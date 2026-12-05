import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/clock.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/chat_entities.dart';
import 'view_models/inbox_view_model.dart';

part 'items/conversation_actions_sheet.dart';
part 'items/conversation_avatar.dart';
part 'items/conversation_preview.dart';
part 'items/conversation_row.dart';
part 'items/inbox_hero.dart';
part 'items/inbox_list.dart';

/// UX-CHAT-001 · /messages · learner–teacher inbox (USYD-765), behind the
/// `chatV1` flag. Live events arrive while the screen is open.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final viewModel = sl<InboxViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-CHAT-001',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.chatTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
        hero: _InboxHero(viewModel: viewModel),
      ),
      body: CubitStateView<List<Conversation>>(
        cubit: viewModel.conversations,
        onRetry: viewModel.load,
        isEmpty: (all) => all.isEmpty,
        emptyTitle: l10n.chatEmpty,
        data: (all) => _InboxList(all: all, viewModel: viewModel),
      ),
    );
  }
}

/// Joins label parts with the language's comma (screen readers pause).
String _spoken(BuildContext context, List<String> parts) =>
    parts.join(context.isArabic ? '، ' : ', ');
