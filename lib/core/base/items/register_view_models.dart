part of '../dependency_injection.dart';

void _registerViewModels() {
  sl.registerFactory(
    () => RegionViewModel(getOptions: sl(), updatePreferences: sl()),
  );
}
