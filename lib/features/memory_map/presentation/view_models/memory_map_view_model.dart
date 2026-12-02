import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/memory_map/domain/entities/memory_map_entities.dart';
import 'package:usayd_flutter/features/memory_map/domain/usecases/get_memory_map_usecase.dart';

/// UX-MOBILE-005 · get__memory_map.
class MemoryMapViewModel {
  MemoryMapViewModel({required GetMemoryMapUseCase getMemoryMap})
    : _getMemoryMap = getMemoryMap;

  final GetMemoryMapUseCase _getMemoryMap;
  bool _isDisposed = false;

  final GenericCubit<MemoryMapView?> memoryMap = GenericCubit(null);

  Future<void> load() => memoryMap.load(() => _getMemoryMap(const NoParams()));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    memoryMap.close();
  }
}
