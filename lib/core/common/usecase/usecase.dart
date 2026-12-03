/// Clean-architecture use case: one application action, pure Dart.
/// Implementations throw `Failure`.
abstract interface class UseCase<T, P> {
  Future<T> call(P params);
}

/// For use cases without parameters.
final class NoParams {
  const NoParams();
}
