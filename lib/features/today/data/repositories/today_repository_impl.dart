import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';
import 'package:usayd_flutter/features/today/domain/repositories/today_repository.dart';
import '../datasources/today_remote_data_source.dart';

/// TodayRepository backed by [TodayRemoteDataSource].
class TodayRepositoryImpl implements TodayRepository {
  const TodayRepositoryImpl(this._remote);

  final TodayRemoteDataSource _remote;

  @override
  Future<TodayView> getLearnerLearningSummary() =>
      guardFailure(() => _remote.getLearnerLearningSummary());
}
