part of 'generic_cubit.dart';

abstract class GenericCubitState<T> extends Equatable {
  final T data;
  final bool changed;
  final Failure? responseError;
  const GenericCubitState({
    required this.data,
    required this.changed,
    this.responseError,
  });

  @override
  List<Object?> get props => [runtimeType, changed, data, responseError];
}

class GenericInitialState<T> extends GenericCubitState<T> {
  const GenericInitialState(T data, [bool changed = false])
    : super(data: data, changed: changed, responseError: null);
}

class GenericLoadingState<T> extends GenericCubitState<T> {
  const GenericLoadingState({required super.data, required super.changed});
}

class GenericDimissLoadingState<T> extends GenericCubitState<T> {
  const GenericDimissLoadingState({
    required super.data,
    required super.changed,
  });
}

class GenericUpdatedState<T> extends GenericCubitState<T> {
  const GenericUpdatedState(T data, bool changed)
    : super(data: data, changed: changed, responseError: null);
}

class GenericErrorState<T> extends GenericCubitState<T> {
  const GenericErrorState({
    required super.data,
    required Failure super.responseError,
    required super.changed,
  });
}
