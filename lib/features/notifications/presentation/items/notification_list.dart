part of '../notifications_screen.dart';

/// “Mark all read”, then Today and Earlier, then the next page.
class _NotificationList extends StatelessWidget {
  const _NotificationList({
    required this.page,
    required this.viewModel,
    required this.viewer,
  });

  final NotificationPage page;
  final NotificationsViewModel viewModel;
  final NotificationViewer viewer;

  Future<void> _report(BuildContext context, Future<bool> action) async {
    final toast = context.toast;
    final failed = context.l10n.notifFailed;
    if (!await action) toast.error(failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    return BlocBuilder<
      GenericCubit<NotificationCategory?>,
      GenericCubitState<NotificationCategory?>
    >(
      bloc: viewModel.filter,
      builder: (context, filter) {
        final shown = NotificationRules.inCategory(
          NotificationRules.visible(
            page.items,
            child: viewer.child,
            kids: viewer.kids,
          ),
          filter.data,
        );
        final groups = NotificationRules.byDay(
          shown,
          nowUtc: sl<Clock>().nowUtc(),
          zoneId: zone,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            if (shown.any((n) => !n.read))
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: UsaydLink(
                  label: l10n.notifMarkAll,
                  onPressed: () =>
                      unawaited(_report(context, viewModel.markAllRead())),
                ),
              ),
            if (shown.isEmpty)
              StatePanel(kind: StatePanelKind.empty, title: l10n.notifEmpty),
            for (final (title, items) in [
              (l10n.notifToday, groups.today),
              (l10n.notifEarlier, groups.earlier),
            ])
              if (items.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text(title, style: context.type.label),
                ),
                UsaydCard(
                  child: Column(
                    children: [
                      for (final (i, n) in items.indexed)
                        _NotificationRow(
                          key: ValueKey(n.id),
                          item: n,
                          zone: zone,
                          divider: i < items.length - 1,
                          onDismiss: () =>
                              unawaited(_report(context, viewModel.dismiss(n))),
                          onOpen: (route) {
                            unawaited(_report(context, viewModel.open(n)));
                            if (route != null) {
                              unawaited(context.push(route));
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ],
            if (page.nextCursor != null)
              Center(
                child: UsaydLink(
                  label: l10n.notifMore,
                  onPressed: () =>
                      unawaited(_report(context, viewModel.loadMore())),
                ),
              ),
          ],
        );
      },
    );
  }
}
