import '../../../../../imports/imports.dart';

/// A selectable / deletable chip with Material and Cupertino styling.
///
/// Usage:
/// ```dart
/// AppChip(
///   label: 'Flutter',
///   selected: true,
///   onSelected: (v) => setState(() => selected = v),
///   onDeleted: () => removeTag('Flutter'),
/// )
/// ```
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.avatar,
    this.onDeleted,
    this.platform,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final Widget? avatar;
  final VoidCallback? onDeleted;
  final AppPlatformStyle? platform;

  @override
  Widget build(BuildContext context) {
    final useCupertino = platform != null
        ? platform == AppPlatformStyle.cupertino
        : context.isCupertinoUi;
    final cs = context.colors;

    if (!useCupertino) {
      if (onDeleted != null || onSelected == null) {
        return InputChip(
          label: Text(label),
          avatar: avatar,
          selected: selected,
          onSelected: onSelected,
          onDeleted: onDeleted,
          deleteIconColor: cs.onSurfaceVariant,
          selectedColor: cs.secondaryContainer,
          checkmarkColor: cs.onSecondaryContainer,
          shape: const RoundedRectangleBorder(borderRadius: AppBorders.full),
        );
      }

      return _HodorFilterChip(
          label: label,
          selected: selected,
          onTap: () => onSelected!(!selected));
    }

    final bg = selected ? cs.secondaryContainer : cs.surfaceContainerHighest;
    final fg = selected ? cs.onSecondaryContainer : cs.onSurface;

    return GestureDetector(
      onTap: onSelected == null ? null : () => onSelected!(!selected),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.decelerate,
        padding: EdgeInsets.only(
          left: avatar != null ? AppSpacing.xs : AppSpacing.md,
          right: onDeleted != null ? AppSpacing.xs : AppSpacing.md,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppBorders.full,
          border: Border.all(
            color: selected ? cs.secondary : cs.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatar != null) ...[
              SizedBox(
                width: 24.w,
                height: 24.h,
                child: ClipOval(child: avatar),
              ),
              SizedBox(width: AppSpacing.xs),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w500,
                fontSize: 13.sp,
              ),
            ),
            if (onDeleted != null) ...[
              SizedBox(width: AppSpacing.xs),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.square(28.w),
                onPressed: onDeleted,
                child: Icon(
                  CupertinoIcons.clear_circled_solid,
                  size: 18.sp,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// HODOR filter chip (spec §5.10): glass pill; when selected, a gradient
/// border, cyan check and glow.
class _HodorFilterChip extends StatelessWidget {
  const _HodorFilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.hodor;
    final r = BorderRadius.circular(22);
    final d = context.reduceMotion ? Duration.zero : AppDurations.fast;
    return Semantics(
      selected: selected,
      button: true,
      child: HodorPressable(
        onTap: onTap,
        borderRadius: r,
        child: AnimatedContainer(
          duration: d,
          padding: EdgeInsets.all(selected ? 1.5 : 1),
          decoration: BoxDecoration(
            borderRadius: r,
            gradient: selected ? HodorGradients.primary : null,
            color: selected ? null : p.chipBorder,
            boxShadow: selected
                ? const [BoxShadow(color: Color(0x4000B4FF), blurRadius: 16)]
                : null,
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: 37),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              color: selected
                  ? (p.isDark ? const Color(0xFF070E26) : Colors.white)
                  : (p.isDark
                      ? const Color(0xFF070B1C)
                      : const Color(0xFFF7F9FF)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (selected) ...[
                const HodorIcon('check', size: 16, color: HodorColors.cyan),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.hodorText.value.copyWith(
                        fontSize: 14,
                        color:
                            selected ? p.text : p.text.withValues(alpha: .85))),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
