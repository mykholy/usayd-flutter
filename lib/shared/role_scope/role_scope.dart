import 'package:flutter/widgets.dart';

/// Role-dependent navigation targets used by the denied state (D-38):
/// “Back to home” → [homeRoute]; on the home screen “Contact support”
/// → [supportRoute] (learner Account 011, kids K11).
class RoleScope extends InheritedWidget {
  const RoleScope({
    super.key,
    required this.isTeacher,
    required this.homeRoute,
    required this.supportRoute,
    required super.child,
  });

  final bool isTeacher;
  final String homeRoute;
  final String supportRoute;

  static RoleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RoleScope>();

  @override
  bool updateShouldNotify(RoleScope old) =>
      old.isTeacher != isTeacher ||
      old.homeRoute != homeRoute ||
      old.supportRoute != supportRoute;
}
