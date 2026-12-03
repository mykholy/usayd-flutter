/// `RegisterRequest.age_band` (approved schema: adult / minor).
enum RegisterAgeBand { adult, minor }

/// Sign-up age choice shown in the form (UX-AUTH-001: 18+ / 13–17 / Under 13).
/// It also drives the default app style (D-35) and the guardian gate.
enum SignUpAge {
  adult,
  teen,
  child;

  RegisterAgeBand get band =>
      this == SignUpAge.adult ? RegisterAgeBand.adult : RegisterAgeBand.minor;
}

/// `RegisterRequest` — post__auth_register.
class Registration {
  const Registration({
    required this.name,
    required this.contact,
    required this.phone,
    required this.password,
    required this.ageBand,
    required this.countryCode,
    required this.timezone,
    this.consentVersions = const [],
  });

  final String name;

  /// Email; the verification code is sent here.
  final String contact;

  /// E.164 phone number (e.g. `+966501234567`). Both email and phone are
  /// required at sign-up.
  final String phone;
  final String password;
  final RegisterAgeBand ageBand;

  /// ISO 3166-1 alpha-2.
  final String countryCode;

  /// IANA zone id.
  final String timezone;

  /// Versioned legal documents accepted (owner content; empty until the
  /// legal document versions are published).
  final List<String> consentVersions;
}
