import '../../../../core/contracts/api_contract.dart';
import '../entities/memory_map_entities.dart';

/// Data port for the memory map.
abstract interface class MemoryMapRepository {
  @OperationId('get__memory_map')
  Future<MemoryMapView> getMemoryMap();
}
