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
  late final StreamSubscription<void> _changes;

  @override
  void initState() {
    super.initState();
    // Today stays mounted under the journey: follow the record.
    _changes = sl<PendingPaymentStore>().changes.listen((_) => _load());
    unawaited(_load(reopen: true));
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }

  Future<void> _load({bool reopen = false}) async {
    final record = await sl<PendingPaymentStore>().read();
    if (!mounted) return;
    final account = sl<SessionCubit>().state.data.user?.id.toString();
    final open = record?.paymentId != null && record?.accountId == account;
    setState(() => _pending = open);
    final resumed = sl<PaymentResume>();
    if (reopen && open && !resumed.done) {
      resumed.done = true;
      unawaited(_open());
    }
  }

  Future<void> _open() => context.push(AppRoute.subscribeConfirm);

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
