import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

/// USYD-780 · resubscribe: fills the draft with the plan, the teacher and,
/// only when the server says those times are still free, the weekly pattern.
/// Otherwise the schedule builder (S3) opens with the teacher and no times.
/// Returns whether the pattern was kept.
bool prefillResubscribe(SubscribeDraft draft, ResubscribeOffer offer) {
  final keep = offer.patternFree && offer.pattern != null;
  draft
    ..pickLearner(offer.learner)
    ..selection = offer.selection
    ..teacherId = offer.teacherId
    ..teacherName = offer.teacherName
    ..learnerZoneId = offer.learnerZoneId
    ..pattern = keep ? offer.pattern : null
    ..lessons = const []
    ..takenStarts = {};
  return keep;
}
