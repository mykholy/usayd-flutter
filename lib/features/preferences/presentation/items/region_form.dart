part of '../region_screen.dart';

/// Language, country (· currency) and timezone selects + Save.
class _RegionForm extends StatelessWidget {
  const _RegionForm({required this.options, required this.viewModel});

  final RegionOptions options;
  final RegionViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String country(String code) => switch (code) {
      'SA' => l10n.countrySa,
      'EG' => l10n.countryEg,
      _ => code,
    };
    String currency(String code) => switch (code) {
      'SAR' => l10n.currencySar,
      'EGP' => l10n.currencyEgp,
      _ => code,
    };
    return BlocBuilder<
      GenericCubit<RegionSelection?>,
      GenericCubitState<RegionSelection?>
    >(
      bloc: viewModel.selection,
      builder: (context, sel) {
        final s = sel.data;
        if (s == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            UsaydSelectField<String>(
              label: l10n.regionLanguage,
              required: true,
              value: s.locale,
              onChanged: (v) => viewModel.update(s.copyWith(locale: v)),
              options: [
                SelectOption(value: 'ar', label: l10n.languageArabic),
                SelectOption(value: 'en', label: l10n.languageEnglish),
              ],
            ),
            UsaydSelectField<String>(
              label: l10n.regionCountry,
              required: true,
              value: s.country,
              onChanged: (v) => viewModel.update(s.copyWith(country: v)),
              options: [
                for (final c in options.countries)
                  SelectOption(
                    value: c.code,
                    label: l10n.regionCountryOption(
                      country(c.code),
                      currency(c.currency),
                    ),
                  ),
              ],
            ),
            UsaydSelectField<String>(
              label: l10n.regionTimezone,
              required: true,
              value: s.zoneId,
              onChanged: (v) => viewModel.update(s.copyWith(zoneId: v)),
              options: [
                for (final z in options.zoneIds)
                  SelectOption(
                    value: z,
                    label: l10n.regionZoneOption(z, context.cityFor(z)),
                  ),
              ],
            ),
            InlineAlert(title: l10n.regionIndependent),
            BlocBuilder<
              GenericCubit<Preference?>,
              GenericCubitState<Preference?>
            >(
              bloc: viewModel.saved,
              builder: (context, saved) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  if (saved is GenericUpdatedState && saved.data != null)
                    InlineAlert(tone: AlertTone.ok, title: l10n.regionSaved),
                  if (saved is GenericErrorState)
                    InlineAlert(
                      tone: AlertTone.err,
                      title: l10n.stateErrorTitle,
                      body: l10n.stateErrorBody(
                        saved.responseError?.errorMessage ?? 'SERVER_ERROR',
                      ),
                    ),
                  UsaydButton(
                    label: l10n.commonSave,
                    expand: true,
                    loading: saved is GenericLoadingState,
                    onPressed: viewModel.save,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
