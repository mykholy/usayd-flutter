import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../../subscription/domain/repositories/lesson_calendar.dart';
import '../domain/entities/booking_entities.dart';
import 'slot_days.dart';
import 'view_models/booking_view_model.dart';

part 'items/booking_choose.dart';
part 'items/booking_done.dart';
part 'items/booking_review.dart';

/// UX-LEARNER-008 · /book/:teacherId (USYD-761, `booking_v1`). No prices and
/// no payment: lessons are paid with credits.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.teacherId});

  final String teacherId;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final viewModel = BookingViewModel(
    repository: sl(),
    clock: sl(),
    teacherId: widget.teacherId,
  );

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _back(BookingState state) {
    if (state.step == BookingStep.review) return viewModel.change();
    context.canPop() ? context.pop() : context.go(AppRoute.teachers);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GenericCubit<BookingState>, GenericCubitState<BookingState>>(
        bloc: viewModel.state,
        builder: (context, state) {
          final l10n = context.l10n;
          final now = state.data;
          return PopScope(
            canPop: now.step != BookingStep.review,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) viewModel.change();
            },
            child: UsaydMobileScaffold(
              screenId: 'UX-LEARNER-008',
              onRefresh: viewModel.load,
              header: NightHeader(
                title: l10n.bookTitle,
                onBack: () => _back(now),
              ),
              body: CubitStateView<BookingOptions>(
                cubit: viewModel.options,
                onRetry: viewModel.load,
                data: (options) => switch (now.step) {
                  BookingStep.choose => _Choose(viewModel, options, now),
                  BookingStep.done => _Done(options, now),
                  _ => _Review(viewModel, options, now),
                },
              ),
              stickyCta: switch (now.step) {
                BookingStep.choose => UsaydButton(
                  label: l10n.bookReview,
                  size: UsaydButtonSize.lg,
                  expand: true,
                  onPressed: now.slot == null ? null : viewModel.review,
                ),
                BookingStep.review || BookingStep.sending => UsaydButton(
                  label: l10n.bookConfirm,
                  size: UsaydButtonSize.lg,
                  expand: true,
                  loading: now.step == BookingStep.sending,
                  onPressed: now.step == BookingStep.sending
                      ? null
                      : () => unawaited(viewModel.confirm()),
                ),
                BookingStep.done => null,
              },
            ),
          );
        },
      );
}
