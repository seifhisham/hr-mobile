import 'package:hodour/src/imports/imports.dart';
import '../auth/providers/session_provider.dart';
import '../../data/models/employee_request.dart';
import 'requests_provider.dart';
import 'request_detail_widgets.dart';
import 'request_widgets.dart';

class RequestsScreen extends ConsumerStatefulWidget {
  const RequestsScreen({super.key});
  @override
  ConsumerState<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.item});
  final EmployeeRequest item;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final tone = switch (item.status) {
      'approved' => HodorTone.success,
      'rejected' => HodorTone.danger,
      'pending' => HodorTone.late,
      _ => HodorTone.neutral,
    };
    final days = requestDayCount(item.from, item.to);
    void open() =>
        context.pushNamed('requestDetails', pathParameters: {'id': item.id});
    return GlassCard(
        blur: false,
        radius: HodorSize.rTile,
        onTap: open,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconChip(requestTypeAsset(item.type), size: 50),
            const SizedBox(width: 10),
            Expanded(
                child: Text(requestTypeLabel(item.type),
                    style: t.value.copyWith(fontSize: 16.5))),
            const SizedBox(width: 8),
            Flexible(
                child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: HodorBadge(
                        label: requestStatusLabel(item.status), tone: tone))),
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const HodorIcon('calendar', size: 18, color: HodorColors.sky),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
                    item.from == null
                        ? 'requests.departure_request'.tr()
                        : item.from == item.to
                            ? item.from!
                            : '${item.from} – ${item.to}'
                                '${days == null ? '' : ' · ${requestDaysLabel(days)}'}',
                    style: t.value.copyWith(fontSize: 14.5))),
          ]),
          if (item.reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(item.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.body.copyWith(color: p.muted)),
          ],
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child:
                AppTextButton(label: 'requests.details'.tr(), onPressed: open),
          ),
        ]));
  }
}

class _RequestsScreenState extends ConsumerState<RequestsScreen>
    with WidgetsBindingObserver {
  String? _status, _type;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(requestsProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(requestsProvider.notifier).refresh();
    }
  }

  List<EmployeeRequest> _filtered(RequestsState state) =>
      filterRequests(state.items, status: _status, type: _type);
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(requestsProvider);
    final managed = ref.watch(managedRequestsProvider);
    final employee =
        ref.watch(sessionProvider.select((s) => s.userOrNull?.employee));
    final p = context.hodor;
    final t = context.hodorText;
    final locked = state.busy || state.pending != null;
    final items = _filtered(state);
    var block = 0;

    final filters = GlassCard(
        radius: 26,
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (context, c) {
            final status = AppDropdown<String>(
                label: 'requests.status_filter'.tr(),
                value: _status ?? '',
                items: [
                  AppDropdownItem(
                      value: '', label: 'requests.all_statuses'.tr()),
                  for (final status in requestStatuses)
                    AppDropdownItem(
                        value: status, label: requestStatusLabel(status))
                ],
                onChanged: (value) =>
                    setState(() => _status = value == '' ? null : value));
            final type = AppDropdown<String>(
                label: 'requests.type'.tr(),
                value: _type ?? '',
                items: [
                  AppDropdownItem(value: '', label: 'requests.all_types'.tr()),
                  for (final type in requestTypes)
                    AppDropdownItem(value: type, label: requestTypeLabel(type))
                ],
                onChanged: (value) =>
                    setState(() => _type = value == '' ? null : value));
            // Side by side when there's room, stacked for large text.
            if (c.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.4) {
              return Column(
                  children: [status, const SizedBox(height: 14), type]);
            }
            return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: status),
              const SizedBox(width: 14),
              Expanded(child: type),
            ]);
          }),
          const SizedBox(height: 18),
          const HodorDivider(),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
                onPressed: () => setState(() {
                      _status = null;
                      _type = null;
                    }),
                child: Text('requests.clear_filters'.tr(),
                    style: t.link.copyWith(fontSize: 16))),
          ),
        ]));

    return AppScaffold(
        body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
                onRefresh: () => ref.read(requestsProvider.notifier).refresh(),
                child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                        HodorSize.screenH,
                        20,
                        HodorSize.screenH,
                        HodorSize.navClearance +
                            MediaQuery.paddingOf(context).bottom),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                                  header: true,
                                  child:
                                      Text('requests.title'.tr(), style: t.h1))
                              .riseIn(block++),
                          const SizedBox(height: 8),
                          Text('design.requests_hint'.tr(),
                                  style: t.body.copyWith(fontSize: 15.5))
                              .riseIn(block++),
                          if (employee != null) ...[
                            const SizedBox(height: 22),
                            GradientButton(
                                    label: 'requests.new'.tr(),
                                    icon: 'plus',
                                    fontSize: 17,
                                    onPressed: locked
                                        ? null
                                        : () => context.pushNamed('newRequest'))
                                .riseIn(block++),
                          ],
                          const SizedBox(height: HodorSize.sectionTop),
                          if (employee == null)
                            Text('account.no_employee'.tr(), style: t.body)
                          else ...[
                            HodorSectionTitle('requests.type'.tr())
                                .riseIn(block++),
                            const SizedBox(height: 14),
                            RequestTypeCards(
                                    onSelected: locked
                                        ? null
                                        : (type) => context.pushNamed(
                                            'newRequest',
                                            queryParameters: {'type': type}))
                                .riseIn(block++),
                            if (managed.items.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              GlassCard(
                                blur: false,
                                radius: HodorSize.rTile,
                                padding: EdgeInsets.zero,
                                child: HodorListRow(
                                    icon: 'calendarCheck',
                                    title: 'notifications.department'.tr(),
                                    onTap: () =>
                                        context.pushNamed('departmentReviews')),
                              ),
                            ],
                            const SizedBox(height: HodorSize.gap),
                            filters.riseIn(block++),
                            const SizedBox(height: HodorSize.gap),
                            RequestFeedback(state: state),
                            if (state.data.isLoading &&
                                state.previousItems == null)
                              const Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Center(
                                      child: CircularProgressIndicator())),
                            if (state.data case RequestFailure(:final failure))
                              Text(failure.message,
                                  style: t.small.copyWith(color: p.danger)),
                            if (state.data
                                    is RequestSuccess<List<EmployeeRequest>> &&
                                items.isEmpty)
                              GlassCard(
                                  padding:
                                      const EdgeInsets.fromLTRB(24, 30, 24, 34),
                                  child: Column(children: [
                                    const IconChip('inbox', size: 72),
                                    const SizedBox(height: 18),
                                    Text(
                                        (state.items.isEmpty
                                                ? 'requests.empty'
                                                : 'requests.no_matches')
                                            .tr(),
                                        textAlign: TextAlign.center,
                                        style: t.value.copyWith(
                                            fontSize: 16.5,
                                            fontWeight: FontWeight.w600,
                                            height: 1.5,
                                            color: p.body)),
                                  ])).riseIn(block++),
                            for (final (i, item) in items.indexed) ...[
                              if (i > 0) const SizedBox(height: HodorSize.gap),
                              if (i < 6)
                                _RequestCard(item: item).riseIn(i, item: true)
                              else
                                _RequestCard(item: item),
                            ],
                          ],
                        ])))));
  }
}
