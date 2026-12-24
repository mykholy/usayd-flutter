import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';

/// USYD-780 · the renewal side of “My subscription”. It loads beside the
/// billing view and never fails the screen: without it the renewal card and
/// the renewal actions are simply not shown, and the status card falls back
/// to what the billing read says.
class RenewalViewModel {
  RenewalViewModel({required RenewalRepository repository, this.learnerId})
    : _repository = repository;

  final RenewalRepository _repository;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  final GenericCubit<RenewalState?> renewal = GenericCubit(null);

  Future<void> load() async {
    try {
      final state = await _repository.getRenewal(learnerId: learnerId);
      if (_isDisposed) return;
      renewal.onUpdateData(state);
    } on Failure {
      // The last good renewal stays; see the class comment.
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    renewal.close();
  }
}
