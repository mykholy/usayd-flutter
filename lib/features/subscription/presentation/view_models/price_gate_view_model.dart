import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';

/// USYD-780 · decides whether the blocking price-change notice shows when the
/// app opens. It asks the server every launch, so an unanswered notice
/// returns until it is answered. Behind `checkout_v1`; never for Kids or
/// teachers (the caller says who is eligible).
///
/// If the server cannot be reached the notice does not show: the server never
/// renews at a new price without the learner's answer, so the app does not
/// lock a learner out because the network failed.
class PriceGateViewModel {
  PriceGateViewModel({
    required RenewalRepository repository,
    required FeatureFlags flags,
  }) : _repository = repository,
       _flags = flags;

  final RenewalRepository _repository;
  final FeatureFlags _flags;
  bool _isDisposed = false;

  final GenericCubit<PriceChange?> pending = GenericCubit(null);

  Future<void> check({required bool eligible}) async {
    if (!_flags.checkoutV1 || !eligible) return;
    try {
      final state = await _repository.getRenewal();
      if (_isDisposed) return;
      pending.onUpdateData(state.priceChange);
    } on Failure {
      // Keep the app usable; see the class comment.
    }
  }

  /// The learner answered: the notice goes away.
  void answered() {
    if (!_isDisposed) pending.onUpdateData(null);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    pending.close();
  }
}
