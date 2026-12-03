part of '../ai_suggestion_card.dart';

class _SuggestionActions extends StatelessWidget {
  const _SuggestionActions({
    required this.title,
    required this.body,
    required this.source,
    required this.onDismiss,
  });

  final String title;
  final String body;
  final String source;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: UsaydSpace.s8,
      runSpacing: UsaydSpace.s4,
      children: [
        UsaydButton(
          label: l10n.aiWhyThis,
          size: UsaydButtonSize.sm,
          variant: UsaydButtonVariant.secondary,
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) =>
                _ProvenanceSheet(title: title, body: body, source: source),
          ),
        ),
        UsaydButton(
          label: l10n.aiDismiss,
          size: UsaydButtonSize.sm,
          variant: UsaydButtonVariant.ghost,
          onPressed: onDismiss,
        ),
      ],
    );
  }
}
