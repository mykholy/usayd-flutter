part of '../teacher_classroom_screen.dart';

/// Time since the teacher opened the lesson, on the app clock.
class _LessonTimer extends StatefulWidget {
  const _LessonTimer({required this.since});

  final DateTime since;

  @override
  State<_LessonTimer> createState() => _LessonTimerState();
}

class _LessonTimerState extends State<_LessonTimer> {
  late final Timer _tick = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gone = sl<Clock>().nowUtc().difference(widget.since);
    final seconds = (gone.inSeconds % 60).toString().padLeft(2, '0');
    final time = context.fmt.digits('${gone.inMinutes}:$seconds');
    return Text(context.l10n.tcElapsed(time), style: context.type.h3);
  }
}
