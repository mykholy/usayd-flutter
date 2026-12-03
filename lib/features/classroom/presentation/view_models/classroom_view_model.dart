import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/features/classroom/domain/entities/classroom_entities.dart';
import 'package:usayd_flutter/features/classroom/domain/usecases/join_lesson_usecase.dart';

/// Media controls state.
class ClassroomControls {
  const ClassroomControls({
    this.micOn = false,
    this.cameraOn = true,
    this.handRaised = false,
    this.resumedAfterCall = true,
  });

  final bool micOn;
  final bool cameraOn;
  final bool handRaised;

  /// Audio focus was released for a phone call; the mic stays paused until
  /// the learner turns it back on.
  final bool resumedAfterCall;

  ClassroomControls copyWith({
    bool? micOn,
    bool? cameraOn,
    bool? handRaised,
    bool? resumedAfterCall,
  }) => ClassroomControls(
    micOn: micOn ?? this.micOn,
    cameraOn: cameraOn ?? this.cameraOn,
    handRaised: handRaised ?? this.handRaised,
    resumedAfterCall: resumedAfterCall ?? this.resumedAfterCall,
  );
}

/// UX-MOBILE-003 · post__lessons__lessonId__join. Media goes through a
/// `ClassroomProvider` adapter (O-03); none is bound in this build.
class ClassroomViewModel {
  ClassroomViewModel({required JoinLessonUseCase joinLesson})
    : _joinLesson = joinLesson;

  final JoinLessonUseCase _joinLesson;
  bool _isDisposed = false;

  /// Reused for retries of the same join (no duplicate join on retry).
  final String _joinKey = newIdempotencyKey();

  final GenericCubit<ClassroomSession?> session = GenericCubit(null);
  final GenericCubit<ClassroomControls> controls = GenericCubit(
    const ClassroomControls(),
  );

  Future<void> join(String lessonId) => session.load(
    () => _joinLesson(
      JoinLessonParams(lessonId: lessonId, idempotencyKey: _joinKey),
    ),
  );

  void toggleMic() {
    final c = controls.state.data;
    controls.onUpdateData(c.copyWith(micOn: !c.micOn, resumedAfterCall: false));
  }

  void toggleCamera() {
    final c = controls.state.data;
    controls.onUpdateData(c.copyWith(cameraOn: !c.cameraOn));
  }

  void toggleHand() {
    final c = controls.state.data;
    controls.onUpdateData(c.copyWith(handRaised: !c.handRaised));
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    session.close();
    controls.close();
  }
}
