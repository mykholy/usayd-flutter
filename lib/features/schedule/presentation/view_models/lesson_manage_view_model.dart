import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/lesson_change_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/lesson_change_repository.dart';

/// USYD-781 · what the server allows for one booked lesson: cancel,
/// reschedule, a pending request, a makeup offer, “what happened”. The app
/// never works eligibility out from dates.
class LessonManageViewModel {
  LessonManageViewModel({
    required LessonChangeRepository repository,
    required this.bookingId,
  }) : _repository = repository;

  final LessonChangeRepository _repository;
  final String bookingId;
  bool _isDisposed = false;

  final GenericCubit<LessonManage?> manage = GenericCubit(null);

  Future<void> load() => manage.load(() => _repository.getManage(bookingId));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    manage.close();
  }
}
