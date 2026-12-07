import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'text_theme.dart';
import 'app_borders.dart';
import 'color_schemes.dart';
import 'hodor_theme.dart';

Color _colorFromHex(String hex) {
  final cleaned = hex.replaceFirst('#', '');
  return Color(int.parse('ff$cleaned', radix: 16));
}

/// Custom theme extension for spacing and other design tokens
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  const AppDesignTokens({
    required this.paddingSmall,
    required this.paddingMedium,
    required this.paddingLarge,
    required this.borderRadiusSmall,
    required this.borderRadiusMedium,
    required this.borderRadiusLarge,
    required this.cardElevation,
  });

  final double paddingSmall;
  final double paddingMedium;
  final double paddingLarge;
  final double borderRadiusSmall;
  final double borderRadiusMedium;
  final double borderRadiusLarge;
  final double cardElevation;

  static const fallback = AppDesignTokens(
    paddingSmall: 8,
    paddingMedium: 16,
    paddingLarge: 24,
    borderRadiusSmall: 4,
    borderRadiusMedium: 12,
    borderRadiusLarge: 24,
    cardElevation: 0,
  );

  @override
  ThemeExtension<AppDesignTokens> copyWith({
    double? paddingSmall,
    double? paddingMedium,
    double? paddingLarge,
    double? borderRadiusSmall,
    double? borderRadiusMedium,
    double? borderRadiusLarge,
    double? cardElevation,
  }) {
    return AppDesignTokens(
      paddingSmall: paddingSmall ?? this.paddingSmall,
      paddingMedium: paddingMedium ?? this.paddingMedium,
      paddingLarge: paddingLarge ?? this.paddingLarge,
      borderRadiusSmall: borderRadiusSmall ?? this.borderRadiusSmall,
      borderRadiusMedium: borderRadiusMedium ?? this.borderRadiusMedium,
      borderRadiusLarge: borderRadiusLarge ?? this.borderRadiusLarge,
      cardElevation: cardElevation ?? this.cardElevation,
    );
  }

  @override
  ThemeExtension<AppDesignTokens> lerp(
    covariant ThemeExtension<AppDesignTokens>? other,
    double t,
  ) {
    if (other is! AppDesignTokens) return this;
    return AppDesignTokens(
      paddingSmall: lerpDouble(paddingSmall, other.paddingSmall, t)!,
      paddingMedium: lerpDouble(paddingMedium, other.paddingMedium, t)!,
      paddingLarge: lerpDouble(paddingLarge, other.paddingLarge, t)!,
      borderRadiusSmall:
          lerpDouble(borderRadiusSmall, other.borderRadiusSmall, t)!,
      borderRadiusMedium:
          lerpDouble(borderRadiusMedium, other.borderRadiusMedium, t)!,
      borderRadiusLarge:
          lerpDouble(borderRadiusLarge, other.borderRadiusLarge, t)!,
      cardElevation: lerpDouble(cardElevation, other.cardElevation, t)!,
    );
  }

  static double? lerpDouble(double? a, double? b, double t) {
    if (a == null && b == null) return null;
    a ??= 0.0;
    b ??= 0.0;
    return a + (b - a) * t;
  }
}

