import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/models/failure.dart';

part 'generic_state.dart';

class GenericCubit<T> extends Cubit<GenericCubitState<T>> {
  GenericCubit(T data) : super(GenericInitialState<T>(data));

  void onUpdateData(T data) {
    if (isClosed) return;
    emit(GenericUpdatedState<T>(data, !state.changed));
  }

  void onLoadingState() {
    if (isClosed) return;
    emit(GenericLoadingState<T>(data: state.data, changed: !state.changed));
  }

  void onDismissLoadingState() {
    if (isClosed) return;
    emit(
      GenericDimissLoadingState<T>(data: state.data, changed: !state.changed),
    );
  }

  void onUpdateToInitState(T data) {
    if (isClosed) return;
    emit(GenericInitialState<T>(data, !state.changed));
  }

  void onErrorState(Failure responseError) {
    if (isClosed) return;
    emit(
      GenericErrorState<T>(
        responseError: responseError,
        changed: !state.changed,
        data: state.data,
      ),
    );
  }
}
