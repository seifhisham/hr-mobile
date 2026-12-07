// HODOR design tokens (see assets/HODOR-Flutter-Handoff/DESIGN_SPEC.md).
//
// Brand colours and gradients are fixed. Surface colours (background, glass,
// text) live in [HodorPalette], a ThemeExtension with a dark variant that
// matches the handoff and a light variant derived from it, so the existing
// light/dark toggle keeps working. Read it with `context.hodor`.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HodorColors {
  HodorColors._();

  // Brand
  static const cyan = Color(0xFF00D8FF);
  static const sky = Color(0xFF00B4FF);
  static const electric = Color(0xFF0030FF);
  static const royal = Color(0xFF0021AD);

  // Dark neutrals
  static const ink = Color(0xFF040714);
  static const text = Color(0xFFEAF2FF);
  static const muted = Color(0xFF8C98B8);
  static const body = Color(0xFFAEB8D3);
  static const dim = Color(0xFF5F6B8C);
  static const navLabel = Color(0xFFA7B2CE);

  // Text on the blue hero / ID cards (same in both modes).
  static const onHero = Colors.white;
  static const onHeroMuted = Color(0xFFC9D6FF);

  // Status
  static const lateText = Color(0xFFFFCB7A);
  static const lateBg = Color(0x24FFB43C);
  static const lateBorder = Color(0x59FFBE5A);
  static const danger = Color(0xFFFF9C9C);
  static const dangerBg = Color(0x24FF5A64);
  static const dangerBorder = Color(0x59FF7882);
  static const successText = Color(0xFF8CF0C0);
  static const successBg = Color(0x2433D69F);
  static const successBorder = Color(0x5933D69F);
  static const activeText = Color(0xFFBFF4FF);
  static const activeBg = Color(0x2900D8FF);
  static const activeBorder = Color(0x8000D8FF);
}

class HodorGradients {
  HodorGradients._();

  /// 120° cyan → sky → electric. Buttons, icon chips, active states.
  static const primary = LinearGradient(
    begin: Alignment(-1, -0.58),
    end: Alignment(1, 0.58),
    colors: [HodorColors.cyan, HodorColors.sky, HodorColors.electric],
    stops: [0, .35, 1],
  );

  /// Icon chip fill (slightly steeper than primary).
  static const chip = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment(1, 0.4),
    colors: [HodorColors.cyan, HodorColors.sky, HodorColors.electric],
    stops: [0, .35, 1],
  );

  /// Home / Attendance header card.
  static const hero = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [Color(0xB30030FF), Color(0x8C0021AD), Color(0x5900B4FF)],
    stops: [0, .55, 1],
  );

  /// Opaque hero for light mode, where the translucent one would wash out.
  static const heroSolid = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [Color(0xFF0A33F0), Color(0xFF0021AD), Color(0xFF1C8FE8)],
    stops: [0, .55, 1],
  );

  /// Account employee ID card.
  static const idCard = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [Color(0xC70030FF), Color(0x9E0021AD), Color(0x6100B4FF)],
    stops: [0, .55, 1],
  );

  /// White top-half highlight laid over buttons and chips.
  static const topHighlight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
    stops: [0, .5],
  );
}

/// Mode-dependent surface tokens.
class HodorPalette extends ThemeExtension<HodorPalette> {
  const HodorPalette({
    required this.isDark,
    required this.background,
    required this.text,
    required this.muted,
    required this.body,
    required this.dim,
    required this.navLabel,
    required this.glass,
    required this.glassBorder,
    required this.field,
    required this.fieldBorder,
    required this.fieldFocused,
    required this.divider,
    required this.navBar,
    required this.navBarBorder,
    required this.homeButton,
    required this.chipFill,
    required this.chipBorder,
    required this.cardShadow,
    required this.orbOpacity,
    required this.hero,
    required this.link,
    required this.lateText,
    required this.danger,
    required this.successText,
  });

  final bool isDark;
  final Color background, text, muted, body, dim, navLabel;
  final Gradient glass, field, navBar, homeButton, hero;
  final Color glassBorder, fieldBorder, fieldFocused, divider, navBarBorder;
  final Color chipFill, chipBorder, cardShadow, link;
  final Color lateText, danger, successText;
  final double orbOpacity;

