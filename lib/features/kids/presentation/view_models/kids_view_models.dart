import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';
import 'package:usayd_flutter/features/kids/domain/usecases/get_kids_mission_usecase.dart';
import 'package:usayd_flutter/features/kids/domain/usecases/get_kids_path_usecase.dart';
import 'package:usayd_flutter/features/kids/domain/usecases/get_kids_stars_usecase.dart';

/// UX-MOBILE-K02 · getLearnerLearningSummary.
class KidsMissionViewModel {
  KidsMissionViewModel({required GetKidsMissionUseCase getMission})
    : _get = getMission;

  final GetKidsMissionUseCase _get;
  bool _isDisposed = false;
  final GenericCubit<KidsMissionView?> mission = GenericCubit(null);

  Future<void> load() => mission.load(() => _get(const NoParams()));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    mission.close();
  }
}

/// UX-MOBILE-K05 · get__memory_map.
class KidsPathViewModel {
  KidsPathViewModel({required GetKidsPathUseCase getPath}) : _get = getPath;

  final GetKidsPathUseCase _get;
  bool _isDisposed = false;
  final GenericCubit<KidsPathView?> path = GenericCubit(null);

  Future<void> load() => path.load(() => _get(const NoParams()));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    path.close();
  }
}

/// UX-MOBILE-K08 · get__achievements (D-43). Private, no ranking.
class KidsStarsViewModel {
  KidsStarsViewModel({required GetKidsStarsUseCase getStars}) : _get = getStars;

  final GetKidsStarsUseCase _get;
  bool _isDisposed = false;
  final GenericCubit<KidsStarsView?> stars = GenericCubit(null);

  Future<void> load() => stars.load(() => _get(const NoParams()));

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    stars.close();
  }
}
