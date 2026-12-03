import '../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../core/common/models/failure.dart';

/// The seven screen states (§9): loading, empty, data, error, denied,
/// offline, success.
sealed class ScreenState<T> {
  const ScreenState();

  /// Maps a `GenericCubit<T?>` state onto a screen state.
  ///
  /// Screen cubits start with `null` data; initial and loading show the
  /// skeleton (keeping previous data on refresh). Errors map by
  /// [FailureKind]; [success] adds the inline “saved / up to date” status.
  static ScreenState<T> fromCubit<T>(
    GenericCubitState<T?> state, {
    bool Function(T data)? isEmpty,
    bool success = false,
  }) {
    final data = state.data;
    return switch (state) {
      GenericErrorState(:final responseError?) => fromFailure<T>(
        responseError,
        data,
      ),
      GenericLoadingState() || GenericInitialState() => ScreenLoading<T>(data),
      _ when data == null => ScreenEmpty<T>(),
      _ when isEmpty?.call(data) ?? false => ScreenEmpty<T>(),
      _ => success ? ScreenSuccess<T>(data) : ScreenData<T>(data),
    };
  }

  /// 403 → denied, offline → offline (keeping [previous]), else error code.
  static ScreenState<T> fromFailure<T>(Failure failure, [T? previous]) =>
      switch (failure.kind) {
        FailureKind.forbidden => ScreenDenied<T>(),
        FailureKind.offline => ScreenOffline<T>(previous),
        _ => ScreenError<T>(failure.errorMessage),
      };
}

/// Skeleton matching the final layout; keeps [previous] while refreshing.
final class ScreenLoading<T> extends ScreenState<T> {
  const ScreenLoading([this.previous]);

  final T? previous;
}

final class ScreenEmpty<T> extends ScreenState<T> {
  const ScreenEmpty();
}

final class ScreenData<T> extends ScreenState<T> {
  const ScreenData(this.data);

  final T data;
}

final class ScreenError<T> extends ScreenState<T> {
  const ScreenError(this.code);

  final String code;
}

final class ScreenDenied<T> extends ScreenState<T> {
  const ScreenDenied();
}

/// Offline; [cached] is the last saved copy when the screen allows it.
final class ScreenOffline<T> extends ScreenState<T> {
  const ScreenOffline([this.cached]);

  final T? cached;
}

/// Data plus an inline success status (saved / up to date).
final class ScreenSuccess<T> extends ScreenState<T> {
  const ScreenSuccess(this.data);

  final T data;
}
