part of '../register_screen.dart';

/// Country (market) and age band. The age band drives the guardian gate
/// and the default app style; it is never inferred.
class _RegisterProfileFields extends StatelessWidget {
  const _RegisterProfileFields({
    required this.viewModel,
    required this.choices,
  });

  final RegisterViewModel viewModel;
  final RegisterChoices choices;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final countries = {
      'EG': l10n.countryEg,
      'SA': l10n.countrySa,
      'AE': l10n.countryAe,
      'KW': l10n.countryKw,
      'QA': l10n.countryQa,
      'BH': l10n.countryBh,
      'OM': l10n.countryOm,
    };
    return _RegisterSection(
      icon: UsaydIcons.globe,
      title: l10n.registerSectionProfile,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s6,
          children: [
            UsaydSelectField<String>(
              label: l10n.registerCountry,
              required: true,
              value: choices.country,
              onChanged: (v) => v == null
                  ? null
                  : viewModel.update(choices.copyWith(country: v)),
              options: [
                for (final e in countries.entries)
                  SelectOption(value: e.key, label: e.value),
              ],
            ),
            FieldMessage(helper: l10n.registerCountryHint),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s6,
          children: [
            FieldLabel(text: l10n.registerAgeBand, required: true),
            SegmentedControl<SignUpAge>(
              expand: true,
              selected: choices.age,
              onChanged: (a) => viewModel.update(choices.copyWith(age: a)),
              options: [
                SegmentOption(
                  value: SignUpAge.adult,
                  label: l10n.registerAgeAdult,
                ),
                SegmentOption(
                  value: SignUpAge.teen,
                  label: l10n.registerAgeTeen,
                ),
                SegmentOption(
                  value: SignUpAge.child,
                  label: l10n.registerAgeChild,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
