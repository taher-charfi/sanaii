import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/donnees_demo.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import 'compte_screen.dart';
import 'inscription_screen.dart';
import 'profil_screen.dart';
import 'rendez_vous_screen.dart';
import 'verification_screen.dart';

/// E9 · Espace artisan.
class EspaceArtisanScreen extends StatelessWidget {
  const EspaceArtisanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AppState>().artisan;
    return a == null ? const _Bienvenue() : _Tableau(a);
  }
}

class _Bienvenue extends StatelessWidget {
  const _Bienvenue();

  Future<void> _connecter(BuildContext context, [String? numero]) async {
    final tel = await context
        .ouvrir<String>(VerificationScreen.artisan(telephone: numero));
    if (tel == null || !context.mounted) return;
    final a = context.app.inscription.parTelephone(tel);
    if (a == null) {
      context.message('Aucun profil avec ce numéro. Créez le vôtre.');
    } else {
      context.app.connecterArtisan(a);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [MarqueSanai3i(), ChoixLangue()]),
          const SizedBox(height: 24),
          Text(context.tr('Faites-vous connaître près de chez vous'),
              style: context.textes.headlineMedium),
          const SizedBox(height: 6),
          Text(context.tr('Gratuit. Les clients vous appellent directement.'),
              style: context.textes.bodyLarge!.copyWith(color: C.ardoise)),
          const SizedBox(height: 22),
          for (final (icone, titre, texte) in const [
            (
              Icons.badge_outlined,
              'Un profil en trois étapes',
              'Métier, zone, photos. Moins de 5 minutes.'
            ),
            (
              Icons.schedule,
              'Disponible quand vous voulez',
              'Le statut s\'éteint seul après 24 h.'
            ),
            (
              Icons.star_outline_rounded,
              'Des avis de vrais clients',
              'Vous pouvez répondre à chacun.'
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(children: [
                CircleAvatar(
                    radius: 24,
                    backgroundColor: C.jaunePale,
                    child: Icon(icone, color: C.anthracite)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr(titre),
                            style: context.textes.titleMedium),
                        Text(context.tr(texte),
                            style: context.textes.bodySmall),
                      ]),
                ),
              ]),
            ),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: () => context.ouvrir(const InscriptionScreen()),
              child: Text(context.tr('Créer mon profil artisan'))),
          const SizedBox(height: 10),
          OutlinedButton(
              onPressed: () => _connecter(context),
              child: Text(context.tr('Déjà inscrit ? Se connecter'))),
          const SizedBox(height: 18),
          Center(
            child: TextButton.icon(
                onPressed: () {
                  if (context.app.distant != null) {
                    _connecter(context, DonneesDemo.telAli);
                    return;
                  }
                  final ali = context.app.inscription
                      .parTelephone(DonneesDemo.telAli);
                  if (ali != null) context.app.connecterArtisan(ali);
                },
                icon: const Icon(Icons.science_outlined, size: 20),
                label: Text(context.tr('Démonstration : entrer comme Ali'))),
          ),
        ],
      );
}

