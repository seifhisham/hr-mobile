import 'package:hodour/src/imports/imports.dart';
import '../../data/models/user_model.dart';
import '../../shared/widgets/privacy_policy_button.dart';
import '../notifications/notification_button.dart';
import '../auth/providers/session_provider.dart';
import '../auth/providers/auth_provider.dart';
import 'biometric_setting.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});
  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(sessionProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final user = session.userOrNull;
    final action = ref.watch(authControllerProvider);
    if (user == null) return const SizedBox.shrink();
    final employee = user.employee;
    final schedule = user.schedule;
    final t = context.hodorText;
    var block = 0;

    // Profile tiles in a two-column grid.
    final tiles = <(String, String, String)>[
      ('building', 'account.company', user.companyName),
      if (user.workspace case final workspace?)
        ('hash', 'auth.company_code', workspace),
      ('globe', 'account.timezone', user.timezone),
      ('calendar', 'account.today', user.today),
    ];

    return AppScaffold(
      body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
              onRefresh: () async {
                if (!ref.read(authControllerProvider).isLoading) {
                  await ref.read(sessionProvider.notifier).refresh();
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                    HodorSize.screenH,
                    16,
                    HodorSize.screenH,
                    HodorSize.navClearance +
                        MediaQuery.paddingOf(context).bottom),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (session
                          case SessionAuthenticated(
                            profileRefresh: RequestFailure(:final failure)
                          )) ...[
                        Text(
                            '${'account.profile_stale'.tr()} ${failure.message}',
                            style: t.small),
                        const SizedBox(height: 10),
                      ],
                      Row(children: [
                        Expanded(
                            child: Semantics(
                                header: true,
                                child:
                                    Text('account.title'.tr(), style: t.h1))),
                        const NotificationButton(dotBadge: true),
                      ]).riseIn(block++),
                      const SizedBox(height: 20),
                      _IdCard(user: user).riseIn(block++),
                      const SizedBox(height: HodorSize.sectionTop),
                      HodorSectionTitle('design.your_profile'.tr())
                          .riseIn(block++),
                      const SizedBox(height: 14),
                      GlassCard(
                        blur: false,
                        radius: HodorSize.rTile,
                        padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
                        child: Row(children: [
                          const IconChip('mail', size: 50),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('auth.email'.tr(), style: t.label),
                                  const SizedBox(height: 3),
                                  SelectableText(user.email,
                                      style: t.value.copyWith(fontSize: 16)),
                                ]),
                          ),
                        ]),
                      ).riseIn(0, item: true),
                      const SizedBox(height: 12),
                      _TileGrid(children: [
                        for (final (i, (icon, label, value)) in tiles.indexed)
                          HodorInfoTile(
                                  icon: icon,
                                  label: label.tr(),
                                  value: value,
                                  phase: Duration(
                                      milliseconds: i.isEven ? 0 : 1200))
                              .riseIn(i + 1, item: true),
                      ]),
                      if (employee != null) ...[
                        const SizedBox(height: HodorSize.sectionTop),
                        HodorSectionTitle('account.schedule'.tr(),
                                icon: 'calendarGrid')
                            .riseIn(block++),
                        const SizedBox(height: 14),
                        if (schedule == null)
                          GlassCard(
                              blur: false,
                              child: Text('account.no_schedule'.tr(),
                                  style: t.body))
                        else
                          _ScheduleCard(
                                  schedule: schedule, timezone: user.timezone)
                              .riseIn(block++),
                      ],
                      const SizedBox(height: HodorSize.sectionTop),
                      GlassCard(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(children: [
                          const BiometricSetting(),
                          const _RowDivider(),
                          HodorListRow(
                              icon: 'lock',
                              title: 'account.change_password'.tr(),
                              onTap: action.isLoading
                                  ? null
                                  : () => context.pushNamed('changePassword')),
                          const _RowDivider(),
                          const PrivacyPolicyButton(row: true),
                          const _RowDivider(),
                          HodorListRow(
                              icon: 'logout',
                              title: 'account.sign_out'.tr(),
                              danger: true,
                              trailing: action.isLoading
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : null,
                              onTap: action.isLoading
                                  ? null
                                  : () => ref
                                      .read(authControllerProvider.notifier)
                                      .logout()),
                        ]),
                      ).riseIn(block++),
                    ]),
              ))),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();
  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16), child: HodorDivider());
}

