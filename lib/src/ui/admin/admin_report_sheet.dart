import 'package:hodour/src/imports/imports.dart';

import '../../data/models/admin_dashboard.dart';
import '../../data/models/admin_report.dart';
import '../../data/models/user_model.dart';
import '../../services/admin_report_service.dart';
import '../auth/providers/session_provider.dart';

final adminReportServiceProvider =
    Provider<AdminReportService>((ref) => AdminReportService.instance);

class AdminReportSheet extends ConsumerStatefulWidget {
  const AdminReportSheet(
      {super.key, required this.user, required this.workforce});

  final AppUser user;
  final List<WorkforceMember> workforce;

  @override
  ConsumerState<AdminReportSheet> createState() => _AdminReportSheetState();
}

class _AdminReportSheetState extends ConsumerState<AdminReportSheet> {
  late DateTime _date = DateTime.parse(widget.user.today);
  AdminReportPeriod _period = AdminReportPeriod.daily;
  String? _department, _employee;
  AdminReportFormat _format = AdminReportFormat.csv;
  RequestState<void> _state = const RequestInitial();

  bool _authorized(AppUser? user) =>
      user?.role == 'admin' &&
      user?.sessionIdentity == widget.user.sessionIdentity;

  Future<void> _download(AdminReportFilter filter) async {
    if (_state.isLoading ||
        !_authorized(ref.read(sessionProvider).userOrNull)) {
      return;
    }
    final service = ref.read(adminReportServiceProvider);
    setState(() => _state = const RequestLoading());
    final format = _format;
    final report = await service.generate(filter, widget.user, format: format);
    if (!mounted || !_authorized(ref.read(sessionProvider).userOrNull)) return;
    await report.fold(
      (failure) async => setState(() => _state = RequestFailure(failure)),
      (bytes) async {
        final result = await service.save(filter, bytes, format: format);
        if (!mounted || !_authorized(ref.read(sessionProvider).userOrNull)) {
          return;
        }
        result.fold(
          (failure) => setState(() => _state = RequestFailure(failure)),
          (saved) {
            setState(() => _state = const RequestInitial());
            if (saved) {
              Navigator.of(context).pop();
              showGlobalToast(
                  message: 'admin.report.saved'.tr(), status: 'success');
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_authorized(ref.watch(sessionProvider).userOrNull)) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text('admin.not_allowed'.tr()),
        ),
      );
    }
    final departments = widget.workforce
        .map((member) => member.department)
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    final employees = widget.workforce
        .where(
            (member) => _department == null || member.department == _department)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final filter = AdminReportFilter.forDate(
      period: _period,
      date: _date,
      today: widget.user.today,
      department: _department,
      employeeId: _employee,
    );
    final busy = _state.isLoading;
    final gap = SizedBox(height: AppSpacing.md);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text('admin.report.title'.tr(),
                  style: context.textTheme.headlineSmall),
            ),
            AppIconButton(
              icon: Icons.close_rounded,
              tooltip: 'requests.close'.tr(),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ]),
          gap,
          AppDropdown<AdminReportPeriod>(
            label: 'admin.report.period'.tr(),
            enabled: !busy,
            value: _period,
            items: [
              for (final period in AdminReportPeriod.values)
                AppDropdownItem(
                    value: period, label: 'admin.report.${period.name}'.tr()),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _period = value);
            },
          ),
          gap,
          AppDatePicker(
            label: (_period == AdminReportPeriod.daily
                    ? 'admin.report.date'
                    : 'admin.report.week_date')
                .tr(),
            value: _date,
            lastDate: DateTime.parse(widget.user.today),
            enabled: !busy,
            onChanged: (date) => setState(() => _date = date),
          ),
          if (_period == AdminReportPeriod.weekly) ...[
            gap,
            Text('${filter.from} – ${filter.to}',
                style: context.textTheme.bodySmall),
          ],
          gap,
          AppDropdown<String>(
            label: 'admin.report.department'.tr(),
            enabled: !busy,
            value: _department ?? '',
            items: [
              AppDropdownItem(
                  value: '', label: 'admin.report.all_departments'.tr()),
              for (final name in departments)
                AppDropdownItem(value: name, label: name),
            ],
            onChanged: (value) => setState(() {
              _department = value == '' ? null : value;
              _employee = null;
            }),
          ),
          gap,
          AppDropdown<String>(
            label: 'admin.report.employee'.tr(),
            enabled: !busy,
            value: _employee ?? '',
            items: [
              AppDropdownItem(
                  value: '', label: 'admin.report.all_employees'.tr()),
              for (final member in employees)
                AppDropdownItem(
                    value: member.id,
                    label: member.employeeNumber == null
                        ? member.name
                        : '${member.name} (${member.employeeNumber})'),
            ],
            onChanged: (value) =>
                setState(() => _employee = value == '' ? null : value),
          ),
          gap,
          AppDropdown<AdminReportFormat>(
            label: 'admin.report.format'.tr(),
            enabled: !busy,
            value: _format,
            items: [
              for (final format in AdminReportFormat.values)
                AppDropdownItem(
                    value: format, label: format.name.toUpperCase()),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _format = value);
            },
          ),
          gap,
          if (_state case RequestFailure(:final failure)) ...[
            Semantics(
                liveRegion: true,
                child: Text(failure.message,
                    style: TextStyle(color: context.colors.error))),
            gap,
          ],
          AppButton(
            label: (busy
                    ? 'admin.report.loading'
                    : _format == AdminReportFormat.pdf
                        ? 'admin.report.save_pdf'
                        : 'admin.report.save')
                .tr(),
            prefixIcon: const Icon(Icons.download_rounded),
            isLoading: busy,
            onPressed: busy ? null : () => _download(filter),
          ),
        ]),
      ),
    );
  }
}
