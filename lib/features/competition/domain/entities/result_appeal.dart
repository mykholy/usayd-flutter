/// Why a learner asks for a second look (USYD-762, UX-LEARNER-025).
enum AppealReason { scoring, technical, rules, other }

enum AppealStage { received, inReview, decided }

/// An appeal as the server holds it. The decision is the server's.
class ResultAppeal {
  const ResultAppeal({
    required this.reason,
    required this.stage,
    required this.sentUtc,
  });

  final AppealReason reason;
  final AppealStage stage;
  final DateTime sentUtc;
}
