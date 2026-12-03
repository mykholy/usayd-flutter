import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';
import 'package:usayd_flutter/features/kids/domain/repositories/kids_repository.dart';

/// Use case over [KidsRepository.getAchievements].
class GetKidsStarsUseCase implements UseCase<KidsStarsView, NoParams> {
  const GetKidsStarsUseCase(this._repository);

  final KidsRepository _repository;

  @override
  Future<KidsStarsView> call(NoParams params) => _repository.getAchievements();
}
