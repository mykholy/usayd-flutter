import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';

/// State of the pay step.
enum PayOutcome { idle, paying, expired, failed }

/// UX-MOBILE-019 · pay a hold. The teacher is notified by the server once
/// payment succeeds; the app only shows the result.
class ConsultationPayViewModel {
  ConsultationPayViewModel({required ConsultationRepository repository})
    : _repository = repository;

  final ConsultationRepository _repository;
  bool _isDisposed = false;

  final GenericCubit<PayOutcome> outcome = GenericCubit(PayOutcome.idle);
  final GenericCubit<Consultation?> booked = GenericCubit(null);

  Future<void> pay(String holdId) async {
    if (outcome.state.data == PayOutcome.paying) return; // double tap
    outcome.onUpdateData(PayOutcome.paying);
    try {
      booked.onUpdateData(await _repository.pay(holdId));
      outcome.onUpdateData(PayOutcome.idle);
    } on Failure catch (f) {
      outcome.onUpdateData(
        f.errorMessage == 'HOLD_EXPIRED'
            ? PayOutcome.expired
            : PayOutcome.failed,
      );
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    outcome.close();
    booked.close();
  }
}
