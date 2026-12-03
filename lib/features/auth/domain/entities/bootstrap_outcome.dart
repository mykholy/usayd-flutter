import '../../../../core/contracts/user_profile.dart';

/// Result of the splash bootstrap (UX-MOBILE-000).
sealed class BootstrapOutcome {
  const BootstrapOutcome();
}

/// No or expired session → sign in.
final class SignedOutOutcome extends BootstrapOutcome {
  const SignedOutOutcome();
}

/// Valid session; [offline] when only the cached session could be used.
final class SignedInOutcome extends BootstrapOutcome {
  const SignedInOutcome(this.user, {this.offline = false});

  final UserProfile user;
  final bool offline;
}

/// Bootstrap could not complete.
final class BootstrapFailedOutcome extends BootstrapOutcome {
  const BootstrapFailedOutcome([this.code = 'BOOTSTRAP_FAILED']);

  final String code;
}
