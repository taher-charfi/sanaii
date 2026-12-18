import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import '../widgets/contact.dart';
import 'rendez_vous_screen.dart';

/// E3 · Profil de l'artisan.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen(this.artisanId, {super.key});
  final int artisanId;

  Future<void> _partager(BuildContext context, Artisan a) async {
    try {
      await SharePlus.instance.share(ShareParams(
          text: context.tr('{nom}, {metier} à {zone}. Contact : {tel}', {
        'nom': a.nom,
        'metier': titreArtisan(context, a),
        'zone': context.tr(a.zone.nom),
        'tel': fmtTel(a.telephone),
      })));
    } catch (_) {
      if (context.mounted) context.message('Partage impossible.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = app.depots.artisans.parId(artisanId);
    // L'artisan et l'équipe peuvent relire un profil non publié.
    final relecture = app.estAdmin || (a != null && a.id == app.artisanId);
    if (a == null || (!a.estVisible() && !relecture)) {
      return Scaffold(
        appBar: AppBar(),
        body: EtatVide(
            icone: Icons.person_off_outlined,
            titre: context.tr('Profil indisponible'),
            texte: context.tr('Cet artisan n\'est plus visible sur Sanaï3i.')),
      );
    }
    final t = app.maintenant;
    final dispo = a.estDisponible(t);
    final s = app.avis.synthese(a);
    final avis = app.avis.publies(a);
    final favori = app.favoris.contains(a.id);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 118,
          backgroundColor: C.anthracite,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                tooltip: context.tr('Partager ce profil'),
                onPressed: () => _partager(context, a),
                icon: const Icon(Icons.share_outlined)),
            IconButton(
                tooltip: context
                    .tr(favori ? 'Retirer des favoris' : 'Ajouter aux favoris'),
                onPressed: () => app.basculerFavori(a),
                icon: Icon(favori ? Icons.favorite : Icons.favorite_border,
                    color: favori ? C.jaune : Colors.white)),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: ColoredBox(
              color: C.anthracite,
              child: Stack(children: [
                PositionedDirectional(
                    end: 18,
                    bottom: -14,
                    child: Icon(iconeMetier(a.metier),
                        size: 104, color: const Color(0xFF30343C))),
              ]),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          sliver: SliverList.list(children: [
            Row(children: [
              AvatarDispo(a, taille: 92),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isole(a.nom), style: context.textes.headlineSmall),
                      Text(
                          '${titreArtisan(context, a)} · ${fmtDistance(context, a.distanceKm(app.lieu.latitude, app.lieu.longitude))}',
                          style: context.textes.bodySmall),
                      const SizedBox(height: 8),
                      if (a.estVisible())
                        Pastille(
                          texte: context.tr('Profil validé par l\'équipe'),
                          icone: Icons.verified_outlined,
                          fond: C.sarcellePale,
                          couleur: C.sarcelle),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: dispo ? C.sarcellePale : C.gris,
                  borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Icon(dispo ? Icons.schedule : Icons.do_not_disturb_on_outlined,
                    color: dispo ? C.sarcelle : C.ardoise),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            context.tr(dispo
                                ? 'Disponible maintenant'
                                : 'Non disponible pour le moment'),
                            style: context.textes.titleSmall!.copyWith(
                                color: dispo ? C.sarcelle : C.anthracite)),
                        Text(
                            dispo
                                ? context.tr(
                                    'Mis à jour {quand}, expire dans {duree}', {
                                    'quand': fmtIlYa(
                                        context, a.disponibilite!.debut),
                                    'duree': fmtDuree(context,
                                        a.disponibilite!.restante(t)),
                                  })
                                : context.tr(
                                    'Demandez un rendez-vous pour plus tard.'),
                            style: context.textes.bodySmall),
                      ]),
                ),
              ]),
            ),
            if (a.description.isNotEmpty || a.specialites.isNotEmpty) ...[
              TitreSection(context.tr('À propos')),
              if (a.description.isNotEmpty)
                Text(isole(a.description), style: context.textes.bodyMedium),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final sp in a.specialites)
                  Pastille(texte: context.tr(sp), couleur: C.anthracite),
              ]),
            ],
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.place_outlined, size: 18, color: C.ardoise),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    context.tr('{zone} et {n} km autour',
                        {'zone': context.tr(a.zone.nom), 'n': a.rayonKm}),
                    style: context.textes.bodySmall),
              ),
            ]),
            TitreSection(
                s.nombre == 0
                    ? context.tr('Avis')
                    : context.tr('Avis {note} / 5',
                        {'note': fmtNote(s.globale)}),
                fin: Text(context.tr('{n} avis', {'n': s.nombre}),
                    style: context.textes.bodySmall)),
            if (s.nombre == 0)
              Text(
                  context.tr(
                      'Contactez cet artisan et laissez le premier avis.'),
                  style: context.textes.bodySmall)
            else ...[
              BarreCritere(context.tr('Ponctualité'), s.ponctualite),
              BarreCritere(context.tr('Qualité du travail'), s.qualite),
              BarreCritere(context.tr('Respect du prix'), s.prix),
            ],
            if (a.photos.isNotEmpty) ...[
              TitreSection(context.tr('Réalisations'),
                  fin: Text(context.tr('{n} photos', {'n': a.photos.length}),
                      style: context.textes.bodySmall)),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: a.photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (c, i) => GestureDetector(
                    onTap: () => _agrandir(context, a, i),
                    child: SizedBox(
                        width: 128,
                        child: PhotoRealisation(a.photos[i], a.metier)),
                  ),
                ),
              ),
            ],
            if (a.prestations.isNotEmpty) ...[
              TitreSection(context.tr('Prix indicatifs'),
                  fin: Text(context.tr('à confirmer avec l\'artisan'),
                      style: context.textes.bodySmall)),
              for (final p in a.prestations)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: const BoxDecoration(
                      border: Border(bottom: BorderSide(color: C.trait))),
                  child: Row(children: [
                    Expanded(
                        child: Text(context.tr(p.libelle),
                            style: context.textes.bodyMedium)),
                    Text(context.tr('dès {n} DT', {'n': p.prix}),
                        style: context.textes.titleSmall),
                  ]),
                ),
            ],
            if (avis.any((v) => v.commentaire.isNotEmpty)) ...[
              TitreSection(context.tr('Derniers avis'),
                  fin: TextButton(
                      onPressed: () => context.ouvrir(TousLesAvisScreen(a.id)),
                      child: Text(context.tr('Tout voir')))),
              for (final v in avis.where((v) => v.commentaire.isNotEmpty).take(3))
                CarteAvis(v),
            ],
            const SizedBox(height: 16),
            if (app.avis.peutNoter(app.client, a))
              OutlinedButton.icon(
                  onPressed: () => laisserAvis(context, a),
                  icon: const Icon(Icons.star_outline_rounded),
                  label: Text(context.tr('Laisser un avis'))),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                    foregroundColor: C.rouge, padding: EdgeInsets.zero),
                onPressed: () => signaler(context, CibleType.profil, a.id),
                icon: const Icon(Icons.flag_outlined, size: 20),
                label: Text(context.tr('Signaler ce profil')),
              ),
            ),
          ]),
        ),
      ]),
      bottomNavigationBar: BarreAction(children: [
        BoutonsContact(a),
        const SizedBox(height: 4),
        TextButton.icon(
            onPressed: () => demanderRendezVous(context, a),
            icon: const Icon(Icons.event_outlined, size: 20),
            label: Text(context.tr('Demander un rendez-vous'))),
      ]),
    );
  }

  void _agrandir(BuildContext context, Artisan a, int i) => showDialog<void>(
        context: context,
        builder: (c) => Dialog(
          insetPadding: const EdgeInsets.all(20),
          backgroundColor: Colors.transparent,
          child: AspectRatio(
            aspectRatio: 1,
            child: PageView(
              controller: PageController(initialPage: i),
              children: [
                for (final p in a.photos)
                  Padding(
                      padding: const EdgeInsets.all(4),
                      child: PhotoRealisation(p, a.metier))
              ],
            ),
          ),
        ),
      );
}

