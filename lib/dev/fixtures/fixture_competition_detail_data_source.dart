import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/competition/data/datasources/competition_detail_remote_data_source.dart';
import '../../features/competition/domain/entities/competition_detail.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE competition details (dev flavor only). The real rules are the
/// owner's.
class FixtureCompetitionDetailDataSource
    implements CompetitionDetailRemoteDataSource {
  FixtureCompetitionDetailDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  final keys = <String>[];
  final _registered = <String>{};

  CompetitionDetail _detail(String id) => CompetitionDetail(
    id: id,
    title: const LocalizedText(ar: 'مسابقة حفظ الجزء ٢٩', en: 'Juz 29 contest'),
    overview: const LocalizedText(
      ar: 'نص تجريبي: نبذة عن المسابقة.',
      en: 'Sample text: what the competition is about.',
    ),
    eligibility: const [
      LocalizedText(ar: 'حفظ الجزء ٢٩', en: 'Has memorized Juz 29'),
    ],
    rules: const [
      LocalizedText(
        ar: 'نص تجريبي: ستظهر القواعد المعتمدة هنا.',
        en: 'Sample text: the approved rules will appear here.',
      ),
    ],
    judging: const LocalizedText(
      ar: 'نص تجريبي: معلم معتمد يقيّم التلاوة.',
      en: 'Sample text: an approved teacher judges the recitation.',
    ),
    stages: [
      CompetitionStage(
        title: const LocalizedText(ar: 'الجولة ١', en: 'Round 1'),
        startUtc: time.dayUtc(12, 18),
      ),
    ],
    zoneId: 'Asia/Riyadh',
    registrationOpen: true,
    registered: _registered.contains(id),
  );

  @override
  Future<CompetitionDetail> getDetail(String id) => scenario.run(() {
    if (id != 'c-29') {
      throw const Failure('COMPETITION_NOT_FOUND', code: 404);
    }
    return _detail(id);
  });

  @override
  Future<CompetitionDetail> register({
    required String id,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return scenario.run(() {
      _registered.add(id);
      return _detail(id);
    });
  }
}
