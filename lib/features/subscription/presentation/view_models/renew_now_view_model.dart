import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/renewal_repository.dart';

/// USYD-780 · “Renew now” / “Pay now”: the server's new quote for a renewal
/// the learner has to complete. Paying it is the pay step (USYD-777, parked),
/// so this stops at the quote.
class RenewNowViewModel {
  RenewNowViewModel({required RenewalRepository repository, this.learnerId})
    : _repository = repository;

  final RenewalRepository _repository;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  final GenericCubit<RenewalQuote?> quote = GenericCubit(null);

  Future<void> load() =>
      quote.load(() => _repository.getRenewalQuote(learnerId: learnerId));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    quote.close();
  }
}
