import '../../core/common/models/failure.dart';
import '../../features/recovery/data/datasources/recovery_remote_data_source.dart';
import 'fixture_scenario.dart';

/// SAMPLE password recovery (dev flavor only): nothing is sent or changed.
/// The code is 123456; 000000 is an expired one.
class FixtureRecoveryDataSource implements RecoveryRemoteDataSource {
  FixtureRecoveryDataSource(this.scenario);

  final FixtureScenario scenario;

  /// Tests: too many tries.
  bool rateLimited = false;

  final requested = <String>[];
  int resets = 0;

  @override
  Future<void> requestCode(String contact) => scenario.run(() {
    if (rateLimited) {
      throw const Failure(
        'RATE_LIMITED',
        code: 429,
        kind: FailureKind.rateLimited,
      );
    }
    requested.add(contact);
  });

  @override
  Future<void> reset({
    required String contact,
    required String code,
    required String password,
  }) => scenario.run(() {
    if (code == '000000') throw const Failure('CODE_EXPIRED', code: 410);
    if (code != '123456') throw const Failure('INVALID_OTP', code: 422);
    resets++;
  });
}
