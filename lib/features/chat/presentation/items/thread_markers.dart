part of '../chat_thread_screen.dart';

/// “Today”, “Yesterday”, the weekday within a week, else the date: a quiet
/// pill between hairlines. A heading for screen readers.
class _DayLine extends StatelessWidget {
  const _DayLine({required this.at, required this.now, required this.zone});

  final DateTime at;
  final DateTime now;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final fmt = context.fmt;
    final label = fmt.isSameLocalDay(at, now, zone)
        ? context.l10n.chatToday
        : chatWhen(context, at, now, zone);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
      child: Semantics(
        header: true,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.bgSubtle.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(UsaydRadius.full),
              border: Border.all(color: c.line),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s12,
                vertical: UsaydSpace.s4,
              ),
              child: Text(
                label,
                style: context.type.labelS.copyWith(color: c.tx2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Above the first message that was unread when the thread opened.
class _NewLine extends StatelessWidget {
  const _NewLine({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final line = Expanded(
      child: Container(height: 1, color: c.lamp.withValues(alpha: 0.5)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
      child: Row(
        spacing: UsaydSpace.s8,
        children: [
          line,
          Text(
            context.l10n.chatNewMessages(count, context.fmt.count(count)),
            style: context.type.labelS.copyWith(
              color: c.txAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
          line,
        ],
      ),
    );
  }
}

/// A system event (a lesson booked or moved), centred with its time.
class _NoticePill extends StatelessWidget {
  const _NoticePill({required this.message, required this.zone});

  final ChatMessage message;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final text = context.l10n.chatSystem(message.text);
    final time = context.fmt.time(message.sentAt, zone);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s8),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.bgAccentSoft,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: UsaydSpace.s12,
              vertical: UsaydSpace.s6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: UsaydSpace.s6,
              children: [
                UsaydIcon(
                  UsaydIcons.calendarCheck,
                  size: UsaydSize.iconS,
                  color: c.txAccent,
                ),
                Flexible(
                  child: Text(
                    '$text${context.l10n.commonSeparator}$time',
                    style: context.type.labelS.copyWith(color: c.txAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The other side is typing: their bubble with three rising dots.
class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: UsaydSpace.s8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          label: '$name ${context.l10n.chatTyping}',
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: ChatBubbleBorder(
                mine: false,
                first: true,
                last: true,
                side: BorderSide(color: c.line),
              ),
              color: c.bgRaised,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s16,
                vertical: UsaydSpace.s14,
              ),
              child: TypingDots(color: c.tx3, dot: 7),
            ),
          ),
        ),
      ),
    );
  }
}

/// While an older page loads, at the top.
class _OlderSpinner extends StatelessWidget {
  const _OlderSpinner();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(UsaydSpace.s12),
    child: Center(
      child: Semantics(
        label: context.l10n.chatEarlier,
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.tokens.lamp,
          ),
        ),
      ),
    ),
  );
}
