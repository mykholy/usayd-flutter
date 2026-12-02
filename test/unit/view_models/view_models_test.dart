import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/login_view_model.dart';

class MockSignIn extends Mock implements SignInUseCase {}

const _user = UserProfile(
  id: 1,
  name: 'n',
  email: 'e',
  locale: 'ar',
  country: 'SA',
  timezone: 'Asia/Riyadh',
  status: 'active',
);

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
}