ThemeData _buildTheme(ColorScheme colorScheme, AppColorsExtension customColors,
    HodorPalette hodor) {
  final base = buildTextTheme();
  // Manrope for UI text, Quicksand for display and headline styles.
  final body = HodorTypography.bodyFamily;
  final heading = HodorTypography.headingFamily;
  TextStyle? h(TextStyle? s) =>
      s?.copyWith(fontFamily: heading, fontWeight: FontWeight.w700);
  final textTheme = base
      .apply(fontFamily: body)
      .copyWith(
        displayLarge: h(base.displayLarge),
        displayMedium: h(base.displayMedium),
        displaySmall: h(base.displaySmall),
        headlineLarge: h(base.headlineLarge),
        headlineMedium: h(base.headlineMedium),
        headlineSmall: h(base.headlineSmall),
        titleLarge: h(base.titleLarge),
      )
      .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface);
  final fieldRadius = BorderRadius.circular(HodorSize.rField);

  return ThemeData(
    useMaterial3: true,
    primaryColor: colorScheme.primary,
    colorScheme: colorScheme,
    textTheme: textTheme,
    extensions: [
      customColors,
      AppDesignTokens.fallback,
      hodor,
    ],
    fontFamily: body,

    // --- Basic Elements ---
    scaffoldBackgroundColor: hodor.background,
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: HodorColors.sky,
      circularTrackColor: Colors.transparent,
      linearTrackColor: hodor.divider,
      refreshBackgroundColor:
          hodor.isDark ? const Color(0xFF0B1433) : Colors.white,
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    iconTheme: IconThemeData(
      color: colorScheme.onSurface,
      size: 24,
    ),

    // --- Widget Themes ---

    // App Bar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: hodor.text,
      iconTheme: IconThemeData(color: hodor.text),
      actionsIconTheme: IconThemeData(color: hodor.text),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: hodor.text,
      ),
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: const RoundedRectangleBorder(borderRadius: AppBorders.input),
        elevation: 0,
      ).copyWith(
        elevation: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) return 2;
          return 0;
        }),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: const RoundedRectangleBorder(borderRadius: AppBorders.input),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: const RoundedRectangleBorder(borderRadius: AppBorders.input),
        side: BorderSide(color: colorScheme.outline, width: 1.5),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: hodor.link,
        minimumSize: const Size(88, 40),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: AppDesignTokens.fallback.cardElevation,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: hodor.glassBorder, width: 1),
        borderRadius: BorderRadius.circular(HodorSize.rTile),
      ),
      color: colorScheme.surfaceContainerLow,
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: hodor.isDark ? const Color(0xFF0E1430) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: hodor.fieldBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: hodor.fieldBorder),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: hodor.fieldBorder.withValues(alpha: .5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: const BorderSide(color: HodorColors.sky, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: const BorderSide(color: HodorColors.dangerBorder),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: hodor.danger, width: 1.5),
      ),
      floatingLabelStyle:
          const TextStyle(color: HodorColors.sky, fontWeight: FontWeight.w700),
      labelStyle: textTheme.labelLarge
          ?.copyWith(color: hodor.muted, fontWeight: FontWeight.w700),
      hintStyle: textTheme.bodyMedium?.copyWith(color: hodor.muted),
      errorStyle: TextStyle(color: hodor.danger, fontWeight: FontWeight.w600),
      prefixIconColor: hodor.muted,
      suffixIconColor: hodor.muted,
    ),

    // Navigation Bar Theme
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
      elevation: 8,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      height: 80,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelSmall?.copyWith(
              color: colorScheme.primary, fontWeight: FontWeight.bold);
        }
        return textTheme.labelSmall
            ?.copyWith(color: colorScheme.onSurfaceVariant);
      }),
    ),

    // Navigation Rail Theme
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
      labelType: NavigationRailLabelType.all,
      unselectedLabelTextStyle:
          textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
      selectedLabelTextStyle: textTheme.labelSmall
          ?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
    ),

    // Tab Bar Theme
    tabBarTheme: TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorColor: colorScheme.primary,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
      unselectedLabelStyle: textTheme.titleSmall,
    ),

    // Floating Action Button Theme
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    // Chip Theme
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      side: BorderSide(color: hodor.chipBorder),
      backgroundColor: hodor.chipFill,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: textTheme.labelMedium,
    ),

    // List Tile Theme
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: const RoundedRectangleBorder(borderRadius: AppBorders.input),
      visualDensity: VisualDensity.comfortable,
      titleTextStyle:
          textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle:
          textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),

    // Switch Theme
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return hodor.muted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return HodorColors.sky;
        return hodor.isDark
            ? Colors.white.withValues(alpha: .1)
            : hodor.text.withValues(alpha: .08);
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return hodor.isDark
            ? Colors.white.withValues(alpha: .22)
            : hodor.text.withValues(alpha: .14);
      }),
    ),

    // SnackBar Theme
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: AppBorders.input),
      elevation: 4,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle:
          textTheme.bodyMedium?.copyWith(color: colorScheme.onInverseSurface),
    ),

    // Dialog Theme
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HodorSize.rCard),
          side: BorderSide(color: hodor.glassBorder)),
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainer,
      titleTextStyle:
          textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      contentTextStyle: textTheme.bodyMedium,
    ),

    // Bottom Sheet Theme
    popupMenuTheme: PopupMenuThemeData(
      color: colorScheme.surfaceContainer,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: hodor.glassBorder)),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: HodorColors.sky,
      collapsedIconColor: HodorColors.sky,
      textColor: hodor.text,
      collapsedTextColor: hodor.text,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      showDragHandle: true,
      elevation: 0,
      backgroundColor: colorScheme.surfaceContainer,
      dragHandleColor: hodor.muted,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
    ),

    // Search Bar Theme
    searchBarTheme: SearchBarThemeData(
      elevation: WidgetStateProperty.all(0),
      backgroundColor: WidgetStateProperty.all(colorScheme.surfaceContainerLow),
      shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
      padding:
          WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 16)),
      hintStyle: WidgetStateProperty.all(
          textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant)),
    ),

    // Badge Theme
    badgeTheme: BadgeThemeData(
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      textStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
    ),

    // Segmented Button Theme
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: colorScheme.secondaryContainer,
        selectedForegroundColor: colorScheme.onSecondaryContainer,
        side: BorderSide(color: colorScheme.outline),
      ),
    ),

    // Tooltip Theme
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle:
          textTheme.labelSmall?.copyWith(color: colorScheme.onInverseSurface),
    ),
  );
}

