part of '../otp_screen.dart';

/// Instructions, the animated code field, status and actions.
class _OtpForm extends StatelessWidget {
  const _OtpForm({required this.viewModel, required this.contact});

  final OtpViewModel viewModel;
  final String contact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    return BlocBuilder<GenericCubit<String>, GenericCubitState<String>>(
      bloc: viewModel.code,
      builder: (context, code) =>
          BlocBuilder<GenericCubit<bool?>, GenericCubitState<bool?>>(
            bloc: viewModel.verified,
            builder: (context, verify) {
              final error = verify is GenericErrorState<bool?>;
              final done =
                  verify is GenericUpdatedState<bool?> && verify.data == true;
              final failure = verify.responseError;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s20,
                children: [
                  Text(
                    l10n.otpEnterCode(contact),
                    textAlign: TextAlign.center,
                    style: context.type.body.copyWith(color: c.tx2),
                  ),
                  OtpCodeField(
                    value: code.data,
                    semanticLabel: l10n.otpCodeLabel,
                    error: error,
                    success: done,
                    enabled: !done && verify is! GenericLoadingState,
                    onChanged: (v) => viewModel.input(v, contact),
                  ),
                  AnimatedSwitcher(
                    duration: context.motion.base,
                    child: done
                        ? const _OtpVerified()
                        : error
                        ? InlineAlert(
                            key: const ValueKey('err'),
                            tone: AlertTone.err,
                            title: failure?.errorMessage == 'INVALID_OTP'
                                ? l10n.otpInvalid
                                : l10n.stateErrorTitle,
                            body: failure?.errorMessage == 'INVALID_OTP'
                                ? null
                                : l10n.stateErrorBody(
                                    failure?.errorMessage ?? 'SERVER_ERROR',
                                  ),
                          )
                        : const SizedBox.shrink(key: ValueKey('none')),
                  ),
                  if (!done) ...[
                    UsaydButton(
                      label: l10n.otpVerify,
                      size: UsaydButtonSize.lg,
                      expand: true,
                      loading: verify is GenericLoadingState,
                      onPressed: code.data.length == OtpViewModel.length
                          ? () => viewModel.submit(contact)
                          : null,
                    ),
                    _OtpResendRow(viewModel: viewModel, contact: contact),
                  ],
                ],
              );
            },
          ),
    );
  }
}
