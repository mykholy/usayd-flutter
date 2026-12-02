import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../auth/presentation/cubits/session_cubit.dart';

part 'items/lamp_loader.dart';
part 'items/splash_error.dart';
part 'items/splash_mark_painter.dart';
part 'items/splash_wordmark.dart';

/// App version shown on the splash (from `--dart-define=APP_VERSION`).
const _appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '0.1.0',
);

/// UX-MOBILE-000 · /splash · post__auth_refresh. Always Night. Visible only
/// while bootstrapping (min 0.8 s, max 2.5 s); the router redirects after.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// The intro (1.3 s) plus a beat of the lamp loader, so the animation is
  /// never cut off. Still inside the 2.5 s maximum.
  static const _introVisible = Duration(milliseconds: 1500);

  /// Spec minimum when motion is reduced (final frame shown at once).
  static const _minVisible = Duration(milliseconds: 800);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = context.motion.enabled;
    if (animate) {
      if (!_intro.isAnimating && _intro.value == 0) unawaited(_intro.forward());
    } else {
      _intro.value = 1;
    }
    if (_started) return;
    _started = true;
    unawaited(
      context.read<SessionCubit>().bootstrap(
        minVisible: animate ? _introVisible : _minVisible,
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UsaydPalette.nightBrand,
    body: SafeArea(
      child:
          BlocBuilder<
            GenericCubit<SessionValue>,
            GenericCubitState<SessionValue>
          >(
            bloc: context.read<SessionCubit>(),
            builder: (context, state) {
              if (state is GenericErrorState<SessionValue>) {
                return _SplashError(
                  code: state.responseError?.errorMessage ?? 'BOOTSTRAP_FAILED',
                  onRetry: () => context.read<SessionCubit>().bootstrap(),
                );
              }
              return Column(
                children: [
                  Expanded(child: _SplashWordmark(animation: _intro)),
                  const _LampLoader(version: _appVersion),
                ],
              );
            },
          ),
    ),
  );
}
