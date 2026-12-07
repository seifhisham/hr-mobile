import 'package:timezone/timezone.dart' as tz;

import 'admin_dashboard.dart';
import 'employee_request.dart';

enum AdminReportPeriod { daily, weekly }

enum AdminReportFormat { csv, pdf }

String reportDate(DateTime date) => date.toIso8601String().substring(0, 10);

class AdminReportFilter {
  const AdminReportFilter({
    required this.period,
    required this.from,
    required this.to,
    this.department,
    this.employeeId,
  });

  factory AdminReportFilter.forDate({
    required AdminReportPeriod period,
    required DateTime date,
    required String today,
    String? department,
    String? employeeId,
  }) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final weekly = period == AdminReportPeriod.weekly;
    final start = weekly ? day.subtract(Duration(days: day.weekday % 7)) : day;
    final end = reportDate(weekly ? start.add(const Duration(days: 6)) : day);
    return AdminReportFilter(
      period: period,
      from: reportDate(start),
      to: end.compareTo(today) > 0 ? today : end,
      department: department,
      employeeId: employeeId,
    );
  }

  final AdminReportPeriod period;
  final String from, to;
  final String? department, employeeId;

  bool includesDate(String date) =>
      date.compareTo(from) >= 0 && date.compareTo(to) <= 0;

  String filename(AdminReportFormat format) =>
      '${period.name}-hr-report-$from-$to.${format.name}';
}

typedef ReportDeduction = ({String employeeId, double days, String approvedBy});

class AdminReport {
  const AdminReport({
    required this.company,
    required this.title,
    required this.details,
    required this.rows,
    required this.attendanceRows,
    required this.metrics,
    required this.reviewFocus,
  });

  final String company, title;
  final List<List<String>> details, rows, attendanceRows, metrics;
  final String reviewFocus;

  static const headers = [
    'Employee',
    'Department',
    'Check-in',
    'Check-out',
    'Deduction (salary days)',
    'Approved / decided by',
    'Leave / excuse',
  ];

  static const attendanceHeaders = [
    'Workday',
    'Employee',
    'Department',
    'Check-in',
    'Check-out',
    'Status',
    'Late',
    'Hours',
    'Timezone',
  ];

  static const note =
      'Deduction days use the decision or recording date in the company timezone. '
      'Leave and excuses include overlapping requests and their status. '
      "Today's attendance is provisional. Manual deductions may apply to another payroll month.";

  String toCsv() {
    final lines = [
      [company, title],
      ...details,
      <String>[],
      headers,
      ...rows,
      <String>[],
      ['Notes', note],
    ];
    final formula = RegExp(r'^\s*[=+\-@]');
    return '\uFEFF${lines.map((line) => line.map((value) {
          final safe = formula.hasMatch(value) ? "'$value" : value;
          return '"${safe.replaceAll('"', '""')}"';
        }).join(',')).join('\r\n')}';
  }
}

