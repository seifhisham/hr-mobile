// HODOR design tokens: colours, gradients, text styles, ThemeData.
// Requires: google_fonts
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HodorColors {
  HodorColors._();

  // Brand
  static const cyan = Color(0xFF00D8FF);
  static const sky = Color(0xFF00B4FF);
  static const electric = Color(0xFF0030FF);
  static const royal = Color(0xFF0021AD);

  // Neutrals
  static const ink = Color(0xFF040714); // screen background
  static const text = Color(0xFFEAF2FF);
  static const muted = Color(0xFF8C98B8); // labels
  static const body = Color(0xFFAEB8D3); // secondary paragraphs
  static const dim = Color(0xFF5F6B8C); // placeholders, off-days
  static const navLabel = Color(0xFFA7B2CE);

  // Status
  static const lateText = Color(0xFFFFCB7A);
  static const lateBg = Color(0x24FFB43C); // 14 %
  static const lateBorder = Color(0x59FFBE5A); // 35 %
  static const danger = Color(0xFFFF9C9C);
  static const dangerBg = Color(0x24FF5A64);
  static const dangerBorder = Color(0x59FF7882);
  static const activeText = Color(0xFFBFF4FF);

  // Glass
  static const glassBorder = Color(0x26FFFFFF); // 15 %
  static const fieldBorder = Color(0x1FFFFFFF); // 12 %
  static const divider = Color(0x12FFFFFF); // 7 %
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

  /// Account employee ID card.
  static const idCard = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [Color(0xC70030FF), Color(0x9E0021AD), Color(0x6100B4FF)],
    stops: [0, .55, 1],
  );

  /// Default glass surface.
  static const glass = LinearGradient(
    begin: Alignment(-0.35, -1),
    end: Alignment(0.35, 1),
    colors: [Color(0x1FFFFFFF), Color(0x0AFFFFFF), Color(0x0F0030FF)],
    stops: [0, .45, 1],
  );

  /// Inputs and selects.
  static const field = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x13FFFFFF), Color(0x08FFFFFF)],
  );

  /// White top-half highlight laid over buttons and chips.
  static const topHighlight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
    stops: [0, .5],
  );
}

class HodorText {
  HodorText._();

  static TextStyle get display => GoogleFonts.quicksand(
      fontSize: 46, fontWeight: FontWeight.w700, height: 1.1, color: HodorColors.text);
  static TextStyle get h1 => GoogleFonts.quicksand(
      fontSize: 32, fontWeight: FontWeight.w700, height: 1.15, color: HodorColors.text);
  static TextStyle get h2 => GoogleFonts.quicksand(
      fontSize: 20, fontWeight: FontWeight.w700, color: HodorColors.text);
  static TextStyle get name => GoogleFonts.quicksand(
      fontSize: 26, fontWeight: FontWeight.w700, height: 1.1, color: HodorColors.text);
  static TextStyle get bigNumber => GoogleFonts.quicksand(
      fontSize: 32, fontWeight: FontWeight.w700, color: HodorColors.text);
  static TextStyle get value => GoogleFonts.manrope(
      fontSize: 15.5, fontWeight: FontWeight.w800, color: HodorColors.text);
  static TextStyle get body => GoogleFonts.manrope(
      fontSize: 14.5, fontWeight: FontWeight.w600, height: 1.5, color: HodorColors.body);
  static TextStyle get label => GoogleFonts.manrope(
      fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: .2, color: HodorColors.muted);
  static TextStyle get button => GoogleFonts.manrope(
      fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: .3, color: Colors.white);
  static TextStyle get small => GoogleFonts.manrope(
      fontSize: 12, fontWeight: FontWeight.w600, height: 1.5, color: HodorColors.body);
  static TextStyle get link => GoogleFonts.manrope(
      fontSize: 15, fontWeight: FontWeight.w800, color: HodorColors.sky);
}

class HodorTheme {
  HodorTheme._();

  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: HodorColors.ink,
      colorScheme: const ColorScheme.dark(
        primary: HodorColors.sky,
        secondary: HodorColors.cyan,
        surface: HodorColors.ink,
        error: HodorColors.danger,
        onPrimary: Colors.white,
        onSurface: HodorColors.text,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: HodorColors.text,
        displayColor: HodorColors.text,
      ),
      dividerColor: HodorColors.divider,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}

/// Spacing and radius constants (logical px).
class HodorSize {
  HodorSize._();
  static const screenPadding = EdgeInsets.fromLTRB(20, 0, 20, 130);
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
}
