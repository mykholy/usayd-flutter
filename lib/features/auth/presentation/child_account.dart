import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/interface_mode.dart';
import '../../../core/design_system/design_system.dart';
import 'cubits/session_cubit.dart';

/// Whether the account belongs to a child: the Kids profile, or a minor in
/// limited mode (O-04). A child never sees a price, Pay, billing or a refund
/// (USYD-783). This is the single answer every money surface asks, and it
/// never sits behind a feature flag: hiding money from a child fails safe.
bool isChildAccount(SessionValue session, InterfaceMode mode) =>
    mode == InterfaceMode.kids || session.limited;

extension ChildAccountContext on BuildContext {
  /// [isChildAccount] for the current session and interface mode. Rebuilds
  /// when the session changes.
  bool get isChildAccount => _childOf(
    watch<SessionCubit>().state.data,
    mode.isKids ? InterfaceMode.kids : InterfaceMode.pro,
  );
}

bool _childOf(SessionValue session, InterfaceMode mode) =>
    isChildAccount(session, mode);
