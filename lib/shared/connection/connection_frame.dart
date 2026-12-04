import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../core/connection/connection_cubit.dart';
import '../../core/connection/connection_status.dart';
import '../../core/design_system/design_system.dart';

/// Shows the [ConnectionStrip] above the whole app and keeps [cubit]
/// watching while the app is on screen (USYD-754).
///
/// The strip pushes the app down instead of covering it. It takes over the
/// status-bar inset, so the screens below do not pad for the status bar a
/// second time; while it slides in, the inset moves over smoothly.
class ConnectionFrame extends StatefulWidget {
  const ConnectionFrame({super.key, required this.cubit, required this.child});

  final ConnectionCubit cubit;
  final Widget child;

  @override
  State<ConnectionFrame> createState() => _ConnectionFrameState();
}

class _ConnectionFrameState extends State<ConnectionFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(vsync: this);
  late final AppLifecycleListener _lifecycle;

  /// The value on the strip. Kept while the strip slides away.
  ConnectionValue _shown = ConnectionValue.online;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.cubit.resumed()),
    );
    unawaited(widget.cubit.start());
    final now = widget.cubit.state.data;
    if (now.status != ConnectionStatus.online) {
      _shown = now;
      _reveal.value = 1;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _reveal.dispose();
    unawaited(widget.cubit.stop());
    super.dispose();
  }

  void _onChange(ConnectionValue value) {
    final motion = context.motion;
    if (value.status == ConnectionStatus.online) {
      _reveal.animateTo(0, duration: motion.slow, curve: UsaydMotion.ease);
      return;
    }
    setState(() => _shown = value);
    _reveal.animateTo(1, duration: motion.slow, curve: UsaydMotion.ease);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<
        GenericCubit<ConnectionValue>,
        GenericCubitState<ConnectionValue>
      >(
        bloc: widget.cubit,
        listener: (context, state) => _onChange(state.data),
        child: AnimatedBuilder(
          animation: _reveal,
          child: widget.child,
          builder: (context, child) {
            final t = _reveal.value;
            final media = MediaQuery.of(context);
            final inset = media.padding.top * t;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (t > 0)
                  ClipRect(
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      heightFactor: t,
                      child: AnnotatedRegion<SystemUiOverlayStyle>(
                        value: context.tokens.isDark
                            ? SystemUiOverlayStyle.light
                            : SystemUiOverlayStyle.dark,
                        child: ConnectionStrip(
                          value: _shown,
                          onRetry: () =>
                              unawaited(widget.cubit.check(manual: true)),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: MediaQuery(
                    data: media.copyWith(
                      padding: media.padding.copyWith(
                        top: media.padding.top - inset,
                      ),
                      viewPadding: media.viewPadding.copyWith(
                        top: math.max(0, media.viewPadding.top - inset),
                      ),
                    ),
                    child: child!,
                  ),
                ),
              ],
            );
          },
        ),
      );
}
