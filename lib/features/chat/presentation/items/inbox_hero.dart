part of '../inbox_screen.dart';

typedef _ListState = GenericCubitState<List<Conversation>?>;
typedef _ListCubit = GenericCubit<List<Conversation>?>;

/// Glass search and filter chips in the night header.
class _InboxHero extends StatelessWidget {
  const _InboxHero({required this.viewModel});

  final InboxViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        _InboxSearch(onChanged: viewModel.search),
        BlocBuilder<_ListCubit, _ListState>(
          bloc: viewModel.conversations,
          builder: (context, list) =>
              BlocBuilder<
                GenericCubit<InboxFilter>,
                GenericCubitState<InboxFilter>
              >(
                bloc: viewModel.filter,
                builder: (context, selected) {
                  final all = list.data ?? const <Conversation>[];
                  final unread = all.where((c) => c.hasUnread).length;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: UsaydSpace.s8,
                      children: [
                        for (final f in InboxFilter.values)
                          _FilterChip(
                            label: l10n.chatFilter(f.name),
                            count: f == InboxFilter.unread ? unread : 0,
                            selected: selected.data == f,
                            onTap: () => viewModel.selectFilter(f),
                          ),
                      ],
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }
}

class _InboxSearch extends StatefulWidget {
  const _InboxSearch({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_InboxSearch> createState() => _InboxSearchState();
}

class _InboxSearchState extends State<_InboxSearch> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    final c = context.tokens;
    OutlineInputBorder edge(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(UsaydRadius.full),
          borderSide: BorderSide(color: color, width: width),
        );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) => TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        style: t.body.copyWith(color: UsaydPalette.nightText),
        cursorColor: c.lamp,
        decoration: InputDecoration(
          filled: true,
          fillColor: UsaydPalette.glassFill,
          hintText: l10n.chatSearchHint,
          hintStyle: t.body.copyWith(color: UsaydPalette.nightText2),
          constraints: BoxConstraints(minHeight: context.mode.minTarget),
          contentPadding: const EdgeInsetsDirectional.symmetric(
            vertical: UsaydSpace.s12,
          ),
          prefixIcon: const UsaydIcon(
            UsaydIcons.search,
            color: UsaydPalette.nightText2,
          ),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.chatSearchClear,
                  onPressed: _clear,
                  icon: const UsaydIcon(
                    UsaydIcons.x,
                    color: UsaydPalette.nightText,
                  ),
                ),
          border: edge(UsaydPalette.glassBorder),
          enabledBorder: edge(UsaydPalette.glassBorder),
          focusedBorder: edge(c.lamp, 1.5),
        ),
      ),
    );
  }
}

/// Glass pill; the selected one is lit with the lamp colour.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final motion = context.motion;
    final fg = selected ? c.onLamp : UsaydPalette.nightText;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: count > 0
          ? chatSpoken(context, [label, context.fmt.count(count)])
          : label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.mode.minTarget),
          child: Center(
            child: AnimatedContainer(
              duration: motion.base,
              curve: UsaydMotion.standardCurve,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: UsaydSpace.s14,
                vertical: UsaydSpace.s6,
              ),
              decoration: BoxDecoration(
                color: selected ? c.lamp : UsaydPalette.glassFill,
                borderRadius: BorderRadius.circular(UsaydRadius.full),
                border: Border.all(
                  color: selected ? c.lamp : UsaydPalette.glassBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: UsaydSpace.s6,
                children: [
                  Text(label, style: t.label.copyWith(color: fg)),
                  if (count > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      padding: const EdgeInsets.symmetric(
                        horizontal: UsaydSpace.s6,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? c.onLamp : c.lamp,
                        borderRadius: BorderRadius.circular(UsaydRadius.full),
                      ),
                      child: Text(
                        context.fmt.count(count),
                        textAlign: TextAlign.center,
                        style: t.labelS.copyWith(
                          color: selected ? c.lamp : c.onLamp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
