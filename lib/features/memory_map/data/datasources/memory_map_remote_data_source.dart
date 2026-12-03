import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/memory_map/domain/entities/memory_map_entities.dart';

/// Remote data source for MemoryMapRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class MemoryMapRemoteDataSource {
  Future<MemoryMapView> getMemoryMap();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingMemoryMapRemoteDataSource implements MemoryMapRemoteDataSource {
  const PendingMemoryMapRemoteDataSource();

  @override
  Future<MemoryMapView> getMemoryMap() =>
      Future.error(const Failure.notIntegrated());
}
