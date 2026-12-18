import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/traductions.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../services/services.dart';
import '../theme.dart';

extension ContexteApp on BuildContext {
  /// Lecture seule, pour les actions.
  AppState get app => read<AppState>();
  TextTheme get textes => Theme.of(this).textTheme;

  /// Traduit avec la langue courante. Les textes suivent la langue car
  /// `MaterialApp` est reconstruit à chaque changement.
  String tr(String cle, [Map<String, Object> p = const {}]) =>
      traduire(read<AppState>().langue, cle,
          p.map((k, v) => MapEntry(k, isole(v.toString()))));

  void message(String cle, [Map<String, Object> p = const {}]) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr(cle, p))));
  }

  Future<T?> ouvrir<T>(Widget ecran) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => ecran));

  Future<T?> feuille<T>(Widget contenu) => showModalBottomSheet<T>(
        context: this,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (c) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
          child: contenu,
        ),
      );
}

/// Garde la ponctuation finale d'un texte latin du bon côté en arabe.
String isole(String s) =>
    RegExp(r'[A-Za-zÀ-ÿ][.!?]$').hasMatch(s) ? '‎$s‎' : s;

// --- Mise en forme -------------------------------------------------------

String fmtNote(double n) => n.toStringAsFixed(1).replaceAll('.', ',');

String fmtDistance(BuildContext c, double km) => km < 1
    ? c.tr('{n} m', {'n': (km * 10).round() * 100})
    : c.tr('{n} km', {'n': km.toStringAsFixed(1).replaceAll('.', ',')});

/// « 18 h », « 45 min ».
String fmtDuree(BuildContext c, Duration d) => d.inHours >= 1
    ? c.tr('{n} h', {'n': d.inHours})
    : c.tr('{n} min', {'n': max(1, d.inMinutes)});

String fmtDate(BuildContext c, DateTime d, {bool heure = false}) {
  final langue = c.read<AppState>().langue;
  return (DateFormat(heure ? 'EEE d MMM, HH:mm' : 'EEE d MMM',
          langue == Langue.ar ? 'ar' : 'fr')
        ..useNativeDigits = false)
      .format(d);
}

String fmtIlYa(BuildContext c, DateTime d) {
  final e = c.read<AppState>().maintenant.difference(d);
  if (e.inMinutes < 1) return c.tr('à l\'instant');
  if (e.inHours < 24) return c.tr('il y a {duree}', {'duree': fmtDuree(c, e)});
  if (e.inDays == 1) return c.tr('hier');
  return c.tr('il y a {n} jours', {'n': e.inDays});
}

String fmtTel(String t) => t.length == 8
    ? '+216 ${t.substring(0, 2)} ${t.substring(2, 5)} ${t.substring(5)}'
    : t;

String titreArtisan(BuildContext c, Artisan a) =>
    c.tr(a.titre.isEmpty ? a.metier.nom : a.titre);

IconData iconeMetier(Metier m) => switch (m.icone) {
      'auto' => Icons.directions_car_outlined,
      'eau' => Icons.water_drop_outlined,
      'eclair' => Icons.bolt_outlined,
      'bois' => Icons.carpenter_outlined,
      'peinture' => Icons.format_paint_outlined,
      'cle' => Icons.key_outlined,
      'froid' => Icons.ac_unit_outlined,
      'mur' => Icons.foundation_outlined,
      _ => Icons.local_laundry_service_outlined,
    };

// --- Marque --------------------------------------------------------------

/// L'arc outrepassé des portes de la médina, avec le « ع » en serrure.
class Logo extends StatelessWidget {
  const Logo({super.key, this.taille = 36});
  final double taille;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: CustomPaint(size: Size.square(taille), painter: _PeintreLogo()));
}

class _PeintreLogo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 100;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(22 * u)),
        Paint()..color = C.jaune);
    final p = Paint()
      ..color = C.anthracite
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5 * u;
    final arc = Path()
      ..moveTo(31 * u, 86 * u)
      ..lineTo(31 * u, 61 * u)
      ..arcToPoint(Offset(69 * u, 61 * u),
          radius: Radius.circular(25.5 * u), largeArc: true)
      ..lineTo(69 * u, 86 * u);
    canvas.drawPath(arc, p);
    final point = Paint()..color = C.anthracite;
    for (var i = 0; i < 5; i++) {
      final a = pi + pi * (i + 1) / 6;
      canvas.drawCircle(
          Offset(50 * u + cos(a) * 16 * u, 44 * u + sin(a) * 16 * u),
          1.9 * u,
          point);
    }
    final tp = TextPainter(
      text: TextSpan(
          text: 'ع',
          style: TextStyle(
              fontFamily: 'ReadexPro',
              fontSize: 30 * u,
              fontWeight: FontWeight.w700,
              color: C.anthracite)),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(50 * u - tp.width / 2, 64 * u - tp.height / 2));
  }

  @override
  bool shouldRepaint(_) => false;
}

