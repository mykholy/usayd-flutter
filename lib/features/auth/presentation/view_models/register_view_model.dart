import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/auth/domain/entities/registration.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/register_usecase.dart';

/// Fields validated on the client (the server re-validates everything).
enum RegisterField { name, email, phone, password, terms }

/// Why a field failed client validation.
enum RegisterFieldError {
  required,
  invalidEmail,
  invalidPhone,
  weakPassword,
  mustAccept,
}

/// Form choices other than the text controllers.
class RegisterChoices {
  const RegisterChoices({
    this.age = SignUpAge.adult,
    this.country = 'SA',
    this.acceptedTerms = false,
    this.reminders = false,
  });

  final SignUpAge age;
  final String country;
  final bool acceptedTerms;

  /// Optional, off by default.
  final bool reminders;

  RegisterChoices copyWith({
    SignUpAge? age,
    String? country,
    bool? acceptedTerms,
    bool? reminders,
  }) => RegisterChoices(
    age: age ?? this.age,
    country: country ?? this.country,
    acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    reminders: reminders ?? this.reminders,
  );
}

/// UX-AUTH-001 (mobile register) · post__auth_register. Email and phone are
/// both required; the verification code goes to the email.
class RegisterViewModel {
  RegisterViewModel({required RegisterUseCase register}) : _register = register;

  final RegisterUseCase _register;
  bool _isDisposed = false;

  /// Single-zone markets → IANA zone sent with the request.
  static const zoneFor = {
    'SA': 'Asia/Riyadh',
    'EG': 'Africa/Cairo',
    'AE': 'Asia/Dubai',
    'KW': 'Asia/Kuwait',
    'QA': 'Asia/Qatar',
    'BH': 'Asia/Bahrain',
    'OM': 'Asia/Muscat',
  };

  final GenericCubit<RegisterChoices> choices = GenericCubit(
    const RegisterChoices(),
  );
  final GenericCubit<Map<RegisterField, RegisterFieldError>> fieldErrors =
      GenericCubit(const {});

  /// Contact the code was sent to (for the OTP step).
  String submittedContact = '';

  /// True once the account is created and the code was sent.
  final GenericCubit<bool?> submitted = GenericCubit(null);

  String _phoneE164 = '';
  bool _phoneValid = false;
  bool _phoneEmpty = true;

  void update(RegisterChoices value) => choices.onUpdateData(value);

  /// Latest value of the phone field: E.164 number and whether
  /// libphonenumber accepts it for the picked calling code.
  void updatePhone({
    required String e164,
    required bool valid,
    required bool empty,
  }) {
    _phoneE164 = e164;
    _phoneValid = valid;
    _phoneEmpty = empty;
  }

  /// Design rule (UX-AUTH-001): ≥ 8 characters including a digit. The
  /// approved schema asks for ≥ 10; the server's 422 is shown if stricter.
  /// The same rules drive the live checklist under the password field.
  static bool strongEnough(String p) => longEnough(p) && hasDigit(p);

  static bool longEnough(String p) => p.length >= 8;

  static bool hasDigit(String p) => RegExp(r'\d').hasMatch(p);

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Map<RegisterField, RegisterFieldError> validate({
    required String name,
    required String email,
    required String password,
  }) {
    final c = choices.state.data;
    final mail = email.trim();
    return {
      if (name.trim().length < 2)
        RegisterField.name: RegisterFieldError.required,
      if (mail.isEmpty)
        RegisterField.email: RegisterFieldError.required
      else if (!_emailPattern.hasMatch(mail))
        RegisterField.email: RegisterFieldError.invalidEmail,
      if (_phoneEmpty)
        RegisterField.phone: RegisterFieldError.required
      else if (!_phoneValid)
        RegisterField.phone: RegisterFieldError.invalidPhone,
      if (password.isEmpty)
        RegisterField.password: RegisterFieldError.required
      else if (!strongEnough(password))
        RegisterField.password: RegisterFieldError.weakPassword,
      if (!c.acceptedTerms) RegisterField.terms: RegisterFieldError.mustAccept,
    };
  }

  Future<void> submit({
    required String name,
    required String email,
    required String password,
  }) async {
    if (submitted.state is GenericLoadingState) return;
    final errors = validate(name: name, email: email, password: password);
    fieldErrors.onUpdateData(errors);
    if (errors.isNotEmpty) return;
    final c = choices.state.data;
    submittedContact = email.trim();
    await submitted.load(() async {
      await _register(
        Registration(
          name: name.trim(),
          contact: submittedContact,
          phone: _phoneE164,
          password: password,
          ageBand: c.age.band,
          countryCode: c.country,
          timezone: zoneFor[c.country] ?? 'UTC',
        ),
      );
      return true;
    });
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    choices.close();
    fieldErrors.close();
    submitted.close();
  }
}
