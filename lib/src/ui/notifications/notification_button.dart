import 'package:hodour/src/imports/imports.dart';
import 'notifications_provider.dart';

/// Bell glass circle with an unread badge.
class NotificationButton extends ConsumerWidget {
  const NotificationButton(
      {super.key, this.color, this.dotBadge = false, this.onBlue = false});
  final Color? color;
  final bool dotBadge;

  /// Set when the button sits on a blue hero card.
  final bool onBlue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (GoRouterState.of(context).name == 'notifications') {
      return const SizedBox.shrink();
    }
    final state = ref.watch(notificationsProvider);
    final count =
        state.data is RequestFailure ? null : state.inbox?.unreadCount;
    final label = count == null
        ? 'notifications.title'.tr()
        : 'notifications.unread_count'.tr(namedArgs: {'count': '$count'});
    final button = HodorCircleButton(
      icon: 'bell',
      iconColor: color,
      onBlue: onBlue,
      tooltip: 'notifications.title'.tr(),
      onPressed: () => context.pushNamed('notifications'),
    );
    return Semantics(
      label: label,
      button: true,
      liveRegion: true,
      onTap: () => context.pushNamed('notifications'),
      excludeSemantics: true,
      child: (count ?? 0) > 0
          ? dotBadge
              ? Badge(
                  backgroundColor: HodorColors.cyan,
                  smallSize: 9,
                  offset: const Offset(-6, 6),
                  child: button)
              : Badge(
                  label: Text(count! > 99 ? '99+' : '$count'),
                  backgroundColor: HodorColors.cyan,
                  textColor: HodorColors.ink,
                  offset: const Offset(-2, 0),
                  child: button)
          : button,
    );
  }
}
