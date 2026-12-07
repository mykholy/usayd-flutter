part of '../chat_thread_screen.dart';

/// Night header: back, the other person with their presence (online, last
/// seen or typing…), the more menu and the next-lesson chip. Its parchment
/// lip rounds the top of the conversation, so older messages slide under
/// it.
class _ThreadHeader extends StatelessWidget {
  const _ThreadHeader({
    required this.thread,
    required this.loading,
    required this.viewModel,
    required this.onBack,
  });

  final ChatThread? thread;
  final bool loading;
  final ThreadViewModel viewModel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final conversation = thread?.conversation;
    final lesson = conversation?.nextLesson;
    return NightSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              UsaydSpace.gutter,
              MediaQuery.paddingOf(context).top + UsaydSpace.s10,
              UsaydSpace.gutter,
              UsaydSpace.s14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s12,
              children: [
                Row(
                  spacing: UsaydSpace.s10,
                  children: [
                    GlassIconButton(
                      icon: UsaydIcons.chevronLeft,
                      directional: true,
                      label: l10n.commonBack,
                      onPressed: onBack,
                    ),
                    if (conversation != null) ...[
                      ChatAvatar(
                        person: conversation.peer,
                        presence: conversation.presence,
                        size: 42,
                        surface: c.bgBrand,
                      ),
                      Expanded(
                        child: _PeerTitle(
                          conversation: conversation,
                          now: viewModel.now(),
                        ),
                      ),
                      GlassIconButton(
                        icon: UsaydIcons.ellipsisVertical,
                        label: l10n.chatAction('more'),
                        onPressed: () => _showThreadMenu(context, viewModel),
                      ),
                    ] else if (loading)
                      const Expanded(child: _PeerPlaceholder())
                    else
                      const Spacer(),
                  ],
                ),
                if (lesson != null)
                  NextLessonChip(lesson: lesson, now: viewModel.now),
              ],
            ),
          ),
          Container(
            height: UsaydRadius.xl,
            decoration: BoxDecoration(
              color: c.bgPage,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(UsaydRadius.xl),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The name, then “typing…” in lamp gold, “Online” with a green dot, or
/// “Last seen …”, followed by the role.
class _PeerTitle extends StatelessWidget {
  const _PeerTitle({required this.conversation, required this.now});

  final Conversation conversation;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    final p = conversation.presence;
    final seen = p.lastSeenAt;
    final typing = conversation.typing;
    final status = typing
        ? l10n.chatTyping
        : p.online
        ? l10n.chatState('online')
        : seen != null
        ? l10n.chatLastSeen(chatWhen(context, seen, now, zone))
        : null;
    final role = conversation.peer.role;
    final line = [?status, if (role != null) context.loc(role)];
    return Semantics(
      header: true,
      container: true,
      label: chatSpoken(context, [conversation.peer.name, ...line]),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            conversation.peer.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.title.copyWith(
              color: c.txOnBrand,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (line.isNotEmpty)
            Row(
              spacing: UsaydSpace.s6,
              children: [
                if (typing)
                  TypingDots(color: c.lamp, dot: 4)
                else if (p.online)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: c.ok,
                      shape: BoxShape.circle,
                    ),
                  ),
                Flexible(
                  child: Text(
                    line.join(l10n.commonSeparator),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      color: typing ? c.lamp : c.txOnBrand2,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// While the conversation loads: a quiet avatar and two lines on the night
/// surface, where the person will be.
class _PeerPlaceholder extends StatelessWidget {
  const _PeerPlaceholder();

  @override
  Widget build(BuildContext context) {
    final ghost = context.tokens.txOnBrand.withValues(alpha: 0.12);
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: ghost,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
      ),
    );
    return ExcludeSemantics(
      child: Row(
        spacing: UsaydSpace.s10,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: ghost, shape: BoxShape.circle),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s8,
            children: [bar(132, 14), bar(84, 10)],
          ),
        ],
      ),
    );
  }
}