class BarreCritere extends StatelessWidget {
  const BarreCritere(this.libelle, this.note, {super.key});
  final String libelle;
  final double note;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(
              flex: 5, child: Text(libelle, style: context.textes.bodyMedium)),
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                  value: note / 5,
                  minHeight: 8,
                  color: C.jaune,
                  backgroundColor: C.trait),
            ),
          ),
          SizedBox(
              width: 42,
              child: Text(fmtNote(note),
                  textAlign: TextAlign.end, style: context.textes.titleSmall)),
        ]),
      );
}

class CarteAvis extends StatelessWidget {
  const CarteAvis(this.avis, {super.key, this.actions, this.signalable = true});
  final Avis avis;
  final Widget? actions;
  final bool signalable;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Bloc(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isole(avis.auteur), style: context.textes.titleSmall),
                      const SizedBox(height: 2),
                      Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Etoiles(avis.noteGlobale()),
                            Text(fmtIlYa(context, avis.date),
                                style: context.textes.bodySmall),
                          ]),
                    ]),
              ),
              if (signalable)
                IconButton(
                    tooltip: context.tr('Signaler cet avis'),
                    onPressed: () =>
                        signaler(context, CibleType.avis, avis.id),
                    icon: const Icon(Icons.flag_outlined,
                        size: 20, color: C.ardoise)),
            ]),
            if (avis.commentaire.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(isole(avis.commentaire), style: context.textes.bodyMedium),
            ],
            if (avis.reponse.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: C.gris, borderRadius: BorderRadius.circular(12)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Réponse de l\'artisan'),
                          style: context.textes.labelSmall!
                              .copyWith(color: C.ardoise)),
                      Text(isole(avis.reponse), style: context.textes.bodyMedium),
                    ]),
              ),
            ?actions,
          ]),
        ),
      );
}

class TousLesAvisScreen extends StatelessWidget {
  const TousLesAvisScreen(this.artisanId, {super.key});
  final int artisanId;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = app.depots.artisans.parId(artisanId)!;
    final avis = app.avis.publies(a);
    return Scaffold(
      appBar: AppBar(
          title: Text(context.tr('Avis sur {nom}', {'nom': a.nom}))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [for (final v in avis) CarteAvis(v)],
      ),
    );
  }
}

Future<void> signaler(BuildContext context, CibleType type, int id) async {
  final motifs = type == CibleType.profil
      ? ModerationService.motifsProfil
      : ModerationService.motifsAvis;
  final motif = await context.feuille<String>(Builder(
    builder: (ctx) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(ctx.tr('Que se passe-t-il ?'),
                  style: ctx.textes.titleLarge),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                  ctx.tr('L\'équipe Sanaï3i examine chaque signalement.'),
                  style: ctx.textes.bodySmall),
            ),
            for (final m in motifs)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: const Icon(Icons.flag_outlined, color: C.rouge),
                title: Text(ctx.tr(m), style: ctx.textes.bodyLarge),
                onTap: () => Navigator.pop(ctx, m),
              ),
          ]),
    ),
  ));
  if (motif == null || !context.mounted) return;
  if (!await exigerClientVerifie(context) || !context.mounted) return;
  final app = context.app;
  if (essayer(context,
      () => app.moderation.signaler(app.client, type, id, motif))) {
    context.message('Signalement envoyé. Merci.');
  }
}
