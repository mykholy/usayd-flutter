import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/kids/domain/entities/kids_entities.dart';
import 'package:usayd_flutter/features/kids/domain/repositories/kids_repository.dart';

/// Use case over [KidsRepository.getPath].
class GetKidsPathUseCase implements UseCase<KidsPathView, NoParams> {
  const GetKidsPathUseCase(this._repository);

  final KidsRepository _repository;

  @override
  Future<KidsPathView> call(NoParams params) => _repository.getPath();
}
