import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// Asks the teacher before declining a paid request.
Future<bool?> showDeclineConsultationSheet(BuildContext context) =>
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
                      l10n.consultationDeclineTitle,
                      style: sheet.type.title,
                    ),
                  ),
                  Text(l10n.consultationDeclineBody, style: sheet.type.body),
                  UsaydButton(
                    key: const ValueKey('consultation-decline-confirm'),
                    label: l10n.consultationDecline,
                    expand: true,
                    onPressed: () => Navigator.of(sheet).pop(true),
                  ),
                  UsaydButton(
                    label: l10n.commonClose,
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
