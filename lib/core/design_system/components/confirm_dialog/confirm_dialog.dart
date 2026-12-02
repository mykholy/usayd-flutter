import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../usayd_button/usayd_button.dart';

/// Confirmation dialog: title, consequence text, primary + cancel.
/// Used for destructive actions (log out, leave a lesson).
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    this.body,
    this.destructive = false,
  });

  final String title;
  final String? body;
  final String confirmLabel;
  final bool destructive;

  /// Shows the dialog; resolves to true only when confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String confirmLabel,
    String? body,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        destructive: destructive,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final text = body;
    return AlertDialog(
      title: Semantics(header: true, child: Text(title)),
      content: text == null ? null : Text(text),
      actionsPadding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.s16,
        0,
        UsaydSpace.s16,
        UsaydSpace.s16,
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s8,
          children: [
            UsaydButton(
              label: confirmLabel,
              expand: true,
              size: UsaydButtonSize.lg,
              variant: destructive
                  ? UsaydButtonVariant.danger
                  : UsaydButtonVariant.primary,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            UsaydButton(
              label: context.l10n.commonCancel,
              expand: true,
              variant: UsaydButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ],
    );
  }
}
