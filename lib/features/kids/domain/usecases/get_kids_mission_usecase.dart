import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';
import 'package:usayd_flutter/features/kids/domain/repositories/kids_repository.dart';

/// Use case over [KidsRepository.getMission].
class GetKidsMissionUseCase implements UseCase<KidsMissionView, NoParams> {
  const GetKidsMissionUseCase(this._repository);

  final KidsRepository _repository;

  @override
  Future<KidsMissionView> call(NoParams params) => _repository.getMission();
}