class _Tableau extends StatelessWidget {
  const _Tableau(this.a);
  final Artisan a;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final s = app.avis.synthese(a);
    final rdv = app.rendezVous.pourArtisan(a);
    final attente =
        rdv.where((r) => r.statut == StatutRdv.enAttente).toList();
    final nonLues = app.notifications.nonLues(a.id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Row(children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      context.tr('Bonjour {nom}',
                          {'nom': a.nom.split(' ').first}),
                      style: context.textes.headlineSmall),
                  Text(
                      '${titreArtisan(context, a)} · ${context.tr(a.zone.nom)}',
                      style: context.textes.bodySmall),
                ]),
          ),
          IconButton(
              tooltip: context.tr('Notifications'),
              onPressed: () => context.ouvrir(NotificationsScreen(a.id)),
              icon: Badge(
                  isLabelVisible: nonLues > 0,
                  label: Text('$nonLues'),
                  child: const Icon(Icons.notifications_outlined))),
          const ChoixLangue(),
        ]),
        const SizedBox(height: 14),
        Align(
            alignment: AlignmentDirectional.centerStart,
            child: _Statut(a)),
        if (a.statutProfil == StatutProfil.refuse) ...[
          const SizedBox(height: 12),
          Note(
              context.tr('Motif : {motif}',
                  {'motif': context.tr(a.motifRefus)}),
              icone: Icons.info_outline,
              fond: C.jaunePale,
              couleur: C.anthracite),
          const SizedBox(height: 10),
          OutlinedButton(
              onPressed: () {
                app.inscription.renvoyer(a);
                context.message('Profil renvoyé à l\'équipe.');
              },
              child: Text(context.tr('Renvoyer pour validation'))),
        ],
        const SizedBox(height: 14),
        _CarteDisponibilite(a),
        if (attente.isNotEmpty) ...[
          TitreSection(context.tr('Demandes de rendez-vous'),
              fin: TextButton(
                  onPressed: () => context
                      .ouvrir(const RendezVousScreen(pourArtisan: true)),
                  child: Text(context.tr('Tout voir')))),
          for (final r in attente.take(2)) CarteRdv(r, pourArtisan: true),
        ],
        TitreSection(context.tr('Contacts reçus')),
        _Statistiques(a),
        const SizedBox(height: 16),
        _grille(context, [
          (
            Icons.star_outline_rounded,
            'Mes avis',
            s.nombre == 0
                ? context.tr('Pas encore d\'avis')
                : '${fmtNote(s.globale)} · ${context.tr('{n} avis', {'n': s.nombre})}',
            () => context.ouvrir(MesAvisScreen(a.id))
          ),
          (
            Icons.edit_outlined,
            'Mon profil',
            context.tr('Modifier'),
            () => context.ouvrir(ModifierProfilScreen(a))
          ),
          (
            Icons.photo_outlined,
            'Mes photos',
            context.tr('{n} photos', {'n': a.photos.length}),
            () => context.ouvrir(ModifierPhotosScreen(a))
          ),
          (
            Icons.sell_outlined,
            'Prix indicatifs',
            context.tr('{n} services', {'n': a.prestations.length}),
            () => context.ouvrir(ModifierPrixScreen(a))
          ),
          (
            Icons.event_outlined,
            'Rendez-vous',
            context.tr('{n} au total', {'n': rdv.length}),
            () => context.ouvrir(const RendezVousScreen(pourArtisan: true))
          ),
          (
            Icons.visibility_outlined,
            'Vue client',
            context.tr('Voir mon profil'),
            () => context.ouvrir(ProfilScreen(a.id))
          ),
        ]),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
              onPressed: app.deconnecterArtisan,
              icon: const Icon(Icons.logout, size: 20),
              label: Text(context.tr('Quitter l\'espace artisan'))),
        ),
      ],
    );
  }

  Widget _grille(BuildContext context,
          List<(IconData, String, String, VoidCallback)> items) =>
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent:
                78 + MediaQuery.textScalerOf(context).scale(14) * 3.1),
        itemBuilder: (_, i) {
          final (icone, titre, texte, action) = items[i];
          return Bloc(
            couleur: C.gris,
            bord: false,
            onTap: action,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                      radius: 19,
                      backgroundColor: C.jaunePale,
                      child: Icon(icone, size: 20, color: C.anthracite)),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr(titre),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textes.titleSmall),
                        Text(texte,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textes.bodySmall),
                      ]),
                ]),
          );
        },
      );
}

class _Statut extends StatelessWidget {
  const _Statut(this.a);
  final Artisan a;

