import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../assessment/presentation/assessment_entry.dart';
import '../../subscription/presentation/view_models/plan_sheet_view_model.dart';
import '../domain/entities/today_entities.dart';
import 'widgets/home_showcase.dart';

part 'items/teacher_credentials_card.dart';
part 'items/teacher_facts_grid.dart';
part 'items/teacher_profile_body.dart';
part 'items/teacher_profile_hero.dart';

/// UX-MOBILE-017 · teacher profile, opened from a featured teacher card
/// (the card passes the [teacher]). No ratings or learner counts by design.
/// Without a teacher (e.g. a cold deep link) it shows TEACHER_NOT_FOUND.
class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key, required this.teacher});

  final FeaturedTeacher? teacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = teacher;
    // Subscribing: a plan was chosen on the plan sheet and `checkout_v1` is on.
    final choosing =
        sl<FeatureFlags>().checkoutV1 && sl<SubscribeDraft>().selection != null;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-017',
      header: NightHeader(
        title: l10n.teacherProfileTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
        hero: t == null ? null : _TeacherProfileHero(teacher: t),
        photo: const AssetImage(UsaydAssets.photoAzharCourtyard),
        photoAlignment: const Alignment(0, -0.6),
      ),
      body: t == null
          ? StatePanel(
              kind: StatePanelKind.error,
              title: l10n.stateErrorTitle,
              body: l10n.stateErrorBody('TEACHER_NOT_FOUND'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s16,
              children: [
                _TeacherProfileBody(teacher: t),
                // Not while choosing a teacher for a plan.
                if (!choosing) AssessmentEntry(teacherId: t.id),
              ],
            ),
      stickyCta: t == null
          ? null
          : UsaydButton(
              label: choosing ? l10n.teacherContinuePlan : l10n.teacherBook,
              icon: UsaydIcons.calendarPlus,
              variant: UsaydButtonVariant.accent,
              size: UsaydButtonSize.lg,
              expand: true,
              onPressed: () {
                if (!choosing) {
                  context.push(
                    sl<FeatureFlags>().bookingV1
                        ? AppRoute.book(t.id)
                        : AppRoute.web(WebDestination.booking),
                  );
                  return;
                }
                // Subscribing: this teacher takes the plan (USYD-775).
                sl<SubscribeDraft>()
                  ..teacherId = t.id
                  ..teacherName = t.name;
                context.push(AppRoute.subscribeSchedule);
              },
            ),
    );
  }
}
