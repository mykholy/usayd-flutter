part of '../inbox_screen.dart';

/// Pinned conversations in their own card, then the rest by last activity.
class _InboxList extends StatelessWidget {
  const _InboxList({required this.all, required this.viewModel});

  final List<Conversation> all;
  final InboxViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    return BlocBuilder<
      GenericCubit<InboxFilter>,
      GenericCubitState<InboxFilter>
    >(
      bloc: viewModel.filter,
      builder: (context, filter) =>
          BlocBuilder<GenericCubit<String>, GenericCubitState<String>>(
            bloc: viewModel.query,
            builder: (context, query) {
              final shown = viewModel.visible(all);
              if (shown.isEmpty) {
                final q = query.data.trim();
                return StatePanel(
                  kind: StatePanelKind.empty,
                  title: l10n.chatNoResults(
                    q.isEmpty ? l10n.chatFilter(filter.data.name) : q,
                  ),
                );
              }
              final pinned = shown.takeWhile((c) => c.pinned).toList();
              final rest = shown.skip(pinned.length).toList();
              final now = sl<Clock>().nowUtc();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s14,
                children: [
                  for (final (i, group) in [
                    if (pinned.isNotEmpty) pinned,
                    if (rest.isNotEmpty) rest,
                  ].indexed)
                    RiseIn(
                      index: i,
                      child: _ConversationGroup(
                        children: [
                          for (final (j, item) in group.indexed)
                            _ConversationRow(
                              key: ValueKey(item.id),
                              item: item,
                              now: now,
                              zone: zone,
                              viewModel: viewModel,
                              divider: j < group.length - 1,
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
    );
  }
}

/// Raised card that clips the swipe backgrounds to its corners.
class _ConversationGroup extends StatelessWidget {
  const _ConversationGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final radius = BorderRadius.circular(context.mode.cardRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: radius,
        border: Border.all(color: c.line),
        boxShadow: [
          BoxShadow(
            color: c.tx.withValues(alpha: c.isDark ? 0.18 : 0.05),
            offset: const Offset(0, 6),
            blurRadius: 18,
            spreadRadius: -8,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: Column(children: children),
        ),
      ),
    );
  }
}
