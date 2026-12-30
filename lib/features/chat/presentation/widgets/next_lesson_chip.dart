import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../../core/common/join_window.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/contracts/learning_models.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../../auth/presentation/cubits/session_cubit.dart';
import '../../domain/entities/chat_entities.dart';

/// The next lesson together, as a glass chip in the header. Inside the join
/// window it lights up in lamp gold with “Join lesson”; it rebuilds itself
/// when the window opens and disappears once the lesson has ended.
class NextLessonChip extends StatefulWidget {
  const NextLessonChip({super.key, required this.lesson, required this.now});

  final ChatLesson lesson;

  /// The app clock (UTC).
  final DateTime Function() now;

  @override
  State<NextLessonChip> createState() => _NextLessonChipState();
}

class _NextLessonChipState extends State<NextLessonChip> {
  Timer? _flip;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(NextLessonChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  /// One timer for the next change: the window opening, then closing.
  void _schedule() {
    _flip?.cancel();
    final now = widget.now();
    final b = widget.lesson.booking;
    final next = [
      JoinWindow.opensAt(b),
      JoinWindow.closesAt(b),
    ].where((at) => at.isAfter(now)).firstOrNull;
    if (next == null) return;
    _flip = Timer(next.difference(now), () {
      if (mounted) setState(_schedule);
    });
  }

  @override
  void dispose() {
    _flip?.cancel();
    super.dispose();
  }

  void _join() {
    final b = widget.lesson.booking;
    final teacher = context.read<SessionCubit>().state.data.isTeacher;
    unawaited(
      context.push(
        !teacher
            ? AppRoute.classroom(b.lessonId ?? b.id)
            : sl<FeatureFlags>().teacherClassroomV1
            ? AppRoute.teacherLive(b.lessonId ?? b.id)
            : AppRoute.web(WebDestination.teacherClassroom),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    final now = widget.now();
    final b = widget.lesson.booking;
    if (JoinWindow.hasEnded(b, now) || b.status == BookingStatus.cancelled) {
      return const SizedBox.shrink();
    }
    final open = JoinWindow.isOpen(b, now);
    final day = fmt.isSameLocalDay(b.startAt, now, zone)
        ? l10n.chatToday
        : fmt.dateParts(b.startAt, zone).weekday;
    final when = '$day ${fmt.time(b.startAt, zone)}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: open
            ? c.lamp.withValues(alpha: 0.16)
            : c.txOnBrand.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(UsaydRadius.lg),
        border: Border.all(
          color: open
              ? c.lamp.withValues(alpha: 0.6)
              : c.txOnBrand.withValues(alpha: 0.14),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(UsaydSpace.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            Row(
              spacing: UsaydSpace.s12,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.lamp.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: UsaydIcon(
                    open ? UsaydIcons.video : UsaydIcons.calendarClock,
                    size: UsaydSize.iconS,
                    color: c.lamp,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.chatNextLesson(when),
                        style: t.label.copyWith(
                          color: c.txOnBrand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        context.loc(widget.lesson.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(color: c.txOnBrand2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (open)
              UsaydButton(
                label: l10n.scheduleJoin,
                icon: UsaydIcons.video,
                variant: UsaydButtonVariant.accent,
                size: UsaydButtonSize.sm,
                expand: true,
                onPressed: _join,
              ),
          ],
        ),
      ),
    );
  }
}
