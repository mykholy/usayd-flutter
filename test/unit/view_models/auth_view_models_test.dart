import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/design_system/components/phone_field/phone_field.dart';
import 'package:usayd_flutter/features/auth/domain/entities/registration.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/otp_usecases.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/register_usecase.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/login_view_model.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/otp_view_model.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/register_view_model.dart';

class MockSignIn extends Mock implements SignInUseCase {}

class MockRegister extends Mock implements RegisterUseCase {}

class MockVerify extends Mock implements VerifyOtpUseCase {}

class MockResend extends Mock implements ResendOtpUseCase {}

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
    registerFallbackValue(
      const Registration(
        name: '',
        contact: '',
        phone: '',
        password: '',
        ageBand: RegisterAgeBand.adult,
        countryCode: 'SA',
        timezone: 'UTC',
      ),
    );
    registerFallbackValue(const OtpParams(contact: '', code: ''));
  });

  test('PhoneEntry treats a bare calling code as empty', () {
    const bare = PhoneEntry(
      e164: '+966',
      iso: 'SA',
      dialCode: '+966',
      valid: false,
    );
    expect(bare.isEmpty, isTrue);
    expect(PhoneEntry.empty.isEmpty, isTrue);
  });

  group('LoginViewModel phone sign-in', () {
    test('sends the E.164 number reported by the phone field', () async {
      final signIn = MockSignIn();
      when(() => signIn(any())).thenAnswer((_) async => _user);
      final vm = LoginViewModel(signIn: signIn)
        ..selectContactKind(ContactKind.phone)
        ..updatePhone(
          e164: '+201012345678',
          iso: 'EG',
          valid: true,
          empty: false,
        );
      expect(vm.dialIso.state.data, 'EG');
      await vm.signIn(password: 'p');
      final sent =
          verify(() => signIn(captureAny())).captured.single as SignInParams;
      expect(sent.contact, '+201012345678');
      vm.dispose();
    });

    test('invalid or empty numbers never reach the API', () async {
      final signIn = MockSignIn();
      final vm = LoginViewModel(signIn: signIn)
        ..selectContactKind(ContactKind.phone);
      await vm.signIn(password: 'p');
      expect(
        vm.fieldErrors.state.data[LoginField.contact],
        LoginFieldError.required,
      );
      vm.updatePhone(e164: '+96612', iso: 'SA', valid: false, empty: false);
      await vm.signIn(password: 'p');
      expect(
        vm.fieldErrors.state.data[LoginField.contact],
        LoginFieldError.invalidPhone,
      );
      verifyNever(() => signIn(any()));
      vm.dispose();
    });
  });

  group('RegisterViewModel', () {
    test('validates name, email, password rule and required terms', () async {
      final register = MockRegister();
      final vm = RegisterViewModel(register: register);
      await vm.submit(name: 'A', email: 'not-an-email', password: 'short');
      expect(vm.fieldErrors.state.data, {
        RegisterField.name: RegisterFieldError.required,
        RegisterField.email: RegisterFieldError.invalidEmail,
        RegisterField.phone: RegisterFieldError.required,
        RegisterField.password: RegisterFieldError.weakPassword,
        RegisterField.terms: RegisterFieldError.mustAccept,
      });
      verifyNever(() => register(any()));
      vm.dispose();
    });

    test('requires both email and phone; rejects an invalid phone', () async {
      final register = MockRegister();
      final vm = RegisterViewModel(register: register)
        ..update(const RegisterChoices(acceptedTerms: true));
      await vm.submit(name: 'Name', email: '', password: 'abcdefg1');
      expect(vm.fieldErrors.state.data, {
        RegisterField.email: RegisterFieldError.required,
        RegisterField.phone: RegisterFieldError.required,
      });
      vm.updatePhone(e164: '+96612', valid: false, empty: false);
      await vm.submit(name: 'Name', email: 'a@b.co', password: 'abcdefg1');
      expect(vm.fieldErrors.state.data, {
        RegisterField.phone: RegisterFieldError.invalidPhone,
      });
      verifyNever(() => register(any()));
      vm.dispose();
    });

    test(
      'maps the age choice to the approved age_band and the market zone',
      () async {
        final register = MockRegister();
        when(() => register(any())).thenAnswer((_) async {});
        final vm = RegisterViewModel(register: register)
          ..update(
            const RegisterChoices(
              acceptedTerms: true,
              age: SignUpAge.teen,
              country: 'EG',
            ),
          )
          ..updatePhone(e164: '+201012345678', valid: true, empty: false);
        await vm.submit(name: 'Name', email: 'a@b.co', password: 'abcdefg1');
        final sent =
            verify(() => register(captureAny())).captured.single
                as Registration;
        expect(sent.contact, 'a@b.co');
        expect(sent.phone, '+201012345678');
        expect(vm.submittedContact, 'a@b.co');
        expect(sent.ageBand, RegisterAgeBand.minor);
        expect(sent.countryCode, 'EG');
        expect(sent.timezone, 'Africa/Cairo');
        expect(vm.submitted.state.data, isTrue);
        vm.dispose();
      },
    );
  });

  group('OtpViewModel', () {
    test('auto-submits at 6 digits; wrong code → error, keeps going', () async {
      final verifyOtp = MockVerify();
      when(
        () => verifyOtp(any()),
      ).thenThrow(const Failure('INVALID_OTP', code: 422));
      final vm = OtpViewModel(verify: verifyOtp, resend: MockResend());
      await vm.input('12a3', 'x');
      expect(vm.code.state.data, '123');
      await vm.input('123456', 'x');
      expect(vm.verified.state, isA<GenericErrorState<bool?>>());
      await vm.input('12345', 'x');
      expect(
        vm.verified.state,
        isA<GenericInitialState<bool?>>(),
        reason: 'editing clears the error',
      );
      vm.dispose();
    });

    test('resend is blocked during the cooldown', () async {
      final resend = MockResend();
      when(() => resend(any())).thenAnswer((_) async {});
      final vm = OtpViewModel(verify: MockVerify(), resend: resend)..start();
      await vm.resend('x');
      verifyNever(() => resend(any()));
      vm.dispose();
    });
  });
}
