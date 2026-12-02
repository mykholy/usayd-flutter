import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:usayd_flutter/features/auth/presentation/view_models/contact_kind.dart';

export 'contact_kind.dart';

/// Which login field failed client-side validation.
enum LoginField { contact, password }

/// Why it failed.
enum LoginFieldError { required, invalidPhone }

/// UX-MOBILE-001 · post__auth_login. Contact is an email or an E.164 phone
/// number (country code + national number).
class LoginViewModel {
  LoginViewModel({required SignInUseCase signIn}) : _signIn = signIn;

  final SignInUseCase _signIn;
  bool _isDisposed = false;

  /// Signed-in profile once the request succeeds.
  final GenericCubit<UserProfile?> loginResponse = GenericCubit(null);

  final GenericCubit<Map<LoginField, LoginFieldError>> fieldErrors =
      GenericCubit(const {});

  final GenericCubit<bool> rememberMe = GenericCubit(false);

  /// Phone is the default sign-in method; email is one tap away.
  final GenericCubit<ContactKind> contactKind = GenericCubit(ContactKind.phone);

  /// ISO country of the calling code (defaults to Saudi Arabia).
  final GenericCubit<String> dialIso = GenericCubit('SA');

  String _phoneE164 = '';
  bool _phoneValid = false;
  bool _phoneEmpty = true;

  void selectContactKind(ContactKind kind) {
    contactKind.onUpdateData(kind);
    fieldErrors.onUpdateData(const {});
  }

  /// Latest value of the phone field: E.164 number, its country and whether
  /// libphonenumber accepts it for that country.
  void updatePhone({
    required String e164,
    required String iso,
    required bool valid,
    required bool empty,
  }) {
    _phoneE164 = e164;
    _phoneValid = valid;
    _phoneEmpty = empty;
    if (iso.isNotEmpty && iso != dialIso.state.data) dialIso.onUpdateData(iso);
  }

  /// Signs in with [email], or with the phone number from [updatePhone] when
  /// [contactKind] is phone.
  Future<void> signIn({String email = '', required String password}) async {
    if (loginResponse.state is GenericLoadingState) return;
    final phone = contactKind.state.data == ContactKind.phone;
    final contact = phone ? _phoneE164 : email.trim();
    final errors = <LoginField, LoginFieldError>{
      if (phone && !_phoneValid)
        LoginField.contact: _phoneEmpty
            ? LoginFieldError.required
            : LoginFieldError.invalidPhone
      else if (contact.isEmpty)
        LoginField.contact: LoginFieldError.required,
      if (password.isEmpty) LoginField.password: LoginFieldError.required,
    };
    fieldErrors.onUpdateData(errors);
    if (errors.isNotEmpty) return;
    await loginResponse.load(
      () => _signIn(SignInParams(contact: contact, password: password)),
    );
  }

  void toggleRememberMe() => rememberMe.onUpdateData(!rememberMe.state.data);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    loginResponse.close();
    fieldErrors.close();
    rememberMe.close();
    contactKind.close();
    dialIso.close();
  }
}
