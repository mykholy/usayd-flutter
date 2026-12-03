import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/core/contracts/learning_models.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/core/contracts/shared_views.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/login_view_model.dart';
import 'package:usayd_flutter/features/competition/domain/usecases/get_competitions_usecase.dart';
import 'package:usayd_flutter/features/competition/presentation/view_models/competition_view_model.dart';
import 'package:usayd_flutter/features/exam/domain/entities/exam_entities.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/load_exam_usecase.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/save_exam_checkpoint_usecase.dart';
import 'package:usayd_flutter/features/exam/domain/usecases/submit_exam_usecase.dart';
import 'package:usayd_flutter/features/exam/presentation/view_models/exam_view_model.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/get_age_band_usecase.dart';
import 'package:usayd_flutter/features/preferences/domain/usecases/update_preferences_usecase.dart';
import 'package:usayd_flutter/features/preferences/presentation/view_models/app_style_view_model.dart';
import 'package:usayd_flutter/features/today/domain/usecases/get_today_usecase.dart';
import 'package:usayd_flutter/features/today/presentation/view_models/today_view_model.dart';

class MockSignIn extends Mock implements SignInUseCase {}

class MockGetToday extends Mock implements GetTodayUseCase {}

class MockGetCompetitions extends Mock implements GetCompetitionsUseCase {}

class MockLoadExam extends Mock implements LoadExamUseCase {}

class MockCheckpoint extends Mock implements SaveExamCheckpointUseCase {}

class MockSubmit extends Mock implements SubmitExamUseCase {}

class MockAgeBand extends Mock implements GetAgeBandUseCase {}

class MockUpdatePrefs extends Mock implements UpdatePreferencesUseCase {}

const _user = UserProfile(
  id: 1,
  name: 'n',
  email: 'e',
  locale: 'ar',
  country: 'SA',
  timezone: 'Asia/Riyadh',
  status: 'active',
);
final _now = DateTime.utc(2026, 12, 1, 15, 55);

ExamView _exam() => ExamView(
  attempt: ExamAttempt(
    id: 'a',
    examId: 'x',
    learnerId: 'l',
    state: ExamAttemptState.active,
    version: 3,
    deadlineAt: _now.add(const Duration(minutes: 11)),
  ),
  questionId: 'q',
  questionNumber: 5,
  prompt: const LocalizedText(ar: 'س', en: 'q'),
  surah: const LocalizedText(ar: 'س', en: 's'),
  ayahs: const [1],
  options: const [
    ExamOption(
      id: 'o1',
      label: LocalizedText(ar: 'أ', en: 'a'),
    ),
  ],
);

