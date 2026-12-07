import '../../imports/imports.dart';

/// A wrapper to initialize [ScreenUtil] with design-specific constraints.
class ScreenUtilWrapper extends StatefulWidget {
  final Widget child;
  final Size designSize;
  final bool minTextAdapt;
  final bool splitScreenMode;

  const ScreenUtilWrapper({
    super.key,
    required this.child,
    this.designSize = const Size(360, 690),
    this.minTextAdapt = true,
    this.splitScreenMode = true,
  });

  @override
  State<ScreenUtilWrapper> createState() => _ScreenUtilWrapperState();
}

class _ScreenUtilWrapperState extends State<ScreenUtilWrapper>
    with WidgetsBindingObserver {
  Size? _screenSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = _currentScreenSize();
  }

  @override
  void didChangeMetrics() {
    final size = _currentScreenSize();
    if (size == _screenSize) return;
    _screenSize = size;
    // ScreenUtil skips private widgets, which would keep the previous
    // display's dimensions after a fold or rotation.
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  Size _currentScreenSize() {
    final view = View.of(context);
    return view.physicalSize / view.devicePixelRatio;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: widget.designSize,
      minTextAdapt: widget.minTextAdapt,
      splitScreenMode: widget.splitScreenMode,
      builder: (context, _) {
        final util = ScreenUtil();
        ScreenUtil.configure(
          designSize: AppLayout.designSizeFor(
            Size(util.screenWidth, util.screenHeight),
            widget.designSize,
          ),
        );
        return widget.child;
      },
    );
  }
}