AdminReport buildAdminReport({
  required AdminReportFilter filter,
  required String company,
  required String timezone,
  required String preparedBy,
  required DateTime generatedAt,
  required List<AttendanceReportRow> attendance,
  required List<WorkforceMember> workforce,
  required List<EmployeeRequest> requests,
  required List<ReportDeduction> deductions,
}) {
  final companyZone = tz.getLocation(timezone);
  bool overlaps(EmployeeRequest request) {
    if (request.type == 'forgotten-check-out') {
      final date = request.attendance?.workDate;
      return date != null && filter.includesDate(date);
    }
    final from = request.from;
    final to = request.to;
    return from != null &&
        to != null &&
        from.compareTo(filter.to) <= 0 &&
        to.compareTo(filter.from) >= 0;
  }

  bool countsDeduction(EmployeeRequest request) {
    final decision = request.decidedAt;
    return request.status != 'pending' &&
        request.salaryDeductionDays != null &&
        decision != null &&
        filter.includesDate(
            reportDate(tz.TZDateTime.from(decision, companyZone)));
  }

  final relevantRequests =
      requests.where((r) => overlaps(r) || countsDeduction(r)).toList();
  final recordedIds = {
    ...attendance.map((r) => r.employeeId),
    ...relevantRequests.map((r) => r.employeeId),
    ...deductions.map((r) => r.employeeId),
  };
  String displayName(String name, String? number) =>
      number == null || number.isEmpty ? name : '$name ($number)';
  final people = {
    for (final row in attendance)
      row.employeeId: (
        name: displayName(row.name, row.employeeNumber),
        department: row.department
      ),
    for (final member in workforce)
      if (member.startDate.compareTo(filter.to) <= 0 &&
          (member.active || recordedIds.contains(member.id)))
        member.id: (
          name: displayName(member.name, member.employeeNumber),
          department: member.department
        ),
  }
      .entries
      .where((entry) =>
          (filter.department == null ||
              entry.value.department == filter.department) &&
          (filter.employeeId == null || entry.key == filter.employeeId))
      .toList()
    ..sort((a, b) {
      final order =
          a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase());
      return order == 0 ? a.key.compareTo(b.key) : order;
    });

  const names = {
    'leave': 'Normal vacation',
    'holiday': 'Personal holiday',
    'sick': 'Sick',
    'unpaid': 'Unpaid',
    'urgent': 'Urgent',
    'excuse': 'Excuse',
    'mission': 'Mission',
    'forgotten-check-out': 'Forgotten check-out',
  };
  String joined(Iterable<String> items, String empty) =>
      items.isEmpty ? empty : items.join('; ');
  final title = filter.period == AdminReportPeriod.weekly
      ? 'Weekly attendance report'
      : 'Daily attendance report';
  final details = [
    ['Period', filter.from, filter.to],
    ['Department', filter.department ?? 'All departments'],
    if (filter.employeeId != null)
      ['Employee', people.firstOrNull?.value.name ?? '--'],
    ['Prepared by', preparedBy],
    ['Generated', generatedAt.toUtc().toIso8601String(), timezone],
  ];
  final rows = <List<String>>[];
  for (final entry in people) {
    final id = entry.key;
    final records = attendance.where((r) => r.employeeId == id).toList()
      ..sort((a, b) => a.workDate.compareTo(b.workDate));
    final employeeRequests = relevantRequests.where((r) => r.employeeId == id);
    final manual = deductions.where((r) => r.employeeId == id);
    String times(DateTime? Function(AttendanceReportRow) select) {
      return joined(records.map((row) {
        final value = select(row);
        final time = reportClock(value, row.timezone);
        return filter.period == AdminReportPeriod.weekly
            ? '${row.workDate}: $time'
            : time;
      }), '--');
    }

    final days = employeeRequests
            .where(countsDeduction)
            .fold<double>(0, (sum, r) => sum + r.salaryDeductionDays!) +
        manual.fold<double>(0, (sum, r) => sum + r.days);
    rows.add([
      entry.value.name,
      entry.value.department,
      times((row) => row.checkIn),
      times((row) => row.checkOut),
      days.toString().replaceFirst(RegExp(r'\.0$'), ''),
      joined([
        for (final r in employeeRequests)
          if (r.status != 'pending')
            '${names[r.type] ?? r.type} (${r.status}): ${r.decidedBy ?? "Not recorded"}',
        for (final r in manual)
          'Manual deduction (${r.days} days): ${r.approvedBy}',
      ], '--'),
      joined(employeeRequests.map((r) {
        final detail = r.type == 'excuse'
            ? ' - ${r.excuseType?.replaceAll('-', ' ')} (${r.durationMinutes} min)'
            : '';
        final dates = r.type == 'forgotten-check-out'
            ? r.attendance?.workDate ?? ''
            : '${r.from} to ${r.to}';
        return '${names[r.type] ?? r.type}$detail (${r.status}, $dates)';
      }), 'None'),
    ]);
  }
  final employees = Map.fromEntries(people);
  final includedAttendance = attendance
      .where((row) =>
          employees.containsKey(row.employeeId) &&
          filter.includesDate(row.workDate))
      .toList()
    ..sort((a, b) {
      final dateOrder = a.workDate.compareTo(b.workDate);
      return dateOrder != 0 ? dateOrder : a.name.compareTo(b.name);
    });
  final checkedIn =
      includedAttendance.where((row) => row.checkIn != null).toList();
  final checkedInEmployees = checkedIn.map((row) => row.employeeId).toSet();
  final open = checkedIn.where((row) => row.checkOut == null).length;
  final missing = employees.length - checkedInEmployees.length;
  final deductionDays =
      rows.fold<double>(0, (total, row) => total + double.parse(row[4]));
  return AdminReport(
    company: company,
    title: title,
    details: details,
    rows: rows,
    attendanceRows: [
      for (final row in includedAttendance)
        [
          row.workDate,
          employees[row.employeeId]!.name,
          row.department,
          reportClock(row.checkIn, row.timezone),
          reportClock(row.checkOut, row.timezone),
          if (row.status.isEmpty) '--' else row.status,
          if (row.late) 'Yes' else 'No',
          if (row.hours case final hours?) _reportNumber(hours) else '--',
          row.timezone,
        ],
    ],
    metrics: [
      ['Employees in scope', '${people.length}'],
      ['Recorded check-ins', '${checkedIn.length}'],
      ['Late records', '${includedAttendance.where((row) => row.late).length}'],
      ['Deduction days', _reportNumber(deductionDays)],
    ],
    reviewFocus: '$open checked-in record(s) have no recorded check-out. '
        '$missing employee(s) have no recorded check-in. '
        'Missing records alone do not establish absence. Current-day attendance may still be in progress.',
  );
}

String reportClock(DateTime? value, String timezone) {
  if (value == null) return '--';
  final local = tz.TZDateTime.from(value, tz.getLocation(timezone));
  return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

String _reportNumber(double value) =>
    value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
