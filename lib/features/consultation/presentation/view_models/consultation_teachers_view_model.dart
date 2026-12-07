import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';

/// UX-MOBILE-019 · the teachers who accept fiqh consultations.
class ConsultationTeachersViewModel {
  ConsultationTeachersViewModel({required ConsultationRepository repository})
    : _repository = repository;

  final ConsultationRepository _repository;
  bool _isDisposed = false;

  final GenericCubit<ConsultationCatalog?> catalog = GenericCubit(null);

  Future<void> load() => catalog.load(_repository.listTeachers);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    catalog.close();
  }
}
