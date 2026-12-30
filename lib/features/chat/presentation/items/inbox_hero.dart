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
                          GlassFilterChip(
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
