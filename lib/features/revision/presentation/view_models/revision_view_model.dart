import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/entities/revision_entities.dart';
import '../../domain/repositories/revision_repository.dart';

class RevisionState {
  const RevisionState({
    this.done = const {},
    this.rating,
    this.saving = false,
    this.failed = false,
  });

  /// Ratings by task id, for what is finished.
  final Map<String, SelfCheck> done;

  /// The rating picked for the task on screen.
  final SelfCheck? rating;
  final bool saving;
  final bool failed;
}

/// One task at a time, then a summary. A retry of one rating reuses its key.
class RevisionViewModel {
  RevisionViewModel({required RevisionRepository repository})
    : _repository = repository;

  final RevisionRepository _repository;
  bool _isDisposed = false;
  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<List<RevisionTask>?> tasks = GenericCubit(null);
  final GenericCubit<RevisionState> state = GenericCubit(const RevisionState());

  RevisionState get _now => state.state.data;

  Future<void> load() async {
    final ok = await tasks.load(_repository.getTasks);
    if (!ok || _isDisposed) return;
    state.onUpdateData(
      RevisionState(
        done: {
          for (final t in tasks.state.data ?? const <RevisionTask>[])
            t.id: ?t.rating,
        },
      ),
    );
  }

  /// The first task still to do; null when all are done.
  RevisionTask? get current {
    for (final t in tasks.state.data ?? const <RevisionTask>[]) {
      if (!_now.done.containsKey(t.id)) return t;
    }
    return null;
  }

  void rate(SelfCheck rating) {
    if (_now.saving) return;
    state.onUpdateData(RevisionState(done: _now.done, rating: rating));
  }

  Future<void> finish() async {
    final task = current;
    final rating = _now.rating;
    if (task == null || rating == null || _now.saving) return;
    final decision = '${task.id}|${rating.name}';
    if (_keyFor != decision) {
      _key = newIdempotencyKey();
      _keyFor = decision;
    }
    final done = _now.done;
    state.onUpdateData(RevisionState(done: done, rating: rating, saving: true));
    try {
      await _repository.complete(
        taskId: task.id,
        rating: rating,
        idempotencyKey: _key,
      );
      if (_isDisposed) return;
      state.onUpdateData(RevisionState(done: {...done, task.id: rating}));
    } on Failure {
      if (_isDisposed) return;
      state.onUpdateData(
        RevisionState(done: done, rating: rating, failed: true),
      );
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    tasks.close();
    state.close();
  }
}
