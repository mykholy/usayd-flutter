import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bridges cubit streams to a [Listenable] for `GoRouter.refreshListenable`.
class CubitListenable extends ChangeNotifier {
  CubitListenable(List<BlocBase<Object?>> cubits) {
    for (final c in cubits) {
      _subscriptions.add(c.stream.listen((_) => notifyListeners()));
    }
  }

  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }
}
