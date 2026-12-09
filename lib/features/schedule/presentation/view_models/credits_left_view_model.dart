import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';

/// USYD-781 · credits for an extra lesson, shown on Schedule: with credits
/// the learner books another lesson (no payment step); with none, the
/// renewal date and what the server allows (top up, change plan).
class CreditsLeftViewModel {
  CreditsLeftViewModel({required LessonChangeRepository repository})
    : _repository = repository;

  final LessonChangeRepository _repository;
  bool _isDisposed = false;

  final GenericCubit<CreditsLeft?> credits = GenericCubit(null);

  Future<void> load() => credits.load(_repository.getCreditsLeft);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    credits.close();
  }
}
