import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';

/// E6 · Avis multicritère.
class AvisScreen extends StatefulWidget {
  const AvisScreen(this.artisan, {super.key});
  final Artisan artisan;

  @override
  State<AvisScreen> createState() => _AvisScreenState();
}

class _AvisScreenState extends State<AvisScreen> {
  final _texte = TextEditingController();
  final _notes = [0, 0, 0];

  static const _criteres = [
    ('Ponctualité', 'A-t-il répondu ou est-il venu à l\'heure ?'),
    ('Qualité du travail', 'La réparation a-t-elle été bien faite ?'),
    ('Respect du prix', 'Le prix annoncé a-t-il été respecté ?'),
  ];
  static const _libelles = ['', 'Mauvais', 'Moyen', 'Bien', 'Très bien', 'Excellent'];

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  void _publier() {
    final app = context.app;
    final ok = essayer(
        context,
        () => app.avis.publier(
            app.client,
            widget.artisan,
            (ponctualite: _notes[0], qualite: _notes[1], respectPrix: _notes[2]),
            _texte.text));
    if (!ok) return;
    context.message('Merci, votre avis est publié.');
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.artisan;
    final complet = _notes.every((n) => n > 0);
    return Scaffold(
      appBar: AppBar(
          title: Text(context.tr('Votre avis sur {nom}', {'nom': a.nom}))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Bloc(
            couleur: C.gris,
            bord: false,
            child: Row(children: [
              AvatarDispo(a),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isole(a.nom), style: context.textes.titleMedium),
                      Text(titreArtisan(context, a),
                          style: context.textes.bodySmall),
                    ]),
              ),
            ]),
          ),
          for (var i = 0; i < 3; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                  border: i < 2
                      ? const Border(bottom: BorderSide(color: C.trait))
                      : null),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr(_criteres[i].$1),
                        style: context.textes.titleMedium),
                    Text(context.tr(_criteres[i].$2),
                        style: context.textes.bodySmall),
                    const SizedBox(height: 4),
                    Row(children: [
                      for (var n = 1; n <= 5; n++)
                        IconButton(
                          tooltip:
                              '${context.tr(_criteres[i].$1)} : ${context.tr('{n} sur 5', {'n': n})}',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 46, minHeight: 48),
                          onPressed: () => setState(() => _notes[i] = n),
                          icon: Icon(
                              n <= _notes[i]
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 36,
                              color: n <= _notes[i]
                                  ? C.jaune
                                  : const Color(0xFFA5ABB4)),
                        ),
                      Expanded(
                        child: Text(context.tr(_libelles[_notes[i]]),
                            textAlign: TextAlign.end,
                            style: context.textes.labelMedium),
                      ),
                    ]),
                  ]),
            ),
          ChampLabel(
            context.tr('Commentaire (facultatif)'),
            child: TextField(
              controller: _texte,
              maxLines: 3,
              maxLength: AvisService.longueurMax,
              decoration: InputDecoration(
                  hintText: context.tr(
                      'Ex. : rapide et honnête, il a trouvé la panne en dix minutes.')),
            ),
          ),
          Note(context.tr(
              'Les avis signalés sont examinés par l\'équipe Sanaï3i.')),
        ],
      ),
      bottomNavigationBar: BarreAction(children: [
        FilledButton(
            onPressed: complet ? _publier : null,
            child: Text(context
                .tr(complet ? 'Publier l\'avis' : 'Notez les trois critères'))),
      ]),
    );
  }
}
