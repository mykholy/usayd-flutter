import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_build_scope.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/owner_slot_chip.dart';

enum _SlotKind { owner, data }

/// Content slot (`CONTENT_SLOTS.csv`).
///
/// - [ContentSlot.owner]: academy-owned content (prices, legal text, bios,
///   support hours, prizes, badge catalogue). Production always renders the
///   documented [safeState]; dev builds show the amber owner marker.
/// - [ContentSlot.data]: runtime data; dev builds underline it as a data slot.
class ContentSlot extends StatelessWidget {
  const ContentSlot.owner({
    super.key,
    required this.slotKey,
    required Widget this.safeState,
  }) : _kind = _SlotKind.owner,
       child = null;

  const ContentSlot.data({
    super.key,
    required this.slotKey,
    required Widget this.child,
  }) : _kind = _SlotKind.data,
       safeState = null;

  /// Key from `CONTENT_SLOTS.csv` / `OWNER_CONTENT_REGISTER.md`.
  final String slotKey;
  final Widget? safeState;
  final Widget? child;
  final _SlotKind _kind;

  @override
  Widget build(BuildContext context) {
    final dev = UsaydBuildScope.showSampleMarkersOf(context);
    switch (_kind) {
      case _SlotKind.owner:
        return dev ? _OwnerSlotChip(slotKey: slotKey) : safeState!;
      case _SlotKind.data:
        if (!dev) return child!;
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: context.tokens.lineStrong, width: 1.5),
            ),
          ),
          child: child,
        );
    }
  }
}
