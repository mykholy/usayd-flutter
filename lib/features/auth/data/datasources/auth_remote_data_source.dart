import '../../../../core/common/models/failure.dart';
import '../../../../core/contracts/user_profile.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../domain/entities/registration.dart';

/// Raw auth calls. Errors propagate unmapped; the repository maps them.
abstract interface class AuthRemoteDataSource {
  Future<bool> hasStoredSession();
  Future<void> refresh();
  Future<UserProfile> getProfile();
  Future<void> login({required String contact, required String password});
  Future<void> register(Registration registration);
  Future<void> verifyContact({required String contact, required String code});
  Future<void> resendCode(String contact);
  Future<void> clearLocalSession();
}

/// [AuthRemoteDataSource] over the existing [ApiClient] (`http`).
/// Not verified against a live backend in this build.
class AuthApiDataSource implements AuthRemoteDataSource {
  const AuthApiDataSource({required this.client, required this.storage});

  final ApiClient client;
  final AuthTokenStorage storage;

  @override
  Future<bool> hasStoredSession() async => await storage.getTokens() != null;

  @override
  Future<void> refresh() => client.refresh();

  @override
  Future<UserProfile> getProfile() => client.getProfile();

  @override
  Future<void> login({required String contact, required String password}) =>
      client.login(email: contact, password: password);

  /// Body follows the approved `RegisterRequest` schema.
  @override
  Future<void> register(Registration r) => client.post(
    '/api/v1/auth/register',
    body: {
      'name': r.name,
      'contact': r.contact,
      // CONTRACT-PENDING: `phone` is not in the approved RegisterRequest yet;
      // the backend contract must add it (E.164) before this ships.
      'phone': r.phone,
      'password': r.password,
      'age_band': r.ageBand.name,
      'country_code': r.countryCode,
      'timezone': r.timezone,
      'consent_versions': r.consentVersions,
    },
  );

  /// No approved operation yet (API gap) — never fakes success.
  @override
  Future<void> verifyContact({required String contact, required String code}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> resendCode(String contact) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> clearLocalSession() => storage.clearTokens();
}
