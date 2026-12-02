import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import 'view_models/otp_view_model.dart';
import 'widgets/auth_form_card.dart';
import 'widgets/auth_ornament.dart';

part 'items/otp_badge.dart';
part 'items/otp_form.dart';
part 'items/otp_resend_row.dart';
part 'items/otp_verified.dart';

/// Contact verification after sign-up (UX-AUTH-001 anatomy: OTP).
/// Verify / resend are API gaps: fixtures in dev, NOT_INTEGRATED in prod.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.contact});

  final String contact;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final viewModel = sl<OtpViewModel>();

  @override
  void initState() {
    super.initState();
    viewModel.start();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<GenericCubit<bool?>, GenericCubitState<bool?>>(
      bloc: viewModel.verified,
      listenWhen: (p, c) => c is GenericUpdatedState<bool?> && c.data == true,
      listener: (context, _) => Future<void>.delayed(
        context.motion.enabled
            ? const Duration(milliseconds: 1400)
            : const Duration(milliseconds: 600),
        () {
          if (context.mounted) context.go(AppRoute.auth);
        },
      ),
      child: UsaydMobileScaffold(
        screenId: 'UX-AUTH-001-OTP',
        header: NightHeader(
          title: l10n.otpTitle,
          onBack: () => context.go(AppRoute.register),
          hero: const _OtpBadge(),
        ),
        body: RiseIn(
          child: AuthFormCard(
            child: _OtpForm(viewModel: viewModel, contact: widget.contact),
          ),
        ),
      ),
    );
  }
}
