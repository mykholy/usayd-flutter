import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/learning_models.dart';
import 'package:usayd_flutter/core/contracts/shared_views.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/login_view_model.dart';
import 'package:usayd_flutter/features/today/domain/usecases/get_today_usecase.dart';
import 'package:usayd_flutter/features/today/presentation/view_models/today_view_model.dart';

class MockSignIn extends Mock implements SignInUseCase {}

class MockGetToday extends Mock implements GetTodayUseCase {}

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

void main() {
  setUpAll(() {
    registerFallbackValue(const SignInParams(contact: '', password: ''));
    registerFallbackValue(const NoParams());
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
}
