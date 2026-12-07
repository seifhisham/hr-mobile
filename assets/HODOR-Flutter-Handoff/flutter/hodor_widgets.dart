// HODOR reusable widgets: background, glass card, icon chip, gradient button,
// bottom nav, pulse ring, entrance animation.
// Requires: flutter_svg, flutter_animate, google_fonts (via hodor_theme.dart)
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'hodor_theme.dart';

bool _reduceMotion(BuildContext context) => MediaQuery.of(context).disableAnimations;

/// SVG icon from assets/icons/<name>.svg, tinted with [color].
class HodorIcon extends StatelessWidget {
  const HodorIcon(this.name, {super.key, this.size = 22, this.color = Colors.white});
  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/icons/$name.svg',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
}

// ---------------------------------------------------------------------------
// Background: ink + 3 blurred orbs that slowly float.
// Put it behind every screen: Stack(children: [HodorBackground(), content]).
// Set [useImage] to true to use the exported PNG (cheaper on low-end devices).
// ---------------------------------------------------------------------------
class HodorBackground extends StatelessWidget {
  const HodorBackground({super.key, this.useImage = false});
  final bool useImage;

  @override
  Widget build(BuildContext context) {
    final animate = !_reduceMotion(context);
    if (useImage) {
      return Positioned.fill(
        child: Image.asset('assets/background/hodor-bg@3x.png', fit: BoxFit.cover),
      );
    }
    return Positioned.fill(
      child: LayoutBuilder(builder: (context, c) {
        return Stack(clipBehavior: Clip.hardEdge, children: [
          const Positioned.fill(child: ColoredBox(color: HodorColors.ink)),
          _orb(
            top: -170, right: -170, size: 440, animate: animate,
            colors: const [HodorColors.electric, HodorColors.royal, Color(0x000021AD)],
            stops: const [0, .45, .72], opacity: .85,
            drift: const Offset(-26, 22), scale: 1.06, period: const Duration(seconds: 11),
          ),
          _orb(
            top: c.maxHeight * .42, left: -190, size: 340, animate: animate,
            colors: const [Color(0x7300B4FF), Color(0x330030FF), Color(0x000030FF)],
            stops: const [0, .45, .7], opacity: 1,
            drift: const Offset(24, -30), scale: 1.08, period: const Duration(seconds: 13),
          ),
          _orb(
            bottom: -160, right: -160, size: 380, animate: animate,
            colors: const [Color(0x8C0030FF), Color(0x400021AD), Color(0x000021AD)],
            stops: const [0, .45, .7], opacity: 1,
            drift: const Offset(-26, 22), scale: 1.06, period: const Duration(seconds: 15),
          ),
        ]);
      }),
    );
  }

  Widget _orb({
    double? top, double? left, double? right, double? bottom,
    required double size, required List<Color> colors, required List<double> stops,
    required double opacity, required Offset drift, required double scale,
    required Duration period, required bool animate,
  }) {
    Widget orb = Opacity(
      opacity: opacity,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: colors, stops: stops),
          ),
        ),
      ),
    );
    if (animate) {
      orb = orb
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .move(begin: Offset.zero, end: drift, duration: period, curve: Curves.easeInOut)
          .scaleXY(begin: 1, end: scale, duration: period, curve: Curves.easeInOut);
    }
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: IgnorePointer(child: RepaintBoundary(child: orb)),
    );
  }
}

