import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_teacher_session_data_source.dart';
import 'package:usayd_flutter/features/teacher_classroom/data/datasources/teacher_session_remote_data_source.dart';
import 'package:usayd_flutter/features/teacher_classroom/data/repositories/teacher_session_repository_impl.dart';

void main() {
  test(
    'the sample lesson names the report segment on today\'s range',
    () async {
      final repository = TeacherSessionRepositoryImpl(
        FixtureTeacherSessionDataSource(FixtureScenario()),
      );
      final session = await repository.getSession('lesson-a');
      final today = session.ranges[session.current];
      expect(today.segmentId, 'mulk-1-5');
      expect(today.ayahs, [1, 2, 3, 4, 5]);
      expect(session.recordingAllowed, isFalse);
    },
  );

  test('production has no session and the flag is off', () async {
    expect(const FeatureFlags().teacherClassroomV1, isFalse);
    await expectLater(
      const PendingTeacherSessionRemoteDataSource().getSession('lesson-a'),
      throwsA(isA<Failure>()),
    );
  });
}
