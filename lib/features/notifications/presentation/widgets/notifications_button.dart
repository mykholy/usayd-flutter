import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../../auth/presentation/child_account.dart';
import '../../../auth/presentation/cubits/session_cubit.dart';
import '../view_models/notifications_badge.dart';

/// The header bell: opens the inbox and shows the unread count. Used only
/// with the `notificationsV1` flag.
class NotificationsButton extends StatefulWidget {
  const NotificationsButton({super.key});

  @override
  State<NotificationsButton> createState() => _NotificationsButtonState();
}

class _NotificationsButtonState extends State<NotificationsButton> {
  final badge = sl<NotificationsBadge>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final viewer = notificationViewer(context);
    if (viewer != null) unawaited(badge.ensureLoaded(viewer));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    return BlocBuilder<GenericCubit<int>, GenericCubitState<int>>(
      bloc: badge,
      builder: (context, state) {
        final count = state.data;
        final label = count > 0
            ? [
                l10n.notifTitle,
                l10n.notifUnread(count, context.fmt.count(count)),
              ].join(context.isArabic ? '، ' : ', ')
            : l10n.notifTitle;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            GlassIconButton(
              icon: UsaydIcons.bell,
              label: label,
              onPressed: () => unawaited(context.push(AppRoute.notifications)),
            ),
            if (count > 0)
              PositionedDirectional(
                top: 2,
                end: 2,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Container(
                      key: const ValueKey('notifications-badge'),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: UsaydSpace.s4,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.lamp,
                        borderRadius: BorderRadius.circular(UsaydRadius.full),
                        border: Border.all(
                          color: UsaydPalette.nightBrand,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        context.fmt.digits(count > 9 ? '9+' : '$count'),
                        style: context.type.labelS.copyWith(
                          color: c.onLamp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The signed-in viewer of the inbox, or null when signed out.
NotificationViewer? notificationViewer(BuildContext context) {
  final user = context.watch<SessionCubit>().state.data.user;
  if (user == null) return null;
  return (
    userId: user.id,
    child: context.isChildAccount,
    kids: context.mode.isKids,
  );
}
