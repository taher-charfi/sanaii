import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/referentiels.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';
import '../widgets/communs.dart';
import '../widgets/contact.dart';
import 'accueil_screen.dart';

/// E2 · Résultats, en liste ou sur la carte.
class ResultatsScreen extends StatefulWidget {
  const ResultatsScreen(
      {super.key, this.metier, this.texte = '', this.urgence = false});
  final Metier? metier;
  final String texte;
  final bool urgence;

  @override
  State<ResultatsScreen> createState() => _ResultatsScreenState();
}

class _ResultatsScreenState extends State<ResultatsScreen> {
  late Metier? _metier = widget.metier;
  late bool _dispo = widget.urgence || context.app.dispoSeulement;
  bool _note4 = false;
  double _rayon = 10;
  Tri _tri = Tri.distance;
  bool _carte = false;
  int? _selection;

  static const _tris = {
    Tri.distance: 'Distance',
    Tri.note: 'Meilleures notes',
    Tri.prix: 'Prix',
  };

  Future<void> _reglages() => context.feuille(StatefulBuilder(
        builder: (ctx, maj) {
          void appliquer(VoidCallback f) {
            setState(f);
            maj(() {});
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(ctx.tr('Affiner la recherche'),
                      style: ctx.textes.titleLarge),
                  const SizedBox(height: 16),
                  Text(ctx.tr('Trier par'), style: ctx.textes.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final e in _tris.entries)
                      PuceFiltre(
                          texte: ctx.tr(e.value),
                          actif: _tri == e.key,
                          onTap: () => appliquer(() => _tri = e.key)),
                  ]),
                  const SizedBox(height: 18),
                  Text(ctx.tr('Rayon : {n} km', {'n': _rayon.round()}),
                      style: ctx.textes.titleSmall),
                  Slider(
                      value: _rayon,
                      min: 2,
                      max: 30,
                      divisions: 14,
                      activeColor: C.anthracite,
                      label: ctx.tr('{n} km', {'n': _rayon.round()}),
                      onChanged: (v) => appliquer(() => _rayon = v)),
                  const SizedBox(height: 8),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(ctx.tr('Afficher les résultats'))),
                ]),
          );
        },
      ));

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final res = app.recherche.rechercher(_metier, app.lieu,
        dispoMaintenant: _dispo,
        noteMin: _note4 ? 4 : 0,
        rayonKm: _rayon,
        tri: _tri,
        texte: widget.texte);
    final titre = widget.urgence
        ? context.tr('Urgence')
        : _metier != null
            ? context.tr(_metier!.nom)
            : widget.texte.isEmpty
                ? context.tr('Tous les artisans')
                : '« ${widget.texte} »';
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titre),
          InkWell(
            onTap: () => choisirLieu(context),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: Text(
                    '${libelleLieu(context, app.lieu)} · ${context.tr('rayon {n} km', {'n': _rayon.round()})}',
                    overflow: TextOverflow.ellipsis,
                    style: context.textes.bodySmall),
              ),
              const Icon(Icons.expand_more, size: 18, color: C.ardoise),
            ]),
          ),
        ]),
        actions: [
          IconButton(
              tooltip: context.tr('Affiner la recherche'),
              onPressed: _reglages,
              icon: const Icon(Icons.tune)),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            children: [
              PuceFiltre(
                  texte: context.tr('Disponible maintenant'),
                  actif: _dispo,
                  couleur: C.sarcelle,
                  onTap: () => setState(() => _dispo = !_dispo)),
              const SizedBox(width: 8),
              PuceFiltre(
                  texte: context.tr('Note ≥ 4'),
                  actif: _note4,
                  onTap: () => setState(() => _note4 = !_note4)),
              if (widget.urgence || (widget.metier == null && widget.texte.isEmpty))
                for (final m in Referentiels.metiers) ...[
                  const SizedBox(width: 8),
                  PuceFiltre(
                      texte: context.tr(m.nom),
                      actif: _metier?.id == m.id,
                      onTap: () => setState(
                          () => _metier = _metier?.id == m.id ? null : m)),
                ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(children: [
            Expanded(
                child: Text(
                    context.tr(
                        res.length == 1
                            ? '1 artisan trouvé'
                            : '{n} artisans trouvés',
                        {'n': res.length}),
                    style: context.textes.bodySmall)),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: C.anthracite,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: C.anthracite,
                  side: const BorderSide(color: C.trait),
                  padding: const EdgeInsets.symmetric(horizontal: 10)),
              segments: [
                ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.view_agenda_outlined, size: 18),
                    label: Text(context.tr('Liste'))),
                ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.map_outlined, size: 18),
                    label: Text(context.tr('Carte'))),
              ],
              selected: {_carte},
              onSelectionChanged: (s) => setState(() {
                _carte = s.first;
                _selection = null;
              }),
            ),
            const SizedBox(width: 8),
          ]),
        ),
        Expanded(
            child: res.isEmpty
                ? _vide(context)
                : _carte
                    ? _vueCarte(context, app, res)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: res.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => CarteArtisan(res[i]),
                      )),
      ]),
    );
  }

  Widget _vide(BuildContext context) => EtatVide(
        icone: Icons.search_off,
        titre: context.tr('Aucun artisan ici pour le moment'),
        texte: context.tr('Élargissez la zone ou retirez un filtre.'),
        actions: [
          if (_rayon < 30)
            FilledButton(
                onPressed: () => setState(() => _rayon = 30),
                child: Text(context.tr('Élargir à 30 km'))),
          if (_dispo || _note4)
            OutlinedButton(
                onPressed: () => setState(() => _dispo = _note4 = false),
                child: Text(context.tr('Retirer les filtres'))),
        ],
      );

  Widget _vueCarte(BuildContext context, AppState app, List<Resultat> res) {
    final choisi =
        res.where((r) => r.artisan.id == _selection).firstOrNull;
    final centre = LatLng(app.lieu.latitude, app.lieu.longitude);
    return Stack(children: [
      FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.coordinates(
            coordinates: [
              centre,
              for (final r in res)
                LatLng(r.artisan.latitude, r.artisan.longitude),
            ],
            padding: const EdgeInsets.all(56),
            maxZoom: 15,
          ),
          interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
          onTap: (_, _) => setState(() => _selection = null),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'tn.annuaire.mobile',
          ),
          CircleLayer(circles: [
            CircleMarker(
                point: centre,
                radius: 9,
                color: const Color(0xFF1A73E8),
                borderColor: Colors.white,
                borderStrokeWidth: 3),
          ]),
          MarkerLayer(markers: [
            for (final r in res)
              Marker(
                point: LatLng(r.artisan.latitude, r.artisan.longitude),
                width: 52,
                height: 52,
                child: Semantics(
                  button: true,
                  label: r.artisan.nom,
                  child: GestureDetector(
                    onTap: () => setState(() => _selection = r.artisan.id),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: r.artisan.id == _selection
                                ? C.anthracite
                                : Colors.white,
                            width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0x40000000), blurRadius: 6)
                        ],
                      ),
                      child: AvatarDispo(r.artisan, taille: 48),
                    ),
                  ),
                ),
              ),
          ]),
          const SimpleAttributionWidget(
              source: Text('OpenStreetMap'), alignment: Alignment.topRight),
        ],
      ),
      if (choisi != null)
        Positioned(
            left: 12, right: 12, bottom: 20, child: CarteArtisan(choisi)),
    ]);
  }
}

class PuceFiltre extends StatelessWidget {
  const PuceFiltre(
      {super.key,
      required this.texte,
      required this.actif,
      required this.onTap,
      this.couleur = C.anthracite});
  final String texte;
  final bool actif;
  final VoidCallback onTap;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: actif,
        child: Material(
          color: actif ? couleur : Colors.white,
          shape: StadiumBorder(
              side: BorderSide(color: actif ? couleur : const Color(0xFFC4C8CE))),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 42),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (actif) ...[
                  const Icon(Icons.check, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Text(texte,
                    style: context.textes.labelMedium!.copyWith(
                        color: actif ? Colors.white : C.anthracite)),
              ]),
            ),
          ),
        ),
      );
}
