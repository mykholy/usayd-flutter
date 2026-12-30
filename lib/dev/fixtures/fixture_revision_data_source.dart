import '../../core/contracts/api_contract.dart';
import '../../features/revision/data/datasources/revision_remote_data_source.dart';
import '../../features/revision/domain/entities/revision_entities.dart';
import 'fixture_scenario.dart';

/// SAMPLE revision tasks (dev flavor only).
class FixtureRevisionDataSource implements RevisionRemoteDataSource {
  FixtureRevisionDataSource(this.scenario);

  final FixtureScenario scenario;

  final keys = <String>[];
  final _done = <String, SelfCheck>{};

  static const _tasks = [
    (
      id: 'rev-1',
      surah: LocalizedText(ar: 'سورة النبأ', en: 'Surah An-Naba'),
      from: 1,
      to: 16,
      reason: RevisionReason.weak,
      minutes: 8,
    ),
    (
      id: 'rev-2',
      surah: LocalizedText(ar: 'سورة عبس', en: 'Surah Abasa'),
      from: 1,
      to: 23,
      reason: RevisionReason.due,
      minutes: 10,
    ),
  ];

  @override
  Future<List<RevisionTask>> getTasks() => scenario.run(
    () => [
      for (final t in _tasks)
        RevisionTask(
          id: t.id,
          surah: t.surah,
          fromAyah: t.from,
          toAyah: t.to,
          reason: t.reason,
          minutes: t.minutes,
          rating: _done[t.id],
        ),
    ],
    empty: () => const [],
  );

  @override
  Future<void> complete({
    required String taskId,
    required SelfCheck rating,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return scenario.run(() {
      _done[taskId] = rating;
    });
  }
}
