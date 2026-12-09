import 'dart:io';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:hodour/src/services/notifications_service.dart';
import 'package:hodour/src/ui/notifications/notifications_provider.dart';
import 'dart:convert';
import 'package:image/image.dart' as image;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hodour/src/app.dart';
import 'package:hodour/src/services/push_notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hodour/src/ui/update/update_provider.dart';
import 'package:app_version_update/data/models/app_version_result.dart';
import 'package:fpdart/fpdart.dart' show Right;
import 'package:hodour/src/ui/notifications/notifications_screen.dart';
import 'package:hodour/src/ui/requests/request_details_screen.dart';
import 'package:hodour/src/ui/requests/request_widgets.dart';
import 'package:hodour/src/ui/requests/new_request_screen.dart';
import 'package:hodour/src/services/request_attachment_service.dart';
import 'package:hodour/src/data/models/employee_request.dart';
import 'package:hodour/src/ui/requests/department_reviews_screen.dart';
import 'package:hodour/src/shared/widgets/ui/app/actions/app_button.dart';
import 'package:hodour/src/shared/widgets/ui/app/display/app_card.dart';
import 'package:hodour/src/shared/widgets/ui/app/layout/app_responsive_builder.dart';
import 'package:hodour/src/shared/widgets/hodor/hodor.dart';
import 'package:hodour/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:hodour/src/theme/app_spacing.dart';
import 'package:hodour/src/data/repositories/auth_repository_impl.dart';
import 'package:hodour/src/services/auth_service.dart';
import 'package:hodour/src/services/biometric_service.dart';
import 'package:hodour/src/ui/auth/login_screen.dart';
import 'package:hodour/src/ui/auth/providers/session_provider.dart';
import 'package:hodour/src/routing/app_router.dart';
import 'package:hodour/src/routing/app_routes.dart';
import 'package:hodour/src/services/attendance_service.dart';
import 'package:hodour/src/services/attendance_location_warning.dart';
import 'package:hodour/src/ui/attendance/attendance_provider.dart';
import 'package:hodour/src/ui/attendance/attendance_monitor_provider.dart';
import 'package:hodour/src/ui/attendance/attendance_work_progress.dart';
import 'package:hodour/src/ui/attendance/attendance_overview.dart';
import 'package:hodour/src/ui/attendance/attendance_monitoring.dart';
import 'package:hodour/src/ui/home/home_header.dart';
import 'package:hodour/src/shared/app_assets.dart';
import 'package:hodour/src/shared/widgets/privacy_policy_button.dart';
import 'package:hodour/src/utils/utils.dart';
import 'package:hodour/src/shared/widgets/toast/toast_card.dart';
import 'attendance_test.dart' show policyJson, recordJson, FakeCapture;
import 'requests_test.dart' show requestJson;
import 'notifications_test.dart' show notificationJson;
import 'sales_test.dart' show salesJson, performanceJson;
import 'package:hodour/src/ui/sales/sales_form_screen.dart';
import 'package:hodour/src/ui/sales/sales_details_screen.dart';
import 'package:hodour/src/shared/widgets/ui/app/inputs/app_dropdown.dart';
import 'package:hodour/src/services/requests_service.dart';
import 'package:hodour/src/ui/requests/requests_provider.dart';
import 'package:hodour/src/services/sales_service.dart';
import 'package:hodour/src/ui/sales/sales_provider.dart';
import 'package:hodour/src/services/admin_dashboard_service.dart';
import 'package:hodour/src/ui/admin/admin_dashboard_provider.dart';
import 'package:hodour/src/shared/widgets/ui/app/inputs/app_text_area.dart';
import 'package:hodour/src/shared/widgets/ui/app/inputs/app_text_field.dart';
import 'package:hodour/src/ui/attendance/attendance_evidence.dart';
import 'package:hodour/src/data/models/attendance_model.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_session_test.dart'
    show TestAdapter, TestBiometrics, jsonResponse, profile, schedules;

class _Translations extends AssetLoader {
  const _Translations(this.values);
  final Map<String, Map<String, dynamic>> values;
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      values[locale.languageCode]!;
}

class _AttachmentPicker extends RequestAttachmentService {
  int picks = 0;
  @override
  FutureEither<RequestAttachment?> pick() => runTask(() async {
        picks++;
        return RequestAttachment(
            name: 'document-$picks.pdf',
            mimeType: 'application/pdf',
            content: base64Encode('%PDF-1.4'.codeUnits));
      }, operation: 'test.pick_attachment');
}

class _ScaledBox extends StatelessWidget {
  const _ScaledBox();
  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: AppSpacing.md);
}

class _EvidenceService extends AttendanceService {
  _EvidenceService(this.items);
  final List<AttendanceEvidence> items;
  @override
  FutureEither<List<AttendanceEvidence>> loadEvidence(String id) async =>
      Right(items);
}

class _NoAttendanceWarning extends AttendanceLocationWarning {
  @override
  Future<void> update(DateTime? deadline, {String? title, String? message}) async {}
}

