import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sanai3i/main.dart';
import 'package:sanai3i/models/models.dart';
import 'package:sanai3i/repositories/stockage.dart';
import 'package:sanai3i/screens/avis_screen.dart';
import 'package:sanai3i/screens/compte_screen.dart';
import 'package:sanai3i/screens/espace_artisan_screen.dart';
import 'package:sanai3i/screens/inscription_screen.dart';
import 'package:sanai3i/screens/moderation_screen.dart';
import 'package:sanai3i/screens/profil_screen.dart';
import 'package:sanai3i/screens/resultats_screen.dart';
import 'package:sanai3i/screens/verification_screen.dart';
import 'package:sanai3i/services/app_state.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    final police = FontLoader('ReadexPro');
    for (final w in [400, 500, 600, 700]) {
      police.addFont(rootBundle.load('assets/fonts/ReadexPro-$w.ttf'));
    }
    await police.load();
  });

  Future<AppState> lancer(WidgetTester tester,
      {Langue langue = Langue.fr, Size taille = const Size(390, 844)}) async {
    tester.view
      ..physicalSize = taille
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = AppState(StockageMemoire(),
        horloge: () => DateTime(2026, 11, 30, 9, 41))
      ..langue = langue;
    await tester.pumpWidget(Sanai3iApp(app));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> toucher(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  testWidgets('Taher : métier, résultats, profil', (tester) async {
    await lancer(tester);
    await toucher(tester, find.text('Mécanicien'));
    expect(find.textContaining('artisans trouvés'), findsOneWidget);
    await toucher(tester, find.text('Ali'));
    expect(find.text("Profil validé par l'équipe"), findsOneWidget);
    expect(find.text('Demander un rendez-vous'), findsOneWidget);
  });

  testWidgets('vérification du numéro puis avis', (tester) async {
    final app = await lancer(tester);
    final ali = app.depots.artisans.parId(101)!;
    app.contacts.enregistrerContact(app.client, ali, Canal.appel);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute(builder: (_) => const ProfilScreen(101)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Laisser un avis'), 300,
        scrollable: find.byType(Scrollable).first);
    await toucher(tester, find.text('Laisser un avis'));
    final champs = find.descendant(
        of: find.byType(VerificationScreen), matching: find.byType(TextField));
    await tester.enterText(champs.at(0), 'Taher');
    await tester.enterText(champs.at(1), '60000555');
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Recevoir le code'));
    final note =
        tester.widget<Text>(find.textContaining('Votre code')).data!;
    final code = RegExp(r'\d{6}').firstMatch(note)![0]!;
    await tester.enterText(champs.at(2), code);
    await tester.pumpAndSettle();
    expect(find.byType(AvisScreen), findsOneWidget);
    for (final critere in [
      'Ponctualité',
      'Qualité du travail',
      'Respect du prix'
    ]) {
      await toucher(tester, find.byTooltip('$critere : 5 sur 5'));
    }
    await toucher(tester, find.text("Publier l'avis"));
    expect(app.avis.deClient(app.client, ali)?.noteGlobale(), 5);
    expect(find.text("Besoin d'un artisan ?"), findsOneWidget);
  });

  testWidgets('Ali : couper et rallumer le statut, accepter un rendez-vous',
      (tester) async {
    final app = await lancer(tester);
    await toucher(tester, find.text('Espace artisan'));
    await toucher(tester, find.text('Démonstration : entrer comme Ali'));
    expect(find.text('Bonjour Ali'), findsOneWidget);
    await toucher(tester, find.byType(Switch).hitTestable());
    expect(app.artisan!.estDisponible(app.maintenant), isFalse);
    await toucher(tester, find.byType(Switch).hitTestable());
    expect(find.text('24 h 00'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Accepter'), 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
    await toucher(tester, find.text('Accepter'));
    expect(app.depots.rendezVous.parId(1)!.statut, StatutRdv.accepte);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("passer l'interface en arabe", (tester) async {
    await lancer(tester);
    await toucher(tester, find.text('عربي'));
    final titre = find.text('تحتاج صنايعي؟');
    expect(titre, findsOneWidget);
    expect(Directionality.of(tester.element(titre)), TextDirection.rtl);
  });

  // Aucun écran ne doit déborder, même sur un petit téléphone ou avec un
  // texte agrandi.
  final ecrans = <String, Widget Function(AppState)>{
    'résultats': (_) => const ResultatsScreen(urgence: true),
    'profil': (_) => const ProfilScreen(101),
    'avis': (a) => AvisScreen(a.depots.artisans.parId(101)!),
    'vérification': (_) => const VerificationScreen.client(),
    'inscription': (_) => const InscriptionScreen(),
    'mes avis': (_) => const MesAvisScreen(101),
    'modifier': (a) => ModifierProfilScreen(a.depots.artisans.parId(101)!),
    'prix': (a) => ModifierPrixScreen(a.depots.artisans.parId(101)!),
    'photos': (a) => ModifierPhotosScreen(a.depots.artisans.parId(101)!),
    'modération': (_) => const ModerationScreen(),
    'favoris': (_) => const FavorisScreen(),
    'contacts': (_) => const MesContactsScreen(),
  };
  for (final langue in Langue.values) {
    for (final echelle in [1.0, 1.4]) {
      testWidgets('aucun débordement, ${langue.name}, texte x$echelle',
          (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = echelle;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final app = await lancer(tester,
            langue: langue, taille: const Size(340, 660));
        app.connecterArtisan(app.depots.artisans.parId(101)!);
        app.basculerFavori(app.artisan!);
        app.contacts
            .enregistrerContact(app.client, app.artisan!, Canal.whatsapp);
        await tester.pumpAndSettle();
        Future<void> parcourir(String nom) async {
          for (var i = 0; i < 6; i++) {
            await tester.dragFrom(const Offset(170, 420), const Offset(0, -300));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: nom);
        }

        for (var i = 0; i < 3; i++) {
          await tester.tap(find.byType(NavigationDestination).at(i));
          await tester.pumpAndSettle();
          await parcourir('onglet $i');
        }
        final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
        for (final e in ecrans.entries) {
          nav.push(MaterialPageRoute(builder: (_) => e.value(app)));
          await tester.pumpAndSettle();
          await parcourir(e.key);
          nav.pop();
          await tester.pumpAndSettle();
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
