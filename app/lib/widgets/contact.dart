import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../screens/avis_screen.dart';
import '../screens/profil_screen.dart';
import '../screens/verification_screen.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import 'communs.dart';

/// Séquence 1 de l'objectif 04 : enregistrer le contact puis ouvrir
/// le téléphone ou WhatsApp.
Future<void> contacter(
    BuildContext context, Artisan artisan, Canal canal) async {
  final app = context.app;
  final message = context.tr(
      'Bonjour {nom}, je vous ai trouvé sur Sanaï3i. J\'ai besoin d\'un service : {metier}, à {zone}. Êtes-vous disponible ?',
      {
        'nom': artisan.nom,
        'metier': context.tr(artisan.metier.nom),
        'zone': context.tr(app.lieu.zone.nom),
      });
  final uri = canal == Canal.appel
      ? Uri(scheme: 'tel', path: '+216${artisan.telephone}')
      : Uri.parse('https://wa.me/216${artisan.telephone}'
          '?text=${Uri.encodeComponent(message)}');

  final evenement = app.contacts.enregistrerContact(app.client, artisan, canal);
  app.contactEnAttente = evenement.id;
  var ouvert = false;
  try {
    ouvert = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ouvert) {
    app.contactEnAttente = null;
    app.contacts.annuler(evenement);
    if (context.mounted) {
      context.message(canal == Canal.appel
          ? 'Impossible d\'ouvrir le téléphone sur cet appareil.'
          : 'Impossible d\'ouvrir WhatsApp sur cet appareil.');
    }
    return;
  }
  // Sur le web, l'application reste affichée : on propose l'avis directement.
  if (kIsWeb && context.mounted) {
    app.contactEnAttente = null;
    await proposerAvis(context, evenement);
  }
}

/// E4 · Retour après le contact.
Future<void> proposerAvis(BuildContext context, ContactEvent c) async {
  final app = context.app;
  final artisan = app.depots.artisans.parId(c.artisanId);
  if (artisan == null) return;
  final dejaNote = app.avis.deClient(app.client, artisan) != null;
  final issue = await context.feuille<String>(SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Builder(
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: AvatarDispo(artisan, taille: 84)),
          const SizedBox(height: 14),
          Text(ctx.tr('Avez-vous pu joindre {nom} ?', {'nom': artisan.nom}),
              style: ctx.textes.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
              ctx.tr(dejaNote
                  ? 'Vous avez déjà noté cet artisan.'
                  : 'Votre avis aide d\'autres clients à choisir : ponctualité, qualité du travail et respect du prix.'),
              style: ctx.textes.bodyMedium!.copyWith(color: C.ardoise),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          if (!dejaNote) ...[
            FilledButton.icon(
                onPressed: () => Navigator.pop(ctx, 'avis'),
                icon: const Icon(Icons.star_outline_rounded),
                label: Text(ctx.tr('Oui, laisser un avis'))),
            const SizedBox(height: 10),
          ],
          OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'tard'),
              child: Text(ctx.tr(dejaNote ? 'Oui' : 'Oui, plus tard'))),
          const SizedBox(height: 4),
          TextButton(
              onPressed: () => Navigator.pop(ctx, 'non'),
              child: Text(ctx.tr('Non, je n\'ai pas pu le joindre'))),
          if (!dejaNote)
            Text(ctx.tr('1 avis par client et par artisan'),
                style: ctx.textes.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    ),
  ));
  if (issue == null) return;
  app.contacts.definirIssue(
      c, issue == 'non' ? IssueContact.nonJoint : IssueContact.joint);
  if (issue == 'avis' && context.mounted) await laisserAvis(context, artisan);
}

/// Vérifie le numéro si besoin (E5), puis ouvre l'avis (E6).
Future<void> laisserAvis(BuildContext context, Artisan artisan) async {
  if (!await exigerClientVerifie(context) || !context.mounted) return;
  await context.ouvrir(AvisScreen(artisan));
}

Future<bool> exigerClientVerifie(BuildContext context) async {
  if (context.app.client.estIdentifie()) return true;
  return await context.ouvrir<bool>(const VerificationScreen.client()) ?? false;
}

class BoutonsContact extends StatelessWidget {
  const BoutonsContact(this.artisan, {super.key});
  final Artisan artisan;

  @override
  Widget build(BuildContext context) {
    // Les deux boutons gardent la même hauteur quand un libellé s'allonge.
    const marge = EdgeInsets.symmetric(horizontal: 8);
    return Row(children: [
      Expanded(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(padding: marge),
          onPressed: () => contacter(context, artisan, Canal.appel),
          icon: const Icon(Icons.call_outlined, size: 20),
          label: Text(context.tr('Appeler'), maxLines: 1),
        ),
      ),
      if (artisan.whatsapp) ...[
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
                padding: marge, backgroundColor: C.whatsapp),
            onPressed: () => contacter(context, artisan, Canal.whatsapp),
            icon: const Icon(Icons.chat_outlined, size: 20),
            label: const Text('WhatsApp', maxLines: 1),
          ),
        ),
      ],
    ]);
  }
}

class CarteArtisan extends StatelessWidget {
  const CarteArtisan(this.resultat, {super.key});
  final Resultat resultat;

  @override
  Widget build(BuildContext context) {
    final a = resultat.artisan;
    final favori = context.watch<AppState>().favoris.contains(a.id);
    return Bloc(
      onTap: () => context.ouvrir(ProfilScreen(a.id)),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AvatarDispo(a, taille: 62),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                        child: Text(isole(a.nom),
                            style: context.textes.titleMedium,
                            overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 5),
                    Icon(Icons.verified_outlined,
                        size: 17,
                        color: C.sarcelle,
                        semanticLabel: context.tr('Profil validé')),
                  ]),
                  Text(
                      '${titreArtisan(context, a)} · ${fmtDistance(context, resultat.distanceKm)}',
                      style: context.textes.bodySmall),
                  const SizedBox(height: 3),
                  Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        NoteResume(resultat.note, resultat.nbAvis),
                        if (a.prixIndicatif != null)
                          Text(
                              context.tr('dès {n} DT',
                                  {'n': a.prixIndicatif!.round()}),
                              style: context.textes.labelMedium),
                      ]),
                  const SizedBox(height: 7),
                  PastilleDispo(a),
                ]),
          ),
          IconButton(
            tooltip: context
                .tr(favori ? 'Retirer des favoris' : 'Ajouter aux favoris'),
            onPressed: () => context.app.basculerFavori(a),
            icon: Icon(favori ? Icons.favorite : Icons.favorite_border,
                color: favori ? C.anthracite : C.ardoise),
          ),
        ]),
        const SizedBox(height: 12),
        BoutonsContact(a),
      ]),
    );
  }
}
