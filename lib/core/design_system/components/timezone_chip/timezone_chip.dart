import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../status_chip/status_chip.dart';

/// Time-zone chip: “Riyadh (UTC+03:00)”. The offset is wrapped in an LTR
/// isolate so it never reorders inside Arabic text.
class TimezoneChip extends StatelessWidget {
  const TimezoneChip({
    super.key,
    required this.city,
    required this.offset,
    this.onNight = false,
  });

  final String city;

  /// e.g. `UTC+03:00`.
  final String offset;

  /// Glass variant for night headers.
  final bool onNight;

  @override
  Widget build(BuildContext context) => StatusChip(
    icon: UsaydIcons.globe,
    label: context.l10n.commonZoneWithOffset(city, offset),
    onNight: onNight,
  );
}
