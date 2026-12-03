import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/memory_map/domain/entities/memory_map_entities.dart';
import 'package:usayd_flutter/features/memory_map/domain/repositories/memory_map_repository.dart';
import '../datasources/memory_map_remote_data_source.dart';

/// MemoryMapRepository backed by [MemoryMapRemoteDataSource].
class MemoryMapRepositoryImpl implements MemoryMapRepository {
  const MemoryMapRepositoryImpl(this._remote);

  final MemoryMapRemoteDataSource _remote;

  @override
  Future<MemoryMapView> getMemoryMap() =>
      guardFailure(() => _remote.getMemoryMap());
}
