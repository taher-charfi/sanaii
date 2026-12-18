import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import '../widgets/contact.dart';
import 'moderation_screen.dart';
import 'profil_screen.dart';
import 'rendez_vous_screen.dart';
import 'verification_screen.dart';

class CompteScreen extends StatelessWidget {
  const CompteScreen({super.key});

  Future<void> _moderation(BuildContext context) async {
    final app = context.app;
    if (!app.estAdmin) {
      if (app.distant != null) {
        await context.ouvrir<String>(const VerificationScreen.equipe());
        if (!context.mounted || !app.estAdmin) return;
      } else {
        final ok = await context.feuille<bool>(const _CodeAdmin());
        if (ok != true || !context.mounted) return;
      }
    }
    await context.ouvrir(const ModerationScreen());
  }

  Future<void> _reinitialiser(BuildContext context) async {
    final app = context.app;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('Réinitialiser la démonstration ?')),
        content: Text(c.tr(app.distant != null
            ? 'Sur tous les téléphones, les profils fictifs reviennent à leur état de départ. Leurs avis, contacts, rendez-vous et signalements sont effacés.'
            : 'Vos favoris, contacts, avis et profils créés sur ce téléphone seront effacés.')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(c.tr('Annuler'))),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.tr('Réinitialiser'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await app.reinitialiser();
    } catch (e) {
      debugPrint('démonstration : $e');
      if (context.mounted) {
        context.message('Modification refusée par le serveur. Réessayez.');
      }
      return;
    }
    if (context.mounted) context.message('Données de démonstration rechargées.');
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final c = app.client;
    // Base partagée : réservé à l'équipe.
    final reset = app.distant == null || app.estAdmin;
    final favoris = app.favoris.length;
    final contacts = app.contacts.duClient(c).length;
    final rdv = app.rendezVous.pourClient(c).length;
    final nonLues = app.notifications.nonLues(c.id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Row(children: [
          Expanded(
              child: Text(context.tr('Compte'),
                  style: context.textes.headlineMedium)),
          const ChoixLangue(),
        ]),
        const SizedBox(height: 16),
        Bloc(
          couleur: C.gris,
          bord: false,
          child: Row(children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: c.verifie ? C.jaune : Colors.white,
              child: c.verifie
                  ? Text(c.nom.characters.first.toUpperCase(),
                      style: context.textes.titleLarge)
                  : const Icon(Icons.person_outline, color: C.ardoise),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.verifie ? c.nom : context.tr('Visiteur'),
                        style: context.textes.titleMedium),
                    if (c.verifie)
                      Text(fmtTel(c.telephone),
                          textDirection: TextDirection.ltr,
                          style: context.textes.bodySmall)
                    else
                      Text(
                          context.tr(
                              'Le numéro n\'est demandé que pour un avis ou un rendez-vous.'),
                          style: context.textes.bodySmall),
                  ]),
            ),
            TextButton(
                onPressed: c.verifie
                    ? app.deconnecterClient
                    : () => exigerClientVerifie(context),
                child: Text(
                    context.tr(c.verifie ? 'Déconnexion' : 'Se connecter'))),
          ]),
        ),
        const SizedBox(height: 14),
        Bloc(
          padding: EdgeInsets.zero,
          child: Column(children: [
            _ligne(context, Icons.favorite_border, 'Favoris', '$favoris',
                () => context.ouvrir(const FavorisScreen())),
            _ligne(context, Icons.call_outlined, 'Mes contacts', '$contacts',
                () => context.ouvrir(const MesContactsScreen())),
            _ligne(
                context,
                Icons.event_outlined,
                'Mes rendez-vous',
                '$rdv',
                () =>
                    context.ouvrir(const RendezVousScreen(pourArtisan: false))),
            _ligne(
                context,
                Icons.notifications_outlined,
                'Notifications',
                nonLues == 0 ? '' : '$nonLues',
                () => context.ouvrir(NotificationsScreen(c.id)),
                dernier: true),
          ]),
        ),
        TitreSection(context.tr('Équipe et démonstration')),
        Bloc(
          padding: EdgeInsets.zero,
          child: Column(children: [
            _ligne(context, Icons.admin_panel_settings_outlined, 'Modération',
                '', () => _moderation(context),
                dernier: !reset),
            if (reset)
              _ligne(
                  context,
                  Icons.restart_alt,
                  'Réinitialiser la démonstration',
                  '',
                  () => _reinitialiser(context),
                  dernier: true),
          ]),
        ),
        const SizedBox(height: 18),
        Text(
            context.tr(app.distant != null
                ? 'Sanaï3i, projet SUP\'COM 2025/2026. Version de démonstration : profils et avis fictifs, données partagées par Firebase.'
                : 'Sanaï3i, projet SUP\'COM 2025/2026. Version de démonstration : profils et avis fictifs, données gardées sur ce téléphone.'),
            style: context.textes.bodySmall),
      ],
    );
  }

  Widget _ligne(BuildContext context, IconData icone, String titre,
          String valeur, VoidCallback action, {bool dernier = false}) =>
      DecoratedBox(
        decoration: BoxDecoration(
            border: dernier
                ? null
                : const Border(bottom: BorderSide(color: C.trait))),
        child: ListTile(
          minTileHeight: 56,
          leading: Icon(icone, color: C.anthracite),
          title: Text(context.tr(titre), style: context.textes.bodyLarge),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(valeur, style: context.textes.labelMedium),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: C.ardoise),
          ]),
          onTap: action,
        ),
      );
}

