import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/entities/app_version.dart';
import '../../domain/repositories/app_status_repository.dart';
import '../datasources/app_status_local_store.dart';
import '../datasources/app_status_remote_data_source.dart';

/// [AppStatusRepository] over the remote status and the device store.
class AppStatusRepositoryImpl implements AppStatusRepository {
  const AppStatusRepositoryImpl(this._remote, this._local);

  final AppStatusRemoteDataSource _remote;
  final AppStatusLocalStore _local;

  static const _minimumKey = 'minimum';
  static String _snoozeKey(AppVersion v) => 'snooze_$v';

  @override
  Future<AppStatus?> getStatus() => guardFailure(_remote.getStatus);

  @override
  Future<AppVersion?> cachedMinimum() async =>
      AppVersion.tryParse(await _local.read(_minimumKey));

  @override
  Future<void> saveMinimum(AppVersion? minimum) =>
      _local.write(_minimumKey, minimum?.toString());

  @override
  Future<DateTime?> snoozedUntil(AppVersion version) async =>
      DateTime.tryParse(await _local.read(_snoozeKey(version)) ?? '');

  @override
  Future<void> snooze(AppVersion version, DateTime until) =>
      _local.write(_snoozeKey(version), until.toUtc().toIso8601String());
}
