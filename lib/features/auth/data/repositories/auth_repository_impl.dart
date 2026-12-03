import '../../../../core/common/models/failure.dart';
import '../../../../core/contracts/user_profile.dart';
import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/bootstrap_outcome.dart';
import '../../domain/entities/registration.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// [AuthRepository] implementation: maps transport errors to [Failure].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<BootstrapOutcome> bootstrap() async {
    if (!await _remote.hasStoredSession()) return const SignedOutOutcome();
    try {
      await _remote.refresh();
      return SignedInOutcome(await _remote.getProfile());
    } catch (e) {
      final failure = mapToFailure(e);
      return switch (failure.kind) {
        FailureKind.unauthenticated => const SignedOutOutcome(),
        FailureKind.offline => const BootstrapFailedOutcome('OFFLINE'),
        _ => const BootstrapFailedOutcome(),
      };
    }
  }

  @override
  Future<UserProfile> signIn({
    required String contact,
    required String password,
  }) async {
    try {
      await _remote.login(contact: contact, password: password);
      return await _remote.getProfile();
    } catch (e) {
      throw mapToFailure(e);
    }
  }

  @override
  Future<void> register(Registration registration) =>
      guardFailure(() => _remote.register(registration));

  @override
  Future<void> verifyContact({required String contact, required String code}) =>
      guardFailure(() => _remote.verifyContact(contact: contact, code: code));

  @override
  Future<void> resendCode(String contact) =>
      guardFailure(() => _remote.resendCode(contact));

  @override
  Future<void> signOut() => _remote.clearLocalSession();
}
