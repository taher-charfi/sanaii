import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../services/firebase_service.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import '../widgets/contact.dart';
import 'accueil_screen.dart';
import 'compte_screen.dart';
import 'espace_artisan_screen.dart';

/// Barre du bas commune : Rechercher, Espace artisan, Compte.
class Coquille extends StatefulWidget {
  const Coquille({super.key});

  @override
  State<Coquille> createState() => CoquilleState();
}

class CoquilleState extends State<Coquille> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void allerA(int i) => context.app.changerOnglet(i);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final app = context.app;
    app.tic();
    final id = app.contactEnAttente;
    if (id == null) return;
    app.contactEnAttente = null;
    final c = app.depots.contacts.parId(id);
    if (c != null) {
      // Laisse l'écran se réafficher avant d'ouvrir la feuille.
      Timer(const Duration(milliseconds: 350), () {
        if (mounted) proposerAvis(context, c);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final a = app.artisan;
    final alertes = a == null ? 0 : app.notifications.nonLues(a.id);
    final alertesClient = app.notifications.nonLues(app.client.id);
    return PopScope(
      canPop: app.onglet == 0,
      onPopInvokedWithResult: (sorti, _) {
        if (!sorti) allerA(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            if (app.distant case final d?) _EtatBase(d.etat),
            Expanded(
              child: IndexedStack(index: app.onglet, children: [
                AccueilScreen(ouvrirEspaceArtisan: () => allerA(1)),
                const EspaceArtisanScreen(),
                const CompteScreen(),
              ]),
            ),
          ]),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFE2E4E8)))),
          child: NavigationBar(
            selectedIndex: app.onglet,
            onDestinationSelected: allerA,
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.search),
                  label: context.tr('Rechercher')),
              NavigationDestination(
                  icon: Badge(
                      isLabelVisible: alertes > 0,
                      label: Text('$alertes'),
                      child: const Icon(Icons.work_outline)),
                  label: context.tr('Espace artisan')),
              NavigationDestination(
                  icon: Badge(
                      isLabelVisible: alertesClient > 0,
                      label: Text('$alertesClient'),
                      child: const Icon(Icons.person_outline)),
                  label: context.tr('Compte')),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandeau affiché tant que la base partagée n'est pas à jour.
class _EtatBase extends StatelessWidget {
  const _EtatBase(this.etat);
  final EtatBase etat;

  @override
  Widget build(BuildContext context) {
    final texte = switch (etat) {
      EtatBase.pret => null,
      EtatBase.chargement => 'Chargement des artisans…',
      EtatBase.horsLigne =>
        'Hors connexion : les dernières données connues sont affichées.',
      EtatBase.refuse =>
        'Accès à la base refusé. Vérifiez les règles Firestore.',
    };
    if (texte == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: C.jaunePale,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(context.tr(texte), style: context.textes.bodySmall),
      ),
    );
  }
}
