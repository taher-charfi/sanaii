import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import 'profil_screen.dart';

/// E10 · Modération, réservée à l'équipe.
class ModerationScreen extends StatelessWidget {
  const ModerationScreen({super.key});

  static const motifsRefus = [
    'Photos insuffisantes',
    'Informations incomplètes',
    'Numéro injoignable',
    'Profil en double',
  ];

  Future<void> _refuser(BuildContext context, Artisan a) async {
    final motif = await context.feuille<String>(Builder(
      builder: (ctx) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(ctx.tr('Pourquoi refuser ce profil ?'),
                    style: ctx.textes.titleLarge),
              ),
              for (final m in motifsRefus)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  title: Text(ctx.tr(m), style: ctx.textes.bodyLarge),
                  onTap: () => Navigator.pop(ctx, m),
                ),
            ]),
      ),
    ));
    if (motif == null || !context.mounted) return;
    final app = context.app;
    app.moderation.refuserProfil(app.administrateur, a, motif);
    context.message('Profil de {nom} refusé.', {'nom': a.nom});
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final attente = app.moderation.enAttente();
    final groupes = app.moderation.groupes();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Modération')),
          actions: [
            IconButton(
                tooltip: context.tr('Quitter la modération'),
                onPressed: () {
                  app.fermerAdmin();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.logout)),
            const SizedBox(width: 4),
          ],
          bottom: TabBar(tabs: [
            Tab(
                text: context
                    .tr('Profils à valider ({n})', {'n': attente.length})),
            Tab(text: context.tr('Signalements ({n})', {'n': groupes.length})),
          ]),
        ),
        body: TabBarView(children: [
          attente.isEmpty
              ? EtatVide(
                  icone: Icons.verified_outlined,
                  titre: context.tr('Tout est validé'),
                  texte: context.tr('Les nouveaux profils arriveront ici.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: attente.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _profil(context, app, attente[i]),
                ),
          groupes.isEmpty
              ? EtatVide(
                  icone: Icons.flag_outlined,
                  titre: context.tr('Aucun signalement'),
                  texte: context.tr('Les avis et profils signalés arriveront ici.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: groupes.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) =>
                      _signalement(context, app, groupes[i]),
                ),
        ]),
      ),
    );
  }

  Widget _profil(BuildContext context, AppState app, Artisan a) => Bloc(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            AvatarDispo(a),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${isole(a.nom)} · ${context.tr(a.metier.nom)}',
                        style: context.textes.titleMedium),
                    Text(
                        '${context.tr('Inscription')} ${fmtIlYa(context, a.inscritLe)} · ${context.tr(a.zone.nom)}',
                        style: context.textes.bodySmall),
                  ]),
            ),
          ]),
          if (a.photos.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: a.photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => SizedBox(
                    width: 92, child: PhotoRealisation(a.photos[i], a.metier)),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            Pastille(
                texte: context.tr('Téléphone vérifié'),
                icone: Icons.check_circle_outline,
                fond: C.sarcellePale,
                couleur: C.sarcelle),
            Pastille(
                texte: context.tr('{p} photos, {n} prix',
                    {'p': a.photos.length, 'n': a.prestations.length})),
          ]),
          if (a.prestations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
                a.prestations
                    .map((p) =>
                        '${context.tr(p.libelle)} ${context.tr('dès {n} DT', {'n': p.prix})}')
                    .join(' · '),
                style: context.textes.bodySmall),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: () => _refuser(context, a),
                    child: Text(context.tr('Refuser')))),
            const SizedBox(width: 10),
            Expanded(
                child: FilledButton.icon(
                    onPressed: () {
                      app.moderation.validerProfil(app.administrateur, a);
                      context.message(
                          'Profil de {nom} publié.', {'nom': a.nom});
                    },
                    icon: const Icon(Icons.check),
                    label: Text(context.tr('Valider')))),
          ]),
        ]),
      );

  Widget _signalement(
      BuildContext context, AppState app, List<Signalement> g) {
    final s = g.first;
    final estAvis = s.cibleType == CibleType.avis;
    final avis = estAvis ? app.depots.avis.parId(s.cibleId) : null;
    final artisan =
        app.depots.artisans.parId(estAvis ? avis?.artisanId ?? 0 : s.cibleId);
    final nom = artisan?.nom ?? '';
    void traiter(Decision d, String message) {
      app.moderation.traiterSignalement(g, d);
      context.message(message);
    }

    return Bloc(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const CircleAvatar(
              backgroundColor: C.rougePale,
              child: Icon(Icons.flag_outlined, color: C.rouge)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      context.tr(
                          estAvis ? 'Avis sur {nom}' : 'Profil de {nom}',
                          {'nom': nom}),
                      style: context.textes.titleMedium),
                  Text(
                      '${context.tr(s.motif)} · ${context.tr(g.length == 1 ? 'signalé 1 fois' : 'signalé {n} fois', {'n': g.length})}',
                      style: context.textes.bodySmall),
                ]),
          ),
        ]),
        if (avis != null) ...[
          const SizedBox(height: 12),
          Note(avis.commentaire,
              icone: avis.statut == StatutAvis.masque
                  ? Icons.visibility_off_outlined
                  : Icons.chat_bubble_outline),
          if (avis.statut == StatutAvis.masque)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  context.tr('Masqué aux clients en attente de votre décision.'),
                  style: context.textes.bodySmall),
            ),
        ],
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8)),
                  onPressed: () =>
                      traiter(Decision.ignorer, 'Signalement classé.'),
                  child: Text(context.tr('Ignorer')))),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: C.anthracite,
                    foregroundColor: Colors.white),
                onPressed: () => estAvis
                    ? traiter(Decision.masquer, 'Avis masqué.')
                    : traiter(Decision.suspendre, 'Profil suspendu.'),
                child: Text(
                    context.tr(estAvis ? 'Masquer l\'avis' : 'Suspendre'))),
          ),
        ]),
        if (!estAvis && artisan != null)
          Row(children: [
            TextButton.icon(
                onPressed: () => launchUrl(
                    Uri(scheme: 'tel', path: '+216${artisan.telephone}')),
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text(context.tr('Contacter'))),
            TextButton(
                onPressed: () => context.ouvrir(ProfilScreen(artisan.id)),
                child: Text(context.tr('Voir le profil'))),
          ]),
      ]),
    );
  }
}
