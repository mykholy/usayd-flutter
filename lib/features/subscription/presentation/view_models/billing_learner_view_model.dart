import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/domain/repositories/guardian_repository.dart';

/// USYD-783 · whose billing a guardian is looking at. Only the list: the
/// choice belongs to the screen and never touches the purchase draft. Every
/// child can be viewed, with or without a consent: their payments stay
/// readable after a withdrawal.
class BillingLearnerViewModel {
  BillingLearnerViewModel({
    required GuardianRepository repository,
    required FeatureFlags flags,
  }) : _repository = repository,
       _flags = flags;

  final GuardianRepository _repository;
  final FeatureFlags _flags;
  bool _isDisposed = false;

  final GenericCubit<List<GuardianChild>> children = GenericCubit(const []);
  final GenericCubit<bool> failed = GenericCubit(false);

  Future<void> load() async {
    if (!_flags.guardianConsentV1) return;
    failed.onUpdateData(false);
    try {
      final list = await _repository.getChildren();
      if (_isDisposed) return;
      children.onUpdateData(list);
    } on Failure {
      if (_isDisposed) return;
      failed.onUpdateData(true);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    children.close();
    failed.close();
  }
}
