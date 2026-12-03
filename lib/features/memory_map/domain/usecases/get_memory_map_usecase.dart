import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/memory_map/domain/entities/memory_map_entities.dart';
import 'package:usayd_flutter/features/memory_map/domain/repositories/memory_map_repository.dart';

/// Use case over [MemoryMapRepository.getMemoryMap].
class GetMemoryMapUseCase implements UseCase<MemoryMapView, NoParams> {
  const GetMemoryMapUseCase(this._repository);

  final MemoryMapRepository _repository;

  @override
  Future<MemoryMapView> call(NoParams params) => _repository.getMemoryMap();
}
