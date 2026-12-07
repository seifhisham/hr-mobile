import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:timezone/data/latest.dart' as tzdata;

import '../config/app_config.dart';
import '../data/models/admin_dashboard.dart';
import '../data/models/admin_report.dart';
import '../data/models/employee_request.dart';
import '../data/models/user_model.dart';
import '../utils/utils.dart';
import 'admin_report_pdf.dart';

class AdminReportService {
  AdminReportService({Dio? client}) : _client = client;
  static final instance = AdminReportService();
  final Dio? _client;
  Dio get _dio => _client ?? AppConfig.dio;

  FutureEither<Uint8List> generate(AdminReportFilter filter, AppUser user,
          {AdminReportFormat format = AdminReportFormat.csv}) =>
      runTask(() async {
        final dates = {'from': filter.from, 'to': filter.to};
        final [attendance, people, requests, deductions] = await Future.wait([
          _list('/attendance', {
            ...dates,
            if (filter.department != null) 'department': filter.department,
            if (filter.employeeId != null) 'employeeId': filter.employeeId,
          }),
          _list('/employees', {'includeDeleted': true}),
          _requests(filter.employeeId),
          _list('/payroll/deductions', dates),
        ]);
        tzdata.initializeTimeZones();
        final report = buildAdminReport(
          filter: filter,
          company: user.companyName,
          timezone: user.timezone,
          preparedBy: user.name,
          generatedAt: DateTime.now(),
          attendance: attendance.map(AttendanceReportRow.fromJson).toList(),
          workforce: people.map(WorkforceMember.fromJson).toList(),
          requests: requests.map(EmployeeRequest.fromJson).toList(),
          deductions: deductions
              .map((r) => (
                    employeeId: r['employeeId'] as String,
                    days: (r['days'] as num).toDouble(),
                    approvedBy: r['approvedBy'] as String,
                  ))
              .toList(),
        );
        return switch (format) {
          AdminReportFormat.csv =>
            Uint8List.fromList(utf8.encode(report.toCsv())),
          AdminReportFormat.pdf => await buildAdminReportPdf(
              report, await rootBundle.load('assets/fonts/Amiri-Regular.ttf')),
        };
      }, operation: 'adminReport.generate', category: LogCategory.network);

  Future<List<Map<String, dynamic>>> _list(
      String path, Map<String, dynamic> query) async {
    final response =
        await _dio.get<List<dynamic>>(path, queryParameters: query);
    return response.data!.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> _requests(String? employeeId) async {
    const limit = 100;
    final requests = <Map<String, dynamic>>[];
    String? before;
    while (true) {
      final page = await _list('/requests', {
        'limit': limit,
        if (before != null) 'before': before,
        if (employeeId != null) 'employeeId': employeeId,
      });
      requests.addAll(page);
      if (page.length < limit) return requests;
      final next = requests.last['id'] as String;
      if (next == before) {
        throw const FormatException('Invalid requests cursor');
      }
      before = next;
    }
  }

  FutureEither<bool> save(AdminReportFilter filter, Uint8List bytes,
          {AdminReportFormat format = AdminReportFormat.csv}) =>
      runTask(
          () async =>
              await FilePicker.saveFile(
                fileName: filter.filename(format),
                type: FileType.custom,
                allowedExtensions: [format.name],
                bytes: bytes,
              ) !=
              null,
          operation: 'adminReport.save',
          category: LogCategory.app);
}
