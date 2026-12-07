// Floating bottom navigation with the raised Home button (spec §5.12).
import 'dart:ui' show ImageFilter;

import 'package:hodour/src/imports/imports.dart';

class HodorNavItem {
  const HodorNavItem({required this.label, required this.icon});
  final String label;

  /// Asset icon name in `assets/hodor/icons`.
  final String icon;
}

class HodorNavBar extends StatelessWidget {
  const HodorNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.featuredIndex,
  });

  final List<HodorNavItem> items;
  final int currentIndex;
  final int featuredIndex;
  final ValueChanged<int> onTap;

  static const barHeight = 76.0;
  static const homeSize = 64.0;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final animate = context.playLoops;
    final others = [
      for (var i = 0; i < items.length; i++)
        if (i != featuredIndex) i
    ];
    final split = (others.length + 1) ~/ 2;
    final r = BorderRadius.circular(HodorSize.rPill);

    final tabs = Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(children: [
        Expanded(
          child: Row(children: [
            for (final i in others.take(split))
              Expanded(child: _item(context, i, animate)),
          ]),
        ),
        SizedBox(width: homeSize + AppSpacing.sm),
        Expanded(
          child: Row(children: [
            for (final i in others.skip(split))
              Expanded(child: _item(context, i, animate)),
          ]),
        ),
      ]),
    );
    final bar = SizedBox(
      height: barHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Clip the glass, leaving the outer tabs clear of the rounded corners.
          ClipRRect(
            borderRadius: r,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: r,
                  gradient: p.navBar,
                  border: Border.all(color: p.navBarBorder),
                  boxShadow: [
                    BoxShadow(
                      color: p.isDark
                          ? const Color(0x66000000)
                          : HodorColors.electric.withValues(alpha: .12),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          tabs,
        ],
      ),
    );

    return SafeArea(
      top: false,
      minimum:
          EdgeInsets.fromLTRB(AppSpacing.ms, 0, AppSpacing.ms, AppSpacing.ms),
      child: SizedBox(
        height: barHeight + AppSpacing.ml,
        child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              bar,
              Positioned(top: 0, child: _home(context, animate)),
            ]),
      ),
    );
  }

  Widget _item(BuildContext context, int i, bool animate) {
    final p = context.hodor;
    final on = i == currentIndex;
    final item = items[i];
    final labelHeight = MediaQuery.textScalerOf(context)
        .scale(14)
        .clamp(AppSpacing.md, AppSpacing.lg);
    Widget tile = AnimatedContainer(
      duration: animate ? AppDurations.fast : Duration.zero,
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: on ? HodorGradients.primary : null,
        boxShadow: on
            ? const [BoxShadow(color: Color(0x8C00B4FF), blurRadius: 18)]
            : null,
      ),
      alignment: Alignment.center,
      child: HodorIcon(item.icon,
          size: 20, color: on || p.isDark ? Colors.white : p.text),
    );
    if (on && animate) {
      tile = RepaintBoundary(
        child: tile.animate(onPlay: (c) => c.repeat(reverse: true)).boxShadow(
              begin: const BoxShadow(color: Color(0x8C00B4FF), blurRadius: 18),
              end: const BoxShadow(color: Color(0xD900D8FF), blurRadius: 26),
              borderRadius: BorderRadius.circular(12),
              duration: const Duration(milliseconds: 1300),
              curve: Curves.easeInOut,
            ),
      );
    }
    return Semantics(
      selected: on,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        child: HodorPressable(
          onTap: () => onTap(i),
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: barHeight,
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              tile,
              SizedBox(height: AppSpacing.xs),
              SizedBox(
                height: labelHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      softWrap: false,
                      maxLines: 1,
                      style: context.hodorText.small.copyWith(
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: on
                            ? (p.isDark ? Colors.white : p.text)
                            : p.navLabel,
                      ),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _home(BuildContext context, bool animate) {
    final p = context.hodor;
    final on = currentIndex == featuredIndex;
    final item = items[featuredIndex];
    Widget btn = Container(
      width: homeSize,
      height: homeSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: on ? HodorGradients.primary : p.homeButton,
        border: Border.all(color: const Color(0x7300D8FF)),
        boxShadow: [
          BoxShadow(color: p.background.withValues(alpha: .9), spreadRadius: 6),
          const BoxShadow(color: Color(0x6600B4FF), blurRadius: 26),
        ],
      ),
      alignment: Alignment.center,
      child: HodorIcon(item.icon,
          size: 26, color: on ? Colors.white : HodorColors.cyan),
    );
    if (animate) {
      btn = RepaintBoundary(
        child: btn.animate(onPlay: (c) => c.repeat(reverse: true)).custom(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeInOut,
              builder: (context, v, child) => DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0x6600D8FF), blurRadius: 26 + 10 * v)
                  ],
                ),
                child: child,
              ),
            ),
      );
    }
    return Semantics(
      selected: on,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Tooltip(
        message: item.label,
        excludeFromSemantics: true,
        child: HodorPressable(
            onTap: () => onTap(featuredIndex),
            borderRadius: BorderRadius.circular(homeSize),
            child: btn),
      ),
    );
  }
}
