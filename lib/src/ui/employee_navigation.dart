import 'package:hodour/src/imports/imports.dart';
import 'notifications/notification_button.dart';
import 'auth/providers/session_provider.dart';
import 'admin/admin_dashboard_provider.dart';

/// Bottom navigation for the workspace shell. Tabs depend on the account:
/// admins get the company dashboard, employees with a profile get sales.
/// Home is the raised centre button; the rest split around it.
class EmployeeNavigation extends ConsumerWidget {
  const EmployeeNavigation({super.key, required this.location});

  /// Current shell path, used to highlight the active tab.
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasEmployee = ref
        .watch(sessionProvider.select((s) => s.userOrNull?.employee != null));
    final isAdmin = ref.watch(isAdminProvider);
    final tabs = <(String, String, HodorNavItem)>[
      (
        'home',
        AppRoutes.home,
        HodorNavItem(label: 'home.home_title'.tr(), icon: 'home')
      ),
      (
        'attendance',
        AppRoutes.attendance,
        HodorNavItem(label: 'attendance.nav_label'.tr(), icon: 'calendarGrid')
      ),
      (
        'requests',
        AppRoutes.requests,
        HodorNavItem(label: 'requests.title'.tr(), icon: 'file')
      ),
      if (isAdmin)
        (
          'adminDashboard',
          AppRoutes.adminDashboard,
          HodorNavItem(label: 'admin.nav_label'.tr(), icon: 'building')
        ),
      (
        'account',
        AppRoutes.account,
        HodorNavItem(label: 'account.title'.tr(), icon: 'user')
      ),
      if (hasEmployee)
        (
          'sales',
          AppRoutes.sales,
          HodorNavItem(label: 'sales.title'.tr(), icon: 'trend')
        ),
    ];
    final current = tabs.indexWhere((tab) => tab.$2 == location);
    return HodorNavBar(
      featuredIndex: 0,
      currentIndex: current < 0 ? 0 : current,
      onTap: (value) => context.goNamed(tabs[value].$1),
      items: [for (final tab in tabs) tab.$3],
    );
  }
}

/// Hero header used by secondary pages (notifications, reviews, admin,
/// change password): icon chip, theme + bell, title and subtitle.
class EmployeeHeading extends StatelessWidget {
  const EmployeeHeading(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      this.chipIcon});
  final String title, subtitle;
  final IconData icon;

  /// HODOR asset icon for the chip; falls back to [icon] in a gradient tile.
  final String? chipIcon;

  @override
  Widget build(BuildContext context) {
    final t = context.hodorText;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.lg),
      child: GlassCard.hero(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (chipIcon != null)
              IconChip(chipIcon!, size: 48)
            else
              ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: HodorGradients.chip,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: const Color(0x59FFFFFF), width: .8),
                    boxShadow: const [
                      BoxShadow(color: Color(0x8000B4FF), blurRadius: 14)
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
              ),
            const Spacer(),
            const NotificationButton(onBlue: true, dotBadge: true),
          ]),
          const SizedBox(height: 18),
          Semantics(
              header: true,
              child: Text(title,
                  style:
                      t.h1.copyWith(fontSize: 28, color: HodorColors.onHero))),
          const SizedBox(height: 6),
          Text(subtitle,
              style: t.body.copyWith(color: HodorColors.onHeroMuted)),
        ]),
      ),
    );
  }
}
