import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/repositories/recovery_repository.dart';

enum RecoveryStep { contact, code, password, done }

enum RecoveryProblem {
  none,
  contactInvalid,
  codeWrong,
  codeExpired,
  tooMany,
  failed,
}

class RecoveryState {
  const RecoveryState({
    this.step = RecoveryStep.contact,
    this.problem = RecoveryProblem.none,
    this.busy = false,
    this.code = '',
  });

  final RecoveryStep step;
  final RecoveryProblem problem;
  final bool busy;
  final String code;
}

/// UX-AUTH-004 · contact → code → new password → done. The password and the
/// code are not stored or logged.
class RecoveryViewModel {
  RecoveryViewModel({required RecoveryRepository repository})
    : _repository = repository;

  final RecoveryRepository _repository;
  bool _isDisposed = false;
  String _contact = '';

  final GenericCubit<RecoveryState> state = GenericCubit(const RecoveryState());

  RecoveryState get _now => state.state.data;

  String get contact => _contact;

  /// An e-mail or a phone number; the server checks it again.
  static bool validContact(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value) ||
      RegExp(r'^\+?[0-9 ]{7,15}$').hasMatch(value);

  void _set(
    RecoveryStep step, {
    RecoveryProblem problem = RecoveryProblem.none,
    bool busy = false,
    String? code,
  }) {
    if (_isDisposed) return;
    state.onUpdateData(
      RecoveryState(
        step: step,
        problem: problem,
        busy: busy,
        code: code ?? _now.code,
      ),
    );
  }

  Future<void> sendCode(String contact) async {
    if (_now.busy) return;
    final value = contact.trim();
    if (!validContact(value)) {
      return _set(_now.step, problem: RecoveryProblem.contactInvalid);
    }
    _set(_now.step, busy: true);
    try {
      await _repository.requestCode(value);
      _contact = value;
      _set(RecoveryStep.code, code: '');
    } on Failure catch (f) {
      _set(_now.step, problem: _problem(f));
    }
  }

  void enterCode(String code) {
    _set(RecoveryStep.code, code: code);
    if (code.length == 6) _set(RecoveryStep.password);
  }

  Future<void> reset(String password) async {
    if (_now.busy || _now.step != RecoveryStep.password) return;
    _set(RecoveryStep.password, busy: true);
    try {
      await _repository.reset(
        contact: _contact,
        code: _now.code,
        password: password,
      );
      _set(RecoveryStep.done, code: '');
    } on Failure catch (f) {
      final problem = _problem(f);
      final codeProblem =
          problem == RecoveryProblem.codeWrong ||
          problem == RecoveryProblem.codeExpired;
      _set(
        codeProblem ? RecoveryStep.code : RecoveryStep.password,
        problem: problem,
        code: codeProblem ? '' : null,
      );
    }
  }

  /// One step back; false when there is nowhere to go inside the flow.
  bool back() {
    switch (_now.step) {
      case RecoveryStep.code:
        _set(RecoveryStep.contact, code: '');
      case RecoveryStep.password:
        _set(RecoveryStep.code, code: '');
      case RecoveryStep.contact || RecoveryStep.done:
        return false;
    }
    return true;
  }

  RecoveryProblem _problem(Failure f) {
    if (f.kind == FailureKind.rateLimited) return RecoveryProblem.tooMany;
    return switch (f.errorMessage) {
      'INVALID_OTP' => RecoveryProblem.codeWrong,
      'CODE_EXPIRED' => RecoveryProblem.codeExpired,
      _ => RecoveryProblem.failed,
    };
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    state.close();
  }
}
