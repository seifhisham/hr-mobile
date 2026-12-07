import 'dart:math' as math;

import '../../../../../imports/imports.dart';

/// Breakpoint labels used by [AppResponsiveBuilder].
enum AppBreakpoint {
  mobile,
  tablet,
  desktop,
}

/// Size limits for displays wider than a regular phone, such as iPhone Duo.
abstract final class AppLayout {
  /// Widest readable column for page content and the navigation dock.
  static const double contentMaxWidth = 640;

  /// Largest shortest side that keeps the phone design's original scaling.
  static const double phoneMaxShortestSide = 430;

  /// Upper limit for ScreenUtil scaling on wider displays.
  static const double maxScale = 1.2;

  /// Design size that keeps ScreenUtil within [maxScale] on wider displays.
  static Size designSizeFor(Size screen, Size base) {
    if (screen.shortestSide <= phoneMaxShortestSide) return base;
    return Size(
      math.max(base.width, screen.width / maxScale),
      // ScreenUtil's split-screen mode measures at least 700 logical pixels.
      math.max(base.height, math.max(screen.height, 700) / maxScale),
    );
  }
}

/// Builds different layouts from viewport width breakpoints.
///
/// Defaults: mobile < 600, tablet < 1024, else desktop.
///
/// Usage:
/// ```dart
/// AppResponsiveBuilder(
///   mobile: (_) => MobileHome(),
///   tablet: (_) => TabletHome(),
///   desktop: (_) => DesktopHome(),
/// )
/// ```
class AppResponsiveBuilder extends StatelessWidget {
  const AppResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.tabletBreakpoint = 600,
    this.desktopBreakpoint = 1024,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;
  final double tabletBreakpoint;
  final double desktopBreakpoint;

  static AppBreakpoint breakpointOf(
    BuildContext context, {
    double tabletBreakpoint = 600,
    double desktopBreakpoint = 1024,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) return AppBreakpoint.desktop;
    if (width >= tabletBreakpoint) return AppBreakpoint.tablet;
    return AppBreakpoint.mobile;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= desktopBreakpoint) {
          return (desktop ?? tablet ?? mobile)(context);
        }
        if (width >= tabletBreakpoint) {
          return (tablet ?? mobile)(context);
        }
        return mobile(context);
      },
    );
  }
}
