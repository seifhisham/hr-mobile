// HODOR surfaces: icon, background, glass card, press feedback, entrance
// animation, gradient text, section title, badge.
import 'dart:ui' show ImageFilter;

import 'package:hodour/src/imports/imports.dart';

/// SVG icon from `assets/hodor/icons/<name>.svg`, tinted with [color]
/// (defaults to the ambient [IconTheme] colour).
class HodorIcon extends StatelessWidget {
  const HodorIcon(this.name, {super.key, this.size = 22, this.color});
  final String name;
  final double size;
  final Color? color;

  static String path(String name) => 'assets/hodor/icons/$name.svg';

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color ?? context.hodor.text;
    // Directional glyphs follow reading direction.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final directional = name == 'chevR' || name == 'chevL' || name == 'arrowR';
    final icon = SvgPicture.asset(
      path(name),
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    return rtl && directional ? Transform.flip(flipX: true, child: icon) : icon;
  }
}

// ---------------------------------------------------------------------------
// Background: base colour, the exported streak artwork (dark mode), and three
// soft orbs that drift slowly. Looping motion stops when the platform asks
// for reduced motion.
// ---------------------------------------------------------------------------
class HodorBackground extends StatelessWidget {
  const HodorBackground({super.key});

  static const asset = 'assets/hodor/background/hodor_bg.png';

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final animate = context.playLoops;
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // The artwork already contains orbs, so the live ones are softer on top.
    final f = p.isDark ? .55 : p.orbOpacity;
    Color a(Color c, double alpha) => c.withValues(alpha: alpha * f);
    return IgnorePointer(
      child: Stack(fit: StackFit.expand, children: [
        ColoredBox(color: p.background),
        if (p.isDark)
          Image.asset(asset,
              fit: BoxFit.cover,
              cacheWidth: (size.width * dpr).round().clamp(1, 1170),
              gaplessPlayback: true,
              excludeFromSemantics: true),
        LayoutBuilder(builder: (context, c) {
          return Stack(clipBehavior: Clip.hardEdge, children: [
            _orb(
              top: -170,
              right: -170,
              size: 440,
              animate: animate,
              colors: [
                a(HodorColors.electric, .85),
                a(HodorColors.royal, .6),
                a(HodorColors.royal, 0)
              ],
              drift: const Offset(-26, 22),
              scale: 1.06,
              period: const Duration(seconds: 11),
            ),
            _orb(
              top: c.maxHeight * .42,
              left: -190,
              size: 340,
              animate: animate,
              colors: [
                a(HodorColors.sky, .45),
                a(HodorColors.electric, .2),
                a(HodorColors.electric, 0)
              ],
              drift: const Offset(24, -30),
              scale: 1.08,
              period: const Duration(seconds: 13),
            ),
            _orb(
              bottom: -160,
              right: -160,
              size: 380,
              animate: animate,
              colors: [
                a(HodorColors.electric, .55),
                a(HodorColors.royal, .25),
                a(HodorColors.royal, 0)
              ],
              drift: const Offset(-26, 22),
              scale: 1.06,
              period: const Duration(seconds: 15),
            ),
          ]);
        }),
      ]),
    );
  }

  Widget _orb({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required List<Color> colors,
    required Offset drift,
    required double scale,
    required Duration period,
    required bool animate,
  }) {
    // The orb itself is cached in its own layer; only its transform animates.
    Widget orb = RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient:
                RadialGradient(colors: colors, stops: const [0, .45, .72]),
          ),
        ),
      ),
    );
    if (animate) {
      orb = orb
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .move(
              begin: Offset.zero,
              end: drift,
              duration: period,
              curve: Curves.easeInOut)
          .scaleXY(
              begin: 1, end: scale, duration: period, curve: Curves.easeInOut);
    }
    return Positioned(
        top: top, left: left, right: right, bottom: bottom, child: orb);
  }
}

// ---------------------------------------------------------------------------
// Press feedback: scale 0.97 on tap down (spec §6), with focus and semantics.
// ---------------------------------------------------------------------------
class HodorPressable extends StatefulWidget {
  const HodorPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;
  final String? semanticLabel;

