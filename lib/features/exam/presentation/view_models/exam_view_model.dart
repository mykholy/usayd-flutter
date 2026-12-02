import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/error_reporter.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/exam/domain/entities/exam_entities.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/load_exam_usecase.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/save_exam_checkpoint_usecase.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/submit_exam_usecase.dart';

/// UX-MOBILE-007 · postExamCheckpoint / submit. The timer counts down to
/// the server deadline; final submission needs a connection.
class ExamViewModel {
  ExamViewModel({
    required LoadExamUseCase loadExam,
    required SaveExamCheckpointUseCase saveCheckpoint,
    required SubmitExamUseCase submitExam,
    required Clock clock,
  }) : _loadExam = loadExam,
       _saveCheckpoint = saveCheckpoint,
       _submitExam = submitExam,
       _clock = clock;

  final LoadExamUseCase _loadExam;
  final SaveExamCheckpointUseCase _saveCheckpoint;
  final SubmitExamUseCase _submitExam;
  final Clock _clock;
  bool _isDisposed = false;
  Timer? _ticker;
  final String _submitKey = newIdempotencyKey();

  final GenericCubit<ExamView?> exam = GenericCubit(null);
  final GenericCubit<String?> selected = GenericCubit(null);

  /// Device connectivity as seen by the last request; false shows the
  /// offline alert and disables submit.
  final GenericCubit<bool> online = GenericCubit(true);
  final GenericCubit<Duration> remaining = GenericCubit(Duration.zero);
  final GenericCubit<ExamAttempt?> submitted = GenericCubit(null);

  Future<void> load(String attemptId) async {
    if (await exam.load(() => _loadExam(attemptId))) _startTimer();
  }

  void _startTimer() {
    _ticker?.cancel();
    _tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final deadline = exam.state.data?.attempt.deadlineAt;
    if (deadline == null) return;
    final left = deadline.difference(_clock.nowUtc());
    remaining.onUpdateData(left.isNegative ? Duration.zero : left);
  }

  /// Every change sends a checkpoint with the attempt version; offline the
  /// answer stays on this device (encrypted queue, J13).
  Future<void> choose(String optionId) async {
    final view = exam.state.data;
    if (view == null) return;
    selected.onUpdateData(optionId);
    try {
      await _saveCheckpoint(
        CheckpointParams(
          attemptId: view.attempt.id,
          attemptVersion: view.attempt.version ?? 0,
          answers: [ExamAnswer(questionId: view.questionId, answer: optionId)],
          idempotencyKey: newIdempotencyKey(),
        ),
      );
      online.onUpdateData(true);
    } on Failure catch (e) {
      if (e.kind == FailureKind.offline) online.onUpdateData(false);
    } catch (e, s) {
      reportUnexpectedError(e, s);
    }
  }

  Future<void> submit() async {
    final view = exam.state.data;
    final answer = selected.state.data;
    if (view == null || answer == null || !online.state.data) return;
    await submitted.load(
      () => _submitExam(
        SubmitExamParams(
          attemptId: view.attempt.id,
          answers: [ExamAnswer(questionId: view.questionId, answer: answer)],
          idempotencyKey: _submitKey,
        ),
      ),
    );
  }

  void setOnline(bool value) => online.onUpdateData(value);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _ticker?.cancel();
    exam.close();
    selected.close();
    online.close();
    remaining.close();
    submitted.close();
  }
}
