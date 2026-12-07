import 'package:hodour/src/imports/imports.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import '../notifications/notification_button.dart';
import 'attendance_provider.dart';
import '../../data/models/attendance_model.dart';
import 'attendance_evidence.dart';
import 'attendance_record_widgets.dart';
import 'attendance_overview.dart';
import '../../data/models/attendance_totals.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});
  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen>
    with WidgetsBindingObserver {
  DateTime? _from, _to;
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    tzdata.initializeTimeZones();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(attendanceProvider.notifier).refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(attendanceProvider.notifier).refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  List<AttendanceRecord> _records(AttendanceSnapshot snapshot) =>
      filterAttendance(snapshot.records,
          from: _from == null ? null : DateFormat('yyyy-MM-dd').format(_from!),
          to: _to == null ? null : DateFormat('yyyy-MM-dd').format(_to!),
          status: _filterStatus);

  static HodorTone _tone(String? status) => switch (status) {
        'On time' => HodorTone.success,
        'Late' => HodorTone.late,
        'Missing check-out' => HodorTone.danger,
        _ => HodorTone.neutral,
      };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(attendanceProvider);
    final snapshot = state.snapshot;
    final records =
        snapshot == null ? <AttendanceRecord>[] : _records(snapshot);
    final p = context.hodor;
    final t = context.hodorText;
    final filtered = _from != null || _to != null || _filterStatus != null;
    var block = 0;

    final hero = GlassCard.hero(
      padding: const EdgeInsets.fromLTRB(22, 22, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Semantics(
                  header: true,
                  child: Text('attendance.nav_label'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.h1.copyWith(color: HodorColors.onHero)))),
          const NotificationButton(dotBadge: true, onBlue: true),
        ]),
        if (snapshot != null)
          AttendanceOverview(
              totals: AttendanceTotals.fromRecords(records),
              filtered: filtered),
      ]),
    );

    final filters = GlassCard(
      blur: false,
      radius: HodorSize.rTile,
      padding: EdgeInsets.zero,
      child: ExpansionTile(
          tilePadding: const EdgeInsetsDirectional.fromSTEB(12, 6, 18, 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          expansionAnimationStyle: context.reduceMotion
              ? AnimationStyle.noAnimation
              : const AnimationStyle(
                  duration: AppDurations.normal, curve: AppCurves.standard),
          leading: const IconChip('sliders', size: 50),
          title: Text('attendance.filters'.tr(),
              style: t.value.copyWith(fontSize: 16.5)),
          children: [
            AppDatePicker(
                label: 'attendance.from'.tr(),
                value: _from,
                onChanged: (date) => setState(() {
                      _from = date;
                      if (_to != null && _to!.isBefore(date)) _to = null;
                    })),
            const SizedBox(height: 10),
            AppDatePicker(
                label: 'attendance.to'.tr(),
                value: _to,
                onChanged: (date) => setState(() {
                      _to = date;
                      if (_from != null && _from!.isAfter(date)) _from = null;
                    })),
            const SizedBox(height: 10),
            AppDropdown<String>(
                label: 'attendance.status_filter'.tr(),
                value: _filterStatus ?? '',
                items: [
                  AppDropdownItem(
                      value: '', label: 'attendance.all_statuses'.tr()),
                  for (final status in [
                    'On time',
                    'Late',
                    'Not scheduled',
                    'Missing check-out'
                  ])
                    AppDropdownItem(
                        value: status, label: attendanceStatus(status))
                ],
                onChanged: (value) =>
                    setState(() => _filterStatus = value == '' ? null : value)),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppTextButton(
                  label: 'attendance.clear_filters'.tr(),
                  onPressed: () => setState(() {
                        _from = null;
                        _to = null;
                        _filterStatus = null;
                      })),
            ),
          ]),
    );

    Widget recordCard(AttendanceRecord record, AttendanceSnapshot snapshot) =>
        GlassCard(
            key: ValueKey(record.id),
            blur: false,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(record.workDate,
                            style: t.h2.copyWith(
                                fontSize: 22,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ]))),
                    const SizedBox(width: 8),
                    Flexible(
                        child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: HodorBadge(
                                label: attendanceStatus(record.status),
                                tone: _tone(record.status)))),
                  ]),
                  const SizedBox(height: 22),
                  AttendanceTimePair(record: record),
                  if (record.checkOut == null &&
                      (record.workDate.compareTo(snapshot.workDate) < 0 ||
                          record.status == 'Missing check-out'))
                    if (snapshot.hasPendingForgottenCheckout(record))
                      Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text('attendance.correction_pending'.tr(),
                              style: t.small.copyWith(
                                  color: HodorColors.sky,
                                  fontWeight: FontWeight.w700)))
                    else
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppTextButton(
                            label: 'requests.types.forgotten_check_out'.tr(),
                            onPressed: () => context.pushNamed('newRequest',
                                queryParameters: {'attendanceId': record.id})),
                      ),
                  const SizedBox(height: 18),
                  AppExpansionPanel(
                      title: 'attendance.record_details'.tr(),
                      children: [
                        Text(
                            '${'attendance.arrival'.tr()}: ${attendanceTime(record.checkIn, record.timezone)}',
                            style: t.body),
                        if (record.checkOut case final checkOut?)
                          Text(
                              '${'attendance.departure'.tr()}: ${attendanceTime(checkOut, record.timezone)}',
                              style: t.body),
                        if (record.branchName case final name?)
                          Text(name, style: t.body),
                        Text(
                            '${record.schedule.name}: ${record.schedule.start} – ${record.schedule.end}',
                            style: t.body),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AppTextButton(
                              label: 'attendance.evidence'.tr(),
                              onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (_) => AttendanceEvidenceDialog(
                                      record: record))),
                        ),
                      ]),
                ]));

    return AppScaffold(
        body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
                onRefresh: () async {
                  if (!state.busy) {
                    await ref.read(attendanceProvider.notifier).refresh();
                  }
                },
                child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                        HodorSize.screenH,
                        12,
                        HodorSize.screenH,
                        HodorSize.navClearance +
                            MediaQuery.paddingOf(context).bottom),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          hero.riseIn(block++),
                          const SizedBox(height: HodorSize.gap),
                          if (state.data.isLoading && snapshot == null)
                            const Padding(
                                padding: EdgeInsets.all(24),
                                child:
                                    Center(child: CircularProgressIndicator())),
                          if (state.noticeKey case final key?)
                            Semantics(
                                liveRegion: true,
                                child: Text(key.tr(), style: t.body)),
                          if (state.data case RequestFailure(:final failure))
                            Text(failure.message,
                                style: t.small.copyWith(color: p.danger)),
                          if (state.pending != null ||
                              state.data is RequestFailure) ...[
                            const SizedBox(height: 10),
                            AppButton(
                                label: (state.pending != null
                                        ? 'attendance.reconcile'
                                        : 'attendance.refresh')
                                    .tr(),
                                variant: ButtonVariant.outline,
                                onPressed: state.busy
                                    ? null
                                    : () => ref
                                        .read(attendanceProvider.notifier)
                                        .refresh()),
                          ],
                          if (snapshot != null) ...[
                            const SizedBox(
                                height: HodorSize.sectionTop - HodorSize.gap),
                            Padding(
                              padding:
                                  const EdgeInsetsDirectional.only(start: 4),
                              child: HodorSectionTitle(
                                  'attendance.history'.tr(),
                                  line: false),
                            ).riseIn(block++),
                            const SizedBox(height: 14),
                            if (snapshot.records.isNotEmpty)
                              filters.riseIn(block++),
                            if (snapshot.records.isNotEmpty && records.isEmpty)
                              Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Text('attendance.no_matches'.tr(),
                                      textAlign: TextAlign.center,
                                      style: t.body)),
                            if (snapshot.records.isEmpty)
                              GlassCard(
                                  blur: false,
                                  child: Column(children: [
                                    const IconChip('calendarGrid', size: 64),
                                    const SizedBox(height: 14),
                                    Text('attendance.no_records'.tr(),
                                        textAlign: TextAlign.center,
                                        style: t.body),
                                  ])).riseIn(block++),
                            for (final (i, record) in records.indexed) ...[
                              const SizedBox(height: HodorSize.gap),
                              if (i < 6)
                                recordCard(record, snapshot)
                                    .riseIn(i, item: true)
                              else
                                recordCard(record, snapshot),
                            ],
                          ],
                        ])))));
  }
}
