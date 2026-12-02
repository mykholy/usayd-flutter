import 'package:flutter/widgets.dart';

/// Build-time presentation flags provided at the app root.
///
/// [showSampleMarkers] is true only when fixture repositories are bound
/// (dev flavor). It controls the “Sample data” tag and the owner/data slot
/// markers; production builds never show them.
class UsaydBuildScope extends InheritedWidget {
  const UsaydBuildScope({
    super.key,
    required this.showSampleMarkers,
    required super.child,
  });

  final bool showSampleMarkers;

  /// Nearest scope; defaults to production behaviour (no markers).
  static bool showSampleMarkersOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<UsaydBuildScope>()
          ?.showSampleMarkers ??
      false;

  @override
  bool updateShouldNotify(UsaydBuildScope oldWidget) =>
      oldWidget.showSampleMarkers != showSampleMarkers;
}
