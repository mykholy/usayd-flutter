import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/view_models/register_view_model.dart';
import 'view_models/recovery_view_model.dart';

/// UX-AUTH-004 · /auth/recover (USYD-763, `account_recovery_v1`).
class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({super.key});

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  final viewModel = RecoveryViewModel(repository: sl());
  final _contact = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _contact.dispose();
    _password.dispose();
    viewModel.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoute.auth);

  String? _message(RecoveryProblem problem) => switch (problem) {
    RecoveryProblem.none => null,
    RecoveryProblem.contactInvalid => context.l10n.recoverContactInvalid,
    RecoveryProblem.codeWrong => context.l10n.recoverCodeWrong,
    RecoveryProblem.codeExpired => context.l10n.recoverCodeExpired,
    RecoveryProblem.tooMany => context.l10n.recoverTooMany,
    RecoveryProblem.failed => context.l10n.recoverFailed,
  };

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<RecoveryState>,
        GenericCubitState<RecoveryState>
      >(
        bloc: viewModel.state,
        builder: (context, state) {
          final l10n = context.l10n;
          final now = state.data;
          final message = _message(now.problem);
          return PopScope(
            canPop:
                now.step == RecoveryStep.contact ||
                now.step == RecoveryStep.done,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) viewModel.back();
            },
            child: UsaydMobileScaffold(
              screenId: 'UX-AUTH-004',
              header: NightHeader(
                title: l10n.recoverTitle,
                onBack: () {
                  if (!viewModel.back()) _leave();
                },
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s16,
                children: [
                  if (message != null)
                    Semantics(
                      liveRegion: true,
                      child: InlineAlert(tone: AlertTone.err, title: message),
                    ),
                  ..._step(context, now),
                ],
              ),
            ),
          );
        },
      );

  List<Widget> _step(BuildContext context, RecoveryState now) {
    final l10n = context.l10n;
    Widget button(String label, VoidCallback onPressed) => UsaydButton(
      label: label,
      size: UsaydButtonSize.lg,
      expand: true,
      loading: now.busy,
      onPressed: now.busy ? null : onPressed,
    );
    return switch (now.step) {
      RecoveryStep.contact => [
        Text(l10n.recoverIntro),
        UsaydTextField(
          label: l10n.recoverContact,
          controller: _contact,
          keyboardType: TextInputType.emailAddress,
          ltr: true,
        ),
        button(
          l10n.recoverSend,
          () => unawaited(viewModel.sendCode(_contact.text)),
        ),
      ],
      RecoveryStep.code => [
        // The same words whether or not an account uses this contact.
        Text(l10n.recoverSent(viewModel.contact)),
        OtpCodeField(
          value: now.code,
          semanticLabel: l10n.otpCodeLabel,
          onChanged: viewModel.enterCode,
        ),
        UsaydButton(
          label: l10n.recoverResend,
          variant: UsaydButtonVariant.ghost,
          loading: now.busy,
          onPressed: now.busy
              ? null
              : () => unawaited(viewModel.sendCode(viewModel.contact)),
        ),
      ],
      RecoveryStep.password => [
        PasswordField(
          controller: _password,
          label: l10n.recoverNewPassword,
          required: true,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: (_) => setState(() {}),
          rules: [
            PasswordRule(
              label: l10n.passwordRuleLength,
              test: RegisterViewModel.longEnough,
            ),
            PasswordRule(
              label: l10n.passwordRuleDigit,
              test: RegisterViewModel.hasDigit,
            ),
          ],
        ),
        button(l10n.recoverSave, () {
          final p = _password.text;
          if (RegisterViewModel.longEnough(p) &&
              RegisterViewModel.hasDigit(p)) {
            unawaited(viewModel.reset(p));
          }
        }),
      ],
      RecoveryStep.done => [
        InlineAlert(tone: AlertTone.ok, title: l10n.recoverDone),
        button(l10n.recoverToSignIn, () => context.go(AppRoute.auth)),
      ],
    };
  }
}