  @override
  State<HodorPressable> createState() => _HodorPressableState();
}

class _HodorPressableState extends State<HodorPressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final p = context.hodor;
    return AnimatedScale(
      scale: _down && !context.reduceMotion ? .97 : 1,
      duration: HodorMotion.press,
      curve: Curves.easeOut,
      child: Semantics(
        label: widget.semanticLabel,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _down = v),
            borderRadius: widget.borderRadius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: p.text.withValues(alpha: .04),
            hoverColor: p.text.withValues(alpha: .03),
            focusColor: HodorColors.sky.withValues(alpha: .14),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

enum GlassVariant { glass, hero, idCard }

// ---------------------------------------------------------------------------
// Frosted glass card. `hero` and `idCard` are the blue gradient header cards.
// ---------------------------------------------------------------------------
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = HodorSize.cardPadding,
    this.radius = HodorSize.rCard,
    this.variant = GlassVariant.glass,
    this.onTap,
    this.blur = true,
    this.semanticLabel,
  });

  const GlassCard.hero({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.onTap,
    this.semanticLabel,
  })  : radius = HodorSize.rHero,
        variant = GlassVariant.hero,
        blur = true;

  const GlassCard.idCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.semanticLabel,
  })  : radius = 30,
        variant = GlassVariant.idCard,
        blur = true;

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final GlassVariant variant;
  final VoidCallback? onTap;

  /// Backdrop blur is the expensive part; long lists turn it off.
  final bool blur;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final r = BorderRadius.circular(radius);
    final (gradient, border, shadow) = switch (variant) {
      GlassVariant.glass => (p.glass, p.glassBorder, p.cardShadow),
      GlassVariant.hero => (
          p.hero,
          const Color(0x38FFFFFF),
          const Color(0x590030FF)
        ),
      GlassVariant.idCard => (
          p.isDark ? HodorGradients.idCard : HodorGradients.heroSolid,
          const Color(0x3DFFFFFF),
          const Color(0x660030FF)
        ),
    };
    final onBlue = variant != GlassVariant.glass;
    Widget surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: gradient,
        border: Border.all(color: border),
      ),
      child: onBlue
          ? DefaultTextStyle.merge(
              style: const TextStyle(color: HodorColors.onHero),
              child: IconTheme.merge(
                  data: const IconThemeData(color: HodorColors.onHero),
                  child: child))
          : child,
    );
    if (blur && p.isDark) {
      surface = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13), child: surface);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
              color: shadow,
              blurRadius: onBlue ? 56 : 50,
              offset: Offset(0, onBlue ? 22 : 24)),
        ],
      ),
      child: HodorPressable(
        onTap: onTap,
        borderRadius: r,
        semanticLabel: semanticLabel,
        child: ClipRRect(borderRadius: r, child: surface),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Entrance animation (spec §6 "Rise in"). Blocks use their index; grid and
// list items pass `item: true`.
// ---------------------------------------------------------------------------
class RiseIn extends StatelessWidget {
  const RiseIn(
      {super.key, required this.index, required this.child, this.item = false});
  final int index;
  final bool item;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    final delay = item
        ? HodorMotion.itemStart + HodorMotion.itemStagger * index
        : HodorMotion.blockStagger * index;
    // Delays live on the effects (inside the animation timeline) rather than
    // on `animate(delay:)`, which schedules a Timer.
    return child
        .animate()
        .fadeIn(
            delay: delay,
            duration: HodorMotion.rise,
            curve: HodorMotion.riseCurve)
        .moveY(
            delay: delay,
            begin: 18,
            end: 0,
            duration: HodorMotion.rise,
            curve: HodorMotion.riseCurve)
        .scaleXY(
            delay: delay,
            begin: .985,
            end: 1,
            duration: HodorMotion.rise,
            curve: HodorMotion.riseCurve);
  }
}

extension HodorRiseIn on Widget {
  Widget riseIn(int index, {bool item = false}) =>
      RiseIn(index: index, item: item, child: this);
}

