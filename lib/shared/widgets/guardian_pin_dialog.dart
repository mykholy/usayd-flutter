import 'package:material_ui/material_ui.dart';

import '../../core/base/dependency_injection.dart';
import '../../core/design_system/design_system.dart';
import '../../features/kids/domain/usecases/verify_guardian_pin_usecase.dart';

/// Guardian PIN prompt (Q-PIN open). Resolves true only for a verified PIN.
class GuardianPinDialog extends StatefulWidget {
  const GuardianPinDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const GuardianPinDialog(),
      ) ??
      false;

  @override
  State<GuardianPinDialog> createState() => _GuardianPinDialogState();
}

class _GuardianPinDialogState extends State<GuardianPinDialog> {
  final _pin = TextEditingController();
  bool _wrong = false;
  bool _checking = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() => _checking = true);
    final ok = await sl<VerifyGuardianPinUseCase>()(_pin.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _wrong = true;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Semantics(header: true, child: Text(l10n.kidsGuardianTitle)),
      content: PasswordField(
        controller: _pin,
        label: l10n.kidsPinLabel,
        icon: null,
        keyboardType: TextInputType.number,
        autofillHints: null,
        errorText: _wrong ? l10n.kidsPinWrong : null,
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s8,
          children: [
            UsaydButton(
              label: l10n.commonConfirm,
              expand: true,
              loading: _checking,
              onPressed: _verify,
            ),
            UsaydButton(
              label: l10n.commonCancel,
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
