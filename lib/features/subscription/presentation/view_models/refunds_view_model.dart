import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/refund_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/refund_repository.dart';

/// USYD-782 · where each refund request is, for the payments list. Beside
/// “My subscription”, a failed read leaves the payments as they were.
class RefundsViewModel {
  RefundsViewModel({required RefundRepository repository, this.learnerId})
    : _repository = repository;

  final RefundRepository _repository;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  /// By payment id.
  final GenericCubit<Map<String, RefundRequest>> byPayment = GenericCubit(
    const {},
  );

  Future<void> load() async {
    try {
      final all = await _repository.getRefunds(learnerId: learnerId);
      if (_isDisposed) return;
      byPayment.onUpdateData({for (final r in all) r.paymentId: r});
    } on Failure {
      // Keep the last good view.
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    byPayment.close();
  }
}
