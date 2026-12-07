import 'package:hodour/src/imports/imports.dart';
import '../../data/models/attendance_totals.dart';

/// Completed time and visit counts, shown inside the Attendance hero card.
class AttendanceOverview extends StatelessWidget {
  const AttendanceOverview(
      {super.key, required this.totals, required this.filtered});
  final AttendanceTotals totals;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    final number = NumberFormat.decimalPattern(context.locale.toString());
    Widget metric(String icon, int value, String label, Duration phase) =>
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconChip(icon, size: 46, phase: phase),
          const SizedBox(height: 12),
          Text(number.format(value),
              style: t.bigNumber.copyWith(color: HodorColors.onHero)),
          const SizedBox(height: 2),
          Text(label.tr(),
              style: t.value
                  .copyWith(fontSize: 14, color: HodorColors.onHeroMuted)),
        ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 22),
      Text('attendance.completed_time'.tr(),
          style:
              t.value.copyWith(fontSize: 15, color: HodorColors.onHeroMuted)),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
            'attendance.duration_value'.tr(namedArgs: {
              'hours': number.format(totals.completedTime.inHours),
              'minutes': number.format(totals.completedTime.inMinutes % 60),
            }),
            style: t.display.copyWith(
                color: HodorColors.onHero,
                fontFeatures: const [FontFeature.tabularFigures()])),
      ),
      const SizedBox(height: 18),
      const HodorDivider(onBlue: true),
      const SizedBox(height: 18),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        metric('calendarCheck', totals.visits, 'attendance.recorded_visits',
            Duration.zero),
        const SizedBox(width: 16),
        metric('clock', totals.lateArrivals, 'attendance.late_arrivals',
            const Duration(milliseconds: 1200)),
      ]),
      const SizedBox(height: 18),
      Text(
          (filtered ? 'attendance.filtered_scope' : 'attendance.overview_scope')
              .tr(),
          style: t.small.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: HodorColors.onHeroMuted)),
    ]);
  }
}
