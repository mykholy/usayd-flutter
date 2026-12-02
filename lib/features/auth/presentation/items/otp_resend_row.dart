part of '../otp_screen.dart';

/// “Resend in 42 s” countdown → “Resend code”, plus change contact.
class _OtpResendRow extends StatelessWidget {
  const _OtpResendRow({required this.viewModel, required this.contact});

  final OtpViewModel viewModel;
  final String contact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<GenericCubit<int>, GenericCubitState<int>>(
      bloc: viewModel.resendIn,
      builder: (context, state) {
        final left = state.data;
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: context.motion.fast,
              child: left > 0
                  ? Padding(
                      key: const ValueKey('wait'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: UsaydSpace.s8,
                      ),
                      child: Text(
                        l10n.otpResendIn('$left'),
                        style: context.type.labelS.copyWith(
                          color: context.tokens.tx3,
                        ),
                      ),
                    )
                  : UsaydLink(
                      key: const ValueKey('resend'),
                      label: l10n.otpResend,
                      onPressed: () => viewModel.resend(contact),
                    ),
            ),
            UsaydLink(
              label: l10n.otpChangeContact,
              onPressed: () => context.go(AppRoute.register),
            ),
          ],
        );
      },
    );
  }
}