/// Two equal columns; rows share the height of their tallest tile.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          child,
        ],
      ]);
    }
    return Column(children: [
      for (var i = 0; i < children.length; i += 2) ...[
        if (i > 0) const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: children[i]),
            const SizedBox(width: 12),
            Expanded(
                child: i + 1 < children.length
                    ? children[i + 1]
                    : const SizedBox.shrink()),
          ]),
        ),
      ],
    ]);
  }
}

/// "Employment details" ID card with the fingerprint watermark.
class _IdCard extends StatelessWidget {
  const _IdCard({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    final employee = user.employee;
    Widget field(String label, String value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.tr(),
                style: t.label
                    .copyWith(fontSize: 13, color: HodorColors.onHeroMuted)),
            const SizedBox(height: 4),
            SelectableText(value,
                style: t.value.copyWith(
                    fontSize: 16.5,
                    color: HodorColors.onHero,
                    letterSpacing: .4)),
          ],
        );

    return GlassCard.idCard(
      padding: EdgeInsets.zero,
      child: Stack(children: [
        // Large fingerprint watermark in the bottom corner.
        PositionedDirectional(
          end: -30,
          bottom: -30,
          child: HodorIcon('fp',
              size: 190, color: Colors.white.withValues(alpha: .13)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('account.employment'.tr().toUpperCase(),
                    style: t.label.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: Colors.white.withValues(alpha: .82))),
              ),
              if (employee != null)
                HodorBadge(
                    label: (employee.active
                            ? 'account.active'
                            : 'account.inactive')
                        .tr(),
                    tone:
                        employee.active ? HodorTone.active : HodorTone.neutral),
            ]),
            const SizedBox(height: 18),
            Row(children: [
              Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: HodorGradients.primary,
                  boxShadow: const [
                    BoxShadow(color: Color(0x8000B4FF), blurRadius: 18)
                  ],
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: const Color(0xFF061033),
                  ),
                  alignment: Alignment.center,
                  child: const HodorIcon('user',
                      size: 34, color: HodorColors.cyan),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: t.name.copyWith(color: HodorColors.onHero)),
                      const SizedBox(height: 6),
                      Text(employee?.jobTitle ?? user.companyName,
                          style: t.value.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: HodorColors.onHeroMuted)),
                    ]),
              ),
            ]),
            const SizedBox(height: 22),
            const HodorDivider(dashed: true, onBlue: true),
            const SizedBox(height: 18),
            if (employee == null)
              Text('account.no_employee'.tr(),
                  style: t.body.copyWith(color: HodorColors.onHeroMuted))
            else ...[
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: field(
                        'account.employee_number', employee.employeeNumber)),
                const SizedBox(width: 14),
                Expanded(
                    child: field('account.department', employee.department)),
              ]),
              const SizedBox(height: 16),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: field('account.national_id', employee.nationalId)),
                const SizedBox(width: 14),
                Expanded(
                    child: field('account.start_date', employee.startDate)),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Schedule name, shift bar, workday pills and grace period.
