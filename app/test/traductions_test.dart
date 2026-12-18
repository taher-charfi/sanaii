import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanai3i/data/referentiels.dart';
import 'package:sanai3i/l10n/traductions.dart';
import 'package:sanai3i/screens/moderation_screen.dart';
import 'package:sanai3i/services/services.dart';

void main() {
  test("chaque phrase de l'interface a sa version arabe", () {
    // Toute chaîne écrite en français dans les écrans et les services :
    // une majuscule initiale, sans interpolation.
    final litteral = RegExp(r"'((?:[^'\\\n]|\\.)*)'");
    const ignorees = {
      'Sanaï3i', 'Sanaï', 'FR', 'Français', 'ReadexPro', 'OpenStreetMap',
      'EEE d MMM', 'EEE d MMM, HH:mm', 'WhatsApp', 'Équipe Sanaï3i',
      'Contenu injurieux (exemple de démonstration).',
      'Notifications indisponibles : ', 'EMULATEUR',
      'Panne réparée le jour même.', 'Fuite réparée, travail propre.',
      'Bon garage.', 'Notification non affichée : ',
    };
    final manquants = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('traductions') || f.path.contains('donnees_demo')) {
        continue;
      }
      for (final ligne in f.readAsLinesSync()) {
        final l = ligne.trimLeft();
        if (l.startsWith('//') ||
            l.startsWith('import') ||
            l.startsWith('export')) {
          continue;
        }
        for (final m in litteral.allMatches(ligne)) {
          final s = m[1]!.replaceAll(r"\'", "'");
          if (s.contains(r'$') || ignorees.contains(s)) continue;
          if (!RegExp(r'^[A-ZÀÉÊ1{]').hasMatch(s)) continue;
          if (!arabe.containsKey(s)) manquants.add('${f.path} : $s');
        }
      }
    }
    expect(manquants, isEmpty, reason: manquants.join('\n'));
  });

  test('référentiels, motifs et créneaux traduits', () {
    for (final s in [
      ...Referentiels.metiers.map((m) => m.nom),
      ...Referentiels.zones.map((z) => z.nom),
      ...Referentiels.specialites.values.expand((l) => l),
      ...ModerationService.motifsAvis,
      ...ModerationService.motifsProfil,
      ...ModerationScreen.motifsRefus,
      ...RendezVousService.creneaux.values,
    ]) {
      expect(arabe.containsKey(s), isTrue, reason: s);
    }
  });

  test('les paramètres sont conservés en arabe', () {
    final p = RegExp(r'\{\w+\}');
    arabe.forEach((fr, ar) => expect(p.allMatches(ar).map((m) => m[0]).toSet(),
        p.allMatches(fr).map((m) => m[0]).toSet(),
        reason: fr));
  });
}
