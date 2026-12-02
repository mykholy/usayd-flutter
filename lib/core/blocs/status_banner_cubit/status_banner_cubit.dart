import '../generic_cubit/generic_cubit.dart';

/// App-wide flag that shows the inline success status (“This view is up to
/// date” / “Your changes were saved”) on the current screen. Set by refresh
/// actions and by the dev state menu.
class StatusBannerCubit extends GenericCubit<bool> {
  StatusBannerCubit() : super(false);

  void show() => onUpdateData(true);

  void hide() => onUpdateData(false);
}