class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule, required this.timezone});
  final WorkSchedule schedule;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final animate = !context.reduceMotion;
    final locale = context.locale.toString();
    // 2023-01-01 was a Sunday; day 0 is Sunday in the schedule data.
    String shortDay(int day) =>
        DateFormat.E(locale).format(DateTime(2023, 1, 1 + day));

    Widget bar = SizedBox(
      height: 22,
      child: Stack(alignment: Alignment.center, children: [
        Container(
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: HodorGradients.primary,
            boxShadow: const [
              BoxShadow(color: Color(0x8000B4FF), blurRadius: 12)
            ],
          ),
        ),
        const Align(
            alignment: AlignmentDirectional.centerStart, child: _Knob()),
        const Align(alignment: AlignmentDirectional.centerEnd, child: _Knob()),
      ]),
    );
    if (animate) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      bar = bar.animate().custom(
          delay: const Duration(milliseconds: 500),
          duration: const Duration(milliseconds: 1300),
          curve: HodorMotion.riseCurve,
          builder: (context, v, child) => ClipRect(
              clipper: _RevealClipper(v, fromRight: rtl), child: child));
    }

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('account.schedule'.tr(),
                  style: t.label.copyWith(fontSize: 13)),
              const SizedBox(height: 4),
              GradientText(schedule.name,
                  style: t.h2.copyWith(fontSize: 24, height: 1.2)),
            ]),
          ),
          const IconChip('calendar', size: 52),
        ]),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: p.isDark
                ? const Color(0x66040714)
                : Colors.white.withValues(alpha: .7),
            border: Border.all(color: p.fieldBorder),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('account.hours'.tr(), style: t.label.copyWith(fontSize: 13)),
            const SizedBox(height: 12),
            bar,
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(schedule.start,
                      style: t.bigNumber.copyWith(fontSize: 28)),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(timezone,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.small.copyWith(color: p.muted, fontSize: 13)),
                ),
              ),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(schedule.end,
                      style: t.bigNumber.copyWith(fontSize: 28)),
                ),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        Text('account.days'.tr(), style: t.label.copyWith(fontSize: 13)),
        const SizedBox(height: 10),
        Semantics(
          label: schedule.days.map((day) => 'account.day_$day'.tr()).join(', '),
          excludeSemantics: true,
          child: Row(children: [
            for (var day = 0; day < 7; day++) ...[
              if (day > 0) const SizedBox(width: 6),
              Expanded(
                  child: _DayPill(
                      short: shortDay(day),
                      on: schedule.days.contains(day),
                      index: day,
                      animate: animate)),
            ],
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 18, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: HodorColors.sky.withValues(alpha: .06),
            border: Border.all(color: HodorColors.sky.withValues(alpha: .22)),
          ),
          child: Row(children: [
            const IconChip('clock', size: 44, breathe: false),
            const SizedBox(width: 10),
            Expanded(
                child: Text('account.grace'.tr(),
                    style: t.value.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: p.muted))),
            GradientText(
                'account.grace_value'
                    .tr(args: [schedule.graceMinutes.toString()]),
                style: t.value.copyWith(fontSize: 18)),
          ]),
        ),
      ]),
    );
  }
}

class _Knob extends StatelessWidget {
  const _Knob();
  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: HodorColors.sky, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x9900D8FF), blurRadius: 10)
          ],
        ),
      );
}

class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.progress, {this.fromRight = false});
  final double progress;
  final bool fromRight;

  @override
  Rect getClip(Size size) {
    final w = size.width * progress.clamp(0, 1);
    return fromRight
        ? Rect.fromLTWH(size.width - w, -20, w, size.height + 40)
        : Rect.fromLTWH(0, -20, w, size.height + 40);
  }

  @override
  bool shouldReclip(_RevealClipper old) =>
      old.progress != progress || old.fromRight != fromRight;
}

class _DayPill extends StatelessWidget {
  const _DayPill(
      {required this.short,
      required this.on,
      required this.index,
      required this.animate});
  final String short;
  final bool on;
  final int index;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final fg = on ? Colors.white : p.dim;
    Widget pill = Container(
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: on ? HodorGradients.primary : null,
        color: on ? null : p.text.withValues(alpha: .04),
        border: Border.all(
            color: on
                ? Colors.white.withValues(alpha: .3)
                : p.text.withValues(alpha: .08)),
        boxShadow: on
            ? const [BoxShadow(color: Color(0x5900B4FF), blurRadius: 12)]
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(short.characters.first.toUpperCase(),
                style: t.value.copyWith(fontSize: 15, color: fg)),
            Text(short,
                style: t.small.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: fg)),
          ]),
        ),
      ),
    );
    if (animate) {
      final delay = Duration(milliseconds: 600 + 60 * index);
      const d = Duration(milliseconds: 500);
      pill = pill
          .animate()
          .scaleXY(
              delay: delay,
              begin: .6,
              end: 1,
              duration: d,
              curve: HodorMotion.popCurve)
          .fadeIn(delay: delay, duration: d);
    }
    return pill;
  }
}