  @override
  Widget build(BuildContext context) {
    final (texte, icone, fond, couleur) = switch (a.statutProfil) {
      StatutProfil.valide => (
          'Profil validé, visible par les clients',
          Icons.verified_outlined,
          C.sarcellePale,
          C.sarcelle
        ),
      StatutProfil.enAttente => (
          'En attente de validation par l\'équipe',
          Icons.hourglass_empty,
          C.jaunePale,
          C.anthracite
        ),
      StatutProfil.refuse => (
          'Profil à corriger',
          Icons.edit_note,
          C.jaunePale,
          C.anthracite
        ),
      StatutProfil.suspendu => (
          'Profil suspendu par l\'équipe',
          Icons.block,
          C.rougePale,
          C.rouge
        ),
    };
    return Pastille(
        texte: context.tr(texte), icone: icone, fond: fond, couleur: couleur);
  }
}

/// Le cadran de 24 h en grand, mis à jour chaque seconde.
class _CarteDisponibilite extends StatefulWidget {
  const _CarteDisponibilite(this.a);
  final Artisan a;

  @override
  State<_CarteDisponibilite> createState() => _CarteDisponibiliteState();
}

class _CarteDisponibiliteState extends State<_CarteDisponibilite> {
  late final Timer _battement;

  @override
  void initState() {
    super.initState();
    _battement = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _battement.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = widget.a;
    final t = app.maintenant;
    final actif = a.estDisponible(t);
    final d = a.disponibilite;
    final reste = actif ? d!.restante(t) : Duration.zero;
    // Arrondi à la minute supérieure : « 24 h 00 » juste après l'activation.
    final minutes = (reste.inSeconds / 60).ceil();
    const clair = Color(0xFFC9CDD3);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: C.anthracite, borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(context.tr('Disponible maintenant'),
                style: context.textes.titleLarge!
                    .copyWith(color: Colors.white)),
          ),
          Semantics(
            label: context.tr('Disponible maintenant'),
            child: Switch(
              value: actif,
              onChanged: a.estVisible()
                  ? (v) => v
                      ? essayer(context, () => app.disponibilites.activer(a))
                      : app.disponibilites.desactiver(a)
                  : null,
            ),
          ),
        ]),
        const SizedBox(height: 14),
        SizedBox.square(
          dimension: 190,
          child: CustomPaint(
            painter: PeintreCadran(actif ? d!.fraction(t) : 0,
                epaisseur: 14,
                couleur: C.jaune,
                fond: const Color(0xFF30343C)),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (actif) ...[
                  Text(context.tr('encore'),
                      style: context.textes.bodySmall!.copyWith(color: clair)),
                  Text(
                      context.tr('{h} h {m}', {
                        'h': minutes ~/ 60,
                        'm': (minutes % 60).toString().padLeft(2, '0')
                      }),
                      style: context.textes.headlineMedium!.copyWith(
                          color: C.jaune,
                          fontSize: 34,
                          fontFeatures: const [FontFeature.tabularFigures()])),
                ] else
                  Text(context.tr('Éteint'),
                      style: context.textes.headlineSmall!
                          .copyWith(color: clair)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
            actif
                ? context.tr('Les clients vous voient disponible jusqu\'à {quand}.',
                    {'quand': fmtDate(context, d!.fin, heure: true)})
                : context.tr(a.estVisible()
                    ? 'Activez pour apparaître dans les recherches urgentes.'
                    : 'Votre profil doit être validé avant d\'activer ce statut.'),
            textAlign: TextAlign.center,
            style: context.textes.bodySmall!.copyWith(color: clair)),
        if (actif) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 1.4)),
                onPressed: () {
                  app.disponibilites.activer(a);
                  context.message('Statut renouvelé pour 24 h.');
                },
                icon: const Icon(Icons.refresh),
                label: Text(context.tr('Renouveler pour 24 h'))),
          ),
        ],
      ]),
    );
  }
}

