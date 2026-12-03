import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Teacher note on the kids mission screen: icon box, eyebrow, note text.
/// The note is teacher-authored runtime content.
class TeacherNoteBubble extends StatelessWidget {
  const TeacherNoteBubble({
    super.key,
    required this.eyebrow,
    required this.note,
  });

  final String eyebrow;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s12,
      children: [
        ExcludeSemantics(
          child: Container(
            width: UsaydSize.iconBox,
            height: UsaydSize.iconBox,
            decoration: BoxDecoration(
              color: c.bgSubtle,
              borderRadius: BorderRadius.circular(UsaydRadius.ico),
            ),
            child: Icon(
              UsaydIcons.messageCircle,
              size: UsaydSize.iconM,
              color: c.tx2,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: t.caption.copyWith(color: c.tx2)),
              Text(note, style: t.body),
            ],
          ),
        ),
      ],
    );
  }
}