void main() {
  Future<ProviderContainer> pumpApp(WidgetTester tester,
      {bool savedSession = false,
      bool? savedDarkMode,
      TestBiometrics? biometrics,
      List<AttendanceEvidence>? evidence,
      bool noEmployee = false,
      bool admin = false,
      bool offline = false,
      bool salesSubmit = false,
      bool salesReview = false,
      AppVersionResult Function()? checkUpdate,
      List<Map<String, dynamic>> salesActivities = const [],
      Map<String, dynamic>? salesPerformance,
      Locale locale = const Locale('en'),
      List<Map<String, dynamic>> requests = const [],
      List<Map<String, dynamic>> notifications = const [],
      List<Map<String, dynamic>> managedRequests = const [],
      bool removeNotificationOnRead = false,
      List<Map<String, dynamic>>? attendanceRecords,
      bool Function()? attendanceUnavailable,
      bool Function()? managedUnavailable,
      FakeCapture? capture,
      RequestAttachmentService? attachmentPicker,
      void Function(RequestOptions)? onRequest,
      Future<void> Function(RequestOptions)? beforeRequest,
      Object? Function(RequestOptions)? respond}) async {
    final attendanceItems = attendanceRecords ?? [recordJson(closed: true)];
    final requestItems = List<Map<String, dynamic>>.of(requests);
    final notificationItems = List<Map<String, dynamic>>.of(notifications);
    final salesItems = List<Map<String, dynamic>>.of(salesActivities);
    SharedPreferences.setMockInitialValues({
      if (savedDarkMode != null) 'appearance.dark_mode': savedDarkMode,
    });
    FlutterSecureStorage.setMockInitialValues(savedSession
        ? {
            AuthService.tokenKey: 'stored-token',
            if (biometrics != null) BiometricService.enabledKey: 'true'
          }
        : {});
    await EasyLocalization.ensureInitialized();
    final translations = <String, Map<String, dynamic>>{};
    await tester.runAsync(() async {
      for (final language in ['en', 'ar']) {
        translations[language] = jsonDecode(await rootBundle.loadString(
            'assets/translations/$language.json')) as Map<String, dynamic>;
      }
    });
    final client = Dio(BaseOptions(baseUrl: 'http://localhost:3002/api'));
    if (beforeRequest != null) {
      client.interceptors
          .add(InterceptorsWrapper(onRequest: (options, handler) async {
        await beforeRequest(options);
        handler.next(options);
      }));
    }
    client.httpClientAdapter = TestAdapter((request) {
      onRequest?.call(request);
      final custom = respond?.call(request);
      if (custom != null) return jsonResponse(custom);
      if (request.path == '/sales/access') {
        return jsonResponse({
          'canSubmit': salesSubmit,
          'canReview': salesReview,
          'canSetTargets': false
        });
      }
      if (request.path.startsWith('/sales/performance')) {
        return jsonResponse(
            salesItems.isEmpty ? [] : [salesPerformance ?? performanceJson()]);
      }
      if (request.path == '/sales/activities' && request.method == 'POST') {
        final entry = {
          ...salesJson(id: request.data['id']),
          ...request.data['activity'] as Map<String, dynamic>
        };
        salesItems.add(entry);
        return jsonResponse(entry, 201);
      }
      if (request.path == '/sales/activities' ||
          request.path == '/sales/activities/me') {
        return jsonResponse(salesItems
            .where((a) =>
                (request.queryParameters['kind'] == null ||
                    a['kind'] == request.queryParameters['kind']) &&
                (request.queryParameters['status'] == null ||
                    a['status'] == request.queryParameters['status']) &&
                (request.queryParameters['employeeId'] == null ||
                    a['employeeId'] == request.queryParameters['employeeId']))
            .toList());
      }
      if (request.path.startsWith('/sales/activities/')) {
        final index =
            salesItems.indexWhere((a) => a['id'] == request.path.split('/')[3]);
        if (index == -1) {
          return jsonResponse({'message': 'Unavailable activity'}, 404);
        }
        if (request.method == 'PATCH') {
          salesItems[index] = {
            ...salesItems[index],
            'revision': (salesItems[index]['revision'] as int) + 1,
            if (request.path.endsWith('/review')) ...{
              'status': request.data['status'],
              'review': {
                'status': request.data['status'],
                'reason': request.data['reason'],
                'by': 'Test Manager',
                'byId': 'user-a',
                'at': '2026-10-07T10:00:00Z'
              }
            } else ...{
              'status': 'pending',
              ...request.data['activity'] as Map<String, dynamic>
            }
          };
        }
        return jsonResponse(salesItems[index]);
      }
      if (request.path == '/notifications') {
        return jsonResponse({
          'items': notificationItems,
          'unreadCount':
              notificationItems.where((n) => n['readAt'] == null).length
        });
      }
      if (request.path.startsWith('/notifications/') &&
          request.path.endsWith('/read')) {
        final id = Uri.decodeComponent(request.path.split('/')[2]);
        final index = notificationItems.indexWhere((n) => n['id'] == id);
        if (removeNotificationOnRead || index == -1) {
          notificationItems.removeWhere((n) => n['id'] == id);
          return jsonResponse({'message': 'Notification not found'}, 404);
        }
        notificationItems[index] = {
          ...notificationItems[index],
          'readAt': notificationItems[index]['readAt'] ?? '2026-10-06T10:10:00Z'
        };
        return jsonResponse(notificationItems[index]);
      }
      if (request.path.endsWith('/manager-review')) {
        final index = managedRequests
            .indexWhere((r) => r['id'] == request.path.split('/')[2]);
        managedRequests[index] = {
          ...managedRequests[index],
          'managerStage': request.data['status'],
          'managerReview': {
            'status': request.data['status'],
            'reason': request.data['reason'],
            'employeeId': 'employee-a',
            'reviewedBy': 'Test Manager',
            'reviewedAt': '2026-10-07T10:00:00Z'
          }
        };
        return jsonResponse(managedRequests[index]);
      }
      if (request.path == '/requests/managed') {
        if (managedUnavailable?.call() ?? false) {
          return jsonResponse({'message': 'Reviews unavailable'}, 503);
        }
        return jsonResponse(managedRequests);
      }
      if (offline) {
        throw DioException(
            requestOptions: request, type: DioExceptionType.connectionError);
      }
      if (request.path == '/auth/login') {
        return jsonResponse(
            {'token': 'new-token', 'user': profile['user']}, 201);
      }
      if (request.path == '/auth/me') {
        return jsonResponse(admin
            ? {
                ...profile,
                'user': {
                  ...profile['user'] as Map<String, dynamic>,
                  'role': 'admin',
                  'employeeId': null
                },
                'employee': null
              }
            : noEmployee
                ? {...profile, 'employee': null}
                : profile);
      }
      if (admin && request.path == '/attendance' && request.method == 'GET') {
        final today = profile['today'] as String;
        return jsonResponse([
          for (final (id, status, late) in [
            ('a', 'On time', false),
            ('b', 'Late', true),
            ('c', 'No record', false),
          ])
            {
              'id': status == 'No record' ? null : 'visit-$id',
              'employeeId': 'employee-$id',
              'name': 'Employee with a fairly long name $id',
              'department': 'Operations and logistics',
              'branchName': 'Head office',
              'workDate': today,
              'checkIn':
                  status == 'No record' ? null : '${today}T09:15:00.000Z',
              'checkOut': null,
              'status': status,
              'late': late,
              'hours': null,
              'timezone': 'UTC',
              'nationalId': '',
              'location': status == 'Late' ? {'status': 'outside'} : null,
            }
        ]);
      }
      if (admin && request.path == '/employees') {
        return jsonResponse([
          for (final id in ['a', 'b', 'c'])
            {
              'id': 'employee-$id',
              'name': 'Employee $id',
              'department': 'Operations and logistics',
              'role': 'employee',
              'startDate': '2024-01-01',
              'active': true,
              'salesEnabled': id == 'a'
            }
        ]);
      }
      if (admin && request.path == '/requests' && request.method == 'GET') {
        return ResponseBody.fromString(jsonEncode([requestJson()]), 200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
              'x-total-count': ['12']
            });
      }
      if (request.path == '/requests/me') return jsonResponse(requestItems);
      if (request.path == '/requests' && request.method == 'POST') {
        final created = {
          ...requestJson(),
          ...request.data as Map<String, dynamic>
        };
        requestItems.insert(0, created);
        return jsonResponse(created, 201);
      }
      if (request.path.endsWith('/withdraw')) {
        final id = request.path.split('/')[2];
        final index = requestItems.indexWhere((r) => r['id'] == id);
        requestItems[index] = {
          ...requestItems[index],
          'status': 'withdrawn',
          'lastChange': {
            'action': 'withdraw',
            'reason': request.data['reason'],
            'by': 'Test Employee',
            'at': '2026-10-06T10:02:00Z'
          }
        };
        return jsonResponse(requestItems[index]);
      }
      if (request.path == '/schedules') return jsonResponse(schedules);
      if (request.path == '/attendance/check-in' ||
          request.path.endsWith('/check-out')) {
        final record = recordJson(closed: request.path.endsWith('/check-out'));
        attendanceItems.clear();
        attendanceItems.add(record);
        return jsonResponse(record);
      }
      if (request.path == '/attendance/me') {
        if (attendanceUnavailable?.call() ?? false) {
          return jsonResponse({'message': 'Attendance unavailable'}, 503);
        }
        return jsonResponse({
          'workDate': '2026-10-05',
          'schedule': schedules.first,
          'records': attendanceItems
        });
      }
      if (request.path.endsWith('/evidence')) return jsonResponse([]);
      if (request.path == '/attendance/policy') return jsonResponse(policyJson);
      if (request.path == '/auth/password') {
        return jsonResponse({'message': 'Current password is incorrect'}, 401);
      }
      return jsonResponse({'message': 'Signed out'}, 201);
    });
    final service = AuthService(client: client, biometrics: biometrics)
      ..initialize();
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      startLocale: locale,
      path: 'assets/translations',
      assetLoader: _Translations(translations),
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: ProviderScope(
          overrides: [
            updateCheckProvider.overrideWithValue(
              () async => Right(
                  checkUpdate?.call() ?? AppVersionResult(canUpdate: false)),
            ),
            if (checkUpdate != null)
              attendanceLocationWarningProvider
                  .overrideWithValue(_NoAttendanceWarning()),
            if (attachmentPicker != null)
              requestAttachmentServiceProvider
                  .overrideWithValue(attachmentPicker),
            salesRepositoryProvider
                .overrideWithValue(SalesService(client: client)),
            adminDashboardRepositoryProvider
                .overrideWithValue(AdminDashboardService(client: client)),
            if (capture != null)
              attendanceCaptureProvider.overrideWithValue(capture),
            notificationsRepositoryProvider
                .overrideWithValue(NotificationsService(client: client)),
            requestsRepositoryProvider
                .overrideWithValue(RequestsService(client: client)),
            attendanceEvidenceServiceProvider.overrideWithValue(evidence == null
                ? AttendanceService(client: client)
                : _EvidenceService(evidence)),
            attendanceRepositoryProvider
                .overrideWithValue(AttendanceService(client: client)),
            authRepositoryProvider
                .overrideWithValue(AuthRepositoryImpl(service: service))
          ],
          child: const RepaintBoundary(
              key: ValueKey('design-preview'), child: App())),
    ));
    await tester.pumpAndSettle();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(App)));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      service.dispose();
      client.close(force: true);
    });
    return container;
  }

  testWidgets('older mobile build stays blocked until the update is installed',
      (tester) async {
    final storeUrl = ThemeData().platform == TargetPlatform.iOS
        ? 'https://apps.apple.com/us/app/hodour/id6829324762'
        : 'https://play.google.com/store/apps/details?id=com.wsc.hodour';
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final messenger = tester.binding.defaultBinaryMessenger;
    final launchedUrls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'launch');
      launchedUrls.add(call.arguments['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    const publishedRelease = 10;
    var installedRelease = 9;
    var checks = 0;
    await pumpApp(tester, checkUpdate: () {
      checks++;
      return AppVersionResult(
        canUpdate: installedRelease < publishedRelease,
        storeUrl: storeUrl,
      );
    });

    final updateButton = find.text('Update now');
    final login = find.byType(LoginScreen);
    expect(updateButton, findsOneWidget);
    expect(login, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(login, findsNothing);

    await tester.tap(updateButton);
    await tester.pumpAndSettle();
    expect(launchedUrls, [storeUrl]);
    expect(login, findsNothing);

    Future<void> returnToApp() async {
      final previousChecks = checks;
      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await tester.pumpAndSettle();
      expect(checks, previousChecks + 1);
    }

    await returnToApp();
    expect(updateButton, findsOneWidget);
    expect(login, findsNothing);

    installedRelease = publishedRelease;
    await returnToApp();
    expect(updateButton, findsNothing);
    expect(login, findsOneWidget);
  },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }));

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets('privacy policy opens before and after login ($locale)',
        (tester) async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        calls.add(call);
        return call.method == 'launch';
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final container = await pumpApp(tester, locale: locale);
      final policy = find.byType(PrivacyPolicyButton);
      await tester.ensureVisible(policy);
      await tester.tap(policy);
      await tester.pumpAndSettle();
      expect(calls.last.method, 'launch');
      expect(calls.last.arguments['url'],
          'https://wallstreetwsc.com/hodour-hr/privacy-policy');
      await tester.enterText(find.byType(TextFormField).first, 'test-company');
      await tester.enterText(
          find.byType(TextFormField).at(1), 'employee@example.test');
      await tester.enterText(find.byType(TextFormField).last, 'password');
      final signIn = find.widgetWithText(AppButton, 'auth.sign_in'.tr());
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pumpAndSettle();
      container.read(appRouterProvider).goNamed('account');
      await tester.pumpAndSettle();
      await tester.ensureVisible(policy);
      expect(policy, findsOneWidget);
      await tester.tap(policy);
      await tester.pumpAndSettle();
      expect(calls.map((call) => call.method), ['launch', 'launch']);
      expect(calls.last.arguments['url'],
          'https://wallstreetwsc.com/hodour-hr/privacy-policy');
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets(
        'admin gets a dashboard tab with company analytics '
        '(${locale.languageCode})', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = await pumpApp(tester,
          savedSession: true, admin: true, locale: locale);
      await tester.pumpAndSettle();
      final label = 'admin.nav_label'.tr();
      expect(find.text(label), findsOneWidget);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
          container
              .read(appRouterProvider)
              .routeInformationProvider
              .value
              .uri
              .path,
          AppRoutes.adminDashboard);
      expect(find.text('admin.today'.tr()), findsOneWidget);
      final export = find.text('admin.report.title'.tr());
      await tester.tap(export);
      await tester.pumpAndSettle();
      expect(find.text('admin.report.period'.tr()), findsOneWidget);
      expect(find.text('admin.report.date'.tr()), findsOneWidget);
      expect(find.text('admin.report.all_departments'.tr()), findsOneWidget);
      expect(find.text('admin.report.all_employees'.tr()), findsOneWidget);
      expect(find.text('admin.report.save'.tr()), findsOneWidget);
      expect(find.text('admin.report.format'.tr()), findsOneWidget);
      final format = find.text('CSV').first;
      await tester.ensureVisible(format);
      await tester.tap(format);
      await tester.pumpAndSettle();
      await tester.tap(find.text('PDF').last);
      await tester.pumpAndSettle();
      expect(find.text('admin.report.save_pdf'.tr()), findsOneWidget);
      await tester.tap(find.byTooltip('requests.close'.tr()));
      await tester.pumpAndSettle();
      // 2 of 3 scheduled employees checked in.
      expect(find.text('67%'), findsWidgets);
      await tester.scrollUntilVisible(
          find.text('admin.requests_hint'.tr(namedArgs: {'count': '12'})), 300,
          scrollable: find.byType(Scrollable).first);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('employees do not get the dashboard tab or route',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    await tester.pumpAndSettle();
    expect(find.text('admin.nav_label'.tr()), findsNothing);
    container.read(appRouterProvider).go(AppRoutes.adminDashboard);
    await tester.pumpAndSettle();
    expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        AppRoutes.home);
  });

  testWidgets('push tap opens authenticated inbox', (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    PushNotificationService.instance.handleLocalResponse(
        const NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: 'fcm'));
    await tester.pumpAndSettle();
    expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/notifications');
  });

  testWidgets('cold push tap waits for session restoration', (tester) async {
    PushNotificationService.instance.handleLocalResponse(
        const NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: 'fcm'));
    final container = await pumpApp(tester, savedSession: true);
    expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/notifications');
  });

  testWidgets(
      'sales form switches schemas and submits completed work with company date',
      (tester) async {
    final writes = <RequestOptions>[];
    final container = await pumpApp(tester,
        savedSession: true, salesSubmit: true, onRequest: (r) {
      if (r.method == 'POST' && r.path == '/sales/activities') writes.add(r);
    });
    container.read(appRouterProvider).goNamed('newSalesActivity');
    await tester.pumpAndSettle();
    expect(find.byType(SalesFormScreen), findsOneWidget);
    Future<void> fill(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('clientName', 'Buyer');
    await fill('purpose', 'Meeting requirements');
    await fill('outcome', 'Interested in apartment');
    await tester.ensureVisible(find.text('Signed deal'));
    await tester.tap(find.text('Signed deal'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('purpose')), findsNothing);
    await fill('propertyReference', 'Unit A12');
    await fill('dealReference', 'Lease-1');
    await fill('value', '12000.25');
    await tester.ensureVisible(find.text('Lease'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lease'));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(AppButton, 'Submit for verification');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(writes.length, 1);
    expect(writes.single.data['activity']['activityDate'], profile['today']);
    expect(writes.single.data['activity']['transactionType'], 'lease');
    expect(writes.single.data['activity'].keys, isNot(contains('purpose')));
    expect(find.byType(SalesDetailsScreen), findsOneWidget);
    expect(find.text('Pending verification'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'signed-deal form fits a small phone with large text (${locale.languageCode})',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await pumpApp(tester,
          savedSession: true, salesSubmit: true, locale: locale);
      container.read(appRouterProvider).goNamed('newSalesActivity');
      await tester.pumpAndSettle();
      final deal = find.text('sales.kinds.closed_deal'.tr());
      await tester.ensureVisible(deal);
      await tester.pumpAndSettle();
      await tester.tap(deal);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('value')), findsOneWidget);
      expect(find.byKey(const ValueKey('currency')), findsOneWidget);
      expect(find.byKey(const ValueKey('purpose')), findsNothing);
      final scroll = find.byType(SingleChildScrollView).first;
      for (var step = 0; step < 8; step++) {
        await tester.drag(scroll, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets(
      'review-only manager can verify team sales with clear final-performance confirmation',
      (tester) async {
    final writes = <RequestOptions>[];
    final container = await pumpApp(tester,
        savedSession: true,
        salesReview: true,
        salesActivities: [salesJson(owner: 'team-employee', canReview: true)],
        onRequest: (r) {
      if (r.method == 'PATCH' && r.path.endsWith('/review')) writes.add(r);
    });
    container.read(appRouterProvider).goNamed('sales');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Register activity'), findsNothing);
    expect(
        find.widgetWithText(AppButton, 'Team sales reviews'), findsOneWidget);
    container.read(appRouterProvider).goNamed('salesActivityDetails',
        pathParameters: {'id': 'activity-a'},
        queryParameters: {'team': 'true'});
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(
        find.byType(TextFormField), 'Confirmed completed work');
    final verify = find.widgetWithText(AppButton, 'Verify activity');
    await tester.ensureVisible(verify);
    await tester.tap(verify);
    await tester.pumpAndSettle();
    expect(
        find.text(
            'Confirm this completed activity? It will count toward monthly performance.'),
        findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(writes.single.data, {
      'expectedRevision': 1,
      'status': 'verified',
      'reason': 'Confirmed completed work'
    });
    expect(find.text('Verified'), findsWidgets);
    expect(find.widgetWithText(AppButton, 'Verify activity'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'sales history stays readable when disabled; self review hidden and logout clears account state',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        salesReview: true,
        salesActivities: [salesJson(canReview: true)]);
    container
        .read(appRouterProvider)
        .goNamed('salesActivityDetails', pathParameters: {'id': 'activity-a'});
    await tester.pumpAndSettle();
    expect(find.text('Buyer'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Verify activity'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Correct activity'), findsNothing);
    container.read(authRepositoryProvider).logout();
    await tester.pumpAndSettle();
    expect(find.text('Buyer'), findsNothing);
    expect(container.read(salesMutationProvider).pending, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'sales English and Arabic screens fit dark mode, landscape and large text',
      (tester) async {
    for (final language in ['en', 'ar']) {
      final container = await pumpApp(tester,
          savedSession: true,
          salesSubmit: true,
          salesReview: true,
          locale: Locale(language),
          salesActivities: [salesJson()]);
      container.read(appRouterProvider).goNamed('sales');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (language == 'ar') {
        expect(Directionality.of(tester.element(find.text('سجل الأنشطة'))),
            TextDirection.rtl);
      }
      tester.view.physicalSize = const Size(812, 375);
      tester.platformDispatcher.textScaleFactorTestValue = 2.5;
      for (final route in ['sales', 'teamSales', 'newSalesActivity']) {
        container.read(appRouterProvider).goNamed(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
      'sales month selector and foreground refresh use current API data',
      (tester) async {
    var accessReads = 0, listReads = 0;
    final container = await pumpApp(tester,
        savedSession: true,
        salesSubmit: true,
        salesActivities: [salesJson()], onRequest: (request) {
      if (request.path == '/sales/access') accessReads++;
      if (request.path == '/sales/activities/me') listReads++;
    });
    container.read(appRouterProvider).goNamed('sales');
    await tester.pumpAndSettle();
    final monthButton = find.text('October 2026');
    await tester.ensureVisible(monthButton);
    await tester.tap(monthButton);
    await tester.pumpAndSettle();
    final month = find
        .byWidgetPredicate((w) => w is AppDropdown<int> && w.label == 'Month');
    tester.widget<AppDropdown<int>>(month).onChanged(9);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(container.read(salesListProvider(false)).month, '2026-09');
    final previousAccess = accessReads, previousLists = listReads;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(accessReads, greaterThan(previousAccess));
    expect(listReads, greaterThan(previousLists));
    expect(container.read(salesListProvider(false)).month, '2026-09');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'returned sales correction retains review context and sends a full revision-aware replacement',
      (tester) async {
    final writes = <RequestOptions>[];
    final container = await pumpApp(tester,
        savedSession: true,
        salesSubmit: true,
        salesActivities: [
          {
            ...salesJson(status: 'returned', revision: 3),
            'activityDate': profile['today'],
            'review': {
              'status': 'returned',
              'reason': 'Clarify the outcome',
              'by': 'Manager',
              'byId': 'manager',
              'at': '2026-10-07T09:00:00Z'
            }
          }
        ], onRequest: (request) {
      if (request.method == 'PATCH' &&
          request.path == '/sales/activities/activity-a') {
        writes.add(request);
      }
    });
    container
        .read(appRouterProvider)
        .goNamed('editSalesActivity', pathParameters: {'id': 'activity-a'});
    await tester.pumpAndSettle();
    final outcome = find.byKey(const ValueKey('outcome'));
    await tester.ensureVisible(outcome);
    await tester.enterText(outcome, 'Client confirmed requirements');
    final save = find.widgetWithText(AppButton, 'Save and resubmit');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(writes.single.data['expectedRevision'], 3);
    expect(writes.single.data['activity']['outcome'],
        'Client confirmed requirements');
    expect(find.text('Pending verification'), findsOneWidget);
    expect(find.text('Previous review'), findsOneWidget);
    expect(find.text('Clarify the outcome'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'notifications badge, unread filter and own request link use fresh data',
      (tester) async {
    final calls = <RequestOptions>[];
    final request = requestJson();
    final container = await pumpApp(tester,
        savedSession: true,
        requests: [request],
        notifications: [
          {...notificationJson(), 'requestId': request['id']}
        ],
        onRequest: calls.add);
    expect(find.bySemanticsLabel('1 unread notifications'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Request approved'), findsOneWidget);
    await tester.tap(find.text('Unread (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as read'));
    await tester.pumpAndSettle();
    expect(find.text('You are all caught up.'), findsOneWidget);
    expect(container.read(notificationsProvider).inbox!.unreadCount, 0);
    expect(calls.where((r) => r.method == 'PATCH').single.data, isNull);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    final before = calls.where((r) => r.path == '/requests/me').length;
    await tester.ensureVisible(find.text('Request approved'));
    await tester.tap(find.text('Request approved'));
    await tester.pumpAndSettle();
    expect(calls.where((r) => r.path == '/requests/me').length,
        greaterThan(before));
    expect(find.byType(RequestDetailsScreen), findsOneWidget);
    expect(find.text('Request details'), findsWidgets);
    expect(find.widgetWithText(AppButton, 'Refresh'), findsNothing);
    final beforePull = calls.where((r) => r.path == '/requests/me').length;
    final detailsScroll = find.descendant(
        of: find.byType(RequestDetailsScreen),
        matching: find.byType(SingleChildScrollView));
    await tester.drag(detailsScroll, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(calls.where((r) => r.path == '/requests/me').length,
        greaterThan(beforePull));
    expect(tester.takeException(), isNull);
  });

  testWidgets('removed alerts refresh the inbox without opening a stale link',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        notifications: [notificationJson()],
        removeNotificationOnRead: true);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request approved'));
    await tester.pumpAndSettle();
    expect(
        find.text(
            'This notification is no longer available. The inbox has been refreshed.'),
        findsOneWidget);
    expect(container.read(notificationsProvider).inbox!.items, isEmpty);
    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets(
      'notification refresh runs in foreground and stops in background and on logout',
      (tester) async {
    var loads = 0;
    final container =
        await pumpApp(tester, savedSession: true, onRequest: (request) {
      if (request.path == '/notifications') loads++;
    });
    final first = loads;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(loads, greaterThan(first));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final paused = loads;
    await tester.pump(const Duration(seconds: 65));
    expect(loads, paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(loads, greaterThan(paused));
    container.read(authRepositoryProvider).logout();
    await tester.pumpAndSettle();
    final signedOut = loads;
    await tester.pump(const Duration(seconds: 31));
    expect(loads, signedOut);
    expect(container.read(notificationsProvider).inbox, isNull);
    expect(find.byTooltip('Notifications'), findsNothing);
  });

  for (final status in ['approved', 'rejected']) {
    testWidgets('manager alert $status opens a server-authorized bottom sheet',
        (tester) async {
      final request = {
        ...requestJson(),
        'employeeId': 'other-employee',
        'employeeName': 'Department Colleague',
        'managerStage': 'pending',
        'managerEmployeeId': 'employee-a'
      };
      var managedReads = 0;
      await pumpApp(tester, savedSession: true, onRequest: (r) {
        if (r.path == '/requests/managed') managedReads++;
      }, managedRequests: [
        request
      ], notifications: [
        {
          ...notificationJson(type: 'manager-review-required'),
          'requestId': request['id']
        }
      ]);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request approved'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Department Colleague'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'Refresh'), findsNothing);
      final beforePull = managedReads;
      await tester.drag(
          find.descendant(
              of: find.byType(RequestDetailsScreen),
              matching: find.byType(SingleChildScrollView)),
          const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(managedReads, greaterThan(beforePull));
      expect(find.text('Withdraw request'), findsNothing);
      final approval = find.text(status == 'approved'
          ? 'Recommend approval to HR'
          : 'Recommend rejection to HR');
      await tester.ensureVisible(approval);
      await tester.tap(approval);
      await tester.pumpAndSettle();
      expect(
          find.text(
              'Use 5–500 trimmed characters for the recommendation reason.'),
          findsOneWidget);
      await tester.enterText(find.byType(AppTextArea), 'Coverage arranged');
      await tester.ensureVisible(approval);
      await tester.tap(approval);
      await tester.pumpAndSettle();
      expect(approval, findsNothing);
      expect(find.text('Recommend rejection to HR'), findsNothing);
      expect(find.text('Coverage arranged'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
      'Arabic dark manager form supports large text landscape and rejection',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        locale: const Locale('ar'),
        managedRequests: [
          {
            ...requestJson(),
            'employeeId': 'colleague',
            'managerStage': 'pending',
            'managerEmployeeId': 'employee-a'
          }
        ]);
    container
        .read(appRouterProvider)
        .goNamed('managedRequestDetails', pathParameters: {'id': 'request-a'});
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(844, 390);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextArea), 'لا تتوفر تغطية للقسم');
    await tester.pumpAndSettle();
    final reject = find.text('التوصية بالرفض للموارد البشرية');
    await tester.ensureVisible(reject);
    await tester.pumpAndSettle();
    await tester.tap(reject);
    await tester.pumpAndSettle();
    expect(reject, findsNothing);
    expect(find.text('لا تتوفر تغطية للقسم'), findsOneWidget);
    expect(
        container.read(managedRequestsProvider).items.single.status, 'pending');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'stale manager alerts cannot open an unauthorized department queue',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        notifications: [notificationJson(type: 'manager-review-required')]);
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request approved'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byType(DepartmentReviewsScreen), findsNothing);
    expect(container.read(managedRequestsProvider).items, isEmpty);
    expect(container.read(notificationsProvider).inbox!.unreadCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('request sheet supports dark RTL and large landscape text',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        locale: const Locale('ar'),
        notifications: [
          {
            ...notificationJson(type: 'manager-review-required'),
            'requestId': 'request-a'
          }
        ],
        managedRequests: [
          {
            ...requestJson(),
            'employeeId': 'colleague',
            'managerStage': 'pending',
            'managerEmployeeId': 'employee-a'
          }
        ]);
    container.read(appRouterProvider).goNamed('notifications');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request approved'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('توصيتك للموارد البشرية'), findsOneWidget);
    tester.view.physicalSize = const Size(812, 375);
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Arabic dark notifications fit a small phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester,
        savedSession: true,
        locale: const Locale('ar'),
        notifications: [
          {
            ...notificationJson(),
            'title': 'تمت الموافقة على الطلب',
            'message': 'تمت الموافقة على إجازتك.'
          }
        ]);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('الإشعارات'));
    await tester.pumpAndSettle();
    expect(find.text('تمت الموافقة على الطلب'), findsOneWidget);
    expect(
        Directionality.of(tester.element(find.text('تمت الموافقة على الطلب'))),
        TextDirection.rtl);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(812, 375);
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('app stays dark with a light system and saved light preference',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container =
        await pumpApp(tester, savedSession: true, savedDarkMode: false);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark);
    expect(Theme.of(tester.element(find.byType(HomeHeader))).brightness,
        Brightness.dark);
    container.read(appRouterProvider).goNamed('account');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to dark mode'), findsNothing);
    expect(find.byTooltip('Switch to light mode'), findsNothing);
  });

  testWidgets('Sales shows one record action, overview tiles and filter chips',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true,
        salesSubmit: true,
        salesReview: true,
        salesActivities: [salesJson()]);
    container.read(appRouterProvider).goNamed('sales');
    await tester.pumpAndSettle();
    expect(find.text('Record completed work'), findsOneWidget);
    // The old explanatory paragraph and filter dropdowns are gone.
    expect(find.text('Filter activities'), findsNothing);
    expect(find.text('All activity types'), findsNothing);
    final returned = find.text('Returned');
    await tester.ensureVisible(returned);
    await tester.tap(returned);
    await tester.pumpAndSettle();
    expect(container.read(salesListProvider(false)).status, 'returned');
    expect(find.text('Returned for correction'), findsWidgets);
    final all = find.text('All').first;
    await tester.ensureVisible(all);
    await tester.tap(all);
    await tester.pumpAndSettle();
    expect(container.read(salesListProvider(false)).status, isNull);
    final meetings = find.text('Client meeting');
    await tester.ensureVisible(meetings);
    await tester.tap(meetings);
    await tester.pumpAndSettle();
    expect(container.read(salesListProvider(false)).kind, 'meeting');
    container.read(appRouterProvider).goNamed('teamSales');
    await tester.pumpAndSettle();
    container
        .read(salesListProvider(true).notifier)
        .filter(employeeId: 'employee-a');
    await tester.pumpAndSettle();
    final previous = find.byTooltip('Previous month');
    await tester.ensureVisible(previous);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(container.read(salesListProvider(true)).employeeId, 'employee-a');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Sales separates verified results and review work and labels target progress',
      (tester) async {
    final performance = {
      ...performanceJson(),
      'target': {
        'employeeId': 'employee-a',
        'month': '2026-10',
        'meetings': 6,
        'deals': 2,
        'transactionValue': 24000,
        'currency': 'USD',
        'revision': 1,
        'reason': 'Monthly goals',
        'updatedBy': 'HR',
        'updatedAt': '2026-10-01T08:00:00Z',
      },
      'achievement': {
        'meetings': 50.0,
        'deals': 50.0,
        'transactionValue': 50.0
      },
    };
    final container = await pumpApp(tester,
        savedSession: true,
        salesSubmit: true,
        salesActivities: [salesJson()],
        salesPerformance: performance);
    container.read(appRouterProvider).goNamed('sales');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Performance breakdown & targets'));
    await tester.tap(find.text('Performance breakdown & targets'));
    await tester.pumpAndSettle();
    final verifiedCard = find
        .ancestor(
            of: find.text('Verified results'), matching: find.byType(AppCard))
        .first;
    expect(
        find.descendant(
            of: verifiedCard, matching: find.text('Client meetings')),
        findsOneWidget);
    expect(
        find.descendant(
            of: verifiedCard, matching: find.text('Property viewings')),
        findsOneWidget);
    expect(find.descendant(of: verifiedCard, matching: find.text('Sales')),
        findsOneWidget);
    expect(find.descendant(of: verifiedCard, matching: find.text('Leases')),
        findsOneWidget);
    expect(
        find.descendant(
            of: verifiedCard, matching: find.text('Pending verification')),
        findsNothing);
    final reviewCard = find
        .ancestor(
            of: find.text('Not counted yet'), matching: find.byType(AppCard))
        .first;
    expect(
        find.descendant(
            of: reviewCard, matching: find.text('Pending verification')),
        findsOneWidget);
    expect(
        find.descendant(
            of: reviewCard, matching: find.text('Returned for correction')),
        findsOneWidget);
    expect(find.text('Verified: 3 / Target: 6'), findsOneWidget);
    expect(find.text('Verified: USD 12,000.00 / Target: USD 24,000.00'),
        findsOneWidget);
    expect(find.text('Counts USD contracts only.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'Sales cards support ${locale.languageCode} dark mode and large text',
        (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await pumpApp(tester,
          savedSession: true,
          locale: locale,
          salesSubmit: true,
          salesReview: true,
          salesActivities: [
            salesJson(),
            salesJson(id: 'verified-a', status: 'verified')
          ]);
      container.read(appRouterProvider).goNamed('sales');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('sales.results_details'.tr()));
      await tester.tap(find.text('sales.results_details'.tr()));
      await tester.pumpAndSettle();
      expect(find.text('sales.target_not_set'.tr()), findsOneWidget);
      expect(find.text('sales.unavailable'.tr()), findsNothing);
      final scroll = find
          .descendant(
              of: find.byType(RefreshIndicator),
              matching: find.byType(Scrollable))
          .first;
      for (var step = 0; step < 14; step++) {
        await tester.drag(scroll, const Offset(0, -450));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      expect(find.text('sales.statuses.verified'.tr()), findsWidgets);
    });
  }

  // Google Play listing captures. A no-op unless run with
  // --dart-define=STORE_SCREENSHOTS=true (see tool/store_screenshots.ps1).
  group('store listing screenshots', () {
    const enabled = bool.fromEnvironment('STORE_SCREENSHOTS');
    const arabic = bool.fromEnvironment('STORE_ARABIC');
    const fontDirectory = String.fromEnvironment('STORE_FONT_DIR');
    final now = DateTime.now();
    String day(int offset) =>
        now.subtract(Duration(days: offset)).toIso8601String().substring(0, 10);
    final today = day(0);
    const shift = {
      'id': 'schedule-a',
      'name': 'Morning shift',
      'start': '09:00',
      'end': '17:00',
      'days': [0, 1, 2, 3, 4],
      'graceMinutes': 15
    };
    const name = arabic ? 'عمر حداد' : 'Omar Haddad';
    final me = {
      'user': {
        'id': 'user-a',
        'name': arabic ? 'عمر حداد' : 'Omar Haddad',
        'email': 'omar.haddad@example.test',
        'role': 'employee',
        'employeeId': 'employee-a'
      },
      'employee': {
        'id': 'employee-a',
        'employeeNumber': 'WSC-0142',
        'nationalId': '29001011234567',
        'name': arabic ? 'عمر حداد' : 'Omar Haddad',
        'email': 'omar.haddad@example.test',
        'department': arabic ? 'المبيعات' : 'Sales',
        'jobTitle': arabic ? 'مستشار مبيعات أول' : 'Senior Sales Consultant',
        'startDate': '2024-03-01',
        'scheduleId': 'schedule-a',
        'active': true,
        'monthlySalary': null
      },
      'company': {'name': 'WSC', 'timezone': 'Africa/Cairo'},
      'today': today,
    };
    final checkIn = now.subtract(const Duration(hours: 3, minutes: 12));
    Map<String, dynamic> record(String date, String inAt, String? outAt,
            {String status = 'On time', String id = 'record'}) =>
        {
          'id': '$id-$date',
          'workDate': date,
          'checkIn': inAt,
          'checkOut': outAt,
          'timezone': 'Africa/Cairo',
          'schedule': shift,
          'status': status
        };
    String at(String date, String time) =>
        DateTime.parse('${date}T$time:00+02:00').toUtc().toIso8601String();
    final requests = [
      {
        ...requestJson(id: 'r1'),
        'type': 'leave',
        'from': day(-14),
        'to': day(-10),
        'reason': arabic ? 'إجازة سنوية مع العائلة' : 'Family vacation',
        'employeeName': name,
        'submittedAt': at(day(1), '10:15'),
      },
      {
        ...requestJson(id: 'r2', status: 'approved'),
        'type': 'mission',
        'from': day(3),
        'to': day(3),
        'reason': arabic ? 'زيارة عميل في المشروع' : 'Client site visit',
        'employeeName': name,
        'submittedAt': at(day(4), '09:40'),
        'decidedAt': at(day(4), '12:00'),
        'decidedBy': 'HR',
      },
      {
        ...requestJson(id: 'r3', status: 'approved'),
        'type': 'sick',
        'from': day(12),
        'to': day(12),
        'reason': arabic ? 'موعد طبي' : 'Medical appointment',
        'employeeName': name,
        'submittedAt': at(day(12), '08:05'),
        'decidedAt': at(day(12), '11:30'),
        'decidedBy': 'HR',
      },
      {
        ...requestJson(id: 'r4', status: 'rejected'),
        'type': 'excuse',
        'from': day(20),
        'to': day(20),
        'reason': arabic ? 'مغادرة مبكرة' : 'Leaving early',
        'employeeName': name,
        'submittedAt': at(day(20), '13:10'),
        'decidedAt': at(day(20), '14:00'),
        'decidedBy': 'HR',
        'decisionReason': arabic ? 'ضغط عمل' : 'Busy day',
      },
    ];
    Map<String, dynamic> activity(String id, String kind, String status,
            int ago, String client, String reference) =>
        {
          ...salesJson(id: id, status: status),
          'kind': kind,
          'activityDate': day(ago),
          'clientName': client,
          'projectName': arabic ? 'ريفر بارك' : 'River Park',
          'propertyReference': reference,
          'purpose': arabic ? 'عرض الوحدات المتاحة' : 'Present available units',
          'outcome': arabic ? 'العميل مهتم' : 'Client interested',
          'employeeName': name,
          'employeeNumber': 'WSC-0142',
          'submittedAt': at(day(ago), '15:00'),
          'updatedAt': at(day(ago), '15:00'),
        };
    final activities = [
      activity('s1', 'meeting', 'pending', 0,
          arabic ? 'سارة منصور' : 'Sara Mansour', 'Tower B / 1204'),
      activity('s2', 'viewing', 'verified', 1,
          arabic ? 'كريم عادل' : 'Karim Adel', 'Building A / Unit 12'),
      activity('s3', 'meeting', 'verified', 3,
          arabic ? 'ليلى فاروق' : 'Laila Farouk', 'Villa 7'),
    ];
    final performance = {
      ...performanceJson(),
      'employeeName': name,
      'employeeNumber': 'WSC-0142',
      'month': today.substring(0, 7),
      'meetings': 14,
      'viewings': 9,
      'meetingTotal': 23,
      'deals': 4,
      'sales': 3,
      'leases': 1,
      'pending': 2,
      'returned': 0,
      'transactionValues': {'EGP': 18450000},
      'target': {
        'employeeId': 'employee-a',
        'month': today.substring(0, 7),
        'meetings': 30,
        'deals': 5,
        'transactionValue': 25000000,
        'currency': 'EGP',
        'revision': 1,
        'reason': 'Monthly target',
        'updatedAt': at(day(7), '09:00'),
        'updatedBy': 'Sales Manager'
      },
      'achievement': {
        'meetings': 76.7,
        'deals': 80.0,
        'transactionValue': 73.8
      },
    };
    final notifications = [
      {
        ...notificationJson(id: 'n1'),
        'requestId': null,
        'title': arabic ? 'تمت الموافقة على الطلب' : 'Request approved',
        'message': arabic
            ? 'تمت الموافقة على مأمورية زيارة العميل'
            : 'Your client site visit mission was approved by HR',
        'createdAt': at(day(0), '09:30'),
      },
      {
        ...notificationJson(id: 'n2', readAt: at(day(1), '18:00')),
        'type': 'sales-reviewed',
        'title': arabic ? 'تم اعتماد نشاط المبيعات' : 'Sales activity verified',
        'message': arabic
            ? 'تم اعتماد معاينة كريم عادل'
            : 'Viewing with Karim Adel was verified by your manager',
        'createdAt': at(day(1), '17:45'),
      },
      {
        ...notificationJson(id: 'n3', readAt: at(day(3), '10:00')),
        'title': arabic ? 'تمت الموافقة على الطلب' : 'Request approved',
        'message': arabic
            ? 'تمت الموافقة على الإجازة المرضية'
            : 'Sick leave on ${day(12)} was approved',
        'createdAt': at(day(12), '11:30'),
      },
    ];
    final history = [
      {
        ...record(today, checkIn.toUtc().toIso8601String(), null),
        'location': {
          'status': 'inside',
          'lastCapturedAt':
              now.subtract(const Duration(minutes: 2)).toUtc().toIso8601String()
        }
      },
      for (final (ago, start, end, late) in [
        (1, '08:52', '17:06', false),
        (2, '09:21', '17:30', true),
        (5, '08:47', '17:02', false),
        (6, '08:58', '17:15', false),
        (7, '08:55', '16:58', false),
        (8, '09:03', '17:11', false),
      ])
        record(day(ago), at(day(ago), start), at(day(ago), end),
            status: late ? 'Late' : 'On time'),
    ];
    final policy = {
      ...policyJson,
      'branchName': arabic ? 'المقر الرئيسي' : 'Head office',
      'tracking': {
        'radiusMeters': 150,
        'graceSeconds': 600,
        'updateIntervalSeconds': 300,
        'staleAfterSeconds': 900,
        'maxCaptureAgeSeconds': 120,
        'maxAccuracyMeters': 50,
        'confirmationSeconds': 60
      }
    };
    Object? respond(RequestOptions request) {
      if (request.path == '/auth/me') return me;
      if (request.path == '/schedules') return [shift];
      if (request.path == '/attendance/me') {
        return {'workDate': today, 'schedule': shift, 'records': history};
      }
      if (request.path.startsWith('/sales/performance')) return [performance];
      if (request.path == '/attendance/policy') return policy;
      return null;
    }

    Future<void> loadFonts(WidgetTester tester) => tester.runAsync(() async {
          GoogleFonts.config.allowRuntimeFetching = false;
          Future<ByteData> bytes(String path) => File(path)
              .readAsBytes()
              .then((data) => ByteData.sublistView(data));
          const latin = {
            'Quicksand': [300, 400, 500, 600, 700],
            'Manrope': [200, 300, 400, 500, 600, 700, 800],
          };
          for (final MapEntry(key: family, value: weights) in latin.entries) {
            for (final weight in weights) {
              final name = '${family}_${weight == 400 ? 'regular' : weight}';
              // Arabic text has no glyphs in Quicksand/Manrope; on devices the
              // system Arabic font fills in, here Segoe UI does.
              final loader = FontLoader(name)
                ..addFont(bytes(arabic
                    ? 'C:/Windows/Fonts/${weight >= 600 ? 'segoeuib' : 'segoeui'}.ttf'
                    : '$fontDirectory/${family.toLowerCase()}_$weight.ttf'));
              await loader.load();
            }
          }
          // Text without a family uses the platform default (Roboto on
          // Android); the test engine's default family is FlutterTest.
          for (final family in ['Roboto', 'FlutterTest', 'Ahem']) {
            final roboto = FontLoader(family);
            for (final weight in ['Regular', 'Medium', 'Bold']) {
              roboto.addFont(bytes(arabic
                  ? 'C:/Windows/Fonts/${weight == 'Bold' ? 'segoeuib' : 'segoeui'}.ttf'
                  : 'tmp/design_fonts/Roboto/Roboto-$weight.ttf'));
            }
            await roboto.load();
          }
          await (FontLoader('MaterialIcons')
                ..addFont(bytes('tmp/design_fonts/MaterialIcons-Regular.otf')))
              .load();
        });

    Future<void> capture(WidgetTester tester, String name) async {
      await tester.runAsync(() => precacheImage(
          const AssetImage(AppAssets.logo), tester.element(find.byType(App))));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('design-preview')));
      await tester.runAsync(() async {
        final shot = await boundary.toImage(pixelRatio: 3);
        final png = await shot.toByteData(format: ui.ImageByteFormat.png);
        final folder = Directory('output/play-store/raw')
          ..createSync(recursive: true);
        await File('${folder.path}/$name${arabic ? '-ar' : ''}.png')
            .writeAsBytes(png!.buffer.asUint8List());
        shot.dispose();
      });
    }

    void sized(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      // Room for the status bar and gesture handle drawn by the store frame.
      tester.view.padding = const FakeViewPadding(top: 40, bottom: 18);
      tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 18);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
    }

    testWidgets('employee screens', (tester) async {
      await loadFonts(tester);
      if (arabic) {
        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.dark;
        addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue);
      }
      final container = await pumpApp(tester,
          savedSession: true,
          locale: arabic ? const Locale('ar') : const Locale('en'),
          salesSubmit: true,
          salesActivities: activities,
          salesPerformance: performance,
          requests: requests,
          notifications: notifications,
          respond: respond);
      sized(tester);
      for (final route in arabic
          ? ['home', 'attendance', 'requests', 'sales']
          : [
              'home',
              'attendance',
              'requests',
              'newRequest',
              'sales',
              'notifications',
              'account',
            ]) {
        container.read(appRouterProvider).goNamed(route);
        await tester.pumpAndSettle();
        await capture(tester, route);
      }
    }, skip: !enabled);

    testWidgets('admin dashboard', (tester) async {
      await loadFonts(tester);
      if (arabic) {
        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.dark;
        addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue);
      }
      final staff = [
        for (final (id, en, ar, dept, status, late, start, end) in [
          ('a', 'Omar Haddad', 'عمر حداد', 'Sales', 'On time', false, '08:52', null),
          ('b', 'Sara Mansour', 'سارة منصور', 'Operations', 'Late', true, '09:24', null),
          ('c', 'Karim Adel', 'كريم عادل', 'Finance', 'On time', false, '08:47', null),
          ('d', 'Laila Farouk', 'ليلى فاروق', 'Sales', 'On time', false, '08:58', '17:05'),
          ('e', 'Youssef Nabil', 'يوسف نبيل', 'Operations', 'No record', false, null, null),
          ('f', 'Mona Samir', 'منى سمير', 'HR', 'On time', false, '08:55', null),
        ])
          (
            id: id,
            name: arabic ? ar : en,
            dept: dept,
            status: status,
            late: late,
            start: start,
            end: end
          )
      ];
      Object? admin(RequestOptions request) {
        if (request.path == '/auth/me') {
          return {
            ...me,
            'user': {
              ...me['user'] as Map<String, dynamic>,
              'name': arabic ? 'هبة رضا' : 'Heba Reda',
              'role': 'admin',
              'employeeId': null
            },
            'employee': null
          };
        }
        if (request.path == '/attendance' && request.method == 'GET') {
          return [
            for (final e in staff)
              {
                'id': e.start == null ? null : 'visit-${e.id}',
                'employeeId': 'employee-${e.id}',
                'name': e.name,
                'department': e.dept,
                'branchName': 'Head office',
                'workDate': today,
                'checkIn': e.start == null ? null : at(today, e.start!),
                'checkOut': e.end == null ? null : at(today, e.end!),
                'status': e.status,
                'late': e.late,
                'hours': null,
                'timezone': 'Africa/Cairo',
                'nationalId': '',
                'location': e.start == null ? null : {'status': 'inside'},
              }
          ];
        }
        if (request.path == '/employees') {
          return [
            for (final e in staff)
              {
                'id': 'employee-${e.id}',
                'name': e.name,
                'department': e.dept,
                'role': 'employee',
                'startDate': '2024-01-01',
                'active': true,
                'salesEnabled': e.dept == 'Sales'
              }
          ];
        }
        if (request.path.startsWith('/sales/performance')) {
          return [performance];
        }
        return null;
      }

      final container = await pumpApp(tester,
          savedSession: true,
          admin: true,
          locale: arabic ? const Locale('ar') : const Locale('en'),
          respond: admin);
      sized(tester);
      container.read(appRouterProvider).goNamed('adminDashboard');
      await tester.pumpAndSettle();
      await capture(tester, 'adminDashboard');
    }, skip: !enabled);
  });

  testWidgets('redesigned workspace navigation and visual previews',
      (tester) async {
    const previews = bool.fromEnvironment('DESIGN_PREVIEWS');
    const previewArabic = bool.fromEnvironment('DESIGN_ARABIC');
    const previewCompleted = bool.fromEnvironment('DESIGN_HOME_COMPLETE');
    const previewActive = bool.fromEnvironment('DESIGN_HOME_ACTIVE');
    if (previews) {
      await tester.runAsync(() async {
        const fontDirectory = String.fromEnvironment('DESIGN_FONT_DIR');
        const arabicFont = String.fromEnvironment('DESIGN_ARABIC_FONT');
        final text = FontLoader('Roboto');
        if (previewArabic) {
          text.addFont(File(arabicFont)
              .readAsBytes()
              .then((bytes) => ByteData.sublistView(bytes)));
        } else {
          for (final weight in ['Regular', 'Medium', 'Bold']) {
            text.addFont(File('$fontDirectory/Roboto/Roboto-$weight.ttf')
                .readAsBytes()
                .then((bytes) => ByteData.sublistView(bytes)));
          }
        }
        await text.load();
        final icons = FontLoader('MaterialIcons')
          ..addFont(File('$fontDirectory/MaterialIcons-Regular.otf')
              .readAsBytes()
              .then((bytes) => ByteData.sublistView(bytes)));
        await icons.load();
      });
    }
    if (previewArabic) {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }
    final container = await pumpApp(tester,
        savedSession: true,
        attendanceRecords: previewActive
            ? [
                {
                  ...recordJson(),
                  'checkIn': DateTime.now()
                      .subtract(const Duration(hours: 3, minutes: 12))
                      .toUtc()
                      .toIso8601String()
                }
              ]
            : previews && !previewCompleted
                ? []
                : null,
        locale: previewArabic ? const Locale('ar') : const Locale('en'),
        salesSubmit: previews,
        salesReview: previews,
        salesActivities: previews
            ? [
                salesJson(),
                {
                  ...salesJson(id: 'viewing-a', status: 'verified'),
                  'kind': 'viewing',
                  'propertyReference': 'Building A / Unit 12'
                }
              ]
            : [],
        notifications: previews ? [notificationJson()] : []);
    for (final route in previewActive
        ? ['home']
        : [
            'home',
            'attendance',
            'requests',
            'account',
            'notifications',
            'newRequest',
            'sales',
            'teamSales',
            'newSalesActivity',
            'changePassword',
            'login'
          ]) {
      if (route == 'login') {
        container.read(authRepositoryProvider).logout();
      } else {
        container.read(appRouterProvider).goNamed(route);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (previews) {
        await tester.runAsync(() => precacheImage(
            const AssetImage(AppAssets.logo),
            tester.element(find.byType(App))));
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('design-preview')));
        await tester.runAsync(() async {
          final preview = await boundary.toImage(pixelRatio: 2);
          final bytes =
              await preview.toByteData(format: ui.ImageByteFormat.png);
          final folder = Directory('artifacts/redesign')
            ..createSync(recursive: true);
          await File(
                  '${folder.path}/$route${previewArabic ? '-ar-dark' : ''}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          if (previewActive && route == 'home') {
            final rect = tester.getRect(find.byType(HomeHeader));
            final full = image.decodePng(bytes.buffer.asUint8List())!;
            final hero = image.copyCrop(full,
                x: (rect.left * 2).round(),
                y: (rect.top * 2).round(),
                width: (rect.width * 2).round(),
                height: ((tester
                                .getRect(find.byKey(
                                    const ValueKey('home-attendance-card')))
                                .bottom -
                            rect.top +
                            8) *
                        2)
                    .round());
            await File('${folder.path}/home-reference.png')
                .writeAsBytes(image.encodePng(hero));
          }
          preview.dispose();
        });
      }
    }
  });

  testWidgets(
      'unauthenticated users see HR guidance and protected routes redirect to login',
      (tester) async {
    final container = await pumpApp(tester);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.textContaining('Accounts are provided by HR'), findsOneWidget);
    expect(find.text('Sign Up'), findsNothing);
    expect(find.text('Forgot Password'), findsNothing);
    container.read(appRouterProvider).goNamed('account');
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets(
      'login reaches profile; wrong current password retains form and session',
      (tester) async {
    final container = await pumpApp(tester);
    await tester.enterText(find.byType(TextFormField).first, 'test-company');
    await tester.enterText(
        find.byType(TextFormField).at(1), 'employee@example.test');
    await tester.enterText(find.byType(TextFormField).last, 'password');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Test'), findsWidgets);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('00123456789012'), findsOneWidget);
    await tester.ensureVisible(find.text('Change password'));
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'incorrect');
    await tester.enterText(fields.at(1), 'new-password');
    await tester.enterText(fields.at(2), 'new-password');
    await tester.ensureVisible(find.byType(AppButton).last);
    await tester.tap(find.byType(AppButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Current password is incorrect'), findsOneWidget);
    expect(find.text('incorrect'), findsOneWidget);
    expect(find.text('new-password'), findsNWidgets(2));
    expect(container.read(sessionProvider), isA<SessionAuthenticated>());
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets('biometric lock hides personal data and offers retry ($locale)',
        (tester) async {
      final biometrics = TestBiometrics()..allowed = false;
      final container = await pumpApp(tester,
          savedSession: true, biometrics: biometrics, locale: locale);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider), isA<SessionUnavailable>());
      expect(find.text('Test Employee'), findsNothing);
      expect(find.byType(HodorNavBar), findsNothing);
      expect(
          find.text(
              locale.languageCode == 'en' ? 'Session locked' : 'الجلسة مقفلة'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
      biometrics.allowed = true;
      await tester.tap(find.byType(AppButton).first);
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider), isA<SessionAuthenticated>());
    });
  }

  testWidgets('stored session stays recoverable when validation is offline',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true, offline: true);
    expect(container.read(sessionProvider), isA<SessionUnavailable>());
    expect(find.text('Unable to validate your session'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Test Employee'), findsNothing);
  });

  testWidgets('navigation stays mounted and stationary between workspace pages',
      (tester) async {
    await pumpApp(tester, savedSession: true);
    final dock = find.byType(HodorNavBar);
    final element = tester.element(dock);
    final position = tester.getTopLeft(dock);
    for (final label in [
      'Attendance',
      'Requests',
      'Account',
      'Sales',
      'Home'
    ]) {
      await tester.tap(find.byTooltip(label));
      await tester.pump();
      expect(find.byType(HodorNavBar), findsOneWidget);
      expect(tester.element(dock), same(element));
      expect(tester.getTopLeft(dock), position);
      await tester.pumpAndSettle();
      expect(tester.element(dock), same(element));
      expect(tester.getTopLeft(dock), position);
      expect(tester.getRect(find.byType(Scaffold).last).bottom,
          closeTo(tester.getRect(find.byType(Scaffold).first).bottom, 1),
          reason: 'The page canvas continues behind the floating dock');
      final scrollView = find.byType(SingleChildScrollView).first;
      expect(tester.getRect(scrollView).bottom,
          closeTo(tester.getRect(find.byType(Scaffold).first).bottom, 1),
          reason:
              'Content scrolls behind the dock without a rectangular cutoff');
      final scrollPadding = tester
          .widget<SingleChildScrollView>(scrollView)
          .padding!
          .resolve(TextDirection.ltr);
      expect(scrollPadding.bottom, greaterThan(tester.getSize(dock).height),
          reason: 'The last content can scroll clear of the dock');
      expect(tester.takeException(), isNull);
    }
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('navigation balances its spacing in ${locale.languageCode}',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 812);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.platformDispatcher.textScaleFactorTestValue = 2.5;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpApp(tester,
          savedSession: true, noEmployee: true, locale: locale);
      final dock = find.byType(HodorNavBar);
      final tabs = find.descendant(of: dock, matching: find.byType(Tooltip));
      final home = tester.getRect(find.descendant(
          of: dock, matching: find.byTooltip('home.home_title'.tr())));
      final sideTabs = [
        for (var i = 0; i < tabs.evaluate().length; i++)
          if (tester.widget<Tooltip>(tabs.at(i)).message !=
              'home.home_title'.tr())
            tester.getRect(tabs.at(i)),
      ]..sort((a, b) => a.center.dx.compareTo(b.center.dx));
      expect(sideTabs, hasLength(3));
      expect(home.center.dx, closeTo(tester.getCenter(dock).dx, 0.5));
      final start = sideTabs.lastWhere((tab) => tab.center.dx < home.center.dx);
      final end = sideTabs.firstWhere((tab) => tab.center.dx > home.center.dx);
      expect(home.left - start.right, greaterThan(0));
      expect(home.left - start.right, closeTo(end.left - home.right, 0.5));
      expect(home.top, lessThan(start.top));
      expect(sideTabs.last.bottom, lessThanOrEqualTo(812 - 34));
      for (var i = 0; i < tabs.evaluate().length; i++) {
        final tab = tabs.at(i);
        final label = tester.widget<Tooltip>(tab).message!;
        if (label == 'home.home_title'.tr()) continue;
        final text = find.descendant(of: tab, matching: find.text(label));
        final tabBounds = tester.getRect(tab);
        final textBounds = tester.getRect(text);
        expect(textBounds.left, greaterThan(tabBounds.left), reason: label);
        expect(textBounds.right, lessThan(tabBounds.right), reason: label);
        expect(find.ancestor(of: text, matching: find.byType(ClipRRect)),
            findsNothing,
            reason: label);
      }
      final sideIcons = find.descendant(
          of: dock,
          matching: find.byWidgetPredicate(
              (widget) => widget is HodorIcon && widget.name != 'home'));
      expect(sideIcons, findsNWidgets(sideTabs.length));
      final iconY = tester.getCenter(sideIcons.first).dy;
      for (var i = 1; i < sideTabs.length; i++) {
        expect(tester.getCenter(sideIcons.at(i)).dy, closeTo(iconY, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'Home attention replaces shortcuts and confirms loaded empty state',
      (tester) async {
    await pumpApp(tester, savedSession: true);
    expect(find.text('Needs your attention'), findsOneWidget);
    expect(
        find.text('You’re all caught up. No actions needed.'), findsOneWidget);
    expect(find.text('Your workspace'), findsNothing);
    expect(find.text('Manage your requests'), findsNothing);
    expect(find.byType(HodorNavBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home attention shows only reviews assigned to this employee',
      (tester) async {
    await pumpApp(tester, savedSession: true, managedRequests: [
      {
        ...requestJson(id: 'review-a'),
        'employeeId': 'other-employee',
        'employeeName': 'Review Employee',
        'managerEmployeeId': 'employee-a',
        'managerStage': 'pending'
      },
      {
        ...requestJson(id: 'review-b'),
        'employeeId': 'another-employee',
        'employeeName': 'Other Manager Employee',
        'managerEmployeeId': 'other-manager',
        'managerStage': 'pending'
      },
      {
        ...requestJson(id: 'review-c', status: 'approved'),
        'employeeId': 'third-employee',
        'managerEmployeeId': 'employee-a',
        'managerStage': 'approved'
      },
    ]);
    expect(find.text('Review department request'), findsOneWidget);
    expect(find.textContaining('Review Employee'), findsOneWidget);
    expect(find.textContaining('Other Manager Employee'), findsNothing);
    final target = find.text('Review department request');
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.byType(RequestDetailsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Home attention retries failed review loading without false all-clear',
      (tester) async {
    var unavailable = true;
    await pumpApp(tester,
        savedSession: true, managedUnavailable: () => unavailable);
    expect(find.text('Unable to check all actions. Please try again.'),
        findsOneWidget);
    expect(find.text('You’re all caught up. No actions needed.'), findsNothing);
    unavailable = false;
    final retry = find.text('Try again');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(
        find.text('You’re all caught up. No actions needed.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home attention links missing checkout to the owned correction',
      (tester) async {
    await pumpApp(tester,
        savedSession: true,
        attendanceRecords: [recordJson(date: '2026-10-04')]);
    final attention = find.text('Forgotten check-out').last;
    await tester.ensureVisible(attention);
    await tester.tap(attention);
    await tester.pumpAndSettle();
    final screen =
        tester.widget<NewRequestScreen>(find.byType(NewRequestScreen));
    expect(screen.attendanceId, recordJson()['id']);
    expect(screen.initialType, 'forgotten-check-out');
    expect(find.byType(NewRequestScreen), findsOneWidget);
    expect(find.text('Departure date'), findsNothing);
    expect(find.text('Departure time'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('same-day request forms omit date pickers', (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    final router = container.read(appRouterProvider);
    for (final type in ['sick', 'urgent', 'mission', 'excuse', 'leave']) {
      router.goNamed('newRequest', queryParameters: {'type': type});
      await tester.pumpAndSettle();
      final expected = type == 'leave' ? findsOneWidget : findsNothing;
      expect(find.text('From date'), expected);
      expect(find.text('To date'), expected);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'reference Home shows one attendance surface and avatar opens account',
      (tester) async {
    await pumpApp(tester,
        savedSession: true, attendanceRecords: [recordJson()]);
    expect(find.text('Assigned shift'), findsOneWidget);
    expect(find.textContaining('Checked in '), findsOneWidget);
    expect(find.text('TE'), findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(HomeHeader),
            matching: find.byKey(const ValueKey('home-attendance-card'))),
        findsOneWidget);
    await tester.tap(find.text('TE'));
    await tester.pumpAndSettle();
    expect(find.text('EMP-000001'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home location status follows attendance and precedes attention',
      (tester) async {
    final container = await pumpApp(tester,
        savedSession: true, attendanceRecords: [recordJson()]);
    final status = find.byType(AttendanceLocationStatus);
    expect(status, findsOneWidget);
    final attendanceRect =
        tester.getRect(find.byKey(const ValueKey('home-attendance-card')));
    final statusRect = tester
        .getRect(find.descendant(of: status, matching: find.byType(AppCard)));
    expect(statusRect.left, attendanceRect.left);
    expect(statusRect.right, attendanceRect.right);
    expect(tester.getTopLeft(find.byType(HomeHeader)).dy, lessThan(24));
    expect(
        tester.getTopLeft(status).dy,
        greaterThan(tester
            .getBottomLeft(find.byKey(const ValueKey('home-attendance-card')))
            .dy));
    expect(
        tester.getBottomLeft(status).dy,
        lessThanOrEqualTo(
            tester.getTopLeft(find.text('Needs your attention')).dy));
    await tester.ensureVisible(find.text('Location details'));
    await tester.tap(find.text('Location details'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    container.read(appRouterProvider).goNamed('attendance');
    await tester.pumpAndSettle();
    expect(find.byType(AttendanceLocationStatus), findsNothing);
    expect(find.text('Location details'), findsNothing);
    container.read(appRouterProvider).goNamed('home');
    await tester.pumpAndSettle();
    expect(find.text('Location details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home startup loads attendance once', (tester) async {
    final paths = <String>[];
    await pumpApp(tester,
        savedSession: true, onRequest: (request) => paths.add(request.path));
    expect(paths.where((path) => path == '/attendance/me'), hasLength(1));
    expect(find.text('Checked out'), findsOneWidget);
    expect(paths.where((path) => path == '/attendance/policy'), hasLength(1));
  });
  testWidgets('Home restores elapsed work ring in Arabic and dark mode',
      (tester) async {
    await pumpApp(tester,
        savedSession: true,
        locale: const Locale('ar'),
        attendanceRecords: [
          {
            ...recordJson(),
            'checkIn': DateTime.now()
                .subtract(const Duration(hours: 4))
                .toUtc()
                .toIso8601String(),
          }
        ]);
    expect(find.byType(AttendanceWorkProgress), findsOneWidget);
    expect(find.textContaining('04:00:'), findsOneWidget);
    final ring = tester.widget<CircularProgressIndicator>(find.descendant(
        of: find.byType(AttendanceWorkProgress),
        matching: find.byType(CircularProgressIndicator)));
    expect(ring.value, closeTo(0.5, 0.001));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
      'Home shows server overnight workday and saved record timezone, blocks closed day',
      (tester) async {
    await pumpApp(tester, savedSession: true, attendanceRecords: [
      {...recordJson(closed: true), 'timezone': 'Asia/Dubai'}
    ]);
    expect(find.text('Monday, 5 October'), findsOneWidget);
    expect(
        find.textContaining('Company calendar date: 2026-10-06'), findsNothing);
    expect(find.text('Checked out'), findsOneWidget);
    expect(find.text('02:00:00'), findsOneWidget);
    expect(find.text('08:00:00'), findsOneWidget);
    expect(find.text('Asia/Dubai'), findsOneWidget);
    expect(find.text('EMP-000001'), findsNothing);
    expect(
        find.descendant(
            of: find.byType(HomeHeader),
            matching: find.text('Monday, 5 October')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byType(HomeHeader), matching: find.text('22:00 – 06:00')),
        findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is HodorIcon && w.name == 'login'),
        findsNothing);
    expect(find.byIcon(Icons.logout_rounded), findsNothing);
  });
  testWidgets(
      'Home performs fresh check-in and exact-record check-out using shared controller',
      (tester) async {
    final capture = FakeCapture();
    final paths = <String>[];
    await pumpApp(tester,
        savedSession: true,
        attendanceRecords: [],
        capture: capture, onRequest: (request) {
      if (request.method == 'POST') paths.add(request.path);
    });
    expect(find.textContaining('Test'), findsWidgets);
    expect(find.text('Not checked in'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is HodorIcon && w.name == 'login'),
        findsNothing);
    expect(find.byType(AttendanceWorkProgress), findsNothing);
    await tester.ensureVisible(find.text('Check in'));
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('Check out'), findsOneWidget);
    expect(find.text('Working'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is HodorIcon && w.name == 'logout'),
        findsNothing);
    expect(find.byType(AttendanceWorkProgress), findsOneWidget);
    expect(find.textContaining(' worked'), findsOneWidget);
    await tester.ensureVisible(find.text('Check out'));
    await tester.tap(find.text('Check out'));
    await tester.pumpAndSettle();
    expect(
        paths, ['/attendance/check-in', '/attendance/owned-record/check-out']);
    expect(capture.calls, 2);
    expect(find.text('Checked out'), findsOneWidget);
    expect(find.byType(AttendanceWorkProgress), findsNothing);
    expect(
        find.byWidgetPredicate((w) => w is IconChip && w.icon == 'checkCircle'),
        findsWidgets);
  });
  for (final checkOut in [false, true]) {
    for (final reducedMotion in [false, true]) {
      testWidgets(
          'attendance rings repel on ${checkOut ? 'check-out' : 'check-in'} press, reduced motion $reducedMotion',
          (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: reducedMotion);
        addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        final capture = FakeCapture()..value = null;
        await pumpApp(tester,
            savedSession: true,
            capture: capture,
            locale: Locale(checkOut ? 'ar' : 'en'),
            attendanceRecords: checkOut ? [recordJson()] : []);
        final label =
            (checkOut ? 'attendance.check_out' : 'attendance.check_in').tr();
        final button = find
            .ancestor(of: find.text(label), matching: find.byType(InkWell))
            .first;
        expect(find.descendant(of: button, matching: find.byType(HodorIcon)),
            findsNothing);
        await tester.ensureVisible(button);
        final before = tester.getRect(button);
        double scale(String key) => tester
            .widget<Transform>(find.byKey(ValueKey(key)))
            .transform
            .entry(0, 0);
        expect(scale('attendance-outer-ring'), 1);
        final gesture = await tester.startGesture(tester.getCenter(button));
        await tester.pump(const Duration(milliseconds: 110));
        await tester.pump(const Duration(milliseconds: 70));
        expect(tester.getRect(button), before, reason: 'Only the rings move');
        if (reducedMotion) {
          expect(scale('attendance-outer-ring'), 1);
          expect(scale('attendance-inner-ring'), 1);
        } else {
          expect(scale('attendance-outer-ring'), greaterThan(1));
          expect(scale('attendance-inner-ring'), greaterThan(1));
          expect(scale('attendance-outer-ring'),
              greaterThan(scale('attendance-inner-ring')));
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(scale('attendance-outer-ring'), 1);
        expect(scale('attendance-inner-ring'), 1);
        expect(capture.calls, 1, reason: 'The action still fires exactly once');
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final checkOut in [false, true]) {
    testWidgets(
        'location off shows top toast for ${checkOut ? 'check-out' : 'check-in'}',
        (tester) async {
      final capture = FakeCapture()
        ..failure = const CaptureFailure('attendance.location_off',
            recovery: CaptureRecovery.locationSettings);
      final posts = <String>[];
      await pumpApp(tester,
          savedSession: true,
          locale: Locale(checkOut ? 'ar' : 'en'),
          attendanceRecords: checkOut ? [recordJson()] : [],
          capture: capture, onRequest: (request) {
        if (request.method == 'POST') posts.add(request.path);
      });
      final label =
          (checkOut ? 'attendance.check_out' : 'attendance.check_in').tr();
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final toast = find.byType(ToastCard);
      expect(toast, findsOneWidget);
      expect(
          find.descendant(
              of: toast, matching: find.text('attendance.location_off'.tr())),
          findsOneWidget);
      final contentTop = tester.getTopLeft(find.byType(Navigator).first).dy;
      expect(tester.getTopLeft(toast).dy - contentTop, lessThan(100));
      expect(find.text('attendance.open_settings'.tr()), findsOneWidget);
      expect(capture.calls, 1);
      expect(posts, isEmpty);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.byType(ToastCard), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
      'Home older open record blocks capture and routes forgotten checkout with owned id',
      (tester) async {
    await pumpApp(tester,
        savedSession: true,
        attendanceRecords: [recordJson(date: '2026-10-04')]);
    expect(
        find.textContaining(
            'An attendance record from 2026-10-04 is still open'),
        findsOneWidget);
    expect(find.text('Check in'), findsNothing);
    // On the capture button and on the attention row.
    expect(find.byWidgetPredicate((w) => w is HodorIcon && w.name == 'exitQ'),
        findsWidgets);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final request = find.text('Forgotten check-out').first;
    await tester.ensureVisible(request);
    await tester.tap(request);
    await tester.pumpAndSettle();
    expect(find.textContaining('2026-10-04'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets('pending forgotten checkout enables Home check-in in $locale',
        (tester) async {
      await pumpApp(tester,
          savedSession: true,
          locale: locale,
          attendanceRecords: [
            recordJson(date: '2026-10-04')
          ],
          requests: [
            {
              ...requestJson(),
              'type': 'forgotten-check-out',
              'attendanceId': 'owned-record',
              'managerStage': 'rejected'
            }
          ]);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(find.text('attendance.forgotten_pending_check_in'.tr()),
          findsOneWidget);
      expect(find.text('attendance.check_in'.tr()), findsOneWidget);
      expect(find.byType(AttendanceWorkProgress), findsNothing);
      expect(tester.takeException(), isNull);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('attendance.check_in'.tr()), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('returning to Home does not reload attendance', (tester) async {
    var loads = 0;
    final container = await pumpApp(tester,
        savedSession: true,
        attendanceRecords: [recordJson()], onRequest: (request) {
      if (request.path == '/attendance/me') loads++;
    });
    final initialLoads = loads;
    expect(initialLoads, greaterThan(0));
    container.read(appRouterProvider).goNamed('account');
    await tester.pumpAndSettle();
    container.read(appRouterProvider).goNamed('home');
    await tester.pumpAndSettle();
    expect(loads, initialLoads);
    expect(find.byType(AttendanceWorkProgress), findsOneWidget);
    expect(find.text('Working'), findsOneWidget);
  });
  testWidgets(
      'Home failure disables capture; refresh and foreground update returned record',
      (tester) async {
    var offline = true;
    final records = <Map<String, dynamic>>[];
    await pumpApp(tester,
        savedSession: true,
        attendanceRecords: records,
        attendanceUnavailable: () => offline);
    expect(find.text('The service is unavailable. Please try again.'),
        findsOneWidget);
    expect(find.text('Check in'), findsNothing);
    offline = false;
    expect(find.text('Refresh'), findsNothing);
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Check in'), findsOneWidget);
    records.add(recordJson());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Check out'), findsOneWidget);
  });
  testWidgets('Arabic dark Home summary supports large text landscape',
      (tester) async {
    await pumpApp(tester,
        savedSession: true,
        locale: const Locale('ar'),
        attendanceRecords: [recordJson()]);
    tester.view.physicalSize = const Size(844, 390);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('2026-10-05'), findsOneWidget);
    expect(find.textContaining('EMP-000001'), findsNothing);
    expect(find.textContaining('تاريخ الشركة'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'attendance overview keeps capture exclusively on Home in $locale',
        (tester) async {
      final container = await pumpApp(tester,
          savedSession: true, locale: locale, attendanceRecords: []);
      expect(find.bySemanticsLabel('attendance.check_in'.tr()), findsOneWidget);
      container.read(appRouterProvider).goNamed('attendance');
      await tester.pumpAndSettle();
      expect(find.text('attendance.check_in'.tr()), findsNothing);
      expect(find.text('attendance.check_out'.tr()), findsNothing);
      expect(find.text('attendance.completed_time'.tr()), findsOneWidget);
      expect(find.text('attendance.no_records'.tr()), findsOneWidget);
      final overview =
          tester.widget<AttendanceOverview>(find.byType(AttendanceOverview));
      expect(overview.totals.visits, 0);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      container.read(appRouterProvider).goNamed('home');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('attendance.check_in'.tr()), findsOneWidget);
    });
  }

  for (final pending in [false, true]) {
    testWidgets('attendance correction respects existing request: $pending',
        (tester) async {
      final container = await pumpApp(tester,
          savedSession: true,
          attendanceRecords: [recordJson(date: '2026-10-04')],
          requests: pending
              ? [
                  {
                    ...requestJson(),
                    'type': 'forgotten-check-out',
                    'attendanceId': 'owned-record',
                  }
                ]
              : []);
      container.read(appRouterProvider).goNamed('attendance');
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<AttendanceOverview>(find.byType(AttendanceOverview))
              .totals
              .completedTime,
          Duration.zero);
      final correction = find.text('Forgotten check-out');
      if (pending) {
        expect(correction, findsNothing);
        final notice = find.text('Correction awaiting review');
        await tester.ensureVisible(notice);
        expect(notice.hitTestable(), findsOneWidget);
      } else {
        await tester.ensureVisible(correction);
        await tester.tap(correction);
        await tester.pumpAndSettle();
        expect(
            tester
                .widget<NewRequestScreen>(find.byType(NewRequestScreen))
                .attendanceId,
            'owned-record');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('attendance overview totals follow the selected history filter',
      (tester) async {
    final container =
        await pumpApp(tester, savedSession: true, attendanceRecords: [
      recordJson(closed: true),
      {
        ...recordJson(date: '2026-10-04', closed: true),
        'id': 'late-record',
        'status': 'Late'
      },
    ]);
    container.read(appRouterProvider).goNamed('attendance');
    await tester.pumpAndSettle();
    AttendanceOverview overview() =>
        tester.widget<AttendanceOverview>(find.byType(AttendanceOverview));
    expect(overview().totals.visits, 2);
    expect(overview().totals.completedTime, const Duration(hours: 12));
    expect(overview().totals.lateArrivals, 1);
    expect(find.text('Current workday'), findsNothing);
    expect(find.text('Check in'), findsNothing);
    expect(find.text('Check out'), findsNothing);
    await tester.ensureVisible(find.text('Filter records'));
    await tester.tap(find.text('Filter records'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('All statuses'));
    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Late').last);
    await tester.pumpAndSettle();
    expect(overview().filtered, isTrue);
    expect(overview().totals.visits, 1);
    expect(overview().totals.completedTime, const Duration(hours: 6));
    expect(overview().totals.lateArrivals, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Arabic dark account without employee supports large text and logout',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await pumpApp(tester,
        savedSession: true, noEmployee: true, locale: const Locale('ar'));
    expect(find.textContaining('حسابك غير مرتبط'), findsOneWidget);
    await tester.tap(find.text('الحساب'));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.text('الحساب').first)),
        TextDirection.rtl);
    await tester.ensureVisible(find.text('تسجيل الخروج'));
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(container.read(sessionProvider), isA<SessionUnauthenticated>());
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets('evidence photo stays bounded with accessible close ($locale)',
        (tester) async {
      final container =
          await pumpApp(tester, savedSession: true, locale: locale, evidence: [
        AttendanceEvidence(
            event: 'check-in',
            latitude: 30.023073,
            longitude: 31.528126,
            accuracyMeters: 20.5,
            distanceMeters: 8.3,
            capturedAt: DateTime.utc(2026, 11, 8, 8, 12),
            submittedAt: DateTime.utc(2026, 11, 8, 8, 12),
            photo: image.encodePng(image.Image(width: 40, height: 100)))
      ]);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      container.read(appRouterProvider).goNamed('attendance');
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).last);
      final record = AttendanceRecord.fromJson(recordJson(closed: true));
      unawaited(showDialog<void>(
          context: context,
          builder: (_) => AttendanceEvidenceDialog(record: record)));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      final photo = tester.getSize(find.byType(InteractiveViewer));
      expect(
          photo.height,
          lessThan(tester.view.physicalSize.height /
              tester.view.devicePixelRatio /
              2));
      final close =
          find.byTooltip(locale.languageCode == 'en' ? 'Close' : 'إغلاق');
      expect(close, findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(find.byType(AttendanceEvidenceDialog), findsNothing);
    });
  }

  testWidgets('attendance evidence and status filtering remain accessible',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    container.read(appRouterProvider).goNamed('attendance');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Record details'));
    await tester.tap(find.text('Record details'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View evidence'));
    await tester.tap(find.text('View evidence'));
    await tester.pumpAndSettle();
    expect(find.text('No evidence available.'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Filter records'));
    await tester.tap(find.text('Filter records'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('All statuses'));
    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Late').last);
    await tester.pumpAndSettle();
    expect(find.text('No records match. Clear or adjust the filters.'),
        findsOneWidget);
    expect(find.text('View evidence'), findsNothing);
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('View evidence'), findsOneWidget);
  });

  testWidgets(
      'request history filters and separates manager from final HR decision',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true, requests: [
      {
        ...requestJson(),
        'managerStage': 'rejected',
        'managerReview': {
          'status': 'rejected',
          'reviewedBy': 'Department manager',
          'reviewedAt': '2026-10-06T10:01:00Z',
          'reason': 'No department coverage'
        }
      }
    ]);
    container.read(appRouterProvider).goNamed('requests');
    await tester.pumpAndSettle();
    expect(find.text('Pending'), findsOneWidget);
    await tester.ensureVisible(find.text('Request details').first);
    await tester.tap(find.text('Request details').first);
    await tester.pumpAndSettle();
    expect(find.text('Recommended rejection'), findsOneWidget);
    expect(find.text('No final reviewer recorded'), findsOneWidget);
    final reason = find.byType(AppTextArea);
    await tester.ensureVisible(reason);
    await tester.enterText(
        find.descendant(of: reason, matching: find.byType(TextField)),
        'No longer needed');
    await tester.ensureVisible(find.text('Withdraw request'));
    await tester.tap(find.text('Withdraw request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Withdraw request').last);
    await tester.pumpAndSettle();
    expect(find.text('Withdrawn'), findsOneWidget);
    expect(find.byType(AppTextArea), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Excuse form accepts an optional reason and submits using assigned shift',
      (tester) async {
    var notificationLoads = 0;
    final container =
        await pumpApp(tester, savedSession: true, onRequest: (request) {
      if (request.path == '/notifications') notificationLoads++;
    });
    container.read(appRouterProvider).goNamed('newRequest');
    await tester.pumpAndSettle();
    final typeSelector = find.byWidgetPredicate((widget) =>
        widget is AppDropdown<String> && widget.label == 'requests.type'.tr());
    await tester.tap(typeSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excuse').last);
    await tester.pumpAndSettle();
    expect(
        find.text('Reason (optional, up to 120 characters)'), findsOneWidget);
    expect(find.text('Choose a date'), findsNothing);
    await tester.ensureVisible(find.text('Submit request'));
    final beforeSubmit = notificationLoads;
    await tester.tap(find.text('Submit request'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        find.descendant(
            of: find.byType(ToastCard),
            matching: find.text('Request saved by the server.')),
        findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(NewRequestScreen), findsNothing);
    expect(
        container
            .read(appRouterProvider)
            .routeInformationProvider
            .value
            .uri
            .path,
        '/requests');
    expect(notificationLoads, greaterThan(beforeSubmit));
    expect(container.read(requestsProvider).items.single.type, 'excuse');
    expect(container.read(requestsProvider).items.single.reason, '');
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'excuse form has no salary-deduction text, offers quick minutes and fits a small phone (${locale.languageCode})',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container =
          await pumpApp(tester, savedSession: true, locale: locale);
      container
          .read(appRouterProvider)
          .goNamed('newRequest', queryParameters: {'type': 'excuse'});
      await tester.pumpAndSettle();
      expect(find.textContaining('Salary deduction'), findsNothing);
      expect(find.textContaining('خصم الراتب'), findsNothing);
      final quick =
          find.text('requests.minutes_short'.tr(namedArgs: {'minutes': '60'}));
      await tester.ensureVisible(quick);
      await tester.pumpAndSettle();
      await tester.tap(quick);
      await tester.pumpAndSettle();
      final minutes = find.byWidgetPredicate(
          (w) => w is AppTextField && w.label == 'requests.duration'.tr());
      expect(tester.widget<AppTextField>(minutes).controller!.text, '60');
      final scroll = find.byType(SingleChildScrollView).first;
      for (var step = 0; step < 8; step++) {
        await tester.drag(scroll, const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'every request type has its own wording, guidance and file prompt (${locale.languageCode})',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container =
          await pumpApp(tester, savedSession: true, locale: locale);
      const guided = {'sick', 'urgent', 'mission', 'unpaid', 'holiday'};
      const namedFile = {'sick', 'mission'};
      for (final type in [
        'leave',
        'sick',
        'unpaid',
        'urgent',
        'excuse',
        'mission',
        'holiday',
        'forgotten-check-out'
      ]) {
        final key = type.replaceAll('-', '_');
        container
            .read(appRouterProvider)
            .goNamed('newRequest', queryParameters: {'type': type});
        await tester.pumpAndSettle();
        String text(String field) => 'requests.profiles.$key.$field'.tr();
        expect(find.text(text('tagline')), findsOneWidget, reason: type);
        if (type != 'excuse') {
          expect(find.text(text('reason')), findsOneWidget, reason: type);
        }
        expect(find.text(text('notice')),
            guided.contains(type) ? findsOneWidget : findsNothing,
            reason: type);
        if (type != 'forgotten-check-out') {
          expect(find.text(text('file')),
              namedFile.contains(type) ? findsOneWidget : findsNothing,
              reason: type);
        }
        expect(tester.takeException(), isNull, reason: type);
      }
    });
  }

  testWidgets('date range shows how many days are being requested',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    container
        .read(appRouterProvider)
        .goNamed('newRequest', queryParameters: {'type': 'leave'});
    await tester.pumpAndSettle();
    expect(find.text('1 day'), findsNothing);
    for (final date in ['10/05/2026', '10/07/2026']) {
      final field = find.text('Choose a date').first;
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Switch to input'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, date);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }
    expect(find.text('3 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic dark request history and form render on a small phone',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final container =
        await pumpApp(tester, savedSession: true, locale: const Locale('ar'));
    container.read(appRouterProvider).goNamed('requests');
    await tester.pumpAndSettle();
    expect(
        find.text('لا توجد طلبات بعد. يمكنك إنشاء طلب جديد.'), findsOneWidget);
    await tester.tap(find.text('طلب جديد'));
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.text('نوع الطلب'))),
        TextDirection.rtl);
    expect(find.byType(RequestTypeCards), findsNothing);
    expect(find.text('requests.from'.tr()).hitTestable(), findsOneWidget);
    expect(find.text('requests.to'.tr()).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('upload card adds files, explains the limit and allows removal',
      (tester) async {
    final picker = _AttachmentPicker();
    final container =
        await pumpApp(tester, savedSession: true, attachmentPicker: picker);
    container.read(appRouterProvider).goNamed('newRequest');
    await tester.pumpAndSettle();
    for (var index = 1; index <= 3; index++) {
      final upload = find.text('Add attachment');
      await tester.ensureVisible(upload);
      await tester.tap(upload);
      await tester.pumpAndSettle();
      expect(find.text('document-$index.pdf'), findsOneWidget);
    }
    final limit = find.text('Choose at most 3 attachments.');
    await tester.ensureVisible(limit);
    await tester.tap(limit);
    await tester.pumpAndSettle();
    expect(picker.picks, 3);
    final remove = find.byTooltip('Remove attachment').first;
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(find.text('document-1.pdf'), findsNothing);
    expect(find.text('Add attachment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('request type card opens the matching form with same-day details',
      (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    container.read(appRouterProvider).goNamed('requests');
    await tester.pumpAndSettle();
    final sick = find.text('requests.types.sick'.tr());
    await tester.ensureVisible(sick);
    await tester.tap(sick);
    await tester.pumpAndSettle();
    expect(find.byType(RequestTypeCards), findsNothing);
    final selector = find.byWidgetPredicate((widget) =>
        widget is AppDropdown<String> && widget.label == 'requests.type'.tr());
    expect(tester.widget<AppDropdown<String>>(selector).value, 'sick');
    expect(find.text('requests.from'.tr()), findsNothing);
    expect(find.text('requests.to'.tr()), findsNothing);
    expect(find.text('requests.same_day'.tr()), findsOneWidget);
    await tester.tap(selector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('requests.types.excuse'.tr()).last);
    await tester.pumpAndSettle();
    expect(tester.widget<AppDropdown<String>>(selector).value, 'excuse');
    expect(tester.takeException(), isNull);
  });

  for (final arabic in [false, true]) {
    testWidgets(
        'request cards support large text and card navigation ${arabic ? 'Arabic dark' : 'English'}',
        (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await pumpApp(tester,
          savedSession: true,
          locale: Locale(arabic ? 'ar' : 'en'),
          requests: [
            {
              ...requestJson(),
              'type': 'sick',
              'reason':
                  'A long request reason that remains readable without pushing the status out of the card.'
            },
            requestJson(id: 'request-b', status: 'approved'),
            requestJson(id: 'request-c', status: 'rejected'),
            requestJson(id: 'request-d', status: 'withdrawn'),
          ]);
      container.read(appRouterProvider).goNamed('requests');
      await tester.pumpAndSettle();
      // Type cells share one column width.
      final typeCards = find.descendant(
          of: find.byType(RequestTypeCards),
          matching: find.byWidgetPredicate(
              (w) => w is HodorPressable && w.onTap != null));
      final cardWidth = tester.getSize(typeCards.first).width;
      for (final card in typeCards.evaluate()) {
        expect(tester.getSize(find.byWidget(card.widget)).width, cardWidth);
      }
      for (final status in ['pending', 'approved', 'rejected', 'withdrawn']) {
        await tester.ensureVisible(find.descendant(
            of: find.byType(HodorBadge),
            matching: find.text(requestStatusLabel(status))));
        expect(tester.takeException(), isNull);
      }
      final type = find.text('requests.types.sick'.tr()).last;
      await tester.ensureVisible(type);
      await tester.tap(type);
      await tester.pumpAndSettle();
      expect(find.byType(RequestDetailsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final route in ['home', 'requests', 'account', 'sales']) {
    testWidgets(
        '$route refresh keeps content; only pulling shows refresh animation',
        (tester) async {
      Completer<void>? gate;
      final container = await pumpApp(tester,
          savedSession: true,
          salesSubmit: true,
          salesActivities: [salesJson()],
          requests: [requestJson()], beforeRequest: (_) async {
        await gate?.future;
      });
      container.read(appRouterProvider).goNamed(route);
      await tester.pumpAndSettle();
      Object currentState() => switch (route) {
            'home' => container.read(attendanceProvider),
            'requests' => container.read(requestsProvider),
            'sales' => container.read(salesListProvider(false)),
            _ => container.read(sessionProvider),
          };
      final previous = currentState();
      int cards() =>
          find.byType(AppCard).evaluate().length +
          find.byType(GlassCard).evaluate().length;
      final cardCount = cards();
      expect(cardCount, greaterThan(0));
      gate = Completer<void>();
      for (final lifecycle in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(lifecycle);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(cards(), cardCount);
      expect(currentState(), same(previous));
      gate.complete();
      await tester.pumpAndSettle();
      expect(currentState(), same(previous));
      gate = Completer<void>();
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, 450));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      expect(cards(), cardCount);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(currentState(), same(previous));
      expect(tester.takeException(), isNull);
    });
  }
  for (final route in ['account', 'sales', 'attendance']) {
    testWidgets('$route uses pull-to-refresh without a refresh button',
        (tester) async {
      var loads = 0;
      final container = await pumpApp(tester,
          savedSession: true, salesSubmit: true, onRequest: (request) {
        if (route == 'account' && request.path == '/auth/me' ||
            route == 'sales' && request.path == '/sales/access' ||
            route == 'attendance' && request.path == '/attendance/me') {
          loads++;
        }
      });
      container.read(appRouterProvider).goNamed(route);
      await tester.pumpAndSettle();
      final before = loads;
      expect(before, greaterThan(0));
      expect(find.text('$route.refresh'.tr()), findsNothing);
      await tester.drag(
          find.byType(SingleChildScrollView).first, const Offset(0, 450));
      await tester.pumpAndSettle();
      expect(loads, greaterThan(before));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('empty notifications show a bell and refresh by pulling',
      (tester) async {
    var loads = 0;
    final container =
        await pumpApp(tester, savedSession: true, onRequest: (request) {
      if (request.path == '/notifications') loads++;
    });
    container.read(appRouterProvider).goNamed('notifications');
    await tester.pumpAndSettle();
    expect(find.text('You have no notifications yet.'), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none_rounded), findsWidgets);
    expect(find.text('Refresh'), findsNothing);
    final before = loads;
    await tester.drag(find.byType(ListView), const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(loads, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  testWidgets('new request omits the guidelines section', (tester) async {
    final container = await pumpApp(tester, savedSession: true);
    container.read(appRouterProvider).goNamed('newRequest');
    await tester.pumpAndSettle();
    expect(find.text('New request'), findsOneWidget);
    expect(find.text('requests.form_intro'.tr()), findsNothing);
    expect(find.text('requests.guidelines'.tr()), findsNothing);
    expect(find.text('requests.range_hint'.tr()), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('request form refreshes by pulling without clearing entered text',
      (tester) async {
    var loads = 0;
    final container =
        await pumpApp(tester, savedSession: true, onRequest: (request) {
      if (request.path == '/requests/me') loads++;
    });
    container.read(appRouterProvider).goNamed('newRequest');
    await tester.pumpAndSettle();
    final reason = find.byType(AppTextArea);
    await tester.ensureVisible(reason);
    await tester.enterText(
        find.descendant(of: reason, matching: find.byType(TextField)),
        'Personal appointment');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final before = loads;
    expect(find.text('requests.refresh'.tr()), findsNothing);
    expect(find.text('requests.reconcile'.tr()), findsNothing);
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(loads, greaterThan(before));
    expect(find.text('Personal appointment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Requests refreshes by dragging down, including an empty list',
      (tester) async {
    var loads = 0;
    final container =
        await pumpApp(tester, savedSession: true, onRequest: (request) {
      if (request.path == '/requests/me') loads++;
    });
    container.read(appRouterProvider).goNamed('requests');
    await tester.pumpAndSettle();
    final before = loads;
    expect(find.text('Refresh'), findsNothing);
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, 450));
    await tester.pumpAndSettle();
    expect(loads, greaterThan(before));
    expect(find.text('No requests yet. Create a request to get started.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('request screens support large text in phone landscape',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await pumpApp(tester, savedSession: true);
    tester.view.physicalSize = const Size(812, 375);
    container.read(appRouterProvider).goNamed('requests');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    container.read(appRouterProvider).goNamed('newRequest');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit request'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('private attachment preview disappears on sign-out',
      (tester) async {
    final png = image.encodePng(image.Image(width: 10, height: 10));
    final container = await pumpApp(tester, savedSession: true, requests: [
      {
        ...requestJson(),
        'attachments': [
          {
            'name': 'private-note.png',
            'mimeType': 'image/png',
            'content': base64Encode(png)
          }
        ]
      }
    ]);
    container
        .read(appRouterProvider)
        .goNamed('requestDetails', pathParameters: {'id': 'request-a'});
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Preview'));
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    final preview = find.byWidgetPredicate((widget) =>
        widget is Image && widget.semanticLabel == 'private-note.png');
    expect(preview, findsOneWidget);
    container.read(authRepositoryProvider).logout();
    await tester.pumpAndSettle();
    expect(preview, findsNothing);
    expect(find.text('private-note.png'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(container.read(requestsProvider).items, isEmpty);
    expect(tester.takeException(), isNull);
  });

  group('iPhone Duo layout', () {
    const displays = {
      'outer portrait': Size(466, 678),
      'outer landscape': Size(678, 466),
      'inner portrait': Size(626, 890),
      'inner landscape': Size(890, 626),
    };

    Future<void> setDisplay(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpAndSettle();
    }

    for (final locale in const [Locale('en'), Locale('ar')]) {
      for (final MapEntry(key: name, value: size) in displays.entries) {
        testWidgets('every screen fits $name (${locale.languageCode})',
            (tester) async {
          final request = requestJson();
          final activity = salesJson();
          final container = await pumpApp(tester,
              savedSession: true,
              locale: locale,
              salesSubmit: true,
              salesReview: true,
              requests: [request],
              managedRequests: [request],
              notifications: [notificationJson()],
              salesActivities: [activity]);
          await setDisplay(tester, size);
          final router = container.read(appRouterProvider);
          for (final route in [
            AppRoutes.home,
            AppRoutes.attendance,
            AppRoutes.requests,
            AppRoutes.account,
            AppRoutes.sales,
            AppRoutes.teamSales,
            AppRoutes.newSalesActivity,
            '/sales/activities/${activity['id']}',
            '/sales/activities/${activity['id']}/edit',
            AppRoutes.notifications,
            AppRoutes.departmentReviews,
            '/department-reviews/${request['id']}',
            AppRoutes.newRequest,
            '/requests/${request['id']}',
            AppRoutes.changePassword,
          ]) {
            router.go(route);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: route);
            final page = find
                .byWidgetPredicate((widget) =>
                    widget is ConstrainedBox &&
                    widget.constraints.maxWidth == AppLayout.contentMaxWidth)
                .last;
            expect(tester.getSize(page).width,
                lessThanOrEqualTo(AppLayout.contentMaxWidth),
                reason: route);
            expect(tester.getCenter(page).dx, closeTo(size.width / 2, 1),
                reason: route);
          }
        });
      }

      testWidgets('admin dashboard fits both displays (${locale.languageCode})',
          (tester) async {
        final container = await pumpApp(tester,
            savedSession: true, admin: true, locale: locale);
        container.read(appRouterProvider).go(AppRoutes.adminDashboard);
        for (final size in displays.values) {
          await setDisplay(tester, size);
          expect(tester.takeException(), isNull, reason: '$size');
        }
      });
    }

    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('login fits both displays (${locale.languageCode})',
          (tester) async {
        await pumpApp(tester, locale: locale);
        for (final size in displays.values) {
          await setDisplay(tester, size);
          expect(find.byType(LoginScreen), findsOneWidget);
          expect(tester.takeException(), isNull, reason: '$size');
        }
      });
    }

    test('scaling is capped on Duo and unchanged on regular phones', () {
      const base = Size(360, 690);
      expect(AppLayout.designSizeFor(const Size(430, 932), base), base);
      for (final size in displays.values) {
        final design = AppLayout.designSizeFor(size, base);
        expect(size.width / design.width,
            lessThanOrEqualTo(AppLayout.maxScale + 0.001));
      }
    });

    testWidgets('folding keeps typed input', (tester) async {
      final container = await pumpApp(tester, savedSession: true);
      container.read(appRouterProvider).go(AppRoutes.changePassword);
      await setDisplay(tester, displays['outer portrait']!);
      await tester.enterText(find.byType(TextFormField).first, 'kept-value');
      await setDisplay(tester, displays['inner portrait']!);
      expect(find.text('kept-value'), findsOneWidget);
      await setDisplay(tester, displays['outer portrait']!);
      expect(find.text('kept-value'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('folding resizes const private widgets', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.physicalSize = displays['outer portrait']!;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const ScreenUtilWrapper(
          child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(child: _ScaledBox()))));
      await tester.pump();
      final outer = tester.getSize(find.byType(_ScaledBox)).width;
      await setDisplay(tester, displays['inner portrait']!);
      final inner = tester.getSize(find.byType(_ScaledBox)).width;
      expect(inner, closeTo(16 * AppLayout.maxScale, 0.01));
      expect(inner, greaterThan(outer));
    });
  });
}
