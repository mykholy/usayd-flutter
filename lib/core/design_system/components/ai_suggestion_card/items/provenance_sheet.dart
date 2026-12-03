part of '../ai_suggestion_card.dart';

/// “Why this?” — explains provenance from data already loaded (UI only).
class _ProvenanceSheet extends StatelessWidget {
  const _ProvenanceSheet({
    required this.title,
    required this.body,
    required this.source,
  });

  final String title;
  final String body;
  final String source;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          0,
          UsaydSpace.gutter,
          UsaydSpace.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            Semantics(header: true, child: Text(l10n.aiWhyThis, style: t.h3)),
            Text(title, style: t.title),
            Text(body, style: t.body),
            Text(source, style: t.caption.copyWith(color: context.tokens.tx3)),
            InlineAlert(title: l10n.aiSuggestionsOnly, tone: AlertTone.ai),
            UsaydButton(
              label: l10n.commonClose,
              expand: true,
              variant: UsaydButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
