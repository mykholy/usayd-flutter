part of '../notifications_screen.dart';

/// One entry. A tap marks it read and opens its screen, if it has one; a
/// swipe toward the start (or the screen reader's action) removes it.
class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    super.key,
    required this.item,
    required this.zone,
    required this.divider,
    required this.onOpen,
    required this.onDismiss,
  });

  final AppNotification item;
  final String zone;
  final bool divider;
  final ValueChanged<String?> onOpen;
  final VoidCallback onDismiss;

  static IconData _icon(NotificationCategory c) => switch (c) {
    NotificationCategory.lessons => UsaydIcons.calendar,
    NotificationCategory.homework => UsaydIcons.bookOpen,
    NotificationCategory.messages => UsaydIcons.messagesSquare,
    NotificationCategory.competitions => UsaydIcons.trophy,
    NotificationCategory.account => UsaydIcons.user,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final t = context.type;
    final route = notificationRoute(
      item.target,
      teacher: context.watch<SessionCubit>().state.data.isTeacher,
      kids: context.mode.isKids,
      chat: sl<FeatureFlags>().chatV1,
    );
    final language = Localizations.localeOf(context).languageCode;
    final title = item.title.of(language);
    final body = item.body.of(language);
    final when = notificationWhen(context, item.createdUtc, zone);
    void open() => onOpen(route);
    final row = Semantics(
      container: true,
      button: true,
      label: [
        if (!item.read) l10n.notifNew,
        title,
        body,
        when,
      ].join(context.isArabic ? '، ' : ', '),
      excludeSemantics: true,
      onTap: open,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.notifDismiss): onDismiss,
      },
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s12,
            children: [
              DoodleBadge(icon: _icon(item.category), blob: c.infoBg, size: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s4,
                  children: [
                    Text(
                      title,
                      style: t.body.copyWith(
                        fontWeight: item.read
                            ? FontWeight.w400
                            : FontWeight.w700,
                      ),
                    ),
                    Text(body, style: t.labelS.copyWith(color: c.tx2)),
                    Text(when, style: t.labelS.copyWith(color: c.tx2)),
                  ],
                ),
              ),
              if (!item.read)
                Container(
                  key: ValueKey('unread-${item.id}'),
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: UsaydSpace.s6),
                  decoration: BoxDecoration(
                    color: c.lamp,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        Dismissible(
          key: ValueKey('swipe-${item.id}'),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) async {
            onDismiss();
            return false;
          },
          background: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s14),
              child: Text(l10n.notifDismiss, style: t.label),
            ),
          ),
          child: row,
        ),
        if (divider) Divider(height: UsaydSize.hairline, color: c.line),
      ],
    );
  }
}

/// The time today, otherwise the day and month.
String notificationWhen(BuildContext context, DateTime at, String zone) {
  final fmt = context.fmt;
  if (fmt.isSameLocalDay(at, sl<Clock>().nowUtc(), zone)) {
    return fmt.time(at, zone);
  }
  final parts = fmt.dateParts(at, zone);
  return '${parts.day} ${parts.month}';
}
