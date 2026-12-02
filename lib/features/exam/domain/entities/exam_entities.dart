import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';

/// One answer option.
class ExamOption {
  const ExamOption({required this.id, required this.label});

  final String id;
  final LocalizedText label;
}

/// Current question (UX-MOBILE-007).
class ExamView {
  const ExamView({
    required this.attempt,
    required this.questionId,
    required this.questionNumber,
    required this.prompt,
    required this.surah,
    required this.ayahs,
    required this.options,
    this.selectedOptionId,
  });

  final ExamAttempt attempt;

  @ApiGap('No approved operation returns exam questions.')
  final String questionId;
  final int questionNumber;
  final LocalizedText prompt;
  final LocalizedText surah;
  final List<int> ayahs;
  final List<ExamOption> options;
  final String? selectedOptionId;
}
