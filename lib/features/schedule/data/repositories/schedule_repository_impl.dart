import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/schedule_repository.dart';
import '../datasources/schedule_remote_data_source.dart';

/// ScheduleRepository backed by [ScheduleRemoteDataSource].
class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl(this._remote);

  final ScheduleRemoteDataSource _remote;

  @override
  Future<ScheduleView> getBookings() =>
      guardFailure(() => _remote.getBookings());
}
