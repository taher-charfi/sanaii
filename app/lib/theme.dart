import 'package:material_ui/material_ui.dart';

/// Charte de l'objectif 03 : le jaune porte l'action principale, la sarcelle
/// la confiance, le rouge uniquement les signalements.
abstract final class C {
  static const jaune = Color(0xFFFFC400);
  static const jaunePale = Color(0xFFFFF3CC);
  static const anthracite = Color(0xFF17191E);
  static const sarcelle = Color(0xFF0A7477);
  static const sarcellePale = Color(0xFFE1F2F1);
  static const ardoise = Color(0xFF5A616B);
  static const gris = Color(0xFFF4F5F7);
  static const trait = Color(0xFFE2E4E8);
  static const rouge = Color(0xFFC0392B);
  static const rougePale = Color(0xFFFBE9E7);
  static const whatsapp = Color(0xFF25D366);
}

ThemeData themeSanai3i() {
  const police = 'ReadexPro';
  final base = ThemeData(
    fontFamily: police,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: const ColorScheme.light(
      primary: C.anthracite,
      onPrimary: Colors.white,
      secondary: C.jaune,
      onSecondary: C.anthracite,
      tertiary: C.sarcelle,
      error: C.rouge,
      surface: Colors.white,
      onSurface: C.anthracite,
      onSurfaceVariant: C.ardoise,
      surfaceContainerHighest: C.gris,
      outline: C.trait,
      outlineVariant: C.trait,
    ),
  );
  TextStyle s(double t, FontWeight w, {Color c = C.anthracite, double h = 1.3}) =>
      TextStyle(
          fontFamily: police, fontSize: t, fontWeight: w, color: c, height: h);
  const forme = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)));
  OutlineInputBorder bord(Color c, [double l = 1]) => OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: c, width: l));

  return base.copyWith(
    textTheme: TextTheme(
      headlineMedium: s(27, FontWeight.w700, h: 1.2),
      headlineSmall: s(22, FontWeight.w700, h: 1.25),
      titleLarge: s(19, FontWeight.w600),
      titleMedium: s(16, FontWeight.w600),
      titleSmall: s(14, FontWeight.w600),
      bodyLarge: s(16, FontWeight.w400, h: 1.45),
      bodyMedium: s(14, FontWeight.w400, h: 1.45),
      bodySmall: s(12.5, FontWeight.w400, c: C.ardoise, h: 1.4),
      labelLarge: s(15, FontWeight.w600),
      labelMedium: s(13, FontWeight.w500),
      labelSmall: s(12, FontWeight.w500),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: C.anthracite,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      titleTextStyle: s(18, FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: C.jaune,
        foregroundColor: C.anthracite,
        disabledBackgroundColor: C.gris,
        disabledForegroundColor: C.ardoise,
        minimumSize: const Size(64, 52),
        shape: forme,
        textStyle: s(15.5, FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: C.anthracite,
        side: const BorderSide(color: C.anthracite, width: 1.4),
        minimumSize: const Size(64, 52),
        shape: forme,
        textStyle: s(15, FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: C.sarcelle,
        minimumSize: const Size(48, 48),
        textStyle: s(14, FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: s(15, FontWeight.w400, c: C.ardoise),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: bord(C.trait),
      enabledBorder: bord(C.trait),
      focusedBorder: bord(C.anthracite, 1.6),
      errorBorder: bord(C.rouge),
      focusedErrorBorder: bord(C.rouge, 1.6),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((e) =>
          e.contains(WidgetState.selected) ? C.sarcelle : const Color(0xFFA5ABB4)),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected) ? C.anthracite : null),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: C.jaunePale,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((e) => s(
          12,
          e.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          c: e.contains(WidgetState.selected) ? C.anthracite : C.ardoise)),
      iconTheme: WidgetStateProperty.resolveWith((e) => IconThemeData(
          color:
              e.contains(WidgetState.selected) ? C.anthracite : C.ardoise)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.anthracite,
      contentTextStyle: s(14, FontWeight.w500, c: Colors.white),
      shape: forme,
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: C.anthracite,
      unselectedLabelColor: C.ardoise,
      indicatorColor: C.jaune,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: C.trait,
      labelStyle: s(14, FontWeight.w600),
      unselectedLabelStyle: s(14, FontWeight.w400),
    ),
    dividerTheme: const DividerThemeData(color: C.trait, space: 1),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: C.anthracite),
  );
}
