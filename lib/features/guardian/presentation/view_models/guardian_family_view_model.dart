import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/domain/repositories/guardian_repository.dart';

enum FamilyPhase { loading, ready, empty, failed }

enum WithdrawStep {
  none,
  explain, // what withdrawing means, before anything happens
  working,
  done,
  failed,
}

/// USYD-783 · the guardian's children and what they agreed to for each, and
/// withdrawing a consent (USYD-343). Withdrawal is explained first: the
/// guardian reads what it does and confirms (D11 is the owner's decision, so
/// the app promises nothing about the lessons; the server decides and the
/// child's view follows it).
class GuardianFamilyViewModel {
  GuardianFamilyViewModel({required GuardianRepository repository})
    : _repository = repository;

  final GuardianRepository _repository;
  bool _isDisposed = false;

  final GenericCubit<FamilyPhase> phase = GenericCubit(FamilyPhase.loading);
  final GenericCubit<List<GuardianChild>> children = GenericCubit(const []);
  final GenericCubit<WithdrawStep> withdrawStep = GenericCubit(
    WithdrawStep.none,
  );

  GuardianChild? targetChild;
  ConsentReceipt? target;
  Failure? lastFailure;

  Future<void> load() async {
    phase.onUpdateData(FamilyPhase.loading);
    await _refresh();
  }

  Future<bool> _refresh() async {
    try {
      final list = await _repository.getChildren();
      if (_isDisposed) return false;
      children.onUpdateData(list);
      phase.onUpdateData(list.isEmpty ? FamilyPhase.empty : FamilyPhase.ready);
      return true;
    } on Failure catch (f) {
      if (_isDisposed) return false;
      lastFailure = f;
      phase.onUpdateData(FamilyPhase.failed);
      return false;
    }
  }

  /// Opens the explanation for one consent. Only an approved one can be
  /// withdrawn.
  void beginWithdraw(GuardianChild child, ConsentReceipt receipt) {
    if (!receipt.canWithdraw) return;
    targetChild = child;
    target = receipt;
    withdrawStep.onUpdateData(WithdrawStep.explain);
  }

  void cancelWithdraw() {
    if (withdrawStep.state.data == WithdrawStep.working) return;
    target = null;
    targetChild = null;
    withdrawStep.onUpdateData(WithdrawStep.none);
  }

  Future<void> confirmWithdraw() async {
    final t = target;
    if (t == null || withdrawStep.state.data != WithdrawStep.explain) return;
    withdrawStep.onUpdateData(WithdrawStep.working);
    try {
      await _repository.withdrawConsent(t.id);
    } on Failure catch (f) {
      if (_isDisposed) return;
      // 409: it was already withdrawn somewhere else; reading it again shows
      // the truth.
      if (f.code != 409) {
        lastFailure = f;
        withdrawStep.onUpdateData(WithdrawStep.failed);
        return;
      }
    }
    if (_isDisposed) return;
    await _refresh();
    if (_isDisposed) return;
    withdrawStep.onUpdateData(WithdrawStep.done);
  }

  /// Closes the result or the failure.
  void closeWithdraw() {
    target = null;
    targetChild = null;
    withdrawStep.onUpdateData(WithdrawStep.none);
  }

  /// After a failed withdrawal: read the explanation again to retry.
  void backToExplain() {
    if (withdrawStep.state.data == WithdrawStep.failed) {
      withdrawStep.onUpdateData(WithdrawStep.explain);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    phase.close();
    children.close();
    withdrawStep.close();
  }
}
