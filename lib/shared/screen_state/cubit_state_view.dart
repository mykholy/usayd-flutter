import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../core/blocs/status_banner_cubit/status_banner_cubit.dart';
import '../../core/design_system/design_system.dart';
import 'screen_state.dart';
import 'screen_state_view.dart';

/// Renders a ViewModel's `GenericCubit<T?>` through the seven states.
/// Uses `BlocBuilder(bloc:)` — no per-screen BlocProvider.
class CubitStateView<T> extends StatelessWidget {
  const CubitStateView({
    super.key,
    required this.cubit,
    required this.data,
    required this.onRetry,
    this.isEmpty,
    this.isHome = false,
    this.writeScreen = false,
    this.emptyTitle,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.skeleton = SkeletonLayout.cards,
    this.skeletonCount = 3,
  });

  final GenericCubit<T?> cubit;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final bool Function(T data)? isEmpty;
  final bool isHome;
  final bool writeScreen;
  final String? emptyTitle;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final SkeletonLayout skeleton;
  final int skeletonCount;

  @override
  Widget build(BuildContext context) {
    final banner = context.watch<StatusBannerCubit>().state.data;
    return BlocBuilder<GenericCubit<T?>, GenericCubitState<T?>>(
      bloc: cubit,
      builder: (context, state) => ScreenStateView<T>(
        state: ScreenState.fromCubit<T>(
          state,
          isEmpty: isEmpty,
          success: banner,
        ),
        data: data,
        onRetry: onRetry,
        isHome: isHome,
        writeScreen: writeScreen,
        emptyTitle: emptyTitle,
        emptyActionLabel: emptyActionLabel,
        onEmptyAction: onEmptyAction,
        skeleton: skeleton,
        skeletonCount: skeletonCount,
      ),
    );
  }
}
