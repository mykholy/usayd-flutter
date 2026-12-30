import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/support_entities.dart';
import '../domain/faq_search.dart';
import 'support_labels.dart';
import 'view_models/support_view_models.dart';

/// UX-PUBLIC-011 · /support (USYD-763, `support_v1`). Questions are public;
/// contact and tickets need a signed-in adult.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final viewModel = SupportViewModel(repository: sl());
  final _search = TextEditingController();
  SupportCategory? category;

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.loadFaq());
    if (sl<SessionCubit>().state.data.status == SessionStatus.signedIn) {
      unawaited(viewModel.loadTickets());
    }
  }

  @override
  void dispose() {
    _search.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _contact() async {
    await context.push(AppRoute.supportNew);
    if (mounted) await viewModel.loadTickets();
  }

  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final signedIn =
        context.watch<SessionCubit>().state.data.status ==
        SessionStatus.signedIn;
    // A minor writes to support through the guardian (O-04).
    final child = context.isChildAccount;
    return UsaydMobileScaffold(
      screenId: 'UX-PUBLIC-011',
      onRefresh: viewModel.loadFaq,
      header: NightHeader(
        title: l10n.commonHelpSupport,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          const SampleDataTag(),
          Text(l10n.supportReplyTime),
          _heading(l10n.supportFaq),
          UsaydTextField(
            label: l10n.supportSearch,
            controller: _search,
            onChanged: (_) => setState(() {}),
          ),
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (final c in SupportCategory.values)
                if (!child || c != SupportCategory.payments)
                  ChoicePill(
                    key: ValueKey('faq-${c.name}'),
                    label: supportCategoryLabel(l10n, c),
                    selected: category == c,
                    onTap: () =>
                        setState(() => category = category == c ? null : c),
                  ),
            ],
          ),
          CubitStateView<List<FaqItem>>(
            cubit: viewModel.faq,
            skeleton: SkeletonLayout.rows,
            onRetry: () => unawaited(viewModel.loadFaq()),
            data: (items) => _faq(items, child),
          ),
          if (!signedIn)
            InlineAlert(title: l10n.supportSignIn)
          else if (child)
            InlineAlert(title: l10n.supportAskGuardian)
          else ...[
            UsaydButton(
              label: l10n.supportContact,
              expand: true,
              onPressed: () => unawaited(_contact()),
            ),
            _heading(l10n.supportTickets),
            CubitStateView<List<SupportTicket>>(
              cubit: viewModel.tickets,
              skeleton: SkeletonLayout.rows,
              onRetry: () => unawaited(viewModel.loadTickets()),
              data: _tickets,
            ),
          ],
        ],
      ),
    );
  }

  Widget _faq(List<FaqItem> items, bool child) {
    final shown = searchFaq(
      [
        for (final i in items)
          if (!child || i.category != SupportCategory.payments) i,
      ],
      languageCode: Localizations.localeOf(context).languageCode,
      query: _search.text,
      category: category,
    );
    if (shown.isEmpty) return InlineAlert(title: context.l10n.supportNoMatch);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        for (final item in shown)
          UsaydCard(
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                key: ValueKey('faq-item-${item.id}'),
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                title: Text(context.loc(item.question)),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Text(context.loc(item.answer))],
              ),
            ),
          ),
      ],
    );
  }

  Widget _tickets(List<SupportTicket> tickets) {
    final l10n = context.l10n;
    if (tickets.isEmpty) return InlineAlert(title: l10n.supportNoTickets);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        for (final t in tickets)
          UsaydCard(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: ValueKey('ticket-${t.id}'),
                onTap: () =>
                    unawaited(context.push(AppRoute.supportTicket(t.id))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s6,
                  children: [
                    Text(t.subject, style: context.type.title),
                    StatusChip(
                      label: ticketStatusLabel(l10n, t.status),
                      tone: t.status == TicketStatus.waitingForYou
                          ? ChipTone.warn
                          : ChipTone.neutral,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
