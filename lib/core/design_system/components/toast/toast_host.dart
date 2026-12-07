import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icon.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_motion.dart';
import '../../tokens/usayd_spacing.dart';
import 'toast_controller.dart';
import 'toast_message.dart';

part 'items/toast_card.dart';
part 'items/toast_countdown.dart';
part 'items/toast_motion.dart';

/// Shows the app's toasts above every screen, sheet and dialog (USYD-758),
/// under the status bar and the connection strip. Provides `context.toast`
/// to everything below it. The toasts belong to the host: when it goes,
/// they go with it.
class ToastHost extends StatefulWidget {
  const ToastHost({super.key, required this.controller, required this.child});

  final ToastController controller;
  final Widget child;

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> {
  ToastController get _toasts => widget.controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncScreenReader();
  }

  @override
  void didUpdateWidget(ToastHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == _toasts) return;
    oldWidget.controller.clear();
    _syncScreenReader();
  }

  @override
  void dispose() {
    _toasts.clear();
    super.dispose();
  }

  void _syncScreenReader() => _toasts.screenReader =
      MediaQuery.maybeAccessibleNavigationOf(context) ?? false;

  @override
  Widget build(BuildContext context) => ToastScope(
    controller: _toasts,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        ListenableBuilder(
          listenable: _toasts,
          builder: (context, _) {
            final message = _toasts.current;
            if (message == null) return const SizedBox.shrink();
            return Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    UsaydSpace.gutter,
                    UsaydSpace.s8,
                    UsaydSpace.gutter,
                    0,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _ToastMotion(
                        key: ObjectKey(message),
                        message: message,
                        controller: _toasts,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

/// Gives widgets below the [ToastHost] its controller.
class ToastScope extends InheritedWidget {
  const ToastScope({super.key, required this.controller, required super.child});

  final ToastController controller;

  static ToastController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ToastScope>();
    assert(scope != null, 'No ToastHost above this context.');
    return scope!.controller;
  }

  @override
  bool updateShouldNotify(ToastScope oldWidget) =>
      controller != oldWidget.controller;
}

/// `context.toast.success('Saved')`.
extension ToastContext on BuildContext {
  ToastController get toast => ToastScope.of(this);
}