/// Text painted with the primary gradient.
class GradientText extends StatelessWidget {
  const GradientText(this.text,
      {super.key,
      this.style,
      this.gradient = HodorGradients.primary,
      this.textAlign,
      this.maxLines});
  final String text;
  final TextStyle? style;
  final Gradient gradient;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) =>
            gradient.createShader(Offset.zero & bounds.size),
        child: Text(text,
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis),
      );
}

/// Section heading ("Request type", "Your employee profile") with the fading
/// hairline after it.
class HodorSectionTitle extends StatelessWidget {
  const HodorSectionTitle(this.title,
      {super.key, this.icon, this.line = true, this.trailing});
  final String title;
  final String? icon;
  final bool line;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final style = context.hodorText.h2;
    final hairline = Container(
      height: 1,
      margin: const EdgeInsetsDirectional.only(start: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          p.text.withValues(alpha: .16),
          p.text.withValues(alpha: 0),
        ]),
      ),
    );
    return Semantics(
      header: true,
      child: Row(children: [
        if (icon != null) ...[
          HodorIcon(icon!, size: 22, color: HodorColors.sky),
          const SizedBox(width: 10),
        ],
        // The title keeps its natural width; the hairline fills what's
        // left, and disappears when the title needs the whole row.
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            final painter = TextPainter(
                text: TextSpan(text: title, style: style),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                maxLines: 1)
              ..layout();
            final fits = painter.width + 40 < c.maxWidth;
            painter.dispose();
            final text = Text(title, style: style);
            if (!line || !fits) return text;
            return Row(children: [text, Expanded(child: hairline)]);
          }),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ]),
    );
  }
}

enum HodorTone { late, danger, success, active, neutral }

/// Pill badge ("Late", "Active", request status…).
class HodorBadge extends StatelessWidget {
  const HodorBadge(
      {super.key,
      required this.label,
      this.tone = HodorTone.neutral,
      this.dot});
  final String label;
  final HodorTone tone;

  /// Leading dot; defaults to on for [HodorTone.active], where it blinks.
  final bool? dot;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final (fg, bg, border) = switch (tone) {
      HodorTone.late => (
          p.lateText,
          HodorColors.lateBg,
          HodorColors.lateBorder
        ),
      HodorTone.danger => (
          p.danger,
          HodorColors.dangerBg,
          HodorColors.dangerBorder
        ),
      HodorTone.success => (
          p.successText,
          HodorColors.successBg,
          HodorColors.successBorder
        ),
      HodorTone.active => (
          p.isDark ? HodorColors.activeText : Colors.white,
          HodorColors.activeBg,
          HodorColors.activeBorder
        ),
      HodorTone.neutral => (p.body, p.chipFill, p.chipBorder),
    };
    final showDot = dot ?? tone == HodorTone.active;
    Widget dotWidget = Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: HodorColors.cyan,
          boxShadow: [BoxShadow(color: HodorColors.cyan, blurRadius: 8)]),
    );
    if (tone == HodorTone.active && context.playLoops) {
      dotWidget = dotWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fade(
              begin: 1, end: .35, duration: const Duration(milliseconds: 900));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (showDot) ...[dotWidget, const SizedBox(width: 8)],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.hodorText.small.copyWith(
                  fontSize: 13, fontWeight: FontWeight.w800, color: fg)),
        ),
      ]),
    );
  }
}

/// Hairline divider in glass cards.
class HodorDivider extends StatelessWidget {
  const HodorDivider({super.key, this.dashed = false, this.onBlue = false});
  final bool dashed;
  final bool onBlue;

  @override
  Widget build(BuildContext context) {
    final color = onBlue
        ? Colors.white.withValues(alpha: .28)
        : context.hodor.divider.withValues(
            alpha: context.hodor.isDark ? .1 : context.hodor.divider.a);
    if (!dashed) return Container(height: 1, color: color);
    return LayoutBuilder(builder: (context, c) {
      final count = (c.maxWidth / 7).floor();
      return Row(children: [
        for (var i = 0; i < count; i++)
          Expanded(
              child: Container(
                  height: 1,
                  margin: const EdgeInsetsDirectional.only(end: 3),
                  color: color)),
      ]);
    });
  }
}
