import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';

/// Asks before cancelling. It promises nothing about money back: the refund
/// rule is not decided (USYD-808 F6).
Future<bool?> showCancelConsultationSheet(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) {
        final l10n = sheet.l10n;
        return ContentSheet(
          child: Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.consultationCancelTitle,
                      style: sheet.type.title,
                    ),
                  ),
                  Text(l10n.consultationCancelBody, style: sheet.type.body),
                  UsaydButton(
                    key: const ValueKey('consultation-cancel-confirm'),
                    label: l10n.consultationCancel,
                    expand: true,
                    onPressed: () => Navigator.of(sheet).pop(true),
                  ),
                  UsaydButton(
                    label: l10n.consultationCancelKeep,
                    variant: UsaydButtonVariant.secondary,
                    expand: true,
                    onPressed: () => Navigator.of(sheet).pop(false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
