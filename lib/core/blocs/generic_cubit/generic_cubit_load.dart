import '../../common/error_reporter.dart';
import '../../common/models/failure.dart';
import 'generic_cubit.dart';

/// The ViewModel async shape from the project guide, in one place:
/// loading → updated, `Failure` → error, anything else → reported + error.
extension GenericCubitLoad<T> on GenericCubit<T> {
  /// Runs [call]; returns true when data was emitted.
  Future<bool> load(Future<T> Function() call) async {
    onLoadingState();
    try {
      final result = await call();
      onUpdateData(result);
      return true;
    } on Failure catch (e) {
      onErrorState(e);
    } catch (e, s) {
      reportUnexpectedError(e, s);
      onErrorState(const Failure('SERVER_ERROR'));
    }
    return false;
  }
}
