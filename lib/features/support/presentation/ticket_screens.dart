import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/support_entities.dart';
import 'support_labels.dart';
import 'view_models/support_view_models.dart';

/// /support/new (UX-PUBLIC-011): a category, a subject and a message.
class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({super.key});

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  final viewModel = TicketViewModel(repository: sl());
  final _subject = TextEditingController();
  final _message = TextEditingController();
  SupportCategory category = SupportCategory.lessons;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final subject = _subject.text.trim();
    final message = _message.text.trim();
    final toast = context.toast;
    if (subject.isEmpty || message.isEmpty) {
      return toast.error(context.l10n.supportFillBoth);
    }
    final failed = context.l10n.supportNotSent;
    final ticket = await viewModel.create(category, subject, message);
    if (!mounted) return;
    if (ticket == null) return toast.error(failed);
    context.pushReplacement(AppRoute.supportTicket(ticket.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-PUBLIC-011-NEW',
      header: NightHeader(
        title: l10n.supportContact,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.support),
      ),
      body: context.isChildAccount
          ? InlineAlert(title: l10n.supportAskGuardian)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s14,
              children: [
                Wrap(
                  spacing: UsaydSpace.s8,
                  runSpacing: UsaydSpace.s8,
                  children: [
                    for (final c in SupportCategory.values)
                      ChoicePill(
                        label: supportCategoryLabel(l10n, c),
                        selected: category == c,
                        onTap: () => setState(() => category = c),
                      ),
                  ],
                ),
                UsaydTextField(
                  label: l10n.supportSubject,
                  controller: _subject,
                ),
                UsaydTextField(
                  label: l10n.supportMessage,
                  controller: _message,
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                ),
                BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
                  bloc: viewModel.sending,
                  builder: (context, sending) => UsaydButton(
                    label: l10n.supportSend,
                    expand: true,
                    loading: sending.data,
                    onPressed: sending.data ? null : () => unawaited(_send()),
                  ),
                ),
              ],
            ),
    );
  }
}

/// /support/tickets/:id: the thread and a reply.
class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  final viewModel = TicketViewModel(repository: sl());
  final _reply = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load(widget.ticketId));
  }

  @override
  void dispose() {
    _reply.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _reply.text.trim();
    if (text.isEmpty) return;
    final toast = context.toast;
    final failed = context.l10n.supportNotSent;
    final sent = await viewModel.reply(widget.ticketId, text);
    if (!mounted) return;
    sent ? _reply.clear() : toast.error(failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = context.isChildAccount;
    final zone = context.watch<SessionCubit>().state.data.user?.timezone;
    return UsaydMobileScaffold(
      screenId: 'UX-PUBLIC-011-TICKET',
      header: NightHeader(
        title: l10n.supportTickets,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.support),
      ),
      body: child
          ? InlineAlert(title: l10n.supportAskGuardian)
          : CubitStateView<SupportTicket>(
              cubit: viewModel.ticket,
              onRetry: () => unawaited(viewModel.load(widget.ticketId)),
              data: (ticket) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  Text(ticket.subject, style: context.type.h2),
                  Text(ticketStatusLabel(l10n, ticket.status)),
                  for (final m in ticket.messages)
                    UsaydCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: UsaydSpace.s6,
                        children: [
                          Text(
                            m.fromSupport ? l10n.supportTeam : l10n.supportYou,
                            style: context.type.label,
                          ),
                          Text(m.text),
                          if (zone != null)
                            Text(
                              context.fmt.shortDate(m.sentUtc, zone),
                              style: context.type.caption,
                            ),
                        ],
                      ),
                    ),
                  UsaydTextField(
                    label: l10n.supportReply,
                    controller: _reply,
                    maxLines: 3,
                    keyboardType: TextInputType.multiline,
                  ),
                  BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
                    bloc: viewModel.sending,
                    builder: (context, sending) => UsaydButton(
                      label: l10n.supportSend,
                      expand: true,
                      loading: sending.data,
                      onPressed: sending.data ? null : () => unawaited(_send()),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
