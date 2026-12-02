import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/ai_coach/domain/entities/coach_entities.dart';
import 'package:usayd_flutter/features/ai_coach/domain/usecases/get_coach_suggestions_usecase.dart';

/// UX-MOBILE-006 · post__learning_plans_suggestions. Suggestions only;
/// a teacher approves.
class CoachViewModel {
  CoachViewModel({required GetCoachSuggestionsUseCase getSuggestions})
    : _getSuggestions = getSuggestions;

  final GetCoachSuggestionsUseCase _getSuggestions;
  bool _isDisposed = false;

  final GenericCubit<CoachView?> coach = GenericCubit(null);

  /// Recommendation ids hidden locally this session.
  final GenericCubit<Set<String>> dismissed = GenericCubit(const {});

  Future<void> load() => coach.load(() => _getSuggestions(const NoParams()));

  void dismiss(String recommendationId) =>
      dismissed.onUpdateData({...dismissed.state.data, recommendationId});

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    coach.close();
    dismissed.close();
  }
}
