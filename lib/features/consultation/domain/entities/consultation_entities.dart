import '../../../../core/contracts/api_contract.dart';

/// Price in integer minor units + ISO 4217 code + exponent; tax included.
/// Computed by the server from the approved price book, never on the client.
class ConsultationPrice {
  const ConsultationPrice({
    required this.amountMinor,
    required this.currency,
    this.exponent = 2,
  });

  final int amountMinor;
  final String currency;
  final int exponent;
}

/// Teachers on offer and the learner's own time zone (IANA id).
class ConsultationCatalog {
  const ConsultationCatalog({
    required this.teachers,
    required this.learnerZoneId,
  });

  final List<ConsultationTeacher> teachers;
  final String learnerZoneId;
}

/// One bookable length and its price from the market's price book (integer
/// minor units, never computed on the client).
class ConsultationOption {
  const ConsultationOption({required this.minutes, required this.price});

  final int minutes;
  final ConsultationPrice price;
}

/// A teacher who accepts fiqh consultations (UX-MOBILE-019).
class ConsultationTeacher {
  const ConsultationTeacher({
    required this.id,
    required this.name,
    required this.specialties,
    required this.options,
    required this.zoneId,
    this.verified = true,
    this.nextFreeAt,
  });

  final String id;
  final String name;
  final LocalizedText specialties;
  final bool verified;
  final List<ConsultationOption> options;

  /// The teacher's IANA time zone.
  final String zoneId;

  /// First free slot in UTC; null when the diary is full.
  final DateTime? nextFreeAt;

  /// Cheapest option, for “from …”.
  ConsultationOption? get cheapest => options.isEmpty
      ? null
      : options.reduce(
          (a, b) => a.price.amountMinor <= b.price.amountMinor ? a : b,
        );
}

/// One start time on the teacher's diary (UTC).
class ConsultationSlot {
  const ConsultationSlot({required this.startUtc, this.taken = false});

  final DateTime startUtc;
  final bool taken;
}

/// A slot kept for the learner while they pay.
class ConsultationHold {
  const ConsultationHold({
    required this.id,
    required this.teacher,
    required this.startUtc,
    required this.minutes,
    required this.price,
    required this.expiresAtUtc,
    required this.learnerZoneId,
    this.question,
  });

  final String id;
  final ConsultationTeacher teacher;
  final DateTime startUtc;
  final int minutes;
  final ConsultationPrice price;
  final DateTime expiresAtUtc;

  /// The learner's IANA time zone, for showing the time.
  final String learnerZoneId;
  final String? question;
}

/// Lifecycle of a booked consultation.
/// The server's state. The app never derives it from the clock.
enum ConsultationStatus {
  awaitingTeacher,
  confirmed,
  completed,
  cancelled,

  /// The teacher said no.
  declined;

  /// Still ahead: waiting for the teacher or confirmed.
  bool get isUpcoming => this == awaitingTeacher || this == confirmed;
}

/// A paid consultation.
class Consultation {
  const Consultation({
    required this.id,
    required this.teacherName,
    required this.startUtc,
    required this.minutes,
    required this.price,
    required this.status,
    required this.learnerZoneId,
    this.question,
    this.canCancel = false,
  });

  final String id;
  final String teacherName;
  final DateTime startUtc;
  final int minutes;
  final ConsultationPrice price;
  final ConsultationStatus status;
  final String learnerZoneId;
  final String? question;

  /// The server's call, per its cancellation rule (USYD-808 F6).
  final bool canCancel;
}
