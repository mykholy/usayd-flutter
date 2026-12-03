import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/common/models/failure.dart';
import '../../../../core/common/usecase/usecase.dart';
import '../../../../core/contracts/user_profile.dart';
import '../../domain/entities/bootstrap_outcome.dart';
import '../../domain/usecases/bootstrap_session_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

/// Where the app session is.
enum SessionStatus { bootstrapping, signedOut, signedIn }

/// App-wide session value.
class SessionValue {
  const SessionValue({
    this.status = SessionStatus.bootstrapping,
    this.user,
    this.offline = false,
  });

  final SessionStatus status;
  final UserProfile? user;
  final bool offline;

  bool get isTeacher => user?.role == 'teacher';

  /// Minors stay in limited mode until guardian consent (O-04).
  bool get limited => user?.isMinor ?? false;
}

/// App-wide session cubit, provided once in main_app.dart. go_router
/// re-evaluates redirects whenever it emits.
class SessionCubit extends GenericCubit<SessionValue> {
  SessionCubit({
    required BootstrapSessionUseCase bootstrapSession,
    required SignOutUseCase signOutUseCase,
  }) : _bootstrap = bootstrapSession,
       _signOut = signOutUseCase,
       super(const SessionValue());

  final BootstrapSessionUseCase _bootstrap;
  final SignOutUseCase _signOut;

  /// Splash bootstrap: visible at least [minVisible], at most [timeout].
  Future<void> bootstrap({
    Duration minVisible = const Duration(milliseconds: 800),
    Duration timeout = const Duration(milliseconds: 2500),
  }) async {
    onLoadingState();
    BootstrapOutcome outcome;
    try {
      final results = await Future.wait<Object?>([
        _bootstrap(const NoParams()),
        Future<void>.delayed(minVisible),
      ]).timeout(timeout);
      outcome = results.first! as BootstrapOutcome;
    } catch (_) {
      outcome = const BootstrapFailedOutcome();
    }
    switch (outcome) {
      case SignedInOutcome(:final user, :final offline):
        onUpdateData(
          SessionValue(
            status: SessionStatus.signedIn,
            user: user,
            offline: offline,
          ),
        );
      case SignedOutOutcome():
        onUpdateData(const SessionValue(status: SessionStatus.signedOut));
      case BootstrapFailedOutcome(:final code):
        onErrorState(Failure(code));
    }
  }

  /// Applies a successful sign-in.
  void signedIn(UserProfile user) =>
      onUpdateData(SessionValue(status: SessionStatus.signedIn, user: user));

  Future<void> signOut() async {
    try {
      await _signOut(const NoParams());
    } finally {
      onUpdateData(const SessionValue(status: SessionStatus.signedOut));
    }
  }
}
