import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/competition/domain/entities/competition_entities.dart';
import 'package:usayd_flutter/features/competition/domain/usecases/get_competitions_usecase.dart';

/// UX-MOBILE-008 · get__competitions__competitionId.
class CompetitionViewModel {
  CompetitionViewModel({required GetCompetitionsUseCase getCompetitions})
    : _getCompetitions = getCompetitions;

  final GetCompetitionsUseCase _getCompetitions;
  bool _isDisposed = false;

  final GenericCubit<CompetitionView?> competitions = GenericCubit(null);

  /// Minors in limited mode see the no-permission state (O-04); the
  /// server still enforces it.
  Future<void> load({required bool limited}) async {
    if (limited) {
      competitions.onErrorState(const Failure.forbidden());
      return;
    }
    await competitions.load(() => _getCompetitions(const NoParams()));
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    competitions.close();
  }
}
