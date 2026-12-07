import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodour/src/data/models/admin_report.dart';
import 'package:hodour/src/data/models/user_model.dart';
import 'package:hodour/src/services/admin_report_service.dart';

import 'auth_session_test.dart' show TestAdapter, jsonResponse;
import 'requests_test.dart' show requestJson;

const user = AppUser(
  id: 'admin',
  email: 'admin@example.test',
  name: 'Report Admin',
  role: 'admin',
  companyName: 'Test Company',
  timezone: 'Africa/Cairo',
  today: '2026-10-06',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('weekly reports run Sunday to Saturday and stop at company today', () {
    final filter = AdminReportFilter.forDate(
      period: AdminReportPeriod.weekly,
      date: DateTime(2026, 10, 5),
      today: user.today,
    );
    expect((filter.from, filter.to), ('2026-10-04', '2026-10-06'));
    expect(filter.filename(AdminReportFormat.csv),
        'weekly-hr-report-2026-10-04-2026-10-06.csv');
  });

  test(
      'exports report columns, filtered REST rows and deductions across request pages',
      () async {
    final client = Dio();
    addTearDown(client.close);
    final requests = <RequestOptions>[];
    client.httpClientAdapter = TestAdapter((options) {
      requests.add(options);
      return switch (options.path) {
        '/attendance' => jsonResponse([
            {
              'id': 'attendance-a',
              'employeeId': 'employee-a',
              'name': 'Test Employee',
              'department': 'Engineering',
              'workDate': '2026-10-06',
              'checkIn': '2026-10-06T07:30:00Z',
              'checkOut': '2026-10-06T15:30:00Z',
              'timezone': 'Africa/Cairo',
              'status': 'On time',
            },
          ]),
        '/employees' => jsonResponse([
            {
              'id': 'employee-a',
              'employeeNumber': 'EMP-001',
              'name': '=Test "Employee"',
              'department': 'Engineering',
              'startDate': '2026-01-01',
              'active': true,
            },
            {
              'id': 'employee-b',
              'name': 'Excluded Employee',
              'department': 'Engineering',
              'startDate': '2026-01-01',
              'active': true,
            },
          ]),
        '/requests' => jsonResponse(
            options.queryParameters.containsKey('before')
                ? [
                    {
                      ...requestJson(status: 'approved'),
                      'from': '2026-10-01',
                      'to': '2026-10-01',
                      'decidedAt': '2026-10-05T21:30:00Z',
                      'decidedBy': 'HR Reviewer',
                      'salaryDeductionDays': 0.5,
                    },
                  ]
                : List.generate(
                    100,
                    (i) => {
                          ...requestJson(id: 'request-$i'),
                          'from': '2026-10-01',
                          'to': '2026-10-01',
                        }),
          ),
        '/payroll/deductions' => jsonResponse([
            {
              'employeeId': 'employee-a',
              'days': 1.25,
              'approvedBy': 'Payroll Reviewer'
            },
          ]),
        _ => fail('Unexpected endpoint ${options.path}'),
      };
    });
    const filter = AdminReportFilter(
      period: AdminReportPeriod.daily,
      from: '2026-10-06',
      to: '2026-10-06',
      department: 'Engineering',
      employeeId: 'employee-a',
    );
    final service = AdminReportService(client: client);
    final bytes = (await service.generate(filter, user))
        .getOrElse((failure) => fail(failure.message));
    final csv = utf8.decode(bytes);
    expect(
        csv,
        contains(
            '"Employee","Department","Check-in","Check-out","Deduction (salary days)"'));
    expect(csv, contains('"\'=Test ""Employee"" (EMP-001)"'));
    expect(csv, contains('"10:30","18:30","1.75"'));
    expect(csv, contains('Normal vacation (approved): HR Reviewer'));
    expect(csv, contains('Payroll Reviewer'));
    expect(csv, isNot(contains('Excluded Employee')));
    expect(
        requests.singleWhere((r) => r.path == '/attendance').queryParameters, {
      'from': '2026-10-06',
      'to': '2026-10-06',
      'department': 'Engineering',
      'employeeId': 'employee-a',
    });
    expect(requests.where((r) => r.path == '/requests').last.queryParameters, {
      'limit': 100,
      'before': 'request-99',
      'employeeId': 'employee-a',
    });

    final csvQueries = {for (final query in requests) query.uri.toString()};
    requests.clear();
    final pdf =
        (await service.generate(filter, user, format: AdminReportFormat.pdf))
            .getOrElse((failure) => fail(failure.message));
    expect(ascii.decode(pdf.take(5).toList()), '%PDF-');
    expect({for (final query in requests) query.uri.toString()}, csvQueries);
    expect(filter.filename(AdminReportFormat.pdf),
        'daily-hr-report-2026-10-06-2026-10-06.pdf');
  });

  test('rejects the whole export when a report feed fails', () async {
    final client = Dio();
    addTearDown(client.close);
    client.httpClientAdapter = TestAdapter((options) =>
        options.path == '/payroll/deductions'
            ? jsonResponse({'message': 'Access denied'}, 403)
            : jsonResponse([]));
    final service = AdminReportService(client: client);
    final result = await service.generate(
        const AdminReportFilter(
          period: AdminReportPeriod.daily,
          from: '2026-10-06',
          to: '2026-10-06',
        ),
        user);
    expect(
        result.fold((failure) => failure.message, (_) => ''), 'Access denied');
  });
}
