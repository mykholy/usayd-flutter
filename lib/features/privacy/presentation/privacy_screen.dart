import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../auth/presentation/child_account.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/repositories/privacy_repository.dart';
import 'view_models/privacy_view_model.dart';

/// /settings/privacy (USYD-760): consent, data requests and the policy. A
/// child cannot send a request (O-04).
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final viewModel = sl<PrivacyViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
    // The context is not readable yet in initState; the card below is only
    // built for a child, and only then is the answer shown.
    if (sl<FeatureFlags>().guardianConsentV1) {
      unawaited(viewModel.loadConsent());
    }
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> ask(DataRequestKind kind) async {
    final l10n = context.l10n;
    final toast = context.toast;
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.privacyAsk(kind.name),
      body: l10n.privacyAskBody,
      confirmLabel: l10n.privacySend,
      destructive: kind == DataRequestKind.deletion,
    );
    if (!confirmed || !mounted) return;
    if (!await viewModel.request(kind)) toast.error(l10n.notifFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = context.isChildAccount;
    return UsaydMobileScaffold(
      screenId: 'PRIVACY-DATA',
      header: NightHeader(
        title: l10n.accountPrivacy,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.settings),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s16,
        children: [
          if (child) ...[
            if (sl<FeatureFlags>().guardianConsentV1)
              CubitStateView<GuardianAskStatus>(
                cubit: viewModel.consent,
                skeleton: SkeletonLayout.rows,
                onRetry: () => unawaited(viewModel.loadConsent()),
                data: (status) => InlineAlert(
                  title: l10n.privacyConsentTitle,
                  body: l10n.privacyConsent(status.name),
                  tone: status == GuardianAskStatus.approved
                      ? AlertTone.ok
                      : AlertTone.info,
                ),
              ),
            InlineAlert(title: l10n.privacyChild),
          ] else
            CubitStateView<Set<DataRequestKind>>(
              cubit: viewModel.pending,
              skeleton: SkeletonLayout.rows,
              onRetry: () => unawaited(viewModel.load()),
              data: (pending) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  for (final kind in DataRequestKind.values)
                    if (pending.contains(kind))
                      InlineAlert(
                        tone: AlertTone.ok,
                        title: l10n.privacyReceived(kind.name),
                      )
                    else
                      UsaydButton(
                        label: l10n.privacyAsk(kind.name),
                        expand: true,
                        variant: kind == DataRequestKind.deletion
                            ? UsaydButtonVariant.danger
                            : UsaydButtonVariant.secondary,
                        onPressed: () => unawaited(ask(kind)),
                      ),
                ],
              ),
            ),
          // No approved privacy policy link yet: the owner provides it.
          ContentSlot.owner(
            slotKey: 'legal.privacy_policy',
            safeState: InlineAlert(title: l10n.privacyPolicySoon),
          ),
        ],
      ),
    );
  }
}
