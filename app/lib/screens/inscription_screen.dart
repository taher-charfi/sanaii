import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/referentiels.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import 'accueil_screen.dart';
import 'resultats_screen.dart';
import 'verification_screen.dart';

class _Etapes extends StatelessWidget {
  const _Etapes(this.etape, this.texte);
  final int etape;
  final String texte;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          for (var i = 1; i <= 3; i++) ...[
            if (i > 1) const SizedBox(width: 6),
            Expanded(
              child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                      color: i <= etape ? C.jaune : C.trait,
                      borderRadius: BorderRadius.circular(3))),
            ),
          ],
        ]),
        const SizedBox(height: 8),
        Text(context.tr(texte), style: context.textes.bodySmall),
      ]);
}

/// E7 · Inscription artisan, étape 1.
class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _d = DonneesInscription();
  final _nom = TextEditingController();
  final _tel = TextEditingController();
  String? _telVerifie;

  @override
  void dispose() {
    _nom.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _continuer() async {
    final app = context.app;
    _d
      ..nom = _nom.text
      ..telephone = _tel.text;
    String? erreur;
    if (_d.metier == null || _d.zone == null || _d.nom.trim().length < 2) {
      erreur = 'Complétez le métier, le nom et la zone.';
    } else if (!AuthService.telephoneValide(_d.telephone)) {
      erreur = 'Saisissez un numéro à 8 chiffres.';
    } else if (!_d.consentement) {
      erreur = 'Acceptez la publication de votre numéro pour continuer.';
    } else if (app.inscription.parTelephone(_d.telephone) != null) {
      erreur = 'Ce numéro a déjà un profil. Connectez-vous.';
    }
    if (erreur != null) {
      context.message(erreur);
      return;
    }
    if (_telVerifie != _d.telephone) {
      _telVerifie = await context.ouvrir<String>(
          VerificationScreen.artisan(telephone: _d.telephone));
      if (_telVerifie == null || !mounted) return;
    }
    await context.ouvrir(RealisationsScreen(_d));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Créer mon profil artisan'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const _Etapes(1, 'Étape 1 sur 3 · Informations · environ 2 min'),
            TitreSection(context.tr('Quel est votre métier ?')),
            GrilleMetiers(
                metiers: Referentiels.metiers,
                choisi: _d.metier,
                onTap: (m) => setState(() => _d.metier = m)),
            ChampLabel(
              context.tr('Nom et prénom'),
              child: TextField(
                  controller: _nom,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  decoration:
                      InputDecoration(hintText: context.tr('Ex. : Ali Ben Salah'))),
            ),
            ChampLabel(
              context.tr('Téléphone (appels et WhatsApp)'),
              child: ChampTelephone(
                  controller: _tel, onChanged: (_) => setState(() {})),
            ),
            ChampLabel(
              context.tr('Zone d\'intervention'),
              child: ChampZone(
                  zone: _d.zone,
                  rayon: _d.rayonKm,
                  onZone: (z) => setState(() => _d.zone = z),
                  onRayon: (r) => setState(() => _d.rayonKm = r)),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _d.whatsapp,
              onChanged: (v) => setState(() => _d.whatsapp = v!),
              title: Text(context.tr('Ce numéro est aussi mon numéro WhatsApp'),
                  style: context.textes.bodyMedium),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _d.consentement,
              onChanged: (v) => setState(() => _d.consentement = v!),
              title: Text(
                  context.tr('J\'accepte que mon numéro soit visible des clients'),
                  style: context.textes.bodyMedium),
            ),
          ],
        ),
        bottomNavigationBar: BarreAction(children: [
          FilledButton(
              onPressed: _continuer, child: Text(context.tr('Continuer'))),
        ]),
      );
}

