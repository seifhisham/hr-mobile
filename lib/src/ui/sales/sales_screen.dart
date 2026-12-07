import 'package:hodour/src/imports/imports.dart';
import '../../data/models/sales_activity.dart';
import '../auth/providers/session_provider.dart';
import 'sales_provider.dart';
import 'sales_widgets.dart';
import 'sales_dashboard_widgets.dart';

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key, this.team = false});
  final bool team;
  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  bool get team => widget.team;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(salesListProvider(team).notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider).userOrNull;
    final accessState = ref.watch(salesAccessProvider);
    final access = accessValue(accessState);
    final state = ref.watch(salesListProvider(team));
    final controller = ref.watch(salesListProvider(team).notifier);
    final dashboard = state.dashboard;
    final allowed =
        user != null && (team ? access.canReview : user.employee != null);
    final rows = dashboard?.performance
            .where((r) =>
                state.employeeId == null || r.employeeId == state.employeeId)
            .toList() ??
        [];
    final employeeChoices = <String, String>{
      for (final row in dashboard?.performance ?? <SalesPerformance>[])
        row.employeeId: '${row.employeeName} · ${row.employeeNumber}',
      for (final item in dashboard?.activities ?? <SalesActivity>[])
        item.employeeId: '${item.employeeName} · ${item.employeeNumber}',
    };
    return AppScaffold(
        appBar: team
            ? AppTopBar(
                title: 'sales.team_title'.tr(),
                titleWidget: Text('sales.team_title'.tr(),
                    style: context.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)))
            : null,
        body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
                onRefresh: () async {
                  await ref.read(salesAccessProvider.notifier).refresh();
                  await controller.refresh();
                },
                child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                        HodorSize.screenH,
                        16,
                        HodorSize.screenH,
                        (team ? 32 : HodorSize.navClearance) +
                            MediaQuery.paddingOf(context).bottom),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!team) ...[
                            const SalesPageHeading().riseIn(0),
                            const SizedBox(height: 20),
                          ],
                          if (team) ...[
                            SalesNotice(
                                text: 'sales.team_hint'.tr(),
                                icon: Icons.fact_check_outlined),
                            SizedBox(height: AppSpacing.md),
                          ],
                          if (accessState.isLoading)
                            const Center(child: CircularProgressIndicator()),
                          if (accessState
                              case RequestFailure(:final failure)) ...[
                            Text(failure.message,
                                style: TextStyle(color: context.colors.error)),
                            AppButton(
                                label: 'sales.refresh_access'.tr(),
                                variant: ButtonVariant.outline,
                                onPressed: () => ref
                                    .read(salesAccessProvider.notifier)
                                    .refresh()),
                          ],
                          if (!allowed)
                            Text((team
                                    ? 'sales.review_unavailable'
                                    : 'account.no_employee')
                                .tr()),
                          if (allowed) ...[
                            if (!team && access.canSubmit) ...[
                              GradientButton(
                                      label: 'sales.register'.tr(),
                                      icon: 'plus',
                                      fontSize: 17,
                                      onPressed: () =>
                                          context.pushNamed('newSalesActivity'))
                                  .riseIn(1),
                              const SizedBox(height: 6),
                            ],
                            if (!team &&
                                !access.canSubmit &&
                                accessState is RequestSuccess<SalesAccess>) ...[
                              SalesNotice(text: 'sales.read_only'.tr()),
                              SizedBox(height: AppSpacing.sm),
                            ],
                            if (!team && access.canReview) ...[
                              AppButton(
                                  label: 'sales.team_title'.tr(),
                                  variant: ButtonVariant.outline,
                                  onPressed: () =>
                                      context.pushNamed('teamSales')),
                              SizedBox(height: AppSpacing.sm),
                            ],
                            SizedBox(height: AppSpacing.sm),
                            SalesMonthBar(
                                key: const ValueKey('sales-month-bar'),
                                label: DateFormat.yMMMM(
                                        context.locale.toString())
                                    .format(
                                        DateTime.parse('${state.month}-01')),
                                onPrevious: () =>
                                    _moveMonth(controller, state, -1),
                                onNext: () => _moveMonth(controller, state, 1),
                                onChoose: () =>
                                    _chooseMonth(context, controller, state)),
                            SizedBox(height: AppSpacing.md),
                            if (team && employeeChoices.isNotEmpty) ...[
                              AppDropdown<String>(
                                  label: 'sales.employee_filter'.tr(),
                                  value: state.employeeId ?? '',
                                  items: [
                                    AppDropdownItem(
                                        value: '',
                                        label: 'sales.all_employees'.tr()),
                                    for (final entry in employeeChoices.entries)
                                      AppDropdownItem(
                                          value: entry.key, label: entry.value),
                                  ],
                                  onChanged: (value) => controller.filter(
                                      kind: state.kind,
                                      status: state.status,
                                      employeeId: value == '' ? null : value)),
                              SizedBox(height: AppSpacing.md),
                            ],
                            if (state.data.isLoading && dashboard == null)
                              const Center(child: CircularProgressIndicator()),
                            if (state.data case RequestFailure(:final failure))
                              Text(failure.message,
                                  style:
                                      TextStyle(color: context.colors.error)),
                            for (final row in team && state.employeeId == null
                                ? <SalesPerformance>[]
                                : rows) ...[
                              SalesOverview(
                                  row: row,
                                  team: team,
                                  onShowStatus: (status) => controller.filter(
                                      status: status,
                                      employeeId:
                                          team ? row.employeeId : null)),
                              SizedBox(height: AppSpacing.sm),
                            ],
                            if (dashboard != null && rows.isEmpty)
                              SalesNotice(text: 'sales.no_summary'.tr()),
                            if (rows.isNotEmpty)
                              SalesDisclosure(
                                  title: 'sales.results_details'.tr(),
                                  child: Column(children: [
                                    for (final row in rows) ...[
                                      SalesPerformanceCard(
                                          row: row, team: team),
                                      SizedBox(height: AppSpacing.md),
                                    ],
                                  ])),
                            const SizedBox(height: HodorSize.sectionTop),
                            SalesSectionHeading(
                                title: 'sales.activity_history'.tr()),
                            const SizedBox(height: 10),
                            SalesFilterRow(
                                options: [
                                  (null, 'sales.filter_all'.tr()),
                                  for (final status in salesStatuses)
                                    (status, salesStatusLabel(status)),
                                ],
                                selected: state.status,
                                onSelected: (value) => controller.filter(
                                    kind: state.kind,
                                    status: value,
                                    employeeId: state.employeeId)),
                            SizedBox(height: AppSpacing.xs),
                            SalesFilterRow(
                                options: [
                                  (null, 'sales.filter_all'.tr()),
                                  for (final kind in salesKinds)
                                    (kind, salesKindLabel(kind)),
                                ],
                                selected: state.kind,
                                onSelected: (value) => controller.filter(
                                    kind: value,
                                    status: state.status,
                                    employeeId: state.employeeId)),
                            if (dashboard != null &&
                                dashboard.activities.isEmpty)
                              AppEmptyState(
                                  icon: Icons.inbox_outlined,
                                  title: 'sales.empty'.tr(),
                                  subtitle: (state.kind != null ||
                                              state.status != null
                                          ? 'sales.empty_filtered_hint'
                                          : team
                                              ? 'sales.empty_team_hint'
                                              : access.canSubmit
                                                  ? 'sales.empty_hint'
                                                  : 'sales.empty_read_only_hint')
                                      .tr()),
                            for (final item in dashboard?.activities ??
                                <SalesActivity>[]) ...[
                              SizedBox(height: AppSpacing.md),
                              SalesActivityCard(
                                  item: item,
                                  team: team,
                                  onTap: () => context.pushNamed(
                                          'salesActivityDetails',
                                          pathParameters: {
                                            'id': item.id
                                          },
                                          queryParameters: {
                                            if (team) 'team': 'true'
                                          })),
                            ],
                          ],
                        ])))));
  }

  void _moveMonth(
      SalesListController controller, SalesListState state, int delta) {
    final date = DateTime.parse('${state.month}-01');
    final next = DateTime(date.year, date.month + delta);
    if (next.year < 1900 || next.year > 2100) return;
    controller.filter(
        month: DateFormat('yyyy-MM').format(next),
        kind: state.kind,
        status: state.status,
        employeeId: state.employeeId);
  }

  Future<void> _chooseMonth(BuildContext context,
      SalesListController controller, SalesListState state) async {
    final initial = DateTime.parse('${state.month}-01');
    var year = initial.year, month = initial.month;
    final date = await showDialog<DateTime>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
            builder: (dialogContext, update) => AlertDialog(
                  title: Text('sales.reporting_month'.tr()),
                  content: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AppDropdown<int>(
                        label: 'sales.year'.tr(),
                        value: year,
                        items: [
                          for (var value = 1900; value <= 2100; value++)
                            AppDropdownItem(value: value, label: '$value')
                        ],
                        onChanged: (value) {
                          if (value != null) update(() => year = value);
                        }),
                    SizedBox(height: AppSpacing.md),
                    AppDropdown<int>(
                        label: 'sales.month'.tr(),
                        value: month,
                        items: [
                          for (var value = 1; value <= 12; value++)
                            AppDropdownItem(
                                value: value,
                                label:
                                    DateFormat.MMMM(context.locale.toString())
                                        .format(DateTime(year, value)))
                        ],
                        onChanged: (value) {
                          if (value != null) update(() => month = value);
                        }),
                  ])),
                  actions: [
                    AppTextButton(
                        label: 'sales.cancel'.tr(),
                        onPressed: () => Navigator.of(dialogContext).pop()),
                    AppTextButton(
                        label: 'sales.confirm'.tr(),
                        onPressed: () => Navigator.of(dialogContext)
                            .pop(DateTime(year, month))),
                  ],
                )));
    if (date != null) {
      await controller.filter(
          month: DateFormat('yyyy-MM').format(date),
          kind: state.kind,
          status: state.status,
          employeeId: state.employeeId);
    }
  }
}
