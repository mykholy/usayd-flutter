import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../core/common/clock.dart';
import '../../../core/common/idempotency_key.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../teacher/domain/repositories/teacher_repository.dart';
import '../domain/entities/teacher_session.dart';
import '../domain/repositories/teacher_session_repository.dart';
import 'lesson_report_prefill.dart';

part 'items/lesson_timer.dart';
part 'items/plan_panel.dart';

/// UX-TEACHER-006 · /teacher/lesson/:lessonId/classroom (USYD-764,
/// `teacher_classroom_v1`). No video provider is connected: the stage is the
/// shared placeholder. Ending the lesson pre-fills the report.
class TeacherClassroomScreen extends StatefulWidget {
  const TeacherClassroomScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  State<TeacherClassroomScreen> createState() => _TeacherClassroomScreenState();
}

class _TeacherClassroomScreenState extends State<TeacherClassroomScreen> {
  final TeacherSessionRepository repository = sl();
  final GenericCubit<TeacherSession?> session = GenericCubit(null);
  final DateTime _since = sl<Clock>().nowUtc();
  final _notes = TextEditingController();
  final _homework = TextEditingController();
  final _marks = <MistakeMark>[];
  int? _range;
  int? _ayah;
  bool _mic = true;
  bool _camera = true;
  bool _recording = false;
  bool _ending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _notes.dispose();
    _homework.dispose();
    session.close();
    super.dispose();
  }

  Future<void> _load() =>
      session.load(() => repository.getSession(widget.lessonId));

  Future<void> _leave() async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.tcLeaveConfirm,
      confirmLabel: l10n.classroomLeave,
      destructive: true,
    );
    if (!ok || !mounted) return;
    context.canPop() ? context.pop() : context.go(AppRoute.teacher);
  }

  Future<void> _end() async {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final toast = context.toast;
    final lines = [
      for (final m in _marks)
        '${l10n.tcMistake(m.kind.name)}: '
            '${l10n.tcPlace(context.loc(m.range.surah), fmt.digits('${m.ayah}'))}',
      _notes.text.trim(),
      if (_homework.text.trim().isNotEmpty)
        l10n.tcHomeworkLine(_homework.text.trim()),
    ];
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.tcEndConfirm,
      confirmLabel: l10n.tcEnd,
    );
    if (!ok || !mounted || _ending) return;
    setState(() => _ending = true);
    try {
      final reports = sl<TeacherRepository>();
      final draft = await reports.loadReport(widget.lessonId);
      await reports.saveLocalDraft(
        prefillReport(draft, marks: _marks, noteLines: lines),
      );
      if (!mounted) return;
      // A fresh address, so an already open report is read again.
      context.go(
        '${AppRoute.teacherReport(widget.lessonId)}?lesson=${newIdempotencyKey()}',
      );
    } on Failure {
      if (!mounted) return;
      setState(() => _ending = false);
      toast.error(l10n.tcNotSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: UsaydMobileScaffold(
        screenId: 'UX-TEACHER-006',
        header: NightHeader(title: l10n.tcTitle, onBack: _leave),
        body: CubitStateView<TeacherSession>(
          cubit: session,
          onRetry: () => unawaited(_load()),
          data: _lesson,
        ),
      ),
    );
  }

  Widget _lesson(TeacherSession s) {
    final l10n = context.l10n;
    final index = _range ?? s.current;
    final stage = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        const SampleDataTag(),
        Text(s.learnerLabel, style: context.type.h2),
        _LessonTimer(since: _since),
        VideoStage(
          micOn: _mic,
          cameraOn: _camera,
          handRaised: false,
          providerLabel: s.providerLabel,
          mainLabel: l10n.tcLearnerVideo,
          qualityLabel: l10n.tcQuality,
          leaveLabel: l10n.tcEnd,
          onToggleMic: () => setState(() => _mic = !_mic),
          onToggleCamera: () => setState(() => _camera = !_camera),
          onToggleHand: null,
          onOpenReader: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => Padding(
              padding: const EdgeInsets.all(UsaydSpace.gutter),
              child: QuranReaderPlaceholder(
                surahName: context.loc(s.ranges[index].surah),
                ayahNumbers: s.ranges[index].ayahs,
              ),
            ),
          ),
          onLeave: () => unawaited(_end()),
        ),
        if (sl<FeatureFlags>().recordingV1 && s.recordingAllowed)
          UsaydButton(
            label: _recording ? l10n.tcStopRecording : l10n.tcRecord,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => setState(() => _recording = !_recording),
          )
        else
          InlineAlert(tone: AlertTone.lock, title: l10n.classroomConsentOff),
      ],
    );
    final work = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        _PlanPanel(
          session: s,
          index: index,
          ayah: _ayah,
          marks: _marks,
          onRange: (i) => setState(() {
            _range = i;
            _ayah = null;
          }),
          onAyah: (a) => setState(() => _ayah = a),
          onMark: (kind) => setState(
            () => _marks.add(
              MistakeMark(kind: kind, range: s.ranges[index], ayah: _ayah!),
            ),
          ),
          onRemove: (m) => setState(() => _marks.remove(m)),
        ),
        UsaydTextField(
          label: l10n.tcNotes,
          controller: _notes,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
        ),
        UsaydTextField(
          label: l10n.tcHomework,
          controller: _homework,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
        ),
        UsaydButton(
          label: l10n.tcEnd,
          size: UsaydButtonSize.lg,
          expand: true,
          loading: _ending,
          onPressed: _ending ? null : () => unawaited(_end()),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 600
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s16,
              children: [
                Expanded(child: stage),
                Expanded(child: work),
              ],
            )
          : Column(spacing: UsaydSpace.s16, children: [stage, work]),
    );
  }
}
