part of '../checkout_review_screen.dart';

/// The server's quote, its expiry or changed total, the renewal and refund
/// text, and the agreements that open Pay.
class _Quote extends StatelessWidget {
  const _Quote({required this.viewModel});

  final CheckoutReviewViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      GenericCubit<CheckoutQuote?>,
      GenericCubitState<CheckoutQuote?>
    >(
      bloc: viewModel.quote,
      builder: (context, state) {
        final q = state.data;
        if (q == null) return const SkeletonView(count: 1);
        return _QuoteBody(viewModel: viewModel, quote: q);
      },
    );
  }
}

class _QuoteBody extends StatelessWidget {
  const _QuoteBody({required this.viewModel, required this.quote});

  final CheckoutReviewViewModel viewModel;
  final CheckoutQuote quote;

  String _money(BuildContext context, int minor) =>
      planMoney(context, minor, quote.currency, exponent: quote.exponent);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final lang = context.languageCode;
    final discount = quote.discountMinor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: viewModel.quoteExpired,
          builder: (context, expired) => expired.data
              ? InlineAlert(
                  key: const ValueKey('review-quote-expired'),
                  title: l10n.reviewQuoteExpiredTitle,
                  tone: AlertTone.warn,
                  action: UsaydButton(
                    label: l10n.reviewQuoteRefresh,
                    size: UsaydButtonSize.sm,
                    onPressed: () => unawaited(viewModel.refreshQuote()),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: viewModel.totalChanged,
          builder: (context, changed) => changed.data
              ? InlineAlert(
                  key: const ValueKey('review-total-changed'),
                  title: l10n.reviewChangedTitle,
                  body: l10n.reviewChangedBody(
                    _money(context, quote.totalMinor),
                  ),
                  tone: AlertTone.warn,
                  action: UsaydButton(
                    label: l10n.reviewChangedConfirm,
                    size: UsaydButtonSize.sm,
                    onPressed: viewModel.confirmChange,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        UsaydCard(
          title: l10n.reviewQuoteTitle,
          icon: UsaydIcons.receipt,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s8,
            children: [
              Text(
                l10n.reviewMerchant(quote.merchant.of(lang)),
                style: context.type.caption.copyWith(color: c.tx2),
              ),
              _Line(l10n.reviewSubtotal, _money(context, quote.subtotalMinor)),
              if (discount != null)
                _Line(l10n.reviewDiscount, _money(context, discount)),
              _Line(
                quote.taxIncluded ? l10n.reviewTaxIncluded : l10n.reviewTax,
                _money(context, quote.taxMinor),
              ),
              _Line(
                l10n.reviewTotal,
                _money(context, quote.totalMinor),
                key: const ValueKey('review-total'),
                strong: true,
              ),
              Text(
                l10n.reviewQuoteValid(
                  context.fmt.time(quote.expiresAtUtc, 'Asia/Riyadh'),
                ),
                style: context.type.caption.copyWith(color: c.tx2),
              ),
            ],
          ),
        ),
        _Words(
          title: l10n.reviewRenewalTitle,
          text: quote.renewalExplain.of(lang),
        ),
        _Words(
          title: l10n.reviewRefundTitle,
          text: quote.refundSummary.of(lang),
        ),
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: viewModel.agreedTerms,
          builder: (context, terms) => ConsentCheckbox(
            key: const ValueKey('review-agree-terms'),
            label: quote.terms.of(lang),
            value: terms.data,
            required: true,
            onChanged: (v) => viewModel.setTerms(agreed: v),
          ),
        ),
        if (quote.autoRenews)
          BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
            bloc: viewModel.agreedRenewal,
            builder: (context, renewal) => ConsentCheckbox(
              key: const ValueKey('review-agree-renewal'),
              label: l10n.reviewAgreeRenewal,
              value: renewal.data,
              required: true,
              onChanged: (v) => viewModel.setRenewal(agreed: v),
            ),
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.type.h3 : context.type.body;
    // Wraps instead of squeezing when the text is large.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: UsaydSpace.s8,
      runSpacing: UsaydSpace.s2,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: UsaydSpace.s2,
    children: [
      Text(title, style: context.type.label),
      Text(
        text,
        style: context.type.caption.copyWith(color: context.tokens.tx2),
      ),
    ],
  );
}

/// Pay opens only with a live hold, a live quote the learner has seen, and
/// every agreement. Offline, it stays off and says why.
class _PayButton extends StatelessWidget {
  const _PayButton({required this.viewModel});

  final CheckoutReviewViewModel viewModel;

  Future<void> _pay(BuildContext context, String quoteId) async {
    viewModel.handOver();
    final notPaid = await context.push<bool>(
      AppRoute.subscribeConfirm,
      extra: quoteId,
    );
    if (notPaid ?? false) viewModel.takeBack();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offline = context.watch<ConnectionCubit>().state.data.isOffline;
    return BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.ready,
      builder: (context, ready) {
        final q = viewModel.quote.state.data;
        return UsaydButton(
          label: q == null
              ? l10n.reviewPayPlain
              : l10n.reviewPay(
                  planMoney(
                    context,
                    q.totalMinor,
                    q.currency,
                    exponent: q.exponent,
                  ),
                ),
          size: UsaydButtonSize.lg,
          expand: true,
          disabledReason: offline ? l10n.reviewPayOffline : null,
          onPressed: ready.data && !offline
              ? () => unawaited(_pay(context, q!.id))
              : null,
        );
      },
    );
  }
}
