import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';
import '../../../../shared/widgets/context_format.dart';
import '../view_models/inbox_view_model.dart';

/// Header control that opens the inbox, with the unread count (muted
/// conversations excluded). Shown only with the `chatV1` flag.
class MessagesButton extends StatefulWidget {
  const MessagesButton({super.key});

  @override
  State<MessagesButton> createState() => _MessagesButtonState();
}

class _MessagesButtonState extends State<MessagesButton> {
  final badge = sl<ChatUnreadBadge>();

  @override
  void initState() {
    super.initState();
    unawaited(badge.ensureLoaded());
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
                l10n.chatTitle,
                l10n.chatUnread(count, context.fmt.count(count)),
              ].join(context.isArabic ? '، ' : ', ')
            : l10n.chatTitle;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            GlassIconButton(
              icon: UsaydIcons.messagesSquare,
              label: label,
              onPressed: () => unawaited(context.push(AppRoute.messages)),
            ),
            if (count > 0)
              PositionedDirectional(
                top: 2,
                end: 2,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Container(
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
