import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/donnees_demo.dart';
import '../models/models.dart';
import '../repositories/depots.dart';
import '../repositories/stockage.dart';
import 'services.dart';

enum EtatBase { chargement, pret, horsLigne, refuse }

typedef _Doc = Map<String, dynamic>;

/// Authentification et données partagées.
///
/// Les dépôts restent en mémoire : les flux Firestore les remplissent, et
/// chaque sauvegarde est envoyée ici sous forme de différences.
class ServiceFirebase implements Partage {
  ServiceFirebase._(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Seul numéro admis à la modération ; les règles Firestore le contrôlent.
  static const telEquipe = '60000999';

  /// `--dart-define=EMULATEUR=10.0.2.2` pour les essais.
  static const _emulateur = String.fromEnvironment('EMULATEUR');
  static const _attenteReseau = Duration(seconds: 12);

  late Depots _depots;
  VoidCallback _surSession = () {};
  VoidCallback _surDonnees = () {};
  void Function(String message) _surErreur = (_) {};

  EtatBase etat = EtatBase.chargement;

  final _flux = <StreamSubscription<Object?>>[];
  Timer? _relance;
  int _generation = 0;
  final _aCharger = <String>{};

  /// Collection -> requête -> document -> contenu.
  final _parts = <String, Map<String, Map<String, _Doc>>>{};
  final _connus = <String, Map<String, _Doc>>{};
  final _docs = <String, Map<int, String>>{};

  String? _verification;
  int? _renvoi;
  PhoneAuthCredential? _auto;

  /// Renvoie `null` si Firebase n'est pas configuré sur cette plateforme :
  /// l'application garde alors ses données locales.
  static Future<ServiceFirebase?> ouvrir() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      await Firebase.initializeApp();
      final auth = FirebaseAuth.instance;
      final db = FirebaseFirestore.instance;
      if (_emulateur.isNotEmpty) {
        await auth.useAuthEmulator(_emulateur, 9099);
        db.useFirestoreEmulator(_emulateur, 8080);
      }
      return ServiceFirebase._(auth, db);
    } catch (e) {
      debugPrint('firebase indisponible : $e');
      return null;
    }
  }

  void demarrer(
    Depots depots, {
    required VoidCallback surSession,
    required VoidCallback surDonnees,
    required void Function(String) surErreur,
  }) {
    _depots = depots;
    _surSession = surSession;
    _surDonnees = surDonnees;
    _surErreur = surErreur;
    _connecter();
  }

  void arreter() {
    _generation++;
    _relance?.cancel();
    _fermerFlux();
  }

  // --- Session -----------------------------------------------------------

  String? get uid => _auth.currentUser?.uid;

  /// Huit chiffres, ou `null` pour un visiteur.
  String? get telephone {
    final t = _auth.currentUser?.phoneNumber;
    return t != null && t.startsWith('+216') ? t.substring(4) : null;
  }

  bool get estEquipe => telephone == telEquipe;

  int get idClient => idDepuis(uid ?? '');

  /// Identifiant entier stable, tiré de l'identifiant Firebase.
  static int idDepuis(String uid) {
    var h = 7;
    for (final c in uid.codeUnits) {
      h = (h * 131 + c) % 4503599627370449;
    }
    return h;
  }

  Future<void> _connecter() async {
    final g = ++_generation;
    _relance?.cancel();
    try {
      if (_auth.currentUser == null) {
        await _auth.signInAnonymously().timeout(_attenteReseau);
      }
      if (g == _generation) _ouvrirFlux();
    } catch (e) {
      debugPrint('connexion anonyme : $e');
      if (g == _generation) _echec(EtatBase.horsLigne);
    }
  }

  void _echec(EtatBase e) {
    etat = e;
    _relance?.cancel();
    _relance = Timer(const Duration(seconds: 15), _connecter);
    _surDonnees();
  }

  Future<void> deconnecter() async {
    _fermerFlux();
    await _auth.signOut();
    _vider();
    _surSession();
    await _connecter();
    _surSession();
  }

  /// Envoie le SMS. [surAuto] est appelé si Android lit le code lui-même.
  Future<void> demanderCode(String tel, {required VoidCallback surAuto}) async {
    if (!AuthService.telephoneValide(tel)) {
      throw const RegleException('Saisissez un numéro à 8 chiffres.');
    }
    _auto = null;
    _verification = null;
    final fini = Completer<void>();
    try {
      // Les numéros fictifs sont déclarés dans la console : aucun SMS, aucun
      // contrôle de l'appareil.
      await _auth.setSettings(
          appVerificationDisabledForTesting:
              tel.startsWith('60000') || _emulateur.isNotEmpty);
      await _auth.verifyPhoneNumber(
        phoneNumber: '+216$tel',
        // Sans délai : sinon Android ressert un code déjà utilisé lors d'une
        // reconnexion rapide.
        timeout: Duration.zero,
        forceResendingToken: _renvoi,
        verificationCompleted: (c) {
          _auto = c;
          if (!fini.isCompleted) fini.complete();
          surAuto();
        },
        verificationFailed: (e) {
          if (!fini.isCompleted) fini.completeError(e);
        },
        codeSent: (id, jeton) {
          _verification = id;
          _renvoi = jeton;
          if (!fini.isCompleted) fini.complete();
        },
        codeAutoRetrievalTimeout: (id) => _verification = id,
      );
      await fini.future.timeout(const Duration(seconds: 60));
    } on FirebaseAuthException catch (e) {
      throw _regle(e);
    } on TimeoutException {
      throw const RegleException(
          'Pas de connexion. Vérifiez Internet puis réessayez.');
    }
  }

  /// Faux si le code est incorrect. Sans [code], utilise le code lu par Android.
  Future<bool> verifierCode(String? code) async {
    final preuve = code == null
        ? _auto
        : _verification == null
            ? null
            : PhoneAuthProvider.credential(
                verificationId: _verification!, smsCode: code);
    if (preuve == null) {
      throw const RegleException('Ce code a expiré. Demandez-en un nouveau.');
    }
    try {
      await _utiliser(preuve);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') return false;
      throw _regle(e);
    } on TimeoutException {
      throw const RegleException(
          'Pas de connexion. Vérifiez Internet puis réessayez.');
    }
    _verification = null;
    _auto = null;
    _renvoi = null;
    await _auth.currentUser!.getIdToken(true);
    _ouvrirFlux();
    await _chargerMonCompte();
    _surSession();
    return true;
  }

  Future<void> _utiliser(PhoneAuthCredential preuve) async {
    final u = _auth.currentUser;
    if (u == null || !u.isAnonymous) {
      _fermerFlux();
      try {
        await _auth.signInWithCredential(preuve).timeout(_attenteReseau);
      } catch (_) {
        await _connecter();
        rethrow;
      }
      _vider();
      return;
    }
    try {
      // Le visiteur garde son identité, donc ses contacts.
      await u.linkWithCredential(preuve).timeout(_attenteReseau);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'credential-already-in-use' &&
          e.code != 'account-exists-with-different-credential') {
        rethrow;
      }
      debugPrint("numéro déjà connu : ${e.code} ${e.credential}");
      await _rejoindre(e.credential ?? preuve, u.uid);
    }
  }

  /// Le numéro a déjà un compte : on y transporte les contacts du visiteur.
  Future<void> _rejoindre(AuthCredential preuve, String ancien) async {
    final miens = _depots.contacts.tous
        .where((c) => c.clientId == idDepuis(ancien))
        .toList();
    _fermerFlux();
    Future<void> reecrire() async {
      for (final c in miens) {
        ecrire(
            'contacts',
            ContactEvent(
                id: c.id,
                canal: c.canal,
                date: c.date,
                clientId: idClient,
                artisanId: c.artisanId,
                issue: c.issue));
      }
    }

    final lot = _db.batch();
    for (final c in miens) {
      final d = _docs['contacts']?[c.id];
      if (d != null) lot.delete(_db.collection('contacts').doc(d));
    }
    await lot.commit().timeout(_attenteReseau);
    try {
      await _auth.signInWithCredential(preuve).timeout(_attenteReseau);
    } catch (_) {
      _connus['contacts']?.clear();
      _docs['contacts']?.clear();
      await reecrire();
      await _connecter();
      rethrow;
    }
    final artisans = Map<String, _Doc>.of(_connus['artisans'] ?? {});
    _vider();
    _connus['artisans'] = artisans;
    await reecrire();
  }

  static RegleException _regle(FirebaseAuthException e) {
    debugPrint('auth : ${e.code} ${e.message}');
    return RegleException(switch (e.code) {
      'too-many-requests' => 'Trop d\'essais. Réessayez plus tard.',
      'network-request-failed' =>
        'Pas de connexion. Vérifiez Internet puis réessayez.',
      'session-expired' ||
      'code-expired' =>
        'Ce code a expiré. Demandez-en un nouveau.',
      'billing-not-enabled' ||
      'quota-exceeded' ||
      'operation-not-allowed' =>
        'L\'envoi de SMS n\'est pas activé pour ce numéro.',
      'invalid-phone-number' => 'Saisissez un numéro à 8 chiffres.',
      _ => 'Connexion impossible. Réessayez.',
    });
  }

  // --- Lecture -----------------------------------------------------------

  void _fermerFlux() {
    for (final f in _flux) {
      f.cancel();
    }
    _flux.clear();
  }

  void _vider() {
    _parts.clear();
    _connus.clear();
    _docs.clear();
  }

  void _ouvrirFlux() {
    _fermerFlux();
    _parts.clear();
    _aCharger.clear();
    etat = EtatBase.chargement;
    final g = ++_generation;
    final moi = uid!;
    final tel = telephone;

    void suivre(String cle, String nom, Query<_Doc> q) {
      final ref = '$cle/$nom';
      _aCharger.add(ref);
      _flux.add(q.snapshots(includeMetadataChanges: true).listen((s) {
        if (g != _generation) return;
        (_parts[cle] ??= {})[nom] = {for (final d in s.docs) d.id: d.data()};
        if (!s.metadata.isFromCache) _aCharger.remove(ref);
        _reconstruire(cle);
      }, onError: (Object e) => _fluxCoupe(g, ref, e)));
    }

    Query<_Doc> tout(String c) => _db.collection(c);

    if (estEquipe) {
      for (final c in const [
        'artisans', 'avis', 'contacts', 'rendezVous', 'signalements'
      ]) {
        suivre(c, 'tout', tout(c));
      }
    } else {
      suivre('artisans', 'valides',
          tout('artisans').where('statutProfil', isEqualTo: 'valide'));
      suivre('avis', 'publies',
          tout('avis').where('statut', isEqualTo: 'publie'));
      for (final c in const ['avis', 'contacts', 'rendezVous', 'signalements']) {
        suivre(c, 'miens', tout(c).where('uid', isEqualTo: moi));
      }
      if (tel != null) {
        suivre('artisans', 'moi',
            tout('artisans').where('telephone', isEqualTo: tel));
        for (final c in const ['contacts', 'rendezVous']) {
          suivre(c, 'recus', tout(c).where('telArtisan', isEqualTo: tel));
        }
      }
    }
    _aCharger.add('clients/moi');
    _flux.add(_db
        .collection('clients')
        .doc(moi)
        .snapshots(includeMetadataChanges: true)
        .listen((s) {
      if (g != _generation) return;
      (_parts['clients'] ??= {})['moi'] = {if (s.exists) s.id: s.data()!};
      if (!s.metadata.isFromCache) _aCharger.remove('clients/moi');
      _reconstruire('clients');
    }, onError: (Object e) => _fluxCoupe(g, 'clients/moi', e)));
    _surSession();

    Timer(_attenteReseau, () {
      if (g == _generation && _aCharger.isNotEmpty &&
          etat == EtatBase.chargement) {
        etat = EtatBase.horsLigne;
        _surDonnees();
      }
    });
  }

  void _fluxCoupe(int g, String ref, Object e) {
    if (g != _generation) return;
    debugPrint('flux $ref : $e');
    _fermerFlux();
    _generation++;
    _echec(e is FirebaseException && e.code == 'permission-denied'
        ? EtatBase.refuse
        : EtatBase.horsLigne);
  }

  void _reconstruire(String cle) {
    final docs = <String, _Doc>{};
    for (final p in (_parts[cle] ?? const {}).values) {
      docs.addAll(p);
    }
    _connus[cle] = docs;
    final ids = _docs[cle] = {};
    final depot = _depots.parCle(cle);
    final elements = <Enregistrable>[];
    docs.forEach((docId, d) {
      try {
        final e = depot.lire(_depuisDoc(d) as _Doc);
        ids[e.id] = docId;
        elements.add(e);
      } catch (erreur) {
        debugPrint('document illisible $cle/$docId : $erreur');
      }
    });
    if (_aCharger.isEmpty) etat = EtatBase.pret;
    depot.remplacer(elements);
    _surDonnees();
  }

  /// Après une connexion : profil et nom connus avant de rendre la main.
  Future<void> _chargerMonCompte() async {
    final tel = telephone, moi = uid;
    if (tel == null || moi == null) return;
    try {
      final a = await _db
          .collection('artisans')
          .where('telephone', isEqualTo: tel)
          .get()
          .timeout(_attenteReseau);
      final c =
          await _db.collection('clients').doc(moi).get().timeout(_attenteReseau);
      (_parts['artisans'] ??= {})['moi'] = {
        for (final d in a.docs) d.id: d.data()
      };
      (_parts['clients'] ??= {})['moi'] = {if (c.exists) c.id: c.data()!};
      _reconstruire('artisans');
      _reconstruire('clients');
    } catch (e) {
      debugPrint('compte : $e');
    }
  }

  // --- Écriture ----------------------------------------------------------

  @override
  void ecrire(String cle, Enregistrable e) {
    final d = _versDoc(cle, e.toJson());
    final existant = _docs[cle]?[e.id];
    existant == null ? _creer(cle, e, d) : _modifier(cle, existant, d);
  }

  void _modifier(String cle, String docId, _Doc d) {
    final avant = _connus[cle]?[docId] ?? const {};
    final diff = {
      for (final c in d.entries)
        if (!_egal(avant[c.key], c.value)) c.key: c.value
    };
    if (cle == 'artisans' && !estEquipe && avant['statutProfil'] != 'refuse') {
      // Seule l'équipe change un statut ; l'écran peut en avoir un ancien.
      diff
        ..remove('statutProfil')
        ..remove('motifRefus');
    }
    if (cle == 'avis' && estEquipe) diff['nbSignalements'] = 0;
    if (diff.isEmpty) return;
    (_connus[cle] ??= {})[docId] = {...avant, ...diff};
    _suivre(_db.collection(cle).doc(docId).update(diff));
  }

  void _creer(String cle, Enregistrable e, _Doc d) {
    final moi = uid;
    if (moi == null) {
      _surErreur('Pas de connexion. Vérifiez Internet puis réessayez.');
      return;
    }
    final lot = _db.batch();
    var docId = '${e.id}';
    if (e is Client) {
      docId = moi;
    } else if (e is ContactEvent || e is RendezVous) {
      d['uid'] = moi;
      d['telArtisan'] = _telArtisan(d['artisanId'] as int);
    } else if (e is Avis) {
      docId = '${e.artisanId}_$moi';
      d['uid'] = moi;
      d['nbSignalements'] = 0;
      final (type, id) = _preuve(e.artisanId);
      d['preuveType'] = type;
      d['preuveId'] = id;
    } else if (e is Signalement) {
      final avis = e.cibleType == CibleType.avis;
      final cible = avis ? _docs['avis']![e.cibleId]! : '${e.cibleId}';
      docId = '${e.cibleType.name}_${cible}_$moi';
      d['uid'] = moi;
      d['cibleDoc'] = cible;
      if (avis) {
        final a = _connus['avis']![cible]!;
        final n = ((a['nbSignalements'] as int?) ?? 0) + 1;
        lot.update(_db.collection('avis').doc(cible), {
          'nbSignalements': n,
          'statut': n >= ModerationService.seuilMasquage
              ? StatutAvis.masque.name
              : a['statut'],
        });
      }
    }
    (_docs[cle] ??= {})[e.id] = docId;
    (_connus[cle] ??= {})[docId] = d;
    lot.set(_db.collection(cle).doc(docId), d);
    _suivre(lot.commit());
  }

  String _telArtisan(int id) =>
      _depots.artisans.parId(id)?.telephone ??
      (_connus['artisans']?['$id']?['telephone'] as String? ?? '');

  /// Contact ou rendez-vous qui donne le droit de noter.
  (String, String) _preuve(int artisanId) {
    bool mien(int clientId, int a) => clientId == idClient && a == artisanId;
    final c = _depots.contacts.tous
        .where((c) =>
            mien(c.clientId, c.artisanId) && c.issue != IssueContact.nonJoint)
        .firstOrNull;
    if (c != null) return ('contacts', _docs['contacts']?[c.id] ?? '${c.id}');
    final r = _depots.rendezVous.tous
        .where((r) =>
            mien(r.clientId, r.artisanId) && r.statut == StatutRdv.accepte)
        .firstOrNull;
    return ('rendezVous', '${_docs['rendezVous']?[r?.id] ?? r?.id ?? 0}');
  }

  @override
  void supprimer(String cle, int id) {
    final docId = _docs[cle]?.remove(id);
    if (docId == null) return;
    _connus[cle]?.remove(docId);
    _suivre(_db.collection(cle).doc(docId).delete());
  }

  void _suivre(Future<void> ecriture) {
    ecriture.catchError((Object e) {
      debugPrint('écriture : $e');
      // Le flux a déjà rétabli la valeur du serveur.
      _surErreur('Modification refusée par le serveur. Réessayez.');
    });
  }

  // --- Démonstration -----------------------------------------------------

  /// Recharge les profils fictifs et efface l'activité qui les concerne.
  /// Les profils créés par de vrais comptes sont conservés.
  Future<void> rechargerDemo(DateTime maintenant) async {
    final docs = documentsDemo(maintenant);
    final ids = {
      for (final d in docs)
        if (d.cle == 'artisans') int.parse(d.id)
    };
    final ecritures = <void Function(WriteBatch)>[];

    for (final c in const ['avis', 'contacts', 'rendezVous', 'signalements']) {
      final s = await _db.collection(c).get().timeout(_attenteReseau);
      for (final d in s.docs) {
        final cible = c == 'signalements'
            ? int.tryParse('${d.data()['cibleDoc']}'.split('_').first)
            : d.data()['artisanId'];
        if (ids.contains(cible)) ecritures.add((b) => b.delete(d.reference));
      }
    }

    for (final d in docs) {
      ecritures.add((b) => b.set(_db.collection(d.cle).doc(d.id), d.contenu));
    }
    for (var i = 0; i < ecritures.length; i += 400) {
      final lot = _db.batch();
      for (final e in ecritures.skip(i).take(400)) {
        e(lot);
      }
      await lot.commit().timeout(const Duration(seconds: 40));
    }
  }

  /// Tous les documents de démonstration, historique des comptes compris.
  static List<({String cle, String id, _Doc contenu})> documentsDemo(
      DateTime maintenant) {
    final t = Depots(StockageMemoire());
    DonneesDemo.charger(t, maintenant);
    final docs = <({String cle, String id, _Doc contenu})>[];

    void poser(String cle, String docId, Enregistrable e, _Doc plus) => docs.add(
        (cle: cle, id: docId, contenu: {..._versDoc(cle, e.toJson()), ...plus}));

    for (final a in t.artisans.tous) {
      poser('artisans', '${a.id}', a, {});
    }
    String docAvis(Avis a) => '${a.artisanId}_demo${a.id}';
    final signales = {
      for (final s in t.signalements.tous)
        if (s.cibleType == CibleType.avis) s.cibleId
    };
    for (final a in t.avis.tous) {
      poser('avis', docAvis(a), a, {
        'uid': 'demo',
        'preuveType': 'demo',
        'preuveId': '',
        'nbSignalements': signales.contains(a.id) ? 2 : 0,
      });
    }
    for (final s in t.signalements.tous) {
      final cible = s.cibleType == CibleType.avis
          ? docAvis(t.avis.parId(s.cibleId)!)
          : '${s.cibleId}';
      poser('signalements', '${s.cibleType.name}_${cible}_demo${s.id}', s,
          {'uid': 'demo', 'cibleDoc': cible});
    }
    for (final c in t.contacts.tous) {
      poser('contacts', 'demo${c.id}', c, {
        'uid': 'demo',
        'telArtisan': t.artisans.parId(c.artisanId)!.telephone,
      });
    }
    String tel(int artisan) => t.artisans.parId(artisan)!.telephone;
    for (final r in t.rendezVous.tous) {
      // Les demandes reçues par Ali viennent des comptes clients de test.
      final c = DonneesDemo.comptes[(r.id - 1) % DonneesDemo.comptes.length];
      poser('rendezVous', 'demo${r.id}', r, {
        'uid': c.uid,
        'clientId': idDepuis(c.uid),
        'nomClient': c.nom,
        'telArtisan': tel(r.artisanId),
      });
    }

    var id = 900000;
    void contact(({String uid, String telephone, String nom}) c, int artisan,
            int jours, {List<int>? notes, String commentaire = ''}) {
      id++;
      final date = maintenant.subtract(Duration(days: jours));
      final docContact = 'demo$id';
      poser(
          'contacts',
          docContact,
          ContactEvent(
              id: id,
              canal: id.isEven ? Canal.appel : Canal.whatsapp,
              date: date,
              clientId: idDepuis(c.uid),
              artisanId: artisan,
              issue: IssueContact.joint),
          {'uid': c.uid, 'telArtisan': tel(artisan)});
      if (notes == null) return;
      poser(
          'avis',
          '${artisan}_${c.uid}',
          Avis(
              id: id,
              clientId: idDepuis(c.uid),
              auteur: c.nom,
              artisanId: artisan,
              ponctualite: notes[0],
              qualite: notes[1],
              respectPrix: notes[2],
              commentaire: commentaire,
              date: date.add(const Duration(hours: 5))),
          {
            'uid': c.uid,
            'preuveType': 'contacts',
            'preuveId': docContact,
            'nbSignalements': 0,
          });
    }

    // Nour peut encore noter Mohamed B. (109), et Hamza peut noter Ali (101).
    final [nour, hamza] = DonneesDemo.comptes;
    contact(nour, 101, 6,
        notes: [5, 5, 4], commentaire: 'Panne réparée le jour même.');
    contact(nour, 106, 12,
        notes: [4, 5, 5], commentaire: 'Fuite réparée, travail propre.');
    contact(nour, 109, 1);
    contact(hamza, 102, 8, notes: [4, 4, 3], commentaire: 'Bon garage.');
    contact(hamza, 101, 2);
    return docs;
  }

  // --- Conversion --------------------------------------------------------

  /// Les instants deviennent des `Timestamp`, comparables dans les règles.
  /// Le jour d'un rendez-vous reste un texte : il n'a pas d'heure.
  static _Doc _versDoc(String cle, _Doc j) {
    Object instant(Object? v) => Timestamp.fromDate(DateTime.parse(v as String));
    final d = {...j};
    if (cle != 'rendezVous' && d['date'] != null) d['date'] = instant(d['date']);
    if (d['inscritLe'] != null) d['inscritLe'] = instant(d['inscritLe']);
    if (d['disponibilite'] case final Map<String, dynamic> dispo) {
      d['disponibilite'] = {
        ...dispo,
        'debut': instant(dispo['debut']),
        'fin': instant(dispo['fin']),
      };
    }
    // Copie : les listes des objets en mémoire restent modifiables.
    return d.map((k, v) => MapEntry(k, v is List ? [...v] : v));
  }

  static Object? _depuisDoc(Object? v) => switch (v) {
        Timestamp() => v.toDate().toIso8601String(),
        Map() => <String, dynamic>{
            for (final e in v.entries) e.key as String: _depuisDoc(e.value)
          },
        List() => [for (final e in v) _depuisDoc(e)],
        _ => v,
      };

  static bool _egal(Object? a, Object? b) {
    if (a is List && b is List) {
      return a.length == b.length &&
          [for (var i = 0; i < a.length; i++) _egal(a[i], b[i])]
              .every((x) => x);
    }
    if (a is Map && b is Map) {
      return a.length == b.length &&
          a.keys.every((k) => b.containsKey(k) && _egal(a[k], b[k]));
    }
    return a == b;
  }
}
