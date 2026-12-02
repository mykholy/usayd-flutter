part of '../register_screen.dart';

/// Titled group inside the register card: brand-tinted icon badge + heading,
/// then its fields. Groups the long form into scannable steps.
class _RegisterSection extends StatelessWidget {
  const _RegisterSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        Row(
          spacing: UsaydSpace.s10,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.bgBrandSoft,
                borderRadius: BorderRadius.circular(UsaydRadius.ico),
              ),
              child: UsaydIcon(icon, size: UsaydSize.iconS, color: c.txBrand),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.type.title.copyWith(color: c.tx),
                ),
              ),
            ),
          ],
        ),
        ...children,
      ],
    );
  }
}

/// Hairline between register sections.
class _RegisterDivider extends StatelessWidget {
  const _RegisterDivider();

  @override
  Widget build(BuildContext context) =>
      Container(height: UsaydSize.hairline, color: context.tokens.line);
}
