part of '../chat_thread_screen.dart';

/// The emoji the panel offers, in five groups (USYD-768). A short, curated
/// set for a Qur'an school, without an emoji package.
const _emojiGroups = [
  (
    key: 'smileys',
    icon: UsaydIcons.smile,
    emoji: [
      ...['😊', '🙂', '😄', '😁', '🥰', '😍', '🤗', '😌', '🤔', '😅'],
      ...['🥲', '😢', '😮', '😇', '🤩', '😴'],
    ],
  ),
  (
    key: 'hands',
    icon: UsaydIcons.hand,
    emoji: ['🤲', '🙏', '👍', '👏', '🙌', '✋', '👌', '💪', '🤝', '👋', '☝️'],
  ),
  (
    key: 'hearts',
    icon: UsaydIcons.heart,
    emoji: ['🤍', '❤️', '💚', '💙', '💛', '🧡', '💜', '🤎', '💖', '💯'],
  ),
  (
    key: 'nature',
    icon: UsaydIcons.moon,
    emoji: ['🌙', '⭐', '✨', '🌟', '☀️', '🌸', '🌹', '🌿', '🌱', '🌧️', '🕌'],
  ),
  (
    key: 'study',
    icon: UsaydIcons.bookOpen,
    emoji: ['📖', '📚', '✏️', '📝', '✅', '🏆', '🎉', '🎯', '⏰', '📅', '💡'],
  ),
];

/// Under the composer instead of the keyboard (USYD-768): the group tabs
/// and Delete, then the group's emoji. A tap types the emoji where the
/// cursor is; one to three emoji alone are sent large.
class _EmojiPanel extends StatefulWidget {
  const _EmojiPanel({required this.onEmoji, required this.onDelete});

  final ValueChanged<String> onEmoji;
  final VoidCallback onDelete;

  static const height = 232.0;

  @override
  State<_EmojiPanel> createState() => _EmojiPanelState();
}

class _EmojiPanelState extends State<_EmojiPanel> {
  int _group = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final group = _emojiGroups[_group];
    return SizedBox(
      height: _EmojiPanel.height,
      child: Column(
        children: [
          Row(
            children: [
              for (final (i, g) in _emojiGroups.indexed)
                _PanelKey(
                  icon: g.icon,
                  label: l10n.chatEmojiGroup(g.key),
                  selected: i == _group,
                  onTap: () => setState(() => _group = i),
                ),
              const Spacer(),
              _PanelKey(
                icon: UsaydIcons.delete,
                label: l10n.chatDeleteChar,
                onTap: widget.onDelete,
                // The key points back along the text, whichever way it runs.
                mirror: context.isRtl,
              ),
            ],
          ),
          Divider(height: 1, color: c.line),
          Expanded(
            child: GridView.extent(
              key: ValueKey(group.key),
              maxCrossAxisExtent: UsaydSize.touchMin + UsaydSpace.s4,
              padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s8),
              children: [
                for (final e in group.emoji)
                  Semantics(
                    button: true,
                    label: e,
                    excludeSemantics: true,
                    onTap: () => widget.onEmoji(e),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => widget.onEmoji(e),
                      child: Center(
                        child: Text(
                          e,
                          style: context.type.body.copyWith(fontSize: 26),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A key on the panel's top row: a group tab (underlined when chosen) or
/// Delete.
class _PanelKey extends StatelessWidget {
  const _PanelKey({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.mirror = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: UsaydSize.touchMin,
          height: UsaydSize.touchMin,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? c.txBrand : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Transform.flip(
            flipX: mirror,
            child: UsaydIcon(
              icon,
              size: UsaydSize.iconM,
              color: selected ? c.txBrand : c.tx3,
            ),
          ),
        ),
      ),
    );
  }
}