// ---------------------------------------------------------------------------
// Glass card (frosted). Use GlassCard.hero / GlassCard.idCard for the
// blue gradient header cards.
// ---------------------------------------------------------------------------
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = HodorSize.cardPadding,
    this.radius = HodorSize.rCard,
    this.gradient = HodorGradients.glass,
    this.borderColor = HodorColors.glassBorder,
    this.shadowColor = const Color(0x4D000000),
  });

  const GlassCard.hero({super.key, required this.child, this.padding = const EdgeInsets.all(22)})
      : radius = HodorSize.rHero,
        gradient = HodorGradients.hero,
        borderColor = const Color(0x38FFFFFF),
        shadowColor = const Color(0x590030FF);

  const GlassCard.idCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)})
      : radius = 30,
        gradient = HodorGradients.idCard,
        borderColor = const Color(0x3DFFFFFF),
        shadowColor = const Color(0x660030FF);

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Gradient gradient;
  final Color borderColor;
  final Color shadowColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [BoxShadow(color: shadowColor, blurRadius: 50, offset: const Offset(0, 22))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: gradient,
              border: Border.all(color: borderColor),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Icon chip: gradient tile + white glyph + breathing glow.
// [size] is the outer box (the tile is 75 % of it), like the 48/36 SVG template.
// ---------------------------------------------------------------------------
class IconChip extends StatelessWidget {
  const IconChip(this.icon, {super.key, this.size = 44, this.breathe = true, this.phase = Duration.zero});
  final String icon; // file name in assets/icons, e.g. 'mail'
  final double size;
  final bool breathe;
  final Duration phase; // offset alternate chips by ~1200 ms

  @override
  Widget build(BuildContext context) {
    final tile = size * 36 / 48;
    final r = BorderRadius.circular(tile * .3);

    Widget glow(double t) => Container(
          width: tile,
          height: tile,
          decoration: BoxDecoration(
            borderRadius: r,
            boxShadow: [
              BoxShadow(
                color: Color.lerp(const Color(0x6600B4FF), const Color(0xBF00D8FF), t)!,
                blurRadius: 12 + 14 * t,
              ),
            ],
          ),
        );

    Widget glowLayer = glow(.5);
    if (breathe && !_reduceMotion(context)) {
      glowLayer = const SizedBox()
          .animate(delay: phase, onPlay: (c) => c.repeat(reverse: true))
          .custom(
            duration: const Duration(milliseconds: 1800),
            curve: Curves.easeInOut,
            builder: (context, v, _) => glow(v),
          );
    }

    return SizedBox.square(
      dimension: size,
      child: Stack(alignment: Alignment.center, children: [
        RepaintBoundary(child: glowLayer),
        Container(
          width: tile,
          height: tile,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: HodorGradients.chip,
            border: Border.all(color: const Color(0x59FFFFFF), width: .8),
          ),
          child: ClipRRect(
            borderRadius: r,
            child: Stack(children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x52FFFFFF), Color(0x00FFFFFF)],
                      stops: [0, .5],
                    ),
                  ),
                ),
              ),
              Center(child: HodorIcon(icon, size: tile * .61)),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Primary pill button with gradient, highlight and a light sweep every 4.8 s.
// ---------------------------------------------------------------------------
class GradientButton extends StatefulWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? icon; // asset icon name, shown left of the label
  final Widget? trailing; // e.g. the arrow circle on Log in
  final bool danger; // "Sign out" style

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> with SingleTickerProviderStateMixin {
  late final AnimationController _shine =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 4800));
  bool _down = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduceMotion(context)) {
      _shine.stop();
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const r = BorderRadius.all(Radius.circular(HodorSize.rPill));
    final danger = widget.danger;
    final fg = danger ? HodorColors.danger : Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _down ? .97 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          height: HodorSize.buttonHeight,
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: danger ? null : HodorGradients.primary,
            color: danger ? HodorColors.dangerBg : null,
            border: danger ? Border.all(color: HodorColors.dangerBorder) : null,
            boxShadow: danger
                ? const [BoxShadow(color: Color(0x26FF3C50), blurRadius: 30, offset: Offset(0, 10))]
                : const [
                    BoxShadow(color: Color(0x660078FF), blurRadius: 30, offset: Offset(0, 12)),
                    BoxShadow(color: Color(0x3300D8FF), blurRadius: 34),
                  ],
          ),
          child: ClipRRect(
            borderRadius: r,
            child: LayoutBuilder(builder: (context, c) {
              return Stack(children: [
                if (!danger)
                  const Positioned.fill(
                    child: DecoratedBox(decoration: BoxDecoration(gradient: HodorGradients.topHighlight)),
                  ),
                AnimatedBuilder(
                  animation: _shine,
                  builder: (context, _) {
                    final v = _shine.value;
                    final t = v < .55 ? 0.0 : (v - .55) / .45;
                    final x = -90 + t * (c.maxWidth * 1.15 + 90);
                    return Positioned(
                      left: x,
                      top: 0,
                      bottom: 0,
                      width: 70,
                      child: Transform(
                        transform: Matrix4.skewX(-0.35),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              const Color(0x00FFFFFF),
                              danger ? const Color(0x2EFFB4B4) : const Color(0x6BFFFFFF),
                              const Color(0x00FFFFFF),
                            ]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (widget.icon != null) ...[
                      HodorIcon(widget.icon!, size: 20, color: fg),
                      const SizedBox(width: 10),
                    ],
                    Text(widget.label, style: HodorText.button.copyWith(color: fg)),
                    if (widget.trailing != null) ...[const SizedBox(width: 10), widget.trailing!],
                  ]),
                ),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floating bottom navigation with the raised Home button.
// ---------------------------------------------------------------------------
enum HodorTab { attendance, requests, home, account, sales }

class HodorNavBar extends StatelessWidget {
  const HodorNavBar({super.key, required this.current, required this.onTap});
  final HodorTab current;
  final ValueChanged<HodorTab> onTap;

  @override
  Widget build(BuildContext context) {
    final animate = !_reduceMotion(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 26),
      child: SizedBox(
        height: 110,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xB8141C3C), Color(0xD1080C1E)],
                  ),
                  border: Border.all(color: const Color(0x24FFFFFF)),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _item(HodorTab.attendance, 'calendarGrid', 'Attendance', animate),
                  _item(HodorTab.requests, 'file', 'Requests', animate),
                  const SizedBox(width: 64),
                  _item(HodorTab.account, 'user', 'Account', animate),
                  _item(HodorTab.sales, 'trend', 'Sales', animate),
                ]),
              ),
            ),
          ),
          Positioned(top: 0, child: _home(animate)),
        ]),
      ),
    );
  }

  Widget _item(HodorTab tab, String icon, String label, bool animate) {
    final on = tab == current;
    Widget tile = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: on ? HodorGradients.primary : null,
        boxShadow: on ? const [BoxShadow(color: Color(0x8C00B4FF), blurRadius: 18)] : null,
      ),
      alignment: Alignment.center,
      child: HodorIcon(icon, size: 20),
    );
    if (on && animate) {
      tile = tile
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .boxShadow(
            begin: const BoxShadow(color: Color(0x8C00B4FF), blurRadius: 18),
            end: const BoxShadow(color: Color(0xD900D8FF), blurRadius: 26),
            borderRadius: BorderRadius.circular(12),
            duration: const Duration(milliseconds: 1300),
            curve: Curves.easeInOut,
          );
    }
    return GestureDetector(
      onTap: () => onTap(tab),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 62,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          tile,
          const SizedBox(height: 4),
          Text(
            label,
            style: HodorText.small.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: on ? Colors.white : HodorColors.navLabel,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _home(bool animate) {
    final on = current == HodorTab.home;
    Widget btn = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: on
            ? HodorGradients.primary
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A1438), Color(0xFF050A1E)],
              ),
        border: Border.all(color: const Color(0x7300D8FF)),
        boxShadow: const [
          BoxShadow(color: Color(0xE6040714), spreadRadius: 6),
          BoxShadow(color: Color(0x6600B4FF), blurRadius: 26),
        ],
      ),
      alignment: Alignment.center,
      child: HodorIcon('home', size: 26, color: on ? Colors.white : HodorColors.cyan),
    );
    if (animate) {
      btn = btn.animate(onPlay: (c) => c.repeat(reverse: true)).custom(
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeInOut,
            builder: (context, v, child) => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: const Color(0x6600D8FF), blurRadius: 26 + 10 * v)],
              ),
              child: child,
            ),
          );
    }
    return GestureDetector(onTap: () => onTap(HodorTab.home), child: btn);
  }
}

