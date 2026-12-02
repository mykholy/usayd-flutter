import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/auth/domain/usecases/otp_usecases.dart';

/// OTP step of sign-up (UX-AUTH-001 anatomy: contact → OTP).
class OtpViewModel {
  OtpViewModel({
    required VerifyOtpUseCase verify,
    required ResendOtpUseCase resend,
  }) : _verify = verify,
       _resend = resend;

  final VerifyOtpUseCase _verify;
  final ResendOtpUseCase _resend;
  bool _isDisposed = false;
  Timer? _cooldownTimer;

  static const length = 6;
  static const cooldown = 60;

  /// Digits typed so far (Western digits, LTR).
  final GenericCubit<String> code = GenericCubit('');

  /// true once verified.
  final GenericCubit<bool?> verified = GenericCubit(null);

  /// Seconds before “Resend code” is available again.
  final GenericCubit<int> resendIn = GenericCubit(cooldown);

  void start() => _startCooldown();

  void _startCooldown() {
    _cooldownTimer?.cancel();
    resendIn.onUpdateData(cooldown);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = resendIn.state.data - 1;
      resendIn.onUpdateData(left < 0 ? 0 : left);
      if (left <= 0) t.cancel();
    });
  }

  /// Accepts only digits, up to [length]; submits automatically when full.
  Future<void> input(String value, String contact) async {
    final digits = value.replaceAll(RegExp('[^0-9]'), '');
    final next = digits.length > length ? digits.substring(0, length) : digits;
    code.onUpdateData(next);
    if (verified.state is GenericErrorState) verified.onUpdateToInitState(null);
    if (next.length == length) await submit(contact);
  }

  Future<void> submit(String contact) async {
    final value = code.state.data;
    if (value.length != length || verified.state is GenericLoadingState) return;
    await verified.load(() async {
      await _verify(OtpParams(contact: contact, code: value));
      return true;
    });
  }

  Future<void> resend(String contact) async {
    if (resendIn.state.data > 0) return;
    code.onUpdateData('');
    _startCooldown();
    try {
      await _resend(contact);
    } catch (_) {
      // Failure surfaces on the next verify attempt; the cooldown still runs.
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _cooldownTimer?.cancel();
    code.close();
    verified.close();
    resendIn.close();
  }
}
