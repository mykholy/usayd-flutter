import '../../../core/l10n/gen/app_localizations.dart';
import '../domain/entities/guardian_entities.dart';

/// What a purpose is called to a guardian.
String purposeLabel(AppLocalizations l10n, ConsentPurpose p) => switch (p) {
  ConsentPurpose.lessons => l10n.purposeLessons,
  ConsentPurpose.recording => l10n.purposeRecording,
  ConsentPurpose.competitions => l10n.purposeCompetitions,
  ConsentPurpose.aiProcessing => l10n.purposeAiProcessing,
};
