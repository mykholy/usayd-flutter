import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/payment_ports.dart';

/// “Your bank is still confirming” on Today (USYD-777), until the server
/// answers. The first one found after a launch opens the confirm screen.
class PendingPaymentBanner extends StatefulWidget {
  const PendingPaymentBanner({super.key});

  @override
  State<PendingPaymentBanner> createState() => _PendingPaymentBannerState();
}

class _PendingPaymentBannerState extends State<PendingPaymentBanner> {
  bool _pending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final record = await sl<PendingPaymentStore>().read();
    if (!mounted) return;
    final account = sl<SessionCubit>().state.data.user?.id.toString();
    final open = record?.paymentId != null && record?.accountId == account;
    setState(() => _pending = open);
    final resumed = sl<PaymentResume>();
    if (open && !resumed.done) {
      resumed.done = true;
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    await context.push(AppRoute.subscribeConfirm);
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    if (!_pending) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('today-pending-payment'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        InlineAlert(tone: AlertTone.warn, title: l10n.paymentPending, body: ''),
        UsaydButton(
          key: const ValueKey('today-pending-payment-open'),
          label: l10n.paymentCheckAgain,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: () => unawaited(_open()),
        ),
      ],
    );
  }
}
