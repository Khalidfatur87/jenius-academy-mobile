import 'package:material_ui/material_ui.dart';

import 'config.dart';

/// Tema aplikasi.
///
/// Warna brand dipakai utuh: varian bawaan `fromSeed` (tonalSpot) menurunkan
/// saturasi sehingga toska brand tampil pastel/pucat. Kartu putih dengan
/// bayangan lembut di atas latar abu-biru, font Poppins seperti website.
ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: AppConfig.primary,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    brightness: brightness,
  );
  final scheme = dark
      ? base.copyWith(
          primaryContainer: const Color(0xFF1D4A55),
          onPrimaryContainer: const Color(0xFFC9EEF6),
        )
      : base.copyWith(
          primary: AppConfig.primary,
          onPrimary: Colors.white,
          // Bawaan varian fidelity = toska pekat; teks biasa di atasnya tidak terbaca.
          primaryContainer: const Color(0xFFD5EDF2),
          onPrimaryContainer: const Color(0xFF0B3C47),
          secondary: AppConfig.accent,
          onSecondary: Colors.white,
          surface: Colors.white,
        );
  final background = dark ? scheme.surface : AppConfig.background;
  final cardColor = dark ? scheme.surfaceContainer : Colors.white;

  final base2 = ThemeData(brightness: brightness).textTheme.apply(
    fontFamily: AppConfig.font,
    bodyColor: scheme.onSurface,
    displayColor: scheme.onSurface,
  );
  final text = base2.copyWith(
    headlineSmall: base2.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
    titleLarge: base2.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base2.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base2.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base2.labelLarge?.copyWith(fontWeight: FontWeight.w600),
  );

  bool selected(Set<WidgetState> s) => s.contains(WidgetState.selected);

  return ThemeData(
    colorScheme: scheme,
    fontFamily: AppConfig.font,
    textTheme: text,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(fontSize: 22),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: dark ? 0 : 3,
      shadowColor: AppConfig.primary.withValues(alpha: 0.18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: dark ? BorderSide(color: scheme.outlineVariant) : BorderSide.none,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: const StadiumBorder(),
        textStyle: text.labelLarge?.copyWith(fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.primary, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      color: WidgetStateProperty.resolveWith(
        (s) => selected(s) ? scheme.primary : cardColor,
      ),
      checkmarkColor: scheme.onPrimary,
      // Warna label tidak diatur per-state di sini (chip tidak menerapkannya
      // ke chip yang tidak terpilih); layar mengatur warna label terpilih.
      labelStyle: TextStyle(
        fontFamily: AppConfig.font,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: cardColor,
        foregroundColor: scheme.onSurface,
        selectedBackgroundColor: scheme.primary,
        selectedForegroundColor: scheme.onPrimary,
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: text.labelLarge,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black26,
      indicatorColor: scheme.primary,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: selected(s) ? scheme.onPrimary : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: AppConfig.font,
          fontSize: 12,
          fontWeight: selected(s) ? FontWeight.w700 : FontWeight.w500,
          color: selected(s) ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.primary.withValues(alpha: 0.15),
    ),
  );
}
