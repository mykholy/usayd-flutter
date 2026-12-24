import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/domain/repositories/guardian_repository.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/learner_ref.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

/// USYD-783 · “Buying for”: the guardian's children. The choice itself lives
/// in [SubscribeDraft]; an adult with no children sees nothing.
class LearnerSwitcherViewModel {
  LearnerSwitcherViewModel({
    required GuardianRepository repository,
    required FeatureFlags flags,
    required this.draft,
  }) : _repository = repository,
       _flags = flags;

  final GuardianRepository _repository;
  final FeatureFlags _flags;
  final SubscribeDraft draft;
  bool _isDisposed = false;

  final GenericCubit<List<GuardianChild>> children = GenericCubit(const []);
  final GenericCubit<bool> failed = GenericCubit(false);

  Future<void> load() async {
    if (!_flags.guardianConsentV1) return;
    failed.onUpdateData(false);
    try {
      final list = await _repository.getChildren();
      if (_isDisposed) return;
      final chosen = draft.forChild.state.data;
      // Gone, or the consent was withdrawn since: back to “myself”.
      if (chosen != null && !list.any((c) => c.id == chosen.id && c.canEnrol)) {
        draft.pickLearner(null);
      }
      children.onUpdateData(list);
    } on Failure {
      if (_isDisposed) return;
      failed.onUpdateData(true);
    }
  }

  void pickSelf() => draft.pickLearner(null);

  void pick(GuardianChild child) {
    if (!child.canEnrol) return;
    draft.pickLearner(LearnerRef(id: child.id, name: child.name));
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    children.close();
    failed.close();
  }
}
