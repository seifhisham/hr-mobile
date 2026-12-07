import 'package:hodour/src/imports/imports.dart';
import '../auth/providers/session_provider.dart';
import '../attendance/attendance_summary.dart';
import '../attendance/attendance_provider.dart';
import '../attendance/attendance_monitoring.dart';
import '../requests/requests_provider.dart';
import '../sales/sales_provider.dart';
import 'home_header.dart';
import 'home_attention.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.userOrNull;
    if (user == null) return const SizedBox.shrink();
    final salesAccess = user.employee == null
        ? accessValue(ref.watch(salesAccessProvider))
        : null;
    final t = context.hodorText;
    return AppScaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            if (user.employee == null) return;
            await Future.wait([
              ref.read(attendanceProvider.notifier).refresh(),
              ref.read(managedRequestsProvider.notifier).refresh(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                HodorSize.screenH,
                12,
                HodorSize.screenH,
                HodorSize.navClearance + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeader(
                    user: user,
                    child: user.employee == null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                                Text('account.no_employee'.tr(), style: t.body),
                                if (salesAccess?.canReview ?? false)
                                  AppTextButton(
                                      label: 'sales.team_title'.tr(),
                                      onPressed: () =>
                                          context.pushNamed('teamSales')),
                              ])
                        : const AttendanceSummary()),
                const AttendanceLocationStatus().riseIn(2),
                if (session
                    case SessionAuthenticated(
                      profileRefresh: RequestFailure(:final failure)
                    )) ...[
                  const SizedBox(height: 12),
                  Text('${'account.profile_stale'.tr()} ${failure.message}',
                      style: t.small),
                ],
                if (user.employee != null) ...[
                  const SizedBox(height: HodorSize.sectionTop),
                  const HomeAttention().riseIn(3),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
