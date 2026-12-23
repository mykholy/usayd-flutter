import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/context_format.dart';

/// “Tue 2 Dec · 7:00 PM” for a server time, in the learner's zone.
extension ChangeFormat on BuildContext {
  String when(DateTime utc, String zoneId) =>
      '${fmt.shortDate(utc, zoneId)} · ${fmt.time(utc, zoneId)}';
}
