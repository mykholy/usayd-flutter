part of '../phone_field.dart';

/// One country: flag · localized name · dial code (LTR, at the end) and a
/// check when selected. Row direction follows the app (RTL in Arabic).
class _CountryRow extends StatelessWidget {
  const _CountryRow({
    super.key,
    required this.country,
    required this.locale,
    required this.selected,
  });

  final Country country;
  final String locale;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final name = Utils.getCountryName(country, locale) ?? country.name ?? '';
    final dial = country.dialCode ?? '';
    final minHeight = context.mode.minTarget > UsaydSize.listRowMin
        ? context.mode.minTarget
        : UsaydSize.listRowMin;
    void pick() => Navigator.of(context).pop(country);
    return Semantics(
      button: true,
      selected: selected,
      label: '$name $dial',
      onTap: pick,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.bgAccentSoft : Colors.transparent,
        child: InkWell(
          onTap: pick,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.gutter,
                vertical: UsaydSpace.s8,
              ),
              child: Row(
                spacing: UsaydSpace.s12,
                children: [
                  _Flag(country: country, width: 30),
                  Expanded(
                    child: Text(
                      name,
                      style: context.type.body.copyWith(
                        color: c.tx,
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  Text(
                    dial,
                    textDirection: TextDirection.ltr,
                    style: context.type.label.copyWith(color: c.tx2),
                  ),
                  SizedBox(
                    width: UsaydSize.iconM,
                    child: selected
                        ? Icon(
                            UsaydIcons.check,
                            size: UsaydSize.iconM,
                            color: c.ok,
                          )
                        : null,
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

/// Picker section heading (“Most used”, “All countries”).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      UsaydSpace.gutter,
      UsaydSpace.s14,
      UsaydSpace.gutter,
      UsaydSpace.s6,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: context.type.labelS.copyWith(color: context.tokens.tx2),
      ),
    ),
  );
}
