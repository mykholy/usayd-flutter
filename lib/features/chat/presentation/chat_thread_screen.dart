import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/chat_entities.dart';
import '../domain/entities/chat_thread.dart';
import '../domain/message_rules.dart';
import '../domain/thread_rules.dart';
import 'view_models/thread_view_model.dart';
import 'widgets/chat_avatar.dart';
import 'widgets/chat_bubble_border.dart';
import 'widgets/message_summary.dart';
import 'widgets/next_lesson_chip.dart';
import 'widgets/typing_dots.dart';

part 'items/thread_arrival.dart';
part 'items/thread_bubble.dart';
part 'items/thread_bubble_extras.dart';
part 'items/thread_bubble_parts.dart';
part 'items/thread_composer.dart';
part 'items/thread_header.dart';
part 'items/thread_list.dart';
part 'items/thread_markers.dart';
part 'items/thread_menu.dart';

/// UX-CHAT-002 · /messages/:id · one conversation (USYD-766), behind the
/// `chatV1` flag: header, messages and the composer. Live events, read
/// receipts and my outbox run while it is open.
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final viewModel = sl<ThreadViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load(widget.conversationId));
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoute.messages);

  void _retry() => unawaited(viewModel.load(widget.conversationId));

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        key: const ValueKey('screen-UX-CHAT-002'),
        backgroundColor: c.bgPage,
        body:
            BlocBuilder<
              GenericCubit<ChatThread?>,
              GenericCubitState<ChatThread?>
            >(
              bloc: viewModel.thread,
              builder: (context, state) {
                final thread = state.data;
                final loading = thread == null && state.responseError == null;
                return Column(
                  children: [
                    _ThreadHeader(
                      thread: thread,
                      loading: loading,
                      viewModel: viewModel,
                      onBack: _back,
                    ),
                    Expanded(
                      child: thread != null && thread.messages.isNotEmpty
                          ? _ThreadList(thread: thread, viewModel: viewModel)
                          : loading
                          ? const _ThreadSkeleton()
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(UsaydSpace.gutter),
                              child: CubitStateView<ChatThread>(
                                cubit: viewModel.thread,
                                onRetry: _retry,
                                isEmpty: (t) => t.messages.isEmpty,
                                emptyTitle: context.l10n.chatThreadEmpty,
                                data: (t) => const SizedBox.shrink(),
                              ),
                            ),
                    ),
                    if (thread != null)
                      _Composer(viewModel: viewModel, online: thread.online),
                  ],
                );
              },
            ),
      ),
    );
  }
}