class MarqueSanai3i extends StatelessWidget {
  const MarqueSanai3i({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Logo(),
          const SizedBox(width: 10),
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: 'Sanaï'),
              // Jaune assombri : lisible sur fond blanc.
              const TextSpan(text: '3', style: TextStyle(color: Color(0xFFB88900))),
              const TextSpan(text: 'i'),
            ]),
            style: context.textes.titleLarge!
                .copyWith(fontWeight: FontWeight.w700, letterSpacing: -.3),
          ),
        ]),
      );
}

class ChoixLangue extends StatelessWidget {
  const ChoixLangue({super.key});

  @override
  Widget build(BuildContext context) {
    final langue = context.watch<AppState>().langue;
    Widget choix(Langue l, String texte, String nom) => Semantics(
          button: true,
          selected: langue == l,
          label: nom,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.app.changerLangue(l),
            child: Container(
              constraints: const BoxConstraints(minWidth: 46, minHeight: 36),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: langue == l ? C.anthracite : null,
                  borderRadius: BorderRadius.circular(20)),
              child: Text(texte,
                  style: context.textes.labelMedium!.copyWith(
                      color: langue == l ? Colors.white : C.ardoise)),
            ),
          ),
        );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
            color: C.gris, borderRadius: BorderRadius.circular(24)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          choix(Langue.fr, 'FR', 'Français'),
          choix(Langue.ar, 'عربي', 'العربية'),
        ]),
      ),
    );
  }
}

// --- Disponibilité : la signature visuelle -------------------------------

/// Avatar entouré d'un cadran de 24 h qui se vide : on voit d'un coup d'œil
/// combien de temps l'artisan reste disponible.
class AvatarDispo extends StatelessWidget {
  const AvatarDispo(this.artisan, {super.key, this.taille = 56});
  final Artisan artisan;
  final double taille;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<AppState>().maintenant;
    final dispo = artisan.estDisponible(t);
    final teintes = [
      (C.jaune, C.anthracite),
      (C.anthracite, Colors.white),
      (C.sarcelle, Colors.white),
    ];
    final (fond, texte) = teintes[(artisan.id + 1) % 3];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: taille,
        child: CustomPaint(
          painter: PeintreCadran(
              dispo ? artisan.disponibilite!.fraction(t) : 0,
              epaisseur: taille * .07),
          child: Padding(
            padding: EdgeInsets.all(taille * .13),
            child: DecoratedBox(
              decoration: BoxDecoration(color: fond, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  artisan.nom.characters.first.toUpperCase(),
                  style: TextStyle(
                      fontSize: taille * .34,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: texte),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PeintreCadran extends CustomPainter {
  PeintreCadran(this.fraction,
      {required this.epaisseur,
      this.fond = C.trait,
      this.couleur = C.sarcelle});
  final double fraction;
  final double epaisseur;
  final Color fond;
  final Color couleur;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Rect.fromCircle(
        center: s.center(Offset.zero),
        radius: (s.shortestSide - epaisseur) / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = epaisseur
      ..color = fond;
    canvas.drawArc(r, 0, 2 * pi, false, p);
    if (fraction > 0) {
      canvas.drawArc(
          r,
          -pi / 2,
          2 * pi * fraction,
          false,
          p
            ..color = couleur
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(PeintreCadran o) =>
      o.fraction != fraction || o.couleur != couleur || o.fond != fond;
}

class PastilleDispo extends StatelessWidget {
  const PastilleDispo(this.artisan, {super.key});
  final Artisan artisan;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<AppState>().maintenant;
    final dispo = artisan.estDisponible(t);
    return Pastille(
      texte: dispo
          ? context.tr('Disponible, encore {duree}', {
              'duree': fmtDuree(context, artisan.disponibilite!.restante(t))
            })
          : context.tr('Non disponible'),
      icone: dispo ? Icons.schedule : Icons.do_not_disturb_on_outlined,
      fond: dispo ? C.sarcellePale : C.gris,
      couleur: dispo ? C.sarcelle : C.ardoise,
    );
  }
}

class Pastille extends StatelessWidget {
  const Pastille(
      {super.key,
      required this.texte,
      this.icone,
      this.fond = C.gris,
      this.couleur = C.ardoise});
  final String texte;
  final IconData? icone;
  final Color fond;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration:
            BoxDecoration(color: fond, borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icone != null) ...[
            Icon(icone, size: 15, color: couleur),
            const SizedBox(width: 5),
          ],
          Flexible(
              child: Text(texte,
                  style: context.textes.labelSmall!.copyWith(color: couleur))),
        ]),
      );
}

// --- Avis ----------------------------------------------------------------

class NoteResume extends StatelessWidget {
  const NoteResume(this.note, this.nombre, {super.key});
  final double note;
  final int nombre;

  @override
  Widget build(BuildContext context) {
    if (nombre == 0) {
      return Text(context.tr('Pas encore d\'avis'),
          style: context.textes.bodySmall);
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star_rounded, size: 19, color: C.jaune),
      const SizedBox(width: 3),
      Text(fmtNote(note), style: context.textes.titleSmall),
      const SizedBox(width: 5),
      Text(context.tr('({n} avis)', {'n': nombre}),
          style: context.textes.bodySmall),
    ]);
  }
}

class Etoiles extends StatelessWidget {
  const Etoiles(this.note, {super.key, this.taille = 16});
  final double note;
  final double taille;

  @override
  Widget build(BuildContext context) => Semantics(
        label: context.tr('{n} sur 5', {'n': fmtNote(note)}),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 1; i <= 5; i++)
            Icon(
                note >= i - .25
                    ? Icons.star_rounded
                    : note >= i - .75
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded,
                size: taille,
                color: note >= i - .75 ? C.jaune : const Color(0xFFA5ABB4)),
        ]),
      );
}