  static const dark = HodorPalette(
    isDark: true,
    background: HodorColors.ink,
    text: HodorColors.text,
    muted: HodorColors.muted,
    body: HodorColors.body,
    dim: HodorColors.dim,
    navLabel: HodorColors.navLabel,
    glass: LinearGradient(
      begin: Alignment(-0.35, -1),
      end: Alignment(0.35, 1),
      colors: [Color(0x1FFFFFFF), Color(0x0AFFFFFF), Color(0x0F0030FF)],
      stops: [0, .45, 1],
    ),
    glassBorder: Color(0x26FFFFFF),
    field: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x13FFFFFF), Color(0x08FFFFFF)],
    ),
    fieldBorder: Color(0x1FFFFFFF),
    fieldFocused: Color(0xD90A1230),
    divider: Color(0x12FFFFFF),
    navBar: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xB8141C3C), Color(0xD1080C1E)],
    ),
    navBarBorder: Color(0x24FFFFFF),
    homeButton: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0A1438), Color(0xFF050A1E)],
    ),
    chipFill: Color(0x0DFFFFFF),
    chipBorder: Color(0x29FFFFFF),
    cardShadow: Color(0x4D000000),
    orbOpacity: 1,
    hero: HodorGradients.hero,
    link: HodorColors.sky,
    lateText: HodorColors.lateText,
    danger: HodorColors.danger,
    successText: HodorColors.successText,
  );

  /// Not part of the handoff (dark only); kept so the theme toggle still works.
  static const light = HodorPalette(
    isDark: false,
    background: Color(0xFFEEF3FF),
    text: Color(0xFF0B1533),
    muted: Color(0xFF5A6787),
    body: Color(0xFF46526F),
    dim: Color(0xFF9AA5BF),
    navLabel: Color(0xFF5A6787),
    glass: LinearGradient(
      begin: Alignment(-0.35, -1),
      end: Alignment(0.35, 1),
      colors: [Color(0xE6FFFFFF), Color(0xB3FFFFFF), Color(0xC7EEF3FF)],
      stops: [0, .45, 1],
    ),
    glassBorder: Color(0xFFFFFFFF),
    field: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xF2FFFFFF), Color(0xCCF5F8FF)],
    ),
    fieldBorder: Color(0x1F0030FF),
    fieldFocused: Color(0xFFFFFFFF),
    divider: Color(0x140B1533),
    navBar: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xE6FFFFFF), Color(0xF2F4F7FF)],
    ),
    navBarBorder: Color(0xFFFFFFFF),
    homeButton: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFFFFF), Color(0xFFE3EAFF)],
    ),
    chipFill: Color(0xB3FFFFFF),
    chipBorder: Color(0x260030FF),
    cardShadow: Color(0x1F0021AD),
    orbOpacity: .35,
    hero: HodorGradients.heroSolid,
    link: Color(0xFF0068DC),
    lateText: Color(0xFFA76200),
    danger: Color(0xFFD23A44),
    successText: Color(0xFF13804F),
  );

  @override
  HodorPalette copyWith() => this;

  @override
  HodorPalette lerp(covariant HodorPalette? other, double t) =>
      other == null || t < .5 ? this : other;
}

/// Text styles. Primary text inherits its colour from the theme; secondary
/// styles take theirs from the palette.
class HodorTypography {
  const HodorTypography(this.p);
  final HodorPalette p;

  static String? get headingFamily => GoogleFonts.quicksand().fontFamily;
  static String? get bodyFamily => GoogleFonts.manrope().fontFamily;

  TextStyle get display => GoogleFonts.quicksand(
      fontSize: 46, fontWeight: FontWeight.w700, height: 1.1, color: p.text);
  TextStyle get h1 => GoogleFonts.quicksand(
      fontSize: 32, fontWeight: FontWeight.w700, height: 1.15, color: p.text);
  TextStyle get h2 => GoogleFonts.quicksand(
      fontSize: 20, fontWeight: FontWeight.w700, height: 1.25, color: p.text);
  TextStyle get name => GoogleFonts.quicksand(
      fontSize: 26, fontWeight: FontWeight.w700, height: 1.1, color: p.text);
  TextStyle get bigNumber => GoogleFonts.quicksand(
      fontSize: 32, fontWeight: FontWeight.w700, height: 1.1, color: p.text);
  TextStyle get value => GoogleFonts.manrope(
      fontSize: 15.5, fontWeight: FontWeight.w800, color: p.text);
  TextStyle get body => GoogleFonts.manrope(
      fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.5, color: p.body);
  TextStyle get label => GoogleFonts.manrope(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      letterSpacing: .2,
      color: p.muted);
  TextStyle get button => GoogleFonts.manrope(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      letterSpacing: .3,
      color: Colors.white);
  TextStyle get small => GoogleFonts.manrope(
      fontSize: 12, fontWeight: FontWeight.w600, height: 1.5, color: p.body);
  TextStyle get link => GoogleFonts.manrope(
      fontSize: 15, fontWeight: FontWeight.w800, color: p.link);
}

/// Spacing and radius constants (logical px).
class HodorSize {
  HodorSize._();
  static const screenH = 20.0;
  static const cardPadding = EdgeInsets.all(20);
  static const gap = 14.0;
  static const sectionTop = 28.0;
  static const rHero = 32.0;
  static const rCard = 28.0;
  static const rTile = 24.0;
  static const rField = 20.0;
  static const rPill = 30.0;
  static const buttonHeight = 56.0;
  static const fieldHeight = 62.0;

  /// Space the floating nav bar takes at the bottom of shell screens.
  static const navClearance = 130.0;
}

/// Motion constants.
class HodorMotion {
  HodorMotion._();
  static const riseCurve = Cubic(0.2, 0.75, 0.25, 1);
  static const popCurve = Cubic(0.3, 1.6, 0.5, 1);
  static const rise = Duration(milliseconds: 750);
  static const blockStagger = Duration(milliseconds: 90);
  static const itemStagger = Duration(milliseconds: 55);
  static const itemStart = Duration(milliseconds: 250);
  static const press = Duration(milliseconds: 150);

  /// Looping ambient motion (orbs, glows, shine, pulse). Widget tests turn
  /// it off in test/flutter_test_config.dart because loops never settle.
  static bool ambientLoops = true;
}

extension HodorContext on BuildContext {
  HodorPalette get hodor =>
      Theme.of(this).extension<HodorPalette>() ?? HodorPalette.dark;
  HodorTypography get hodorText => HodorTypography(hodor);
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// Whether looping ambient motion should run.
  bool get playLoops => !reduceMotion && HodorMotion.ambientLoops;
}
