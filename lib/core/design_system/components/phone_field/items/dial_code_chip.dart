part of '../phone_field.dart';

/// Selector content: flag, dial code and a ▾ so it reads as a picker.
/// Always LTR (it sits at the start of the LTR number row).
class _DialCodeChip extends StatelessWidget {
  const _DialCodeChip({
    required this.country,
    required this.locale,
    required this.focused,
  });

  final Country? country;
  final String locale;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final ct = country;
    final dial = ct?.dialCode ?? '';
    final name = ct == null ? '' : (Utils.getCountryName(ct, locale) ?? '');
    return Semantics(
      label: context.l10n.phoneCountryCode(name, dial),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: UsaydSpace.s6),
        child: Container(
          constraints: const BoxConstraints(minHeight: UsaydSize.iconBox),
          padding: const EdgeInsets.symmetric(
            horizontal: UsaydSpace.s10,
            vertical: UsaydSpace.s6,
          ),
          decoration: BoxDecoration(
            color: focused ? c.bgSubtle : c.bgRaised,
            borderRadius: BorderRadius.circular(UsaydRadius.full),
            border: Border.all(color: c.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            spacing: UsaydSpace.s6,
            children: [
              if (ct != null) _Flag(country: ct, width: 24),
              Text(
                dial,
                textDirection: TextDirection.ltr,
                style: context.type.label.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(UsaydIcons.chevronDown, size: UsaydSize.iconS, color: c.tx2),
            ],
          ),
        ),
      ),
    );
  }
}

/// Country flag from the package assets, softly rounded.
class _Flag extends StatelessWidget {
  const _Flag({required this.country, required this.width});

  final Country country;
  final double width;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(UsaydRadius.xs),
    child: Image.asset(
      country.flagUri,
      package: 'intl_phone_number_input',
      width: width,
      height: width * 0.7,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => SizedBox(width: width, height: width * 0.7),
    ),
  );
}
