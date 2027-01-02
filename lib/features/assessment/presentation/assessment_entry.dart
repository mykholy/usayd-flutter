import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/child_account.dart';

/// The way into the free assessment (USYD-774): for a learner with no plan.
/// Nothing when `booking_v1` is off or for a child, whose guardian books.
class AssessmentEntry extends StatelessWidget {
  const AssessmentEntry({super.key, this.teacherId});

  final String? teacherId;

  @override
  Widget build(BuildContext context) {
    if (!sl<FeatureFlags>().bookingV1 || context.isChildAccount) {
      return const SizedBox.shrink();
    }
    return UsaydButton(
      key: const ValueKey('assessment-entry'),
      label: context.l10n.assessStart,
      variant: UsaydButtonVariant.secondary,
      expand: true,
      onPressed: () => unawaited(
        context.push(
          Uri(
            path: AppRoute.assessment,
            queryParameters: teacherId == null ? null : {'teacher': teacherId},
          ).toString(),
        ),
      ),
    );
  }
}
