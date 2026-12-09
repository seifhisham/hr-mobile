import 'package:hodour/src/imports/core_imports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui/notifications/notification_refresh.dart';
import 'ui/sales/sales_refresh.dart';
import 'ui/attendance/attendance_monitoring.dart';
import 'ui/update/update_gate.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget current = _buildMaterialApp(context, ref);
    current = AppPlatformScope(
      style: AppPlatformStyle.material,
      child: current,
    );
    return ScreenUtilWrapper(child: current);
  }

  Widget _buildMaterialApp(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => 'design.portal'.tr(context: context),
      debugShowCheckedModeBanner: false,
      darkTheme: buildDarkTheme(primaryColorHex: '#2457A7'),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(appRouterProvider),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) {
        Widget current = child!;
        current = SkeletonWrapper(child: current);
        current = SessionListenerWrapper(child: current);
        current = NotificationRefresh(child: current);
        current = SalesRefresh(child: current);
        current = AttendanceMonitoring(child: current);
        if (!kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS)) {
          current = UpdateGate(child: current);
        }
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemStatusBarContrastEnforced: false,
            statusBarBrightness: Brightness.dark,
            statusBarIconBrightness: Brightness.light,
          ),
          child: ColoredBox(
              color: Theme.of(context).colorScheme.surface, child: current),
        );
      },
    );
  }
}
