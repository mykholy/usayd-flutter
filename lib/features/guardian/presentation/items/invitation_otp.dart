part of '../guardian_invitation_screen.dart';

/// The one-time code the guardian was sent.
class _Otp extends StatefulWidget {
  const _Otp({required this.viewModel});

  final GuardianInvitationViewModel viewModel;

  @override
  State<_Otp> createState() => _OtpState();
}

class _OtpState extends State<_Otp> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    return BlocBuilder<GenericCubit<OtpError>, GenericCubitState<OtpError>>(
      bloc: vm.otpError,
      builder: (context, state) {
        final error = state.data;
        final hint = vm.challenge.state.data?.destinationHint ?? '';
        return Column(
          key: const ValueKey('guardian-otp'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.guardianOtpTitle, style: context.type.h2),
            ),
            if (hint.isNotEmpty)
              Text(
                l10n.guardianOtpBody(hint),
                style: context.type.body.copyWith(color: context.tokens.tx2),
              ),
            OtpCodeField(
              value: _code,
              semanticLabel: l10n.guardianOtpField,
              error: error == OtpError.wrong,
              onChanged: (v) => setState(() => _code = v),
            ),
            if (error != OtpError.none)
              InlineAlert(
                key: const ValueKey('guardian-otp-error'),
                tone: AlertTone.err,
                title: switch (error) {
                  OtpError.wrong => l10n.guardianOtpWrong,
                  OtpError.tooMany => l10n.guardianOtpTooMany,
                  _ => l10n.guardianOtpFailed,
                },
              ),
            UsaydButton(
              key: const ValueKey('guardian-otp-verify'),
              label: l10n.guardianOtpVerify,
              size: UsaydButtonSize.lg,
              expand: true,
              onPressed: _code.length < 6
                  ? null
                  : () => unawaited(vm.submitCode(_code)),
            ),
            UsaydButton(
              key: const ValueKey('guardian-otp-resend'),
              label: l10n.guardianOtpResend,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: () => unawaited(vm.requestCode()),
            ),
          ],
        );
      },
    );
  }
}