class ChampZone extends StatelessWidget {
  const ChampZone(
      {super.key,
      required this.zone,
      required this.rayon,
      required this.onZone,
      required this.onRayon});
  final Zone? zone;
  final int rayon;
  final ValueChanged<Zone> onZone;
  final ValueChanged<int> onRayon;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        DropdownButtonFormField<int>(
          initialValue: zone?.id,
          isExpanded: true,
          hint: Text(context.tr('Choisir une zone')),
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.place_outlined, color: C.sarcelle)),
          items: [
            for (final z in Referentiels.zones)
              DropdownMenuItem(
                  value: z.id,
                  child: Text(context.tr(z.nom),
                      style: context.textes.bodyLarge)),
          ],
          onChanged: (id) => onZone(Referentiels.zone(id!)),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final r in const [5, 10, 20, 30])
            PuceFiltre(
                texte: context.tr('{n} km', {'n': r}),
                actif: rayon == r,
                onTap: () => onRayon(r)),
        ]),
      ]);
}

/// E8 · Réalisations et prix, étape 2.
class RealisationsScreen extends StatefulWidget {
  const RealisationsScreen(this.donnees, {super.key});
  final DonneesInscription donnees;

  @override
  State<RealisationsScreen> createState() => _RealisationsScreenState();
}

class _RealisationsScreenState extends State<RealisationsScreen> {
  late final _d = widget.donnees;
  final _prix = GlobalKey<EditeurPrixState>();

  void _envoyer({bool passer = false}) {
    final app = context.app;
    if (!passer) {
      final prix = _prix.currentState!.valeurs();
      if (prix == null) return;
      _d.prestations = prix;
    }
    late Artisan a;
    if (!essayer(context, () => a = app.inscription.inscrire(_d))) return;
    app.connecterArtisan(a);
    Navigator.of(context).popUntil((r) => r.isFirst);
    context.message('Profil envoyé. L\'équipe le vérifie avant publication.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('Créer mon profil artisan'))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const _Etapes(2, 'Étape 2 sur 3 · Réalisations et prix'),
            TitreSection(context.tr('Montrez votre travail')),
            Text(context.tr('Ajoutez 3 à 6 photos de vos réalisations.'),
                style: context.textes.bodySmall),
            const SizedBox(height: 10),
            EditeurPhotos(
                photos: _d.photos,
                metier: _d.metier!,
                onChange: () => setState(() {})),
            TitreSection(context.tr('Vos spécialités')),
            ChoixSpecialites(
                metier: _d.metier!,
                choisies: _d.specialites,
                onChange: () => setState(() {})),
            TitreSection(context.tr('Prix indicatifs (facultatif)')),
            Text(
                context.tr(
                    'Affichés « dès … DT » ; vous confirmez le prix au téléphone.'),
                style: context.textes.bodySmall),
            const SizedBox(height: 10),
            EditeurPrix(key: _prix, initiales: _d.prestations),
            const SizedBox(height: 16),
            Note(
                context.tr(
                    'Étape 3 : l\'équipe Sanaï3i vérifie votre profil avant sa publication.'),
                icone: Icons.verified_user_outlined,
                fond: C.sarcellePale,
                couleur: C.sarcelle),
          ],
        ),
        bottomNavigationBar: BarreAction(children: [
          FilledButton(
              onPressed: _envoyer,
              child: Text(context.tr('Envoyer pour validation'))),
          TextButton(
              onPressed: () => _envoyer(passer: true),
              child: Text(context.tr('Passer cette étape'))),
        ]),
      );
}

class ChoixSpecialites extends StatelessWidget {
  const ChoixSpecialites(
      {super.key,
      required this.metier,
      required this.choisies,
      required this.onChange});
  final Metier metier;
  final List<String> choisies;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in Referentiels.specialites[metier.id]!)
          PuceFiltre(
              texte: context.tr(s),
              actif: choisies.contains(s),
              onTap: () {
                choisies.contains(s) ? choisies.remove(s) : choisies.add(s);
                onChange();
              }),
      ]);
}

