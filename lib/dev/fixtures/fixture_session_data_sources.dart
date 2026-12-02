import '../../core/contracts/api_contract.dart';
import '../../core/contracts/session_models.dart';
import '../../features/classroom/data/datasources/classroom_remote_data_source.dart';
import '../../features/classroom/domain/entities/classroom_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _baqarah = LocalizedText(ar: 'سورة البقرة', en: 'Surah Al-Baqarah');

/// SAMPLE classroom join (no provider SDK; capabilities unverified).
class FixtureClassroomDataSource implements ClassroomRemoteDataSource {
  const FixtureClassroomDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  @override
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  }) => scenario.run(
    () => ClassroomSession(
      join: JoinResponse(
        provider: ClassroomProviderId.livekit,
        mode: JoinMode.embedded,
        expiresAt: time.todayUtc(17),
        capabilities: const {},
      ),
      readerSurah: _baqarah,
      readerAyahs: const [1, 2],
    ),
    errorCode: 'PROVIDER_UNAVAILABLE',
  );
}
