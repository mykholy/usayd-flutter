import '../../features/competition/data/datasources/appeal_remote_data_source.dart';
import '../../features/competition/domain/entities/result_appeal.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE result appeal (dev flavor only).
class FixtureAppealDataSource implements AppealRemoteDataSource {
  FixtureAppealDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  final keys = <String>[];
  ResultAppeal? appeal;

  @override
  Future<ResultAppeal?> getAppeal() => scenario.run(() => appeal);

  @override
  Future<ResultAppeal> send({
    required AppealReason reason,
    required String details,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return scenario.run(
      () => appeal ??= ResultAppeal(
        reason: reason,
        stage: AppealStage.received,
        sentUtc: time.clock.nowUtc(),
      ),
    );
  }
}