class _Statistiques extends StatelessWidget {
  const _Statistiques(this.a);
  final Artisan a;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    const semaine = Duration(days: 7);
    final parSemaine = app.contacts.parSemaine(a);
    final maxi = max(1, parSemaine.reduce(max));
    final appels = app.contacts.compterContacts(a, semaine, canal: Canal.appel);
    final wa = app.contacts.compterContacts(a, semaine, canal: Canal.whatsapp);
    return Bloc(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${appels + wa}', style: context.textes.headlineMedium),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(context.tr('sur les 7 derniers jours'),
                  style: context.textes.bodySmall),
            ),
          ),
        ]),
        Text(
            context.tr('{a} appels · {w} WhatsApp', {'a': appels, 'w': wa}),
            style: context.textes.bodyMedium),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, n) in parSemaine.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Column(children: [
                Text('$n', style: context.textes.labelMedium),
                const SizedBox(height: 4),
                Container(
                  height: 4 + 52 * n / maxi,
                  decoration: BoxDecoration(
                      color: i == 3 ? C.sarcelle : const Color(0xFFB9D9D8),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(5))),
                ),
                const SizedBox(height: 5),
                Text(
                    i == 3
                        ? context.tr('7 j')
                        : context.tr('-{n} sem.', {'n': 3 - i}),
                    style: context.textes.labelSmall!
                        .copyWith(color: C.ardoise)),
              ]),
            ),
          ],
        ]),
      ]),
    );
  }
}

class MesAvisScreen extends StatelessWidget {
  const MesAvisScreen(this.artisanId, {super.key});
  final int artisanId;

  Future<void> _repondre(BuildContext context, Avis v) async {
    final reponse = await context.feuille<String>(_FeuilleReponse(v.reponse));
    if (reponse != null && context.mounted) {
      context.app.avis.repondre(v, reponse);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = app.depots.artisans.parId(artisanId)!;
    final avis = app.avis.publies(a);
    final s = app.avis.synthese(a);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mes avis'))),
      body: avis.isEmpty
          ? EtatVide(
              icone: Icons.star_outline_rounded,
              titre: context.tr('Pas encore d\'avis'),
              texte: context.tr(
                  'Vos clients peuvent vous noter après un appel ou un rendez-vous.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(children: [
                  Text(fmtNote(s.globale),
                      style: context.textes.headlineMedium),
                  const SizedBox(width: 10),
                  Etoiles(s.globale, taille: 22),
                ]),
                const SizedBox(height: 8),
                BarreCritere(context.tr('Ponctualité'), s.ponctualite),
                BarreCritere(context.tr('Qualité du travail'), s.qualite),
                BarreCritere(context.tr('Respect du prix'), s.prix),
                const SizedBox(height: 14),
                for (final v in avis)
                  CarteAvis(v,
                      signalable: false,
                      actions: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                            style: TextButton.styleFrom(
                                padding: EdgeInsets.zero),
                            onPressed: () => _repondre(context, v),
                            child: Text(context.tr(v.reponse.isEmpty
                                ? 'Répondre'
                                : 'Modifier la réponse'))),
                      )),
              ],
            ),
    );
  }
}

class _FeuilleReponse extends StatefulWidget {
  const _FeuilleReponse(this.initiale);
  final String initiale;

  @override
  State<_FeuilleReponse> createState() => _FeuilleReponseState();
}

class _FeuilleReponseState extends State<_FeuilleReponse> {
  late final _texte = TextEditingController(text: widget.initiale);

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('Votre réponse'),
                  style: context.textes.titleLarge),
              const SizedBox(height: 12),
              TextField(
                  controller: _texte,
                  autofocus: true,
                  maxLines: 3,
                  maxLength: 200),
              FilledButton(
                  onPressed: () => Navigator.pop(context, _texte.text),
                  child: Text(context.tr('Publier la réponse'))),
            ]),
      );
}

class ModifierProfilScreen extends StatefulWidget {
  const ModifierProfilScreen(this.a, {super.key});
  final Artisan a;

  @override
  State<ModifierProfilScreen> createState() => _ModifierProfilScreenState();
}

class _ModifierProfilScreenState extends State<ModifierProfilScreen> {
  late final _nom = TextEditingController(text: widget.a.nom);
  late final _titre = TextEditingController(text: widget.a.titre);
  late final _desc = TextEditingController(text: widget.a.description);
  late Zone _zone = widget.a.zone;
  late int _rayon = widget.a.rayonKm;
  late bool _whatsapp = widget.a.whatsapp;
  late final _specs = [...widget.a.specialites];

