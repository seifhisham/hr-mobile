import '../../../../../imports/imports.dart';

/// Adaptive page scaffold — Material [Scaffold] or [CupertinoPageScaffold].
///
/// Usage:
/// ```dart
/// AppScaffold(
///   appBar: AppTopBar(title: 'Home'),
///   body: HomeBody(),
///   floatingActionButton: AppFab(onPressed: _add, icon: Icons.add),
/// )
/// ```
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.drawer,
    this.endDrawer,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
    this.platform,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final Widget? endDrawer;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool extendBody;
  final AppPlatformStyle? platform;

  @override
  Widget build(BuildContext context) {
    final useCupertino = platform != null
        ? platform == AppPlatformStyle.cupertino
        : context.isCupertinoUi;
    // Without an explicit colour every page paints the HODOR background.
    final paintBackground = backgroundColor == null;
    final bg = backgroundColor ?? Colors.transparent;
    Widget withBackground(Widget page) => paintBackground
        ? Stack(
            fit: StackFit.expand,
            children: [const HodorBackground(), page],
          )
        : page;
    // The tree shape stays constant so a fold or rotation preserves page state.
    final body = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.contentMaxWidth),
        child: SizedBox.expand(child: this.body),
      ),
    );
    final bottomNavigationBar = this.bottomNavigationBar == null
        ? null
        : Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppLayout.contentMaxWidth),
              child: this.bottomNavigationBar,
            ),
          );

    if (useCupertino) {
      final navigationBar = appBar == null
          ? null
          : CupertinoNavigationBar(
              backgroundColor: bg,
              middle: appBar is AppTopBar
                  ? Text((appBar as AppTopBar).title)
                  : appBar,
            );

      Widget page = CupertinoPageScaffold(
        navigationBar: navigationBar,
        backgroundColor: bg,
        child: SafeArea(child: body),
      );

      if (bottomNavigationBar != null || floatingActionButton != null) {
        page = Stack(
          children: [
            Positioned.fill(child: page),
            if (floatingActionButton != null)
              Positioned(
                right: AppSpacing.lg,
                bottom:
                    AppSpacing.lg + (bottomNavigationBar != null ? 56.h : 0),
                child: floatingActionButton!,
              ),
            if (bottomNavigationBar != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: bottomNavigationBar,
              ),
          ],
        );
      }

      return withBackground(page);
    }

    return withBackground(Scaffold(
      appBar: appBar,
      body: body,
      extendBody: extendBody,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      endDrawer: endDrawer,
      backgroundColor: bg,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    ));
  }
}
