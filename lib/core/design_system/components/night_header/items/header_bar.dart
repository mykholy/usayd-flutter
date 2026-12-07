part of '../night_header.dart';

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.title,
    required this.onBack,
    required this.actions,
    required this.heading,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final back = onBack;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: UsaydSpace.s48),
      child: Row(
        spacing: UsaydSpace.s8,
        children: [
          if (back != null)
            GlassIconButton(
              icon: UsaydIcons.chevronLeft,
              directional: true,
              label: context.l10n.commonBack,
              onPressed: back,
            )
          else
            SizedBox.square(
              dimension: UsaydSize.headerControl,
              child: Center(child: BrandMark(onNight: context.onNight)),
            ),
          Expanded(
            child: _HeaderTitle(title: title, heading: heading),
          ),
          ...actions,
        ],
      ),
    );
  }
}