// ---------------------------------------------------------------------------
// Pulse ring (Home "Check in"): stack 1–3 of these behind the button.
// ---------------------------------------------------------------------------
class PulseRing extends StatelessWidget {
  const PulseRing({super.key, required this.size, this.delay = Duration.zero});
  final double size;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final ring = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x9900D8FF), width: 1.5),
      ),
    );
    if (_reduceMotion(context)) return ring;
    return ring
        .animate(delay: delay, onPlay: (c) => c.repeat())
        .scaleXY(begin: .9, end: 1.15, duration: const Duration(milliseconds: 2400), curve: Curves.easeOut)
        .fadeOut(duration: const Duration(milliseconds: 2400), curve: Curves.easeOut);
  }
}

// ---------------------------------------------------------------------------
// Entrance animation. Use on each top-level block (index 0, 1, 2…) and,
// with item: true, on grid/list items.
//   GlassCard(...).riseIn(2)
//   RequestTypeCell(...).riseIn(i, item: true)
// Skip it when MediaQuery.disableAnimations is true.
// ---------------------------------------------------------------------------
extension HodorRiseIn on Widget {
  Widget riseIn(int index, {bool item = false}) {
    final delay = item
        ? HodorMotion.itemStart + HodorMotion.itemStagger * index
        : HodorMotion.blockStagger * index;
    return animate(delay: delay)
        .fadeIn(duration: HodorMotion.rise, curve: HodorMotion.riseCurve)
        .moveY(begin: 18, end: 0, duration: HodorMotion.rise, curve: HodorMotion.riseCurve)
        .scaleXY(begin: .985, end: 1, duration: HodorMotion.rise, curve: HodorMotion.riseCurve);
  }
}
