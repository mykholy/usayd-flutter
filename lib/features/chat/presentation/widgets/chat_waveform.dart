import 'package:material_ui/material_ui.dart';

/// The bars of a voice note or a recitation (USYD-768), read from the
/// start edge (the right in Arabic). The part already played takes
/// [played], the rest [rest]. A tap moves to that point. It is decorative
/// for screen readers: the bubble speaks the progress.
class ChatWaveform extends StatelessWidget {
  const ChatWaveform({
    super.key,
    required this.bars,
    required this.progress,
    required this.played,
    required this.rest,
    this.height = 28,
    this.onSeek,
  });

  /// Loudness, 0–1 per bar; resampled to fit the width.
  final List<double> bars;

  /// 0–1.
  final double progress;
  final Color played;
  final Color rest;
  final double height;
  final ValueChanged<double>? onSeek;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        void seek(Offset at) {
          final x = (at.dx / width).clamp(0.0, 1.0);
          onSeek?.call(rtl ? 1 - x : x);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: onSeek == null ? null : (d) => seek(d.localPosition),
          child: CustomPaint(
            size: Size(width, height),
            painter: _WavePainter(
              bars: bars,
              progress: progress,
              played: played,
              rest: rest,
              rtl: rtl,
            ),
          ),
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.bars,
    required this.progress,
    required this.played,
    required this.rest,
    required this.rtl,
  });

  static const _bar = 3.0;
  static const _gap = 2.0;
  static const _flat = 0.25;

  final List<double> bars;
  final double progress;
  final Color played;
  final Color rest;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = ((size.width + _gap) / (_bar + _gap)).floor();
    if (count <= 0) return;
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final level = bars.isEmpty
          ? _flat
          : bars[(i * bars.length / count).floor().clamp(0, bars.length - 1)];
      final h = (size.height * level).clamp(_bar, size.height);
      final start = i * (_bar + _gap);
      final x = rtl ? size.width - start - _bar : start;
      paint.color = (i + 0.5) / count <= progress ? played : rest;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (size.height - h) / 2, _bar, h),
          const Radius.circular(_bar / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.progress != progress ||
      old.played != played ||
      old.rest != rest ||
      old.rtl != rtl ||
      !identical(old.bars, bars);
}
