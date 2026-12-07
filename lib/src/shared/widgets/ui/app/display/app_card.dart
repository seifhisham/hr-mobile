import '../../../../../imports/imports.dart';

/// A themed card widget with consistent padding, radius, and optional header.
///
/// Usage:
/// ```dart
/// AppCard(
///   child: Text('Card content'),
/// )
///
/// // With a header
/// AppCard(
///   title: 'Recent Transactions',
///   trailing: TextButton(onPressed: _seeAll, child: const Text('See all')),
///   child: TransactionList(),
/// )
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding,
    this.margin,
    this.onTap,
    this.showShadow = false,
    this.color,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  /// When true, uses [AppShadows.card] instead of a border outline.
  final bool showShadow;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;
    final tt = context.theme.textTheme;

    final p = context.hodor;
    // Default and surface colours render as HODOR glass; the home blue renders
    // as the hero gradient; any other colour stays a tinted surface.
    final glass =
        color == null || color == cs.surface || color == cs.surfaceContainerLow;
    final hero = color == context.appColors.homeBlue;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null || leading != null || trailing != null)
          Padding(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              top: AppSpacing.md,
              bottom: AppSpacing.sm,
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, SizedBox(width: 12.w)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Text(
                          title!,
                          style: tt.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        Padding(
          padding: padding ??
              EdgeInsets.fromLTRB(
                AppSpacing.md,
                title == null ? AppSpacing.md : 0,
                AppSpacing.md,
                AppSpacing.md,
              ),
          child: child,
        ),
      ],
    );

    final radius =
        BorderRadius.circular(hero ? HodorSize.rHero : HodorSize.rTile);
    final body = hero
        ? DefaultTextStyle.merge(
            style: const TextStyle(color: HodorColors.onHero),
            child: IconTheme.merge(
                data: const IconThemeData(color: HodorColors.onHero),
                child: content))
        : content;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: hero ? const Color(0x590030FF) : p.cardShadow,
            blurRadius: showShadow || hero ? 50 : 30,
            offset: Offset(0, showShadow || hero ? 22 : 14),
          ),
        ],
      ),
      child: HodorPressable(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            gradient: glass
                ? p.glass
                : hero
                    ? p.hero
                    : null,
            color: glass || hero ? null : color,
            borderRadius: radius,
            border: Border.all(
                color: hero ? const Color(0x38FFFFFF) : p.glassBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: body,
        ),
      ),
    );
  }
}
