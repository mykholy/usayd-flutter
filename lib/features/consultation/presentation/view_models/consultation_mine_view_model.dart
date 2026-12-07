import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';

/// UX-MOBILE-019 · the learner's own consultations, newest first.
class ConsultationMineViewModel {
  ConsultationMineViewModel({required ConsultationRepository repository})
    : _repository = repository;

  final ConsultationRepository _repository;
  bool _isDisposed = false;

  final GenericCubit<List<Consultation>?> items = GenericCubit(null);

  Future<void> load() => items.load(_repository.mine);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    items.close();
  }
}