void main() {
  setUpAll(() {
    registerFallbackValue(const SignInParams(contact: '', password: ''));
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const CheckpointParams(
        attemptId: '',
        attemptVersion: 0,
        answers: [],
        idempotencyKey: '',
      ),
    );
    registerFallbackValue(
      const SubmitExamParams(attemptId: '', answers: [], idempotencyKey: ''),
    );
    registerFallbackValue(
      const UpdatePreferencesParams(
        preference: Preference(),
        idempotencyKey: '',
      ),
    );
  });

  group('LoginViewModel', () {
    test('empty fields are flagged and the use case is never called', () async {
      final signIn = MockSignIn();
      final vm = LoginViewModel(signIn: signIn);
      await vm.signIn(email: ' ', password: '');
      expect(vm.fieldErrors.state.data, {
        LoginField.contact: LoginFieldError.required,
        LoginField.password: LoginFieldError.required,
      });
      verifyNever(() => signIn(any()));
      vm.dispose();
    });

    test('phone is the default sign-in method', () {
      final vm = LoginViewModel(signIn: MockSignIn());
      expect(vm.contactKind.state.data, ContactKind.phone);
      vm.dispose();
    });

    test('success emits the profile; Failure emits error state', () async {
      final signIn = MockSignIn();
      final vm = LoginViewModel(signIn: signIn)
        ..selectContactKind(ContactKind.email);
      when(() => signIn(any())).thenAnswer((_) async => _user);
      await vm.signIn(email: 'a@b.c', password: 'p');
      expect(vm.loginResponse.state, isA<GenericUpdatedState<UserProfile?>>());

      when(() => signIn(any())).thenThrow(
        const Failure('RATE_LIMITED', code: 429, kind: FailureKind.rateLimited),
      );
      await vm.signIn(email: 'a@b.c', password: 'p');
      expect(vm.loginResponse.state, isA<GenericErrorState<UserProfile?>>());
      expect(
        vm.loginResponse.state.responseError?.kind,
        FailureKind.rateLimited,
      );
      vm.dispose();
      vm.dispose(); // double dispose is safe
    });
  });

  group('TodayViewModel join window', () {
    LessonEntry at(DateTime start) => LessonEntry(
      booking: Booking(
        id: 'b',
        learnerId: 'l',
        teacherId: 't',
        startAt: start,
        status: BookingStatus.confirmed,
      ),
    );

    test('opens 10 minutes before the start and closes at the end', () {
      final vm = TodayViewModel(
        getToday: MockGetToday(),
        clock: FixedClock(_now),
      );
      expect(vm.canJoin(at(_now.add(const Duration(minutes: 5)))), isTrue);
      expect(vm.canJoin(at(_now.add(const Duration(minutes: 11)))), isFalse);
      expect(vm.canJoin(at(_now.subtract(const Duration(hours: 2)))), isFalse);
      vm.dispose();
    });
  });

  group('CompetitionViewModel', () {
    test('minors in limited mode get the denied state; no request', () async {
      final get = MockGetCompetitions();
      final vm = CompetitionViewModel(getCompetitions: get);
      await vm.load(limited: true);
      expect(vm.competitions.state.responseError?.kind, FailureKind.forbidden);
      verifyNever(() => get(any()));
      vm.dispose();
    });
  });

  group('ExamViewModel', () {
    ExamViewModel make(MockCheckpoint cp, MockSubmit submit) {
      final load = MockLoadExam();
      when(() => load(any())).thenAnswer((_) async => _exam());
      return ExamViewModel(
        loadExam: load,
        saveCheckpoint: cp,
        submitExam: submit,
        clock: FixedClock(_now),
      );
    }

    test('timer counts down to the server deadline', () async {
      final vm = make(MockCheckpoint(), MockSubmit());
      await vm.load('a');
      expect(vm.remaining.state.data, const Duration(minutes: 11));
      vm.dispose();
    });

    test(
      'offline checkpoint keeps the answer and blocks final submit',
      () async {
        final cp = MockCheckpoint();
        final submit = MockSubmit();
        when(() => cp(any())).thenThrow(const Failure.offline());
        final vm = make(cp, submit);
        await vm.load('a');
        await vm.choose('o1');
        expect(vm.selected.state.data, 'o1');
        expect(vm.online.state.data, isFalse);
        await vm.submit();
        verifyNever(() => submit(any()));
        vm.dispose();
      },
    );

    test(
      'checkpoint carries the attempt version; retries reuse the submit key',
      () async {
        final cp = MockCheckpoint();
        final submit = MockSubmit();
        when(() => cp(any())).thenAnswer((_) async => _exam().attempt);
        when(() => submit(any())).thenThrow(const Failure('SERVER_ERROR'));
        final vm = make(cp, submit);
        await vm.load('a');
        await vm.choose('o1');
        final sent =
            verify(() => cp(captureAny())).captured.single as CheckpointParams;
        expect(sent.attemptVersion, 3);
        await vm.submit();
        await vm.submit();
        final keys = verify(() => submit(captureAny())).captured
            .cast<SubmitExamParams>()
            .map((p) => p.idempotencyKey)
            .toSet();
        expect(keys, hasLength(1));
        vm.dispose();
      },
    );
  });

  group('AppStyleViewModel', () {
    test('suggestion follows the age band; everything else → Professional', () {
      expect(AppStyleViewModel.suggestedFor(AgeBand.kids), InterfaceMode.kids);
      expect(
        AppStyleViewModel.suggestedFor(AgeBand.simple),
        InterfaceMode.pro,
        reason: 'legacy server band; the app has no Simple style',
      );
      expect(
        AppStyleViewModel.suggestedFor(AgeBand.unknown),
        InterfaceMode.pro,
      );
    });

    test(
      'ui_mode (C-04, PROPOSED) is not sent while proposed_api_v1 is off',
      () async {
        final update = MockUpdatePrefs();
        final age = MockAgeBand();
        when(() => age(any())).thenAnswer((_) async => AgeBand.pro);
        final vm = AppStyleViewModel(
          getAgeBand: age,
          updatePreferences: update,
          flags: const FeatureFlags(),
        );
        await vm.load(InterfaceMode.pro);
        vm.select(InterfaceMode.kids);
        await vm.save();
        expect(vm.saved.state.data, isTrue);
        verifyNever(() => update(any()));
        vm.dispose();
      },
    );
  });
}
