import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A message bubble: large corners, small ones where it joins the next
/// bubble of the same run, and a tail on the last bubble of a run. The tail
/// points to the sender's side: the end for mine, the start for theirs.
class ChatBubbleBorder extends ShapeBorder {
  const ChatBubbleBorder({
    required this.mine,
    required this.first,
    required this.last,
    this.side = BorderSide.none,
  });

  static const double radius = 18;
  static const double joint = 6;
  static const double tail = 6;

  final bool mine;
  final bool first;
  final bool last;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Drawn with the sender on the right, then mirrored for the left.
    final right = mine == (textDirection != TextDirection.rtl);
    double x(double v) => right ? rect.left + v : rect.right - v;
    double y(double v) => rect.top + v;
    final w = rect.width;
    final h = rect.height;
    final top = first ? radius : joint;
    Radius r(double v) => Radius.circular(v);
    final path = Path()
      ..moveTo(x(radius), y(0))
      ..lineTo(x(w - top), y(0))
      ..arcToPoint(Offset(x(w), y(top)), radius: r(top), clockwise: right);
    if (last) {
      path
        ..lineTo(x(w), y(math.max(top, h - 12)))
        ..quadraticBezierTo(x(w), y(h - 1), x(w + tail), y(h))
        ..quadraticBezierTo(x(w - 2), y(h), x(w - 10), y(h));
    } else {
      path
        ..lineTo(x(w), y(h - joint))
        ..arcToPoint(
          Offset(x(w - joint), y(h)),
          radius: r(joint),
          clockwise: right,
        );
    }
    return path
      ..lineTo(x(radius), y(h))
      ..arcToPoint(
        Offset(x(0), y(h - radius)),
        radius: r(radius),
        clockwise: right,
      )
      ..lineTo(x(0), y(radius))
      ..arcToPoint(Offset(x(radius), y(0)), radius: r(radius), clockwise: right)
      ..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
      getOuterPath(rect, textDirection: textDirection),
      side.toPaint(),
    );
  }
}
