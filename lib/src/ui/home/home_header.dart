import 'package:hodour/src/imports/imports.dart';
import '../../shared/widgets/app_logo.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/user_model.dart';
import '../notifications/notification_button.dart';
import '../attendance/attendance_provider.dart';
import '../attendance/attendance_record_widgets.dart' show attendanceTime;

/// Home hero card (company, bell, avatar, greeting, date) followed by the
/// glass attendance card that holds the shift, status and [child].
class HomeHeader extends ConsumerStatefulWidget {
  const HomeHeader({super.key, required this.user, this.child});
  final AppUser user;
  final Widget? child;
  @override
  ConsumerState<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends ConsumerState<HomeHeader> {
  @override
  void initState() {
    super.initState();
    tzdata.initializeTimeZones();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final snapshot =
        user.employee == null ? null : ref.watch(attendanceProvider).snapshot;
    final p = context.hodor;
    final t = context.hodorText;
    final name = user.employee?.name ?? user.name;
    final current = snapshot?.current;
    final schedule = current?.schedule ?? snapshot?.schedule;
    final working = current != null && current.checkOut == null;
    final status = switch (current) {
      null => 'attendance.not_checked_in_short',
      final record when record.checkOut != null => 'attendance.checked_out',
      _ => 'attendance.working',
    };
    final date = DateTime.tryParse(snapshot?.workDate ?? user.today);

    final hero = GlassCard.hero(
      padding: const EdgeInsets.fromLTRB(22, 20, 20, 26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x6600B4FF), blurRadius: 18)
              ],
            ),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: const AppLogo(size: 54)),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Text(user.companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      t.h2.copyWith(fontSize: 22, color: HodorColors.onHero))),
          const NotificationButton(onBlue: true, dotBadge: true),
          const SizedBox(width: 10),
          Semantics(
            label: 'account.title'.tr(),
            button: true,
            excludeSemantics: true,
            child: HodorPressable(
              onTap: () => context.goNamed('account'),
              borderRadius: BorderRadius.circular(30),
              child: _InitialsAvatar(initials: homeInitials(name)),
            ),
          ),
        ]),
        const SizedBox(height: 22),
        Semantics(
            header: true,
            child: Text(
                homeGreeting(DateTime.now(), user.timezone).tr(namedArgs: {
                  'name': name.trim().split(RegExp(r'\s+')).first
                }),
                style: t.h1.copyWith(
                    fontSize: 30, height: 1.2, color: HodorColors.onHero))),
        if (date != null) ...[
          const SizedBox(height: 8),
          Text(
              DateFormat('EEEE, d MMMM', context.locale.toString())
                  .format(date),
              semanticsLabel: snapshot?.workDate ?? user.today,
              style: t.value
                  .copyWith(fontSize: 16, color: HodorColors.onHeroMuted)),
        ],
      ]),
    );

    final card = GlassCard(
      key: const ValueKey('home-attendance-card'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (schedule != null) ...[
            IntrinsicHeight(
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                const IconChip('calendar', size: 50),
                const SizedBox(width: 10),
                Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('home.assigned_shift'.tr(),
                            style: t.label.copyWith(fontSize: 13)),
                        const SizedBox(height: 4),
                        Text('${schedule.start} – ${schedule.end}',
                            semanticsLabel:
                                '${schedule.name}: ${schedule.start} – ${schedule.end}',
                            style: t.value.copyWith(
                                fontSize: 17,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ])),
                      ],
                    )),
                Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: p.text.withValues(alpha: .12)),
                Expanded(
                    flex: 5,
                    child: Row(children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: working ? HodorColors.cyan : p.muted,
                          border: Border.all(
                              color: p.text.withValues(alpha: .2), width: 2),
                          boxShadow: working
                              ? const [
                                  BoxShadow(
                                      color: HodorColors.cyan, blurRadius: 10)
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(status.tr(), style: t.value),
                            if (working)
                              Text(
                                  'home.checked_in'.tr(namedArgs: {
                                    'time': attendanceTime(
                                            current.checkIn, current.timezone)
                                        .split(' ')
                                        .skip(1)
                                        .join(' ')
                                  }),
                                  style: t.small.copyWith(color: p.muted)),
                          ])),
                    ])),
              ]),
            ),
            const SizedBox(height: 20),
          ],
          if (widget.child != null) widget.child!,
        ],
      ),
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      hero.riseIn(0),
      const SizedBox(height: HodorSize.gap),
      card.riseIn(1),
      const SizedBox(height: HodorSize.gap),
    ]);
  }
}

/// Initials in a dark disc with a gradient ring.
class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials});
  final String initials;

  @override
  Widget build(BuildContext context) => Container(
        width: 52,
        height: 52,
        padding: const EdgeInsets.all(2.5),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: HodorGradients.primary,
          boxShadow: [BoxShadow(color: Color(0x6600B4FF), blurRadius: 16)],
        ),
        child: Container(
          decoration: const BoxDecoration(
              shape: BoxShape.circle, color: Color(0xFF061033)),
          alignment: Alignment.center,
          child: Text(initials.toUpperCase(),
              style: context.hodorText.h2
                  .copyWith(fontSize: 18, color: Colors.white)),
        ),
      );
}

String homeInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first)
    .join();

String homeGreeting(DateTime now, String timezone) {
  late final DateTime local;
  try {
    local = tz.TZDateTime.from(now, tz.getLocation(timezone));
  } on tz.LocationNotFoundException {
    local = now.toUtc();
  }
  return switch (local.hour) {
    < 12 => 'home.good_morning',
    < 18 => 'home.good_afternoon',
    _ => 'home.good_evening',
  };
}