// --- Photos --------------------------------------------------------------

final _cacheImages = <String, Uint8List>{};

class PhotoRealisation extends StatelessWidget {
  const PhotoRealisation(this.source, this.metier, {super.key});
  final String source;
  final Metier metier;

  @override
  Widget build(BuildContext context) {
    final Widget contenu;
    if (source.startsWith('demo:')) {
      final i = int.parse(source.substring(5)) % 3;
      final (fond, trait) = const [
        (C.anthracite, Colors.white),
        (C.sarcelle, Colors.white),
        (C.jaune, C.anthracite),
      ][i];
      contenu = ColoredBox(
        color: fond,
        child: Center(
            child: Icon(i == 1 ? Icons.build_outlined : iconeMetier(metier),
                color: trait, size: 34)),
      );
    } else {
      contenu = Image.memory(
          _cacheImages.putIfAbsent(source, () => base64Decode(source)),
          fit: BoxFit.cover,
          gaplessPlayback: true);
    }
    return Semantics(
      image: true,
      label: context.tr('Photo de réalisation'),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.expand(child: contenu)),
    );
  }
}

// --- Structure -----------------------------------------------------------

class TitreSection extends StatelessWidget {
  const TitreSection(this.titre, {super.key, this.fin});
  final String titre;
  final Widget? fin;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 10),
        child: Row(children: [
          Expanded(
              child: Semantics(
                  header: true,
                  child: Text(titre, style: context.textes.titleMedium))),
          ?fin,
        ]),
      );
}

class Bloc extends StatelessWidget {
  const Bloc(
      {super.key,
      required this.child,
      this.couleur = Colors.white,
      this.bord = true,
      this.padding = const EdgeInsets.all(14),
      this.onTap});
  final Widget child;
  final Color couleur;
  final bool bord;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: couleur,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: bord ? const BorderSide(color: C.trait) : BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class Note extends StatelessWidget {
  const Note(this.texte,
      {super.key,
      this.icone = Icons.info_outline,
      this.fond = C.gris,
      this.couleur = C.ardoise});
  final String texte;
  final IconData icone;
  final Color fond;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration:
            BoxDecoration(color: fond, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(icone, size: 22, color: couleur),
          const SizedBox(width: 12),
          Expanded(
              child: Text(texte,
                  style: context.textes.bodyMedium!
                      .copyWith(color: C.anthracite, fontSize: 13.5))),
        ]),
      );
}

class EtatVide extends StatelessWidget {
  const EtatVide(
      {super.key,
      required this.icone,
      required this.titre,
      required this.texte,
      this.actions = const []});
  final IconData icone;
  final String titre;
  final String texte;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
                radius: 36,
                backgroundColor: C.jaunePale,
                child: Icon(icone, size: 32, color: C.anthracite)),
            const SizedBox(height: 18),
            Text(titre,
                style: context.textes.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(texte,
                style: context.textes.bodyMedium!.copyWith(color: C.ardoise),
                textAlign: TextAlign.center),
            for (final a in actions) ...[
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: a),
            ],
          ]),
        ),
      );
}

/// Zone d'action fixe, à portée du pouce.
class BarreAction extends StatelessWidget {
  const BarreAction({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
            color: Colors.white, border: Border(top: BorderSide(color: C.trait))),
        child: SafeArea(
          top: false,
          child: Padding(
            // La barre remonte au-dessus du clavier.
            padding: EdgeInsets.fromLTRB(
                16, 12, 16, 12 + MediaQuery.viewInsetsOf(context).bottom),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children),
          ),
        ),
      );
}

class ChampLabel extends StatelessWidget {
  const ChampLabel(this.label, {super.key, required this.child, this.aide});
  final String label;
  final String? aide;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: context.textes.titleSmall),
          if (aide != null) Text(aide!, style: context.textes.bodySmall),
          const SizedBox(height: 8),
          child,
        ]),
      );
}

/// Exécute une action et affiche la règle non respectée, le cas échéant.
bool essayer(BuildContext context, VoidCallback action) {
  try {
    action();
    return true;
  } on RegleException catch (e) {
    context.message(e.message);
    return false;
  }
}
