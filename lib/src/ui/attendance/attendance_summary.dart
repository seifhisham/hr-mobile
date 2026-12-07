import 'package:hodour/src/imports/imports.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import '../../data/models/attendance_model.dart';
import 'attendance_provider.dart';
import 'attendance_work_progress.dart';
import 'attendance_record_widgets.dart';

class AttendanceSummary extends ConsumerStatefulWidget {
  const AttendanceSummary({super.key});
  @override
  ConsumerState<AttendanceSummary> createState() => _AttendanceSummaryState();
}

class _AttendanceSummaryState extends ConsumerState<AttendanceSummary>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _ringController;
  late final Animation<double> _ringWave;

  @override
  void initState() {
    super.initState();
    _ringController =
        AnimationController(vsync: this, duration: AppDurations.medium);
    _ringWave = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 0, end: 1)
              .chain(CurveTween(curve: AppCurves.decelerate)),
          weight: 35),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1, end: 0)
              .chain(CurveTween(curve: AppCurves.smooth)),
          weight: 65),
    ]).animate(_ringController);
    tzdata.initializeTimeZones();
    WidgetsBinding.instance.addObserver(this);
    ref.read(attendanceCaptureProvider).discardLostCapture();
  }

  @override
  void dispose() {
    _ringController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(attendanceProvider.notifier).refresh();
    } else {
      _ringController.reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _ringController.reset();
  }

  void _repelRings() {
    if (!MediaQuery.disableAnimationsOf(context) &&
        !_ringController.isAnimating) {
      _ringController.forward(from: 0);
    }
  }

  /// A decorative ring that springs outward when the button is pressed.
  Widget _actionRing(
          {required BoxDecoration decoration,
          required double padding,
          required double expansion,
          required String name,
          required Widget child}) =>
      Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        Positioned.fill(
            child: IgnorePointer(
                child: AnimatedBuilder(
          animation: _ringWave,
          builder: (context, child) => Transform.scale(
              key: ValueKey(name),
              scale: 1 + expansion * _ringWave.value,
              child: child),
          child: DecoratedBox(decoration: decoration),
        ))),
        Padding(padding: EdgeInsets.all(padding), child: child),
      ]);

  @override
  Widget build(BuildContext context) {
    ref.listen(attendanceProvider.select((state) => state.action), (_, next) {
      if (next case RequestFailure(failure: final CaptureFailure failure)) {
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          showGlobalToast(
              message: failure.message.tr(),
              status: 'error',
              duration: const Duration(seconds: 5));
        }
      }
    });
    final state = ref.watch(attendanceProvider);
    final snapshot = state.snapshot;
    return _homeSummary(context, state, snapshot);
  }

  Widget _homeSummary(BuildContext context, AttendanceState state,
      AttendanceSnapshot? snapshot) {
    final p = context.hodor;
    final t = context.hodorText;
    final current = snapshot?.current;
    final olderOpen = current == null ? snapshot?.blockingOlderOpen : null;
    final canSubmit = snapshot?.canSubmit ?? false;
    final label = olderOpen != null
        ? 'requests.types.forgotten_check_out'
        : current == null
            ? 'attendance.check_in'
            : 'attendance.check_out';
    final enabled = !state.busy && state.pending == null;
    // The pulse invites the first tap of the day only.
    final idle = current == null && olderOpen == null && enabled;

    final button = Material(
      type: MaterialType.transparency,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        label: label.tr(),
        button: true,
        enabled: enabled,
        excludeSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.white.withValues(alpha: .08),
          onTapDown:
              !enabled || olderOpen != null ? null : (_) => _repelRings(),
          onTap: !enabled
              ? null
              : olderOpen != null
                  ? () => context.pushNamed('newRequest',
                      queryParameters: {'attendanceId': olderOpen.id})
                  : () {
                      _repelRings();
                      ref.read(attendanceProvider.notifier).submit();
                    },
          child: Ink(
            width: 158,
            height: 158,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: HodorGradients.primary,
            ),
            child: Stack(alignment: Alignment.center, children: [
              // Glossy highlight on the upper half.
              Positioned(
                top: 10,
                left: 26,
                right: 26,
                height: 64,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(60),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: .28),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: state.action.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    // Scales down rather than overflowing at large text sizes.
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 130),
                            child: Text(label.tr(),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                style: t.h2.copyWith(
                                    fontSize: olderOpen != null ? 16 : 22,
                                    height: 1.15,
                                    color: Colors.white)))),
              ),
            ]),
          ),
        ),
      ),
    );

    final rings = SizedBox.square(
      dimension: 232,
      child: Stack(alignment: Alignment.center, children: [
        if (idle) ...[
          const PulseRing(size: 200),
          const PulseRing(size: 200, delay: Duration(milliseconds: 1200)),
        ],
        _actionRing(
            name: 'attendance-outer-ring',
            padding: 18,
            expansion: 0.08,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HodorColors.electric.withValues(alpha: .08),
              border: Border.all(
                  color: HodorColors.sky.withValues(alpha: .22), width: 1.5),
            ),
            child: _actionRing(
                name: 'attendance-inner-ring',
                padding: 10,
                expansion: 0.05,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.isDark
                      ? const Color(0xFF071034)
                      : HodorColors.electric.withValues(alpha: .08),
                  border: Border.all(
                      color: HodorColors.sky.withValues(alpha: .35), width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: HodorColors.sky.withValues(alpha: .35),
                        blurRadius: 40),
                  ],
                ),
                child: button)),
      ]),
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (snapshot?.awaitingForgottenApproval ?? false)
        Semantics(
            liveRegion: true,
            child: Text('attendance.forgotten_pending_check_in'.tr(),
                style: t.body)),
      if ((snapshot?.current?.branchName ?? snapshot?.policy.branchName)
          case final branch?)
        Text(branch, style: t.value.copyWith(fontSize: 17)),
      if (state.noticeKey case final key?)
        Semantics(
            liveRegion: true,
            child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(key.tr(), style: t.body))),
      if (current case AttendanceRecord(checkOut: final checkOut?)) ...[
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HodorSize.rTile),
            color: HodorColors.successBg,
            border: Border.all(color: HodorColors.successBorder),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const IconChip('checkCircle', size: 44, breathe: false),
              const SizedBox(width: 8),
              Expanded(
                  child: _homeTime(context, 'attendance.check_in',
                      current.checkIn, current.timezone)),
              const SizedBox(width: 12),
              Expanded(
                  child: _homeTime(context, 'attendance.check_out', checkOut,
                      current.timezone)),
            ]),
            const SizedBox(height: 6),
            Text(current.timezone, style: t.small.copyWith(color: p.muted)),
          ]),
        ),
      ],
      if (state.data.isLoading && snapshot == null)
        const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator())),
      if (state.data case RequestFailure(:final failure))
        Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(failure.message,
                style: t.small.copyWith(color: p.danger))),
      if (canSubmit || olderOpen != null) ...[
        const SizedBox(height: 10),
        Center(child: _workProgress(current, olderOpen, rings)),
        if (current == null) const SizedBox(height: 18),
        if (olderOpen != null)
          Text(
              'attendance.older_open'
                  .tr(namedArgs: {'date': olderOpen.workDate}),
              textAlign: TextAlign.center,
              style: t.body)
        else if (current == null)
          Text(
              'attendance.capture_explanation'.tr(namedArgs: {
                'radius': snapshot!.policy.radiusMeters.toStringAsFixed(0),
                'accuracy':
                    snapshot.policy.maxAccuracyMeters.toStringAsFixed(0),
              }),
              textAlign: TextAlign.center,
              style: t.body.copyWith(fontSize: 14)),
      ],
      if (state.action case RequestFailure(:final failure)) ...[
        const SizedBox(height: 14),
        Text(failure is CaptureFailure ? failure.message.tr() : failure.message,
            style: t.small.copyWith(color: p.danger, fontSize: 13)),
        if (failure case CaptureFailure(:final recovery)
            when recovery != CaptureRecovery.retry) ...[
          const SizedBox(height: 10),
          AppButton(
              label: 'attendance.open_settings'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () =>
                  ref.read(attendanceCaptureProvider).openSettings(recovery)),
        ],
      ],
    ]);
  }

  Widget _homeTime(BuildContext context, String label, DateTime value,
          String timezone) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label.tr(), style: context.hodorText.label),
        const SizedBox(height: 2),
        Text(attendanceClock(value, timezone),
            style: context.hodorText.value.copyWith(
                fontSize: 18,
                fontFeatures: const [FontFeature.tabularFigures()])),
      ]);

  Widget _workProgress(AttendanceRecord? current, AttendanceRecord? olderOpen,
          Widget child) =>
      current != null && current.checkOut == null && olderOpen == null
          ? AttendanceWorkProgress(record: current, child: child)
          : child;
}