  @override
  void dispose() {
    for (final c in [_nom, _titre, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _enregistrer() {
    if (_nom.text.trim().length < 2) {
      context.message('Indiquez votre nom.');
      return;
    }
    final a = widget.a;
    if (a.zone.id != _zone.id) {
      a
        ..zone = _zone
        ..latitude = _zone.latitude
        ..longitude = _zone.longitude;
    }
    a
      ..nom = _nom.text.trim()
      ..titre = _titre.text.trim()
      ..description = _desc.text.trim()
      ..rayonKm = _rayon
      ..whatsapp = _whatsapp
      ..specialites = _specs;
    context.app.inscription.modifier(a);
    context.message('Profil enregistré.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Mon profil'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            ChampLabel(context.tr('Nom et prénom'),
                child: TextField(controller: _nom, maxLength: 40)),
            ChampLabel(context.tr('Activité'),
                child: TextField(
                    controller: _titre,
                    maxLength: 40,
                    decoration: InputDecoration(
                        hintText: context.tr(widget.a.metier.nom)))),
            ChampLabel(context.tr('À propos'),
                child: TextField(
                    controller: _desc,
                    maxLines: 4,
                    maxLength: 300,
                    decoration: InputDecoration(
                        hintText: context.tr(
                            'Votre expérience, ce que vous réparez…')))),
            ChampLabel(context.tr('Vos spécialités'),
                child: ChoixSpecialites(
                    metier: widget.a.metier,
                    choisies: _specs,
                    onChange: () => setState(() {}))),
            ChampLabel(context.tr('Zone d\'intervention'),
                child: ChampZone(
                    zone: _zone,
                    rayon: _rayon,
                    onZone: (z) => setState(() => _zone = z),
                    onRayon: (r) => setState(() => _rayon = r))),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _whatsapp,
              onChanged: (v) => setState(() => _whatsapp = v),
              title: Text(context.tr('Être contacté sur WhatsApp'),
                  style: context.textes.bodyMedium),
            ),
          ],
        ),
        bottomNavigationBar: BarreAction(children: [
          FilledButton(
              onPressed: _enregistrer, child: Text(context.tr('Enregistrer'))),
        ]),
      );
}

class ModifierPhotosScreen extends StatefulWidget {
  const ModifierPhotosScreen(this.a, {super.key});
  final Artisan a;

  @override
  State<ModifierPhotosScreen> createState() => _ModifierPhotosScreenState();
}

class _ModifierPhotosScreenState extends State<ModifierPhotosScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Mes photos'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(context.tr('Ajoutez 3 à 6 photos de vos réalisations.'),
                style: context.textes.bodySmall),
            const SizedBox(height: 12),
            EditeurPhotos(
                photos: widget.a.photos,
                metier: widget.a.metier,
                onChange: () {
                  context.app.inscription.modifier(widget.a);
                  setState(() {});
                }),
          ],
        ),
      );
}

class ModifierPrixScreen extends StatefulWidget {
  const ModifierPrixScreen(this.a, {super.key});
  final Artisan a;

  @override
  State<ModifierPrixScreen> createState() => _ModifierPrixScreenState();
}

class _ModifierPrixScreenState extends State<ModifierPrixScreen> {
  final _prix = GlobalKey<EditeurPrixState>();

  void _enregistrer() {
    final v = _prix.currentState!.valeurs();
    if (v == null) return;
    widget.a.prestations = v;
    context.app.inscription.modifier(widget.a);
    context.message('Prix enregistrés.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Prix indicatifs'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
                context.tr(
                    'Affichés « dès … DT » ; vous confirmez le prix au téléphone.'),
                style: context.textes.bodySmall),
            const SizedBox(height: 12),
            EditeurPrix(key: _prix, initiales: widget.a.prestations),
          ],
        ),
        bottomNavigationBar: BarreAction(children: [
          FilledButton(
              onPressed: _enregistrer, child: Text(context.tr('Enregistrer'))),
        ]),
      );
}