class _CodeAdmin extends StatefulWidget {
  const _CodeAdmin();

  @override
  State<_CodeAdmin> createState() => _CodeAdminState();
}

class _CodeAdminState extends State<_CodeAdmin> {
  final _code = TextEditingController();
  bool _erreur = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _valider() {
    if (context.app.ouvrirAdmin(_code.text)) {
      Navigator.pop(context, true);
    } else {
      setState(() => _erreur = true);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.tr('Accès réservé à l\'équipe'),
                  style: context.textes.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _valider(),
                decoration: InputDecoration(
                    hintText: context.tr('Code de l\'équipe'),
                    errorText:
                        _erreur ? context.tr('Code incorrect.') : null),
              ),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: _valider, child: Text(context.tr('Entrer'))),
            ]),
      );
}

class FavorisScreen extends StatelessWidget {
  const FavorisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final res = [
      for (final id in app.favoris)
        if (app.depots.artisans.parId(id) case final a? when a.estVisible())
          Resultat(a, a.distanceKm(app.lieu.latitude, app.lieu.longitude),
              app.avis.synthese(a).globale, app.avis.synthese(a).nombre)
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Favoris'))),
      body: res.isEmpty
          ? EtatVide(
              icone: Icons.favorite_border,
              titre: context.tr('Aucun favori'),
              texte: context.tr(
                  'Touchez le cœur d\'un artisan pour le retrouver ici, même hors connexion.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: res.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => CarteArtisan(res[i]),
            ),
    );
  }
}

class MesContactsScreen extends StatelessWidget {
  const MesContactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final liste = app.contacts.duClient(app.client);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mes contacts'))),
      body: liste.isEmpty
          ? EtatVide(
              icone: Icons.call_outlined,
              titre: context.tr('Aucun contact'),
              texte: context.tr(
                  'Les artisans que vous appelez apparaissent ici pour les noter plus tard.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: liste.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _carte(context, app, liste[i]),
            ),
    );
  }

  Widget _carte(BuildContext context, AppState app, ContactEvent e) {
    final a = app.depots.artisans.parId(e.artisanId);
    if (a == null) return const SizedBox.shrink();
    final nonJoint = e.issue == IssueContact.nonJoint;
    return Bloc(
      onTap: () => context.ouvrir(ProfilScreen(a.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          AvatarDispo(a),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isole(a.nom), style: context.textes.titleMedium),
                  Text(
                      '${context.tr(e.canal == Canal.appel ? 'Appel' : 'WhatsApp')} · ${fmtIlYa(context, e.date)}',
                      style: context.textes.bodySmall),
                  if (nonJoint)
                    Text(context.tr('Non joint'),
                        style: context.textes.bodySmall),
                ]),
          ),
        ]),
        if (!nonJoint && app.avis.peutNoter(app.client, a)) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
              onPressed: () => laisserAvis(context, a),
              icon: const Icon(Icons.star_outline_rounded),
              label: Text(context.tr('Laisser un avis'))),
        ],
      ]),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen(this.destinataireId, {super.key});
  final int destinataireId;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    final app = context.app;
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => app.notifications.toutLire(widget.destinataireId));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final liste = app.notifications.pour(widget.destinataireId);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Notifications'))),
      body: liste.isEmpty
          ? EtatVide(
              icone: Icons.notifications_outlined,
              titre: context.tr('Rien de nouveau'),
              texte: context.tr(
                  'Les réponses et les demandes de rendez-vous arrivent ici.'))
          : ListView.separated(
              itemCount: liste.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) => ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: const CircleAvatar(
                    backgroundColor: C.jaunePale,
                    child: Icon(Icons.notifications_outlined,
                        color: C.anthracite)),
                title: Text(
                    context.tr(liste[i].message, {
                      for (final e in liste[i].parametres.entries)
                        e.key: context.tr(e.value)
                    }),
                    style: context.textes.bodyMedium),
                subtitle: Text(fmtIlYa(context, liste[i].date),
                    style: context.textes.bodySmall),
              ),
            ),
    );
  }
}
