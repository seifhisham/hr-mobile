import 'package:hodour/src/imports/imports.dart';
import '../../data/models/sales_activity.dart';
import '../notifications/notification_button.dart';

/// Page title with the app-wide shortcuts; no decorative logo tile.
class SalesPageHeading extends StatelessWidget {
  const SalesPageHeading({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Semantics(
                header: true,
                child: Text('sales.title'.tr(), style: context.hodorText.h1))),
        const NotificationButton(dotBadge: true),
      ]);
}

/// Keeps secondary controls out of the main task while preserving their context.
class SalesDisclosure extends StatefulWidget {
  const SalesDisclosure(
      {super.key,
      required this.title,
      required this.child,
      this.initiallyExpanded = false});
  final String title;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<SalesDisclosure> createState() => _SalesDisclosureState();
}

class _SalesDisclosureState extends State<SalesDisclosure> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final content = _expanded
        ? Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm), child: widget.child)
        : const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          button: true,
          child: GlassCard(
            blur: false,
            radius: HodorSize.rTile,
            padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(children: [
              Expanded(
                  child: GradientText(widget.title,
                      style: context.hodorText.value.copyWith(fontSize: 17))),
              const SizedBox(width: 10),
              AnimatedRotation(
                turns: _expanded ? .5 : 0,
                duration:
                    context.reduceMotion ? Duration.zero : AppDurations.fast,
                child:
                    const HodorIcon('chev', size: 22, color: HodorColors.sky),
              ),
            ]),
          ),
        ),
        if (MediaQuery.disableAnimationsOf(context))
          content
        else
          AnimatedSize(
            duration: AppDurations.quick,
            curve: AppCurves.standard,
            alignment: AlignmentDirectional.topStart,
            child: content,
          ),
      ],
    );
  }
}

/// Previous / current / next month in one glass pill.
class SalesMonthBar extends StatelessWidget {
  const SalesMonthBar({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.onChoose,
  });
  final String label;
  final VoidCallback onPrevious, onNext, onChoose;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    Widget arrow(String icon, String tooltip, VoidCallback onTap) => Tooltip(
          message: tooltip,
          excludeFromSemantics: true,
          child: Semantics(
            button: true,
            label: tooltip,
            excludeSemantics: true,
            child: HodorPressable(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: SizedBox.square(
                  dimension: 48,
                  child:
                      Center(child: HodorIcon(icon, size: 22, color: p.text))),
            ),
          ),
        );
    return GlassCard(
      radius: 30,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(children: [
        arrow('chevL', 'sales.previous_month'.tr(), onPrevious),
        Expanded(
            child: Semantics(
                button: true,
                hint: 'sales.reporting_month'.tr(),
                child: HodorPressable(
                  onTap: onChoose,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: GradientText(label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: context.hodorText.h2.copyWith(fontSize: 21)),
                  ),
                ))),
        arrow('chevR', 'sales.next_month'.tr(), onNext),
      ]),
    );
  }
}

/// The month at a glance: four numbers, no paragraphs. Awaiting and
/// returned tiles open the matching part of the history.
class SalesOverview extends StatelessWidget {
  const SalesOverview(
      {super.key, required this.row, this.team = false, this.onShowStatus});
  final SalesPerformance row;
  final bool team;
  final ValueChanged<String>? onShowStatus;

  @override
  Widget build(BuildContext context) => GlassCard(
        radius: 30,
        padding: const EdgeInsets.all(14),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (team) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
              child: Text(row.employeeName, style: context.hodorText.value),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 12),
              child: Text(row.employeeNumber, style: context.hodorText.small),
            ),
          ],
          LayoutBuilder(builder: (context, constraints) {
            final single = constraints.maxWidth < 260 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.4;
            const gap = 12.0;
            Widget tile(String label, int value,
                    {String? status, _Tone tone = _Tone.neutral}) =>
                _StatTile(
                    label: label,
                    value: value,
                    tone: value > 0 ? tone : _Tone.neutral,
                    onTap: status == null || value == 0 || onShowStatus == null
                        ? null
                        : () => onShowStatus!(status));
            final tiles = [
              tile('sales.meeting_total'.tr(), row.meetingTotal),
              tile('sales.deals'.tr(), row.deals),
              tile('sales.awaiting_review'.tr(), row.pending,
                  status: 'pending', tone: _Tone.waiting),
              tile('sales.returned_short'.tr(), row.returned,
                  status: 'returned', tone: _Tone.attention),
            ];
            // Tiles in a row share one height, however many lines their
            // labels need, so no box looks shorter or offset from its
            // neighbour.
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (single)
                    for (var i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(height: gap),
                      tiles[i],
                    ]
                  else
                    for (var i = 0; i < tiles.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: gap),
                      IntrinsicHeight(
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                            Expanded(child: tiles[i]),
                            const SizedBox(width: gap),
                            Expanded(child: tiles[i + 1]),
                          ])),
                    ],
                ]);
          }),
        ]),
      );
}

enum _Tone { neutral, waiting, attention }

class _StatTile extends StatelessWidget {
  const _StatTile(
      {required this.label,
      required this.value,
      required this.tone,
      this.onTap});
  final String label;
  final int value;
  final _Tone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final t = context.hodorText;
    final r = BorderRadius.circular(22);
    final (tint, border) = switch (tone) {
      _Tone.attention => (HodorColors.dangerBg, HodorColors.dangerBorder),
      _Tone.waiting => (HodorColors.lateBg, HodorColors.lateBorder),
      _Tone.neutral => (null, p.glassBorder),
    };
    final number =
        Text('$value', style: t.bigNumber.copyWith(fontSize: 38, height: 1.1));
    return HodorPressable(
      onTap: onTap,
      borderRadius: r,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 14, 18),
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: tint == null ? p.glass : null,
          color: tint,
          border: Border.all(color: border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            switch (tone) {
              _Tone.neutral => GradientText('$value',
                  style: t.bigNumber.copyWith(fontSize: 38, height: 1.1)),
              _Tone.waiting => DefaultTextStyle.merge(
                  style: TextStyle(color: p.lateText), child: number),
              _Tone.attention => DefaultTextStyle.merge(
                  style: TextStyle(color: p.danger), child: number),
            },
            const Spacer(),
            if (onTap != null) HodorIcon('chevR', size: 18, color: p.muted),
          ]),
          const SizedBox(height: 8),
          Text(label,
              style: t.value.copyWith(
                  fontSize: 15, fontWeight: FontWeight.w700, height: 1.35)),
        ]),
      ),
    );
  }
}

/// A single-select row of chips (first option is usually "All").
class SalesFilterRow extends StatelessWidget {
  const SalesFilterRow(
      {super.key,
      required this.options,
      required this.selected,
      required this.onSelected});

  /// `null` value means "no filter".
  final List<(String?, String)> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => ShaderMask(
      // Fade the trailing edge so a cut-off chip reads as "scroll for more".
      shaderCallback: (bounds) => const LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0, .86, 1],
          ).createShader(bounds, textDirection: Directionality.of(context)),
      blendMode: BlendMode.dstIn,
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 6),
          clipBehavior: Clip.none,
          child: Row(children: [
            for (final (value, label) in options) ...[
              AppChip(
                  label: label,
                  selected: selected == value,
                  onSelected: (_) => onSelected(value)),
              const SizedBox(width: 10),
            ],
            const SizedBox(width: 24),
          ])));
}
