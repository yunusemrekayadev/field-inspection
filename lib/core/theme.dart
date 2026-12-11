import 'package:flutter/material.dart';

import '../features/inspection/domain/reports.dart';

/// Brand tokens for Field Inspection: deep petrol teal with a high-visibility
/// safety orange accent, plus status, category, and severity colors that
/// stay readable outdoors in light mode and on night shifts in dark mode.
@immutable
class FieldPalette extends ThemeExtension<FieldPalette> {
  const FieldPalette({
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.onHeroMuted,
    required this.accent,
    required this.onAccent,
    required this.draft,
    required this.queued,
    required this.submitted,
    required this.maintenance,
    required this.safety,
    required this.quality,
    required this.low,
    required this.medium,
    required this.high,
  });

  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color onHeroMuted;
  final Color accent;
  final Color onAccent;
  final Color draft;
  final Color queued;
  final Color submitted;
  final Color maintenance;
  final Color safety;
  final Color quality;
  final Color low;
  final Color medium;
  final Color high;

  static const light = FieldPalette(
    heroStart: Color(0xff15414d),
    heroEnd: Color(0xff2b6a74),
    onHero: Colors.white,
    onHeroMuted: Color(0xffcde6ea),
    accent: Color(0xffef7d22),
    onAccent: Color(0xff2e1300),
    draft: Color(0xff5a6670),
    queued: Color(0xffb86a00),
    submitted: Color(0xff1f7a4f),
    maintenance: Color(0xff2c64b0),
    safety: Color(0xffc8461f),
    quality: Color(0xff7a4bb0),
    low: Color(0xff2e7d4f),
    medium: Color(0xffb57a00),
    high: Color(0xffc0392b),
  );

  static const dark = FieldPalette(
    heroStart: Color(0xff1b5361),
    heroEnd: Color(0xff2f7580),
    onHero: Colors.white,
    onHeroMuted: Color(0xffcde6ea),
    accent: Color(0xffff9a4a),
    onAccent: Color(0xff2e1300),
    draft: Color(0xffa9b6bf),
    queued: Color(0xffffc46b),
    submitted: Color(0xff86d9a9),
    maintenance: Color(0xff94bcff),
    safety: Color(0xffff9c7d),
    quality: Color(0xffcfaaff),
    low: Color(0xff86d9a9),
    medium: Color(0xffffcf66),
    high: Color(0xffff8a7d),
  );

  LinearGradient get hero => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroStart, heroEnd],
  );

  Color status(ReportStatus status) => switch (status) {
    ReportStatus.draft => draft,
    ReportStatus.queued => queued,
    ReportStatus.submitted => submitted,
  };

  Color category(Category category) => switch (category) {
    Category.maintenance => maintenance,
    Category.safety => safety,
    Category.quality => quality,
  };

  Color severity(Severity severity) => switch (severity) {
    Severity.low => low,
    Severity.medium => medium,
    Severity.high => high,
  };

  @override
  FieldPalette copyWith({Color? accent}) => FieldPalette(
    heroStart: heroStart,
    heroEnd: heroEnd,
    onHero: onHero,
    onHeroMuted: onHeroMuted,
    accent: accent ?? this.accent,
    onAccent: onAccent,
    draft: draft,
    queued: queued,
    submitted: submitted,
    maintenance: maintenance,
    safety: safety,
    quality: quality,
    low: low,
    medium: medium,
    high: high,
  );

  @override
  FieldPalette lerp(FieldPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return FieldPalette(
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      onHero: mix(onHero, other.onHero),
      onHeroMuted: mix(onHeroMuted, other.onHeroMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      draft: mix(draft, other.draft),
      queued: mix(queued, other.queued),
      submitted: mix(submitted, other.submitted),
      maintenance: mix(maintenance, other.maintenance),
      safety: mix(safety, other.safety),
      quality: mix(quality, other.quality),
      low: mix(low, other.low),
      medium: mix(medium, other.medium),
      high: mix(high, other.high),
    );
  }
}

extension FieldThemeContext on BuildContext {
  FieldPalette get field =>
      Theme.of(this).extension<FieldPalette>() ?? FieldPalette.light;
}

ThemeData buildFieldTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff245c6b),
        brightness: brightness,
      ).copyWith(
        surface: light ? const Color(0xfff5f7f8) : const Color(0xff0f1517),
        surfaceContainerLowest: light ? Colors.white : const Color(0xff0a0f11),
        surfaceContainerLow: light
            ? const Color(0xffeff3f4)
            : const Color(0xff151c1f),
        surfaceContainer: light
            ? const Color(0xffe9eef0)
            : const Color(0xff1a2226),
        surfaceContainerHigh: light
            ? const Color(0xffe2e8eb)
            : const Color(0xff222b2f),
        surfaceContainerHighest: light
            ? const Color(0xffdae2e5)
            : const Color(0xff2b3539),
      );
  final radius = BorderRadius.circular(16);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    brightness: brightness,
  );
  final text = base.textTheme.copyWith(
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    ),
  );
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    textTheme: text,
    extensions: [light ? FieldPalette.light : FieldPalette.dark],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        color: colors.onSurface,
        fontSize: 22,
        letterSpacing: -0.6,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(colors.outlineVariant),
      enabledBorder: border(colors.outlineVariant),
      focusedBorder: border(colors.primary, 2),
      errorBorder: border(colors.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: radius),
        side: BorderSide(color: colors.outline),
        textStyle: text.labelLarge?.copyWith(fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      elevation: 0,
      backgroundColor: colors.surfaceContainerLow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => text.labelMedium?.copyWith(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: light
          ? FieldPalette.light.accent
          : FieldPalette.dark.accent,
      textColor: light
          ? FieldPalette.light.onAccent
          : FieldPalette.dark.onAccent,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: text.labelLarge,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: colors.outlineVariant),
      labelStyle: text.labelLarge,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.secondaryContainer,
    ),
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Icon(Icons.check_rounded)
            : null,
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.primaryContainer,
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
  );
}
