import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/common/clock.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/today_entities.dart';
import '../domain/teacher_filter.dart';
import 'view_models/today_view_model.dart';
import 'widgets/home_showcase.dart';
import 'widgets/teacher_filters.dart';

/// UX-MOBILE-016 · all featured teachers as a vertical list of rich cards,
/// under the same night header as Today. No ratings or learner counts.
class TeachersScreen extends StatefulWidget {
  const TeachersScreen({super.key});

  @override
  State<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends State<TeachersScreen> {
  final viewModel = sl<TodayViewModel>();
  final _search = TextEditingController();
  TeacherFilter filter = const TeacherFilter();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    _search.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Widget _card(BuildContext context, TodayView view, FeaturedTeacher teacher) {
    final booking = sl<FeatureFlags>().bookingV1;
    final next = view.nextSlots[teacher.id];
    final zone = view.zoneId;
    return FeaturedTeacherCard(
      teacher: teacher,
      nextSlot: booking && next != null && zone != null
          ? context.l10n.teachersNextSlot(
              '${context.fmt.shortDate(next, zone)} · '
              '${context.fmt.time(next, zone)}',
            )
          : null,
      onBook: booking
          ? () => unawaited(context.push(AppRoute.book(teacher.id)))
          : null,
      onViewProfile: () => unawaited(
        context.push(AppRoute.teacherProfile(teacher.id), extra: teacher),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = sl<FeatureFlags>().bookingV1;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-016',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.homeTeachersTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
        hero: Text(
          l10n.homeTeachersNote,
          style: context.type.body.copyWith(color: context.surfaceTx2),
        ),
        photo: const AssetImage(UsaydAssets.photoAzharCourtyard),
        photoAlignment: const Alignment(0, -0.35),
      ),
      body: CubitStateView<TodayView>(
        cubit: viewModel.today,
        onRetry: viewModel.load,
        isEmpty: (v) => v.featuredTeachers.isEmpty,
        data: (view) {
          final now = sl<Clock>().nowUtc();
          final shown = [
            for (final t in view.featuredTeachers)
              if (!booking ||
                  filter.matches(
                    t,
                    nextSlotUtc: view.nextSlots[t.id],
                    nowUtc: now,
                  ))
                t,
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              if (booking)
                TeacherFilters(
                  search: _search,
                  filter: filter,
                  onChanged: (f) => setState(() => filter = f),
                ),
              if (shown.isEmpty) InlineAlert(title: l10n.teachersNoMatch),
              for (var i = 0; i < shown.length; i++)
                ScrollReveal(
                  key: ValueKey('teacher-card-${shown[i].id}'),
                  index: i,
                  builder: (context, _) => _card(context, view, shown[i]),
                ),
              Text(
                l10n.homeTeachersNoRatings,
                style: context.type.caption.copyWith(color: context.tokens.tx2),
              ),
            ],
          );
        },
      ),
    );
  }
}
