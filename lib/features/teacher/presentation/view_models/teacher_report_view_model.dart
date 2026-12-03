import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/error_reporter.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/usecases/load_report_usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/usecases/publish_report_usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/usecases/save_local_report_draft_usecase.dart';

/// UX-MOBILE-010 · post__lessons__lessonId__report. Drafts autosave on this
/// device; the server draft (P-35) is PROPOSED and not called.
class TeacherReportViewModel {
  TeacherReportViewModel({
    required LoadReportUseCase loadReport,
    required SaveLocalReportDraftUseCase saveLocalDraft,
    required PublishReportUseCase publishReport,
  }) : _loadReport = loadReport,
       _saveLocalDraft = saveLocalDraft,
       _publishReport = publishReport;

  final LoadReportUseCase _loadReport;
  final SaveLocalReportDraftUseCase _saveLocalDraft;
  final PublishReportUseCase _publishReport;
  bool _isDisposed = false;
  final String _publishKey = newIdempotencyKey();

  final GenericCubit<ReportDraft?> draft = GenericCubit(null);

  /// True once the current draft is saved on this device.
  final GenericCubit<bool> savedLocally = GenericCubit(false);
  final GenericCubit<bool> published = GenericCubit(false);

  Future<void> load(String lessonId) => draft.load(() => _loadReport(lessonId));

  void setAttendance(Attendance value) =>
      _update(draft.state.data?.copyWith(attendance: value));

  void setSegment(String id, SegmentResult result) {
    final d = draft.state.data;
    if (d == null) return;
    _update(
      d.copyWith(
        segments: [
          for (final s in d.segments)
            s.id == id
                ? ReportSegment(id: s.id, label: s.label, result: result)
                : s,
        ],
      ),
    );
  }

  void setNote(String note) => _update(draft.state.data?.copyWith(note: note));

  void _update(ReportDraft? next) {
    if (next == null) return;
    draft.onUpdateData(next);
    savedLocally.onUpdateData(false);
    unawaited(_autosave(next));
  }

  Future<void> _autosave(ReportDraft value) async {
    try {
      await _saveLocalDraft(value);
      savedLocally.onUpdateData(true);
    } catch (e, s) {
      reportUnexpectedError(e, s);
    }
  }

  /// Called by slide-to-publish; throws so the slide shows the error.
  Future<void> publish() async {
    final d = draft.state.data;
    if (d == null || !d.isComplete) throw StateError('incomplete');
    final ok = await published.load(() async {
      await _publishReport(
        PublishReportParams(draft: d, idempotencyKey: _publishKey),
      );
      return true;
    });
    if (!ok) throw StateError('publish failed');
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    draft.close();
    savedLocally.close();
    published.close();
  }
}
