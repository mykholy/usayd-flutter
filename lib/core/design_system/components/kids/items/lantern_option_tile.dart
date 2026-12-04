part of '../lantern_picker.dart';

class _LanternOptionTile extends StatelessWidget {
  const _LanternOptionTile({
    required this.label,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 64,
          child: Column(
            spacing: UsaydSpace.s4,
            children: [
              Container(
                width: 56,
                height: 72,
                padding: const EdgeInsets.all(UsaydSpace.s4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? c.tx : c.line,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: UsaydIllustration(asset),
              ),
              Text(label, style: context.type.caption.copyWith(color: c.tx)),
            ],
          ),
        ),
      ),
    );
  }
}
