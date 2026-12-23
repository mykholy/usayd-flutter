import '../../core/common/models/failure.dart';
import '../../core/contracts/user_profile.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/domain/entities/registration.dart';
import 'fixture_home_catalog.dart';

/// SAMPLE auth. Any contact signs in as a learner; a contact containing
/// “teacher” signs in as a teacher; “minor” gives a limited (minor) learner;
/// password “wrong” simulates INVALID_CREDENTIALS.
///
/// Pinned demo account (dev flavor only): [demoPhone] / [demoPassword], and
/// the verification code [demoOtp]. A wrong password for the demo phone is
/// rejected like a real account.
class FixtureAuthDataSource implements AuthRemoteDataSource {
  FixtureAuthDataSource({
    this.startSignedIn = false,
    this.role = 'learner',
    bool minor = false,
  }) : _minor = minor;

  static const demoPhone = '+201069103550';
  static const demoPassword = '123456';
  static const demoOtp = '123456';

  bool startSignedIn;
  String role;
  bool _session = false;
  bool _minor;
  bool _demo = false;

  @override
  Future<bool> hasStoredSession() async => _session || startSignedIn;

  @override
  Future<void> refresh() async {}

  @override
  Future<UserProfile> getProfile() async => UserProfile(
    id: 1,
    name: role == 'teacher' ? sampleTeacherName : sampleLearnerName,
    email: 'yousef.abdullah@example.com',
    phone: _demo ? demoPhone : null,
    locale: 'ar',
    country: _demo ? 'EG' : 'SA',
    timezone: role == 'teacher' || _demo ? 'Africa/Cairo' : 'Asia/Riyadh',
    status: 'active',
    role: role,
    isMinor: _minor,
  );

  @override
  Future<void> login({
    required String contact,
    required String password,
  }) async {
    final demo = contact == demoPhone;
    if (password == 'wrong' || (demo && password != demoPassword)) {
      throw const Failure(
        'INVALID_CREDENTIALS',
        code: 401,
        kind: FailureKind.validation,
      );
    }
    _demo = demo;
    role = contact.contains('teacher') ? 'teacher' : 'learner';
    _minor = contact.contains('minor');
    _session = true;
  }

  /// A contact containing “taken” simulates CONTACT_ALREADY_REGISTERED.
  @override
  Future<void> register(Registration registration) async {
    if (registration.contact.contains('taken')) {
      throw const Failure(
        'CONTACT_ALREADY_REGISTERED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
  }

  /// SAMPLE: [demoOtp] verifies; anything else is INVALID_OTP.
  @override
  Future<void> verifyContact({
    required String contact,
    required String code,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (code != demoOtp) {
      throw const Failure(
        'INVALID_OTP',
        code: 422,
        kind: FailureKind.validation,
      );
    }
  }

  @override
  Future<void> resendCode(String contact) async {}

  @override
  Future<void> clearLocalSession() async {
    _session = false;
    _demo = false;
    startSignedIn = false;
  }
}
