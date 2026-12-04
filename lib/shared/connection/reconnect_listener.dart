import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../core/connection/connection_cubit.dart';
import '../../core/connection/connection_status.dart';

/// Wraps a screen's offline state (USYD-754).
///
/// When it appears, it tells the app-wide [ConnectionCubit] that a request
/// failed, so the connection strip shows if the connection is really gone.
/// When the connection comes back, it calls [onReconnect], so the screen
/// reloads by itself.
class ReconnectListener extends StatefulWidget {
  const ReconnectListener({
    super.key,
    required this.onReconnect,
    required this.child,
  });

  final VoidCallback onReconnect;
  final Widget child;

  @override
  State<ReconnectListener> createState() => _ReconnectListenerState();
}

class _ReconnectListenerState extends State<ReconnectListener> {
  @override
  void initState() {
    super.initState();
    context.read<ConnectionCubit>().reportFailure();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ConnectionCubit, GenericCubitState<ConnectionValue>>(
        listenWhen: (previous, current) =>
            previous.data.isOffline && !current.data.isOffline,
        listener: (_, _) => widget.onReconnect(),
        child: widget.child,
      );
}