ThemeData buildLightTheme({required String primaryColorHex}) {
  const p = HodorPalette.light;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: HodorColors.electric,
    brightness: Brightness.light,
  ).copyWith(
    primary: const Color(0xFF0050E6),
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFD6E4FF),
    onPrimaryContainer: const Color(0xFF0B1533),
    secondary: HodorColors.sky,
    onSecondary: Colors.white,
    secondaryContainer: const Color(0xFFDCEBFF),
    onSecondaryContainer: const Color(0xFF0B1533),
    tertiary: const Color(0xFF0089B8),
    error: p.danger,
    onError: Colors.white,
    errorContainer: const Color(0xFFFFE1E3),
    onErrorContainer: const Color(0xFF7A0F18),
    surface: p.background,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFF7F9FF),
    surfaceContainer: Colors.white,
    surfaceContainerHigh: const Color(0xFFF4F7FF),
    surfaceContainerHighest: const Color(0xFFE6EDFF),
    outline: const Color(0xFF8E9AB8),
    outlineVariant: const Color(0x1F0030FF),
    surfaceTint: Colors.transparent,
    inverseSurface: const Color(0xFF0B1533),
    onInverseSurface: const Color(0xFFEEF3FF),
  );
  return _buildTheme(colorScheme, AppPalettes.light, p);
}

ThemeData buildDarkTheme({required String primaryColorHex}) {
  const p = HodorPalette.dark;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: HodorColors.electric,
    brightness: Brightness.dark,
  ).copyWith(
    primary: HodorColors.sky,
    // Ink on sky reads at 8:1; white on sky would be 2.3:1.
    onPrimary: HodorColors.ink,
    primaryContainer: const Color(0xFF0B2A80),
    onPrimaryContainer: const Color(0xFFD7E9FF),
    secondary: HodorColors.cyan,
    onSecondary: HodorColors.ink,
    secondaryContainer: const Color(0xFF132459),
    onSecondaryContainer: const Color(0xFFD7E9FF),
    tertiary: const Color(0xFF7FE3FF),
    onTertiary: HodorColors.ink,
    tertiaryContainer: const Color(0xFF0E3550),
    onTertiaryContainer: const Color(0xFFCDF3FF),
    error: HodorColors.danger,
    onError: const Color(0xFF3A0A10),
    errorContainer: const Color(0xFF3A1420),
    onErrorContainer: const Color(0xFFFFD6D9),
    surface: HodorColors.ink,
    onSurface: HodorColors.text,
    onSurfaceVariant: HodorColors.muted,
    surfaceDim: HodorColors.ink,
    surfaceBright: const Color(0xFF1C2647),
    surfaceContainerLowest: const Color(0xFF02040C),
    // Opaque equivalents of the glass tints, so contrast stays measurable.
    surfaceContainerLow: const Color(0xFF0D1433),
    surfaceContainer: const Color(0xFF0B1230),
    surfaceContainerHigh: const Color(0xFF111A3D),
    surfaceContainerHighest: const Color(0xFF18224A),
    outline: HodorColors.dim,
    outlineVariant: const Color(0x1FFFFFFF),
    surfaceTint: Colors.transparent,
    inverseSurface: const Color(0xFFEAF2FF),
    onInverseSurface: HodorColors.ink,
    inversePrimary: HodorColors.electric,
  );
  return _buildTheme(colorScheme, AppPalettes.dark, p);
}

CupertinoThemeData buildCupertinoTheme({required String primaryColorHex}) {
  final seed =
      _colorFromHex(primaryColorHex.isNotEmpty ? primaryColorHex : '#007AFF');

  return CupertinoThemeData(
    applyThemeToAll: true,
    primaryColor: seed,
    primaryContrastingColor: CupertinoColors.white,
    brightness: null, // Allow system-wide dark mode support
    scaffoldBackgroundColor: CupertinoColors.systemBackground,
    barBackgroundColor: CupertinoColors.systemGrey6,
    textTheme: CupertinoTextThemeData(
      primaryColor: seed,
      textStyle: const TextStyle(
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      actionTextStyle: TextStyle(
        color: seed,
        fontSize: 17,
        fontWeight: FontWeight.w400,
      ),
      navTitleTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      navLargeTitleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 34,
        letterSpacing: 0.41,
      ),
      tabLabelTextStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.24,
      ),
      pickerTextStyle: const TextStyle(
        fontSize: 21,
        letterSpacing: -0.41,
      ),
      dateTimePickerTextStyle: const TextStyle(
        fontSize: 21,
        letterSpacing: -0.41,
      ),
    ),
  );
}
