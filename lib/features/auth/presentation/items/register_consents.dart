part of '../register_screen.dart';

/// Required Terms & Privacy consent + optional reminders (off by default).
class _RegisterConsents extends StatelessWidget {
  const _RegisterConsents({
    required this.viewModel,
    required this.choices,
    required this.error,
  });

  final RegisterViewModel viewModel;
  final RegisterChoices choices;
  final RegisterFieldError? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConsentCheckbox(
          label: l10n.registerTerms,
          required: true,
          value: choices.acceptedTerms,
          onChanged: (v) =>
              viewModel.update(choices.copyWith(acceptedTerms: v)),
        ),
        if (error != null)
          FieldMessage(error: _RegisterFormState.message(l10n, error)),
        ConsentCheckbox(
          label: l10n.registerReminders,
          value: choices.reminders,
          onChanged: (v) => viewModel.update(choices.copyWith(reminders: v)),
        ),
      ],
    );
  }
}
