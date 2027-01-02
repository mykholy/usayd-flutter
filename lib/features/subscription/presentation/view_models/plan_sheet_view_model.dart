import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/learner_ref.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/subscription_repository.dart';

/// The plan and term the learner chose, kept for the next steps of the
/// journey (teacher, schedule, hold, pay).
class SubscribeDraft {
  SubscribeSelection? selection;

  /// The teacher chosen for the plan (USYD-761).
  String? teacherId;
  String? teacherName;

  /// The teacher who assessed the learner (USYD-774): Subscribe goes straight
  /// to their times.
  ({String planId, String id, String name})? recommendedTeacher;

  /// Times the review step found taken: the schedule marks them busy.
  Set<DateTime> takenStarts = {};

  /// The weekly pattern and the dates it gives, after any single swaps
  /// (USYD-775). Survives going back from the review step.
  WeeklyPattern? pattern;
  List<PlannedLesson> lessons = const [];
  String? learnerZoneId;

  /// The child this purchase is for; null when the learner buys for
  /// themselves. The one place the choice is kept (USYD-783).
  final GenericCubit<LearnerRef?> forChild = GenericCubit(null);

  /// Another learner is another purchase: nothing chosen for one carries
  /// over to the other.
  void pickLearner(LearnerRef? child) {
    if (child?.id == forChild.state.data?.id) return;
    _clear();
    forChild.onUpdateData(child);
  }

  /// Signing out: the next account starts with nothing.
  void reset() {
    _clear();
    forChild.onUpdateData(null);
  }

  void _clear() {
    selection = null;
    teacherId = null;
    teacherName = null;
    recommendedTeacher = null;
    takenStarts = {};
    pattern = null;
    lessons = const [];
    learnerZoneId = null;
  }
}

/// USYD-773 · plan sheet. Decides what the learner sees instead of prices
/// and Subscribe; the app never computes a price (USYD-772).
class PlanSheetViewModel {
  PlanSheetViewModel({
    required SubscriptionRepository repository,
    required FeatureFlags flags,
    required SubscribeDraft draft,
  }) : _repository = repository,
       _flags = flags,
       _draft = draft;

  final SubscriptionRepository _repository;
  final FeatureFlags _flags;
  final SubscribeDraft _draft;
  bool _isDisposed = false;

  final GenericCubit<PlanCatalog?> catalog = GenericCubit(null);
  final GenericCubit<PlanTerm> term = GenericCubit(PlanTerm.monthly);

  /// True once “Notify me” went through, so the button says so.
  final GenericCubit<bool> notified = GenericCubit(false);

  /// The child the plan would be for; null for the learner themselves.
  LearnerRef? get forChild => _draft.forChild.state.data;

  GenericCubit<LearnerRef?> get chosenChild => _draft.forChild;

  Future<void> load() => catalog.load(_repository.getCatalog);

  void pickTerm(PlanTerm value) => term.onUpdateData(value);

  /// A child (Kids profile, or a minor in limited mode) never sees a price
  /// (S11); checkout off comes next; then sign-in; then the country.
  PlanAvailability availability(
    PlanCatalog value, {
    required bool isChild,
    required bool signedIn,
  }) {
    if (isChild) return PlanAvailability.guardian;
    if (!_flags.checkoutV1) return PlanAvailability.soon;
    if (!signedIn) return PlanAvailability.signedOut;
    if (!value.countryServed) return PlanAvailability.countryNotServed;
    return PlanAvailability.ready;
  }

  /// Remembers the choice for the teacher and schedule steps.
  void choose(SubscriptionPlan plan) {
    _draft.selection = SubscribeSelection(
      planId: plan.id,
      term: term.state.data,
      planName: plan.name,
    );
    if (_draft.recommendedTeacher case final t? when t.planId == plan.id) {
      _draft
        ..teacherId = t.id
        ..teacherName = t.name;
    }
  }

  /// The recommendation is for its own plan only.
  bool hasTeacher(String planId) => _draft.recommendedTeacher?.planId == planId;

  /// Returns true when the learner is on the waitlist.
  Future<bool> notifyMe(String planId) async {
    try {
      await _repository.joinWaitlist(planId: planId);
      notified.onUpdateData(true);
      return true;
    } on Failure {
      return false;
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    catalog.close();
    term.close();
    notified.close();
  }
}
