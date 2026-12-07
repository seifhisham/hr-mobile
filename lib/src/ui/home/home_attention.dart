import 'package:hodour/src/imports/imports.dart';
import '../auth/providers/session_provider.dart';
import '../attendance/attendance_provider.dart';
import '../requests/requests_provider.dart';
import '../requests/request_widgets.dart';

final homeAttentionProvider = Provider((ref) {
  final attendance = ref.watch(attendanceProvider);
  final managed = ref.watch(managedRequestsProvider);
  final employeeId =
      ref.watch(sessionProvider.select((s) => s.userOrNull?.employee?.id));
  final snapshot = attendance.snapshot;
  final missing = snapshot?.blockingOlderOpen ??
      (snapshot?.current?.status == 'Missing check-out' &&
              snapshot?.current?.checkOut == null &&
              !snapshot!.hasPendingForgottenCheckout(snapshot.current!)
          ? snapshot.current
          : null);
  final reviews = managed.items.where((item) => item.canReview(employeeId));
  final failed =
      attendance.data is RequestFailure || managed.data is RequestFailure;
  final loaded = attendance.data.isSuccess && managed.data.isSuccess;
  return (
    missing: missing,
    reviews: reviews.toList(),
    failed: failed,
    loaded: loaded
  );
});

class HomeAttention extends ConsumerStatefulWidget {
  const HomeAttention({super.key});
  @override
  ConsumerState<HomeAttention> createState() => _HomeAttentionState();
}

class _HomeAttentionState extends ConsumerState<HomeAttention>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(managedRequestsProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final attention = ref.watch(homeAttentionProvider);
    final missing = attention.missing;
    final reviews = attention.reviews;
    final failed = attention.failed;
    final loaded = attention.loaded;
    final t = context.hodorText;
    var i = 0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Text('design.needs_attention'.tr(),
                style: t.h2.copyWith(fontSize: 24)),
          )),
      const SizedBox(height: 14),
      if (failed)
        GlassCard(
            blur: false,
            radius: HodorSize.rTile,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('design.attention_unavailable'.tr(), style: t.body),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppTextButton(
                        label: 'design.attention_retry'.tr(),
                        onPressed: () {
                          ref.read(attendanceProvider.notifier).refresh();
                          ref.read(managedRequestsProvider.notifier).refresh();
                        }),
                  ),
                ]))
      else if (!loaded)
        GlassCard(
            blur: false,
            radius: HodorSize.rTile,
            child: Row(children: [
              const SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.4)),
              const SizedBox(width: 16),
              Expanded(
                  child: Text('design.attention_loading'.tr(), style: t.body)),
            ]))
      else ...[
        if (missing != null) ...[
          _item(
              context,
              'exitQ',
              'requests.types.forgotten_check_out'.tr(),
              missing.workDate,
              () => context.pushNamed('newRequest', queryParameters: {
                    'type': 'forgotten-check-out',
                    'attendanceId': missing.id,
                  })).riseIn(i++, item: true),
          const SizedBox(height: 12),
        ],
        for (final item in reviews) ...[
          _item(
              context,
              'calendarCheck',
              'design.review_request'.tr(),
              '${item.employeeName} · ${requestTypeLabel(item.type)}',
              () => context.pushNamed('managedRequestDetails',
                  pathParameters: {'id': item.id})).riseIn(i++, item: true),
          const SizedBox(height: 12),
        ],
        if (missing == null && reviews.isEmpty)
          GlassCard(
              blur: false,
              radius: HodorSize.rTile,
              padding: const EdgeInsets.fromLTRB(16, 18, 20, 18),
              child: Row(children: [
                const IconChip('checkCircle', size: 56),
                const SizedBox(width: 14),
                Expanded(
                    child: Text('design.attention_clear'.tr(),
                        style: t.value.copyWith(fontSize: 16.5, height: 1.4))),
              ])),
      ],
    ]);
  }

  Widget _item(BuildContext context, String icon, String title, String subtitle,
          VoidCallback onTap) =>
      GlassCard(
        blur: false,
        radius: HodorSize.rTile,
        padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
        onTap: onTap,
        child: Row(children: [
          IconChip(icon, size: 52),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.hodorText.value),
              const SizedBox(height: 4),
              Text(subtitle, style: context.hodorText.small),
            ],
          )),
          const SizedBox(width: 8),
          HodorIcon('chevR', size: 18, color: context.hodor.muted),
        ]),
      );
}
