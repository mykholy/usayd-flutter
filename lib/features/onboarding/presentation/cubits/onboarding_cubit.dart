import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../domain/repositories/onboarding_store.dart';

/// Whether the welcome pages were seen: null until [load] finishes.
class OnboardingCubit extends GenericCubit<bool?> {
  OnboardingCubit({required OnboardingStore store})
    : _store = store,
      super(null);

  final OnboardingStore _store;

  Future<void> load() async => onUpdateData(await _store.seen());

  /// Skip or Start: never show the pages again on this device.
  Future<void> complete() async {
    await _store.markSeen();
    onUpdateData(true);
  }
}
