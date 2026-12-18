import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/referentiels.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import 'resultats_screen.dart';

/// E1 · Accueil et recherche.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key, required this.ouvrirEspaceArtisan});
  final VoidCallback ouvrirEspaceArtisan;

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final _texte = TextEditingController();
  bool _tous = false;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  void _rechercher() {
    FocusScope.of(context).unfocus();
    final texte = _texte.text.trim();
    final m = context.app.recherche
        .reconnaitreMetier(texte, (s) => context.tr(s));
    context.ouvrir(ResultatsScreen(metier: m, texte: m == null ? texte : ''));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final disponibles = app.recherche
        .rechercher(null, app.lieu, dispoMaintenant: true, rayonKm: 10)
        .length;
    final metiers =
        _tous ? Referentiels.metiers : Referentiels.metiers.take(6).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [MarqueSanai3i(), ChoixLangue()]),
        const SizedBox(height: 22),
        Text(context.tr('Besoin d\'un artisan ?'),
            style: context.textes.headlineMedium),
        const SizedBox(height: 4),
        Text(
            context.tr(
                'Trouvez, comparez et contactez un artisan près de vous, sans créer de compte.'),
            style: context.textes.bodyMedium!.copyWith(color: C.ardoise)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: C.gris, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            TextField(
              controller: _texte,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _rechercher(),
              decoration: InputDecoration(
                hintText: context.tr('Métier, ex. plombier'),
                prefixIcon: const Icon(Icons.search, color: C.ardoise),
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: C.trait)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => choisirLieu(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                  child: Row(children: [
                    const Icon(Icons.place_outlined, color: C.sarcelle),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(libelleLieu(context, app.lieu),
                            style: context.textes.titleSmall)),
                    Text(context.tr('Modifier'),
                        style: context.textes.labelMedium!
                            .copyWith(color: C.sarcelle)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
            onPressed: _rechercher,
            icon: const Icon(Icons.search),
            label: Text(context.tr('Rechercher'))),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          value: app.dispoSeulement,
          onChanged: app.changerDispoSeulement,
          title: Text(
              context.tr('Uniquement les artisans disponibles maintenant'),
              style: context.textes.bodyMedium),
        ),
        Bloc(
          couleur: C.anthracite,
          bord: false,
          onTap: () => context.ouvrir(const ResultatsScreen(urgence: true)),
          child: Row(children: [
            SizedBox.square(
              dimension: 46,
              child: CustomPaint(
                painter: PeintreCadran(.78,
                    epaisseur: 4,
                    couleur: C.jaune,
                    fond: const Color(0xFF3A3E46)),
                child: const Icon(Icons.bolt, color: C.jaune, size: 24),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Urgence'),
                        style: context.textes.titleMedium!
                            .copyWith(color: Colors.white)),
                    Text(
                        context.tr('{n} artisans disponibles autour de vous',
                            {'n': disponibles}),
                        style: context.textes.bodySmall!
                            .copyWith(color: const Color(0xFFC9CDD3))),
                  ]),
            ),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ]),
        ),
        TitreSection(context.tr('Métiers'),
            fin: TextButton(
                onPressed: () => setState(() => _tous = !_tous),
                child: Text(context.tr(_tous ? 'Réduire' : 'Tout voir')))),
        GrilleMetiers(
          metiers: metiers,
          onTap: (m) => context.ouvrir(ResultatsScreen(metier: m)),
        ),
        if (app.artisan == null) ...[
          const SizedBox(height: 22),
          Bloc(
            onTap: widget.ouvrirEspaceArtisan,
            child: Row(children: [
              const CircleAvatar(
                  radius: 22,
                  backgroundColor: C.jaunePale,
                  child: Icon(Icons.work_outline, color: C.anthracite)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('Vous êtes artisan ?'),
                          style: context.textes.titleSmall),
                      Text(context.tr('Créez votre profil en moins de 5 min'),
                          style: context.textes.bodySmall),
                    ]),
              ),
              const Icon(Icons.chevron_right, color: C.ardoise),
            ]),
          ),
        ],
      ],
    );
  }
}

String libelleLieu(BuildContext context, Lieu l) => l.gps
    ? context.tr('Ma position, près de {zone}', {'zone': context.tr(l.zone.nom)})
    : context.tr(l.zone.nom);

class GrilleMetiers extends StatelessWidget {
  const GrilleMetiers(
      {super.key, required this.metiers, required this.onTap, this.choisi});
  final List<Metier> metiers;
  final ValueChanged<Metier> onTap;
  final Metier? choisi;

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: metiers.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent:
                58 + MediaQuery.textScalerOf(context).scale(13) * 2.2),
        itemBuilder: (context, i) {
          final m = metiers[i];
          final actif = m.id == choisi?.id;
          return Semantics(
            button: true,
            selected: actif,
            child: Material(
              color: actif ? C.jaunePale : C.gris,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                      color: actif ? C.jaune : Colors.transparent, width: 2)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onTap(m),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(iconeMetier(m), size: 28, color: C.anthracite),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(context.tr(m.nom),
                              style: context.textes.labelMedium),
                        ),
                      ),
                    ]),
              ),
            ),
          );
        },
      );
}

/// Choix de la zone, ou de la position du téléphone.
Future<void> choisirLieu(BuildContext context) async {
  final app = context.app;
  final choix = await context.feuille<Object>(Builder(
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(ctx.tr('Où avez-vous besoin d\'un artisan ?'),
              style: ctx.textes.titleLarge),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: const Icon(Icons.my_location, color: C.sarcelle),
          title: Text(ctx.tr('Utiliser ma position'),
              style: ctx.textes.titleSmall!.copyWith(color: C.sarcelle)),
          onTap: () => Navigator.pop(ctx, 'gps'),
        ),
        const Divider(),
        for (final z in Referentiels.zones)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text(ctx.tr(z.nom), style: ctx.textes.bodyLarge),
            trailing: !app.lieu.gps && app.lieu.zone.id == z.id
                ? const Icon(Icons.check, color: C.sarcelle)
                : null,
            onTap: () => Navigator.pop(ctx, z),
          ),
      ],
    ),
  ));
  if (choix is Zone) app.changerLieu(Lieu.deZone(choix));
  if (choix == 'gps' && context.mounted) await _utiliserPosition(context);
}

Future<void> _utiliserPosition(BuildContext context) async {
  final app = context.app;
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (context.mounted) {
        context.message('Activez la localisation, ou choisissez une zone.');
      }
      return;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    if (p == LocationPermission.denied ||
        p == LocationPermission.deniedForever) {
      if (context.mounted) {
        context.message('Position refusée. Choisissez une zone dans la liste.');
      }
      return;
    }
    if (context.mounted) context.message('Recherche de votre position…');
    final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 12)));
    final zone = Referentiels.zoneLaPlusProche(pos.latitude, pos.longitude);
    final ecart = Zone.distanceEntre(
        zone.latitude, zone.longitude, pos.latitude, pos.longitude);
    if (!context.mounted) return;
    if (ecart > 30) {
      context.message(
          'Sanaï3i couvre le Grand Tunis pour le moment. Choisissez une zone.');
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    app.changerLieu(Lieu(zone, pos.latitude, pos.longitude, gps: true));
  } catch (_) {
    if (context.mounted) {
      context.message('Position introuvable. Choisissez une zone dans la liste.');
    }
  }
}