class EditeurPhotos extends StatelessWidget {
  const EditeurPhotos(
      {super.key,
      required this.photos,
      required this.metier,
      required this.onChange});
  final List<String> photos;
  final Metier metier;
  final VoidCallback onChange;

  static const max = 6;

  Future<void> _ajouter(BuildContext context) async {
    final source = await context.feuille<ImageSource>(Builder(
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(ctx.tr('Prendre une photo')),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(ctx.tr('Choisir dans la galerie')),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          const SizedBox(height: 12),
        ]),
      ),
    ));
    if (source == null) return;
    try {
      final f = await ImagePicker()
          .pickImage(source: source, maxWidth: 640, maxHeight: 640, imageQuality: 55);
      if (f == null) return;
      photos.add(base64Encode(await f.readAsBytes()));
      onChange();
    } catch (_) {
      if (context.mounted) {
        context.message('Photo impossible. Vérifiez l\'accès aux images.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        children: [
          for (final p in photos)
            Stack(children: [
              Positioned.fill(child: PhotoRealisation(p, metier)),
              PositionedDirectional(
                top: 2,
                end: 2,
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: C.anthracite),
                  tooltip: context.tr('Retirer cette photo'),
                  iconSize: 18,
                  onPressed: () {
                    photos.remove(p);
                    onChange();
                  },
                  icon: const Icon(Icons.close),
                ),
              ),
            ]),
          if (photos.length < max)
            Bloc(
              padding: const EdgeInsets.all(4),
              onTap: () => _ajouter(context),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_outlined, color: C.ardoise),
                    const SizedBox(height: 6),
                    Text(context.tr('Ajouter'),
                        style: context.textes.labelMedium),
                  ]),
            ),
        ],
      );
}

class EditeurPrix extends StatefulWidget {
  const EditeurPrix({super.key, required this.initiales});
  final List<Prestation> initiales;

  @override
  State<EditeurPrix> createState() => EditeurPrixState();
}

class EditeurPrixState extends State<EditeurPrix> {
  late final _lignes = [
    for (final p in widget.initiales) _ligne(p.libelle, '${p.prix}'),
    if (widget.initiales.isEmpty) _ligne('', ''),
  ];

  (TextEditingController, TextEditingController) _ligne(String l, String p) =>
      (TextEditingController(text: l), TextEditingController(text: p));

  @override
  void dispose() {
    for (final (a, b) in _lignes) {
      a.dispose();
      b.dispose();
    }
    super.dispose();
  }

  /// Lignes remplies ; `null` si l'une est incomplète.
  List<Prestation>? valeurs() {
    final res = <Prestation>[];
    for (final (l, p) in _lignes) {
      final libelle = l.text.trim(), prix = int.tryParse(p.text) ?? 0;
      if (libelle.isEmpty && p.text.isEmpty) continue;
      if (libelle.isEmpty || prix <= 0) {
        context.message('Indiquez un service et un prix sur chaque ligne.');
        return null;
      }
      res.add(Prestation(libelle, prix));
    }
    return res;
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, (l, p)) in _lignes.indexed)
          Padding(
            key: ObjectKey(l),
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Expanded(
                flex: 5,
                child: TextField(
                    controller: l,
                    inputFormatters: [LengthLimitingTextInputFormatter(40)],
                    decoration: InputDecoration(
                        hintText: context.tr('Service, ex. diagnostic'))),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextField(
                    controller: p,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: InputDecoration(
                        hintText: context.tr('Prix'),
                        suffixText: context.tr('DT'))),
              ),
              IconButton(
                  tooltip: context.tr('Retirer ce service'),
                  onPressed: () => setState(() => _lignes.removeAt(i)),
                  icon: const Icon(Icons.close, color: C.ardoise)),
            ]),
          ),
        if (_lignes.length < 8)
          TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => setState(() => _lignes.add(_ligne('', ''))),
              icon: const Icon(Icons.add),
              label: Text(context.tr('Ajouter un service'))),
      ]);
}
