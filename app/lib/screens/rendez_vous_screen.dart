import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import '../widgets/contact.dart';
import 'resultats_screen.dart';

/// Séquence 5 : date, créneau, puis accepté ou refusé. Sans calendrier.
Future<void> demanderRendezVous(BuildContext context, Artisan a) async {
  if (!await exigerClientVerifie(context) || !context.mounted) return;
  final envoye = await context.feuille<bool>(_FormulaireRdv(a));
  if (envoye == true && context.mounted) {
    context.message('Demande envoyée à {nom}. Vous serez prévenu de sa réponse.',
        {'nom': a.nom});
  }
}

class _FormulaireRdv extends StatefulWidget {
  const _FormulaireRdv(this.artisan);
  final Artisan artisan;

  @override
  State<_FormulaireRdv> createState() => _FormulaireRdvState();
}

class _FormulaireRdvState extends State<_FormulaireRdv> {
  final _besoin = TextEditingController();
  late final DateTime _base = DateUtils.dateOnly(context.app.maintenant);
  late DateTime _date = DateUtils.addDaysToDate(_base, 1);
  String _creneau = 'matin';
  String? _erreur;

  @override
  void dispose() {
    _besoin.dispose();
    super.dispose();
  }

  void _envoyer() {
    final app = context.app;
    try {
      app.rendezVous.demander(app.client, widget.artisan, _date, _creneau,
          besoin: _besoin.text);
      Navigator.pop(context, true);
    } on RegleException catch (e) {
      setState(() => _erreur = e.message);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  context.tr('Rendez-vous avec {nom}',
                      {'nom': widget.artisan.nom}),
                  style: context.textes.titleLarge),
              ChampLabel(
                context.tr('Quel jour ?'),
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: 14,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (c, i) {
                      final d = DateUtils.addDaysToDate(_base, i);
                      return PuceFiltre(
                        texte: switch (i) {
                          0 => context.tr('Aujourd\'hui'),
                          1 => context.tr('Demain'),
                          _ => fmtDate(context, d),
                        },
                        actif: d == _date,
                        onTap: () => setState(() => _date = d),
                      );
                    },
                  ),
                ),
              ),
              ChampLabel(
                context.tr('À quel moment ?'),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final e in RendezVousService.creneaux.entries)
                    PuceFiltre(
                        texte: context.tr(e.value),
                        actif: _creneau == e.key,
                        onTap: () => setState(() => _creneau = e.key)),
                ]),
              ),
              ChampLabel(
                context.tr('Votre besoin (facultatif)'),
                child: TextField(
                  controller: _besoin,
                  maxLines: 2,
                  maxLength: 160,
                  decoration: InputDecoration(
                      hintText: context.tr('Ex. : fuite sous l\'évier')),
                ),
              ),
              if (_erreur != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Note(context.tr(_erreur!),
                      icone: Icons.error_outline,
                      fond: C.jaunePale,
                      couleur: C.anthracite),
                ),
              FilledButton(
                  onPressed: _envoyer,
                  child: Text(context.tr('Envoyer la demande'))),
              const SizedBox(height: 8),
              Text(
                  context.tr(
                      'L\'artisan accepte ou refuse. Rien à payer dans l\'application.'),
                  style: context.textes.bodySmall,
                  textAlign: TextAlign.center),
            ]),
      );
}

class CarteRdv extends StatelessWidget {
  const CarteRdv(this.rdv, {super.key, this.pourArtisan = false});
  final RendezVous rdv;
  final bool pourArtisan;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final nom = pourArtisan
        ? rdv.nomClient
        : app.depots.artisans.parId(rdv.artisanId)?.nom ?? '';
    final (texte, icone, fond, couleur) = switch (rdv.statut) {
      StatutRdv.enAttente => (
          'En attente',
          Icons.hourglass_empty,
          C.jaunePale,
          C.anthracite
        ),
      StatutRdv.accepte => (
          'Accepté',
          Icons.check,
          C.sarcellePale,
          C.sarcelle
        ),
      StatutRdv.refuse => ('Refusé', Icons.close, C.gris, C.ardoise),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Bloc(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(isole(nom), style: context.textes.titleMedium)),
            Pastille(
                texte: context.tr(texte),
                icone: icone,
                fond: fond,
                couleur: couleur),
          ]),
          const SizedBox(height: 4),
          Text(
              '${fmtDate(context, rdv.date)} · ${context.tr(RendezVousService.creneaux[rdv.creneau] ?? rdv.creneau)}',
              style: context.textes.bodyMedium),
          if (rdv.besoin.isNotEmpty)
            Text(isole(rdv.besoin), style: context.textes.bodySmall),
          if (pourArtisan && rdv.statut == StatutRdv.enAttente) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => app.rendezVous.repondre(rdv, false),
                      child: Text(context.tr('Refuser')))),
              const SizedBox(width: 10),
              Expanded(
                  child: FilledButton(
                      onPressed: () => app.rendezVous.repondre(rdv, true),
                      child: Text(context.tr('Accepter')))),
            ]),
          ],
        ]),
      ),
    );
  }
}

class RendezVousScreen extends StatelessWidget {
  const RendezVousScreen({super.key, required this.pourArtisan});
  final bool pourArtisan;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final liste = pourArtisan
        ? app.rendezVous.pourArtisan(app.artisan!)
        : app.rendezVous.pourClient(app.client);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Rendez-vous'))),
      body: liste.isEmpty
          ? EtatVide(
              icone: Icons.event_outlined,
              titre: context.tr('Aucun rendez-vous'),
              texte: context.tr(pourArtisan
                  ? 'Les demandes des clients apparaîtront ici.'
                  : 'Ouvrez un profil pour demander un rendez-vous.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final r in liste) CarteRdv(r, pourArtisan: pourArtisan)
              ],
            ),
    );
  }
}
