import 'package:hodour/src/imports/imports.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/attendance_model.dart';

class AttendanceTimePair extends StatelessWidget {
  const AttendanceTimePair({super.key, required this.record});
  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    final muted = context.hodor.muted;
    Widget time(String label, DateTime? value, String icon) => Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            HodorIcon(icon, size: 20, color: HodorColors.sky),
            const SizedBox(width: 8),
            Expanded(
                child: Text(label.tr(),
                    style: t.value.copyWith(fontSize: 15, color: muted))),
          ]),
          const SizedBox(height: 8),
          Text(
              value == null
                  ? 'attendance.open'.tr()
                  : attendanceClock(value, record.timezone),
              semanticsLabel: value == null
                  ? 'attendance.open'.tr()
                  : attendanceTime(value, record.timezone),
              style: t.value.copyWith(
                  fontSize: 21,
                  letterSpacing: .6,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        time('attendance.arrival', record.checkIn, 'login'),
        const SizedBox(width: 16),
        time('attendance.departure', record.checkOut, 'logout'),
      ]),
      const SizedBox(height: 12),
      Text(record.timezone, style: t.body.copyWith(color: muted)),
    ]);
  }
}

String attendanceTime(DateTime timestamp, String timezone) {
  try {
    return DateFormat('yyyy-MM-dd HH:mm')
        .format(tz.TZDateTime.from(timestamp, tz.getLocation(timezone)));
  } on tz.LocationNotFoundException {
    return '${DateFormat('yyyy-MM-dd HH:mm').format(timestamp.toUtc())} UTC';
  }
}

String attendanceClock(DateTime timestamp, String timezone) {
  try {
    return DateFormat('HH:mm:ss')
        .format(tz.TZDateTime.from(timestamp, tz.getLocation(timezone)));
  } on tz.LocationNotFoundException {
    return '${DateFormat('HH:mm:ss').format(timestamp.toUtc())} UTC';
  }
}

String attendanceStatus(String? status) => switch (status) {
      'On time' => 'attendance.on_time'.tr(),
      'Late' => 'attendance.late'.tr(),
      'Not scheduled' => 'attendance.not_scheduled'.tr(),
      'Missing check-out' => 'attendance.missing_checkout'.tr(),
      _ => status ?? '',
    };
