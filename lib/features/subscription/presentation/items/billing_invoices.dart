part of '../billing_screen.dart';

/// Invoices and receipts. Opening one asks the server for a fresh signed
/// link and hands it to the system viewer, which has its own share action:
/// nothing is downloaded or kept by the app.
class _Invoices extends StatelessWidget {
  const _Invoices({
    required this.viewModel,
    required this.invoices,
    required this.zone,
    required this.readOnly,
  });

  final BillingViewModel viewModel;
  final List<InvoiceRecord> invoices;
  final String zone;
  final bool readOnly;

  Future<void> _open(BuildContext context, InvoiceRecord i) async {
    final l10n = context.l10n;
    final toast = context.toast;
    final result = await viewModel.openInvoice(i.id);
    if (result == InvoiceOpenResult.unavailable) {
      toast.error(l10n.billingOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return UsaydCard(
      key: const ValueKey('billing-invoices'),
      title: l10n.billingInvoicesTitle,
      icon: UsaydIcons.receipt,
      child: invoices.isEmpty
          ? Text(l10n.billingInvoicesEmpty, style: context.type.body)
          : BlocBuilder<GenericCubit<String?>, GenericCubitState<String?>>(
              bloc: viewModel.opening,
              builder: (context, opening) => Column(
                children: [
                  for (final (n, i) in invoices.indexed)
                    ListRow(
                      key: ValueKey('billing-invoice-${i.id}'),
                      title: UsaydFormat.ltr(i.number),
                      subtitle: [
                        i.kind == InvoiceKind.receipt
                            ? l10n.billingReceiptKind
                            : l10n.billingInvoiceKind,
                        fmt.shortDate(i.issuedAtUtc, zone),
                        i.amount.text(context),
                      ].join(l10n.commonSeparator),
                      showDivider: n != invoices.length - 1,
                      trailing: UsaydButton(
                        key: ValueKey('billing-open-${i.id}'),
                        label: opening.data == i.id
                            ? l10n.billingOpening
                            : l10n.billingOpenPdf,
                        size: UsaydButtonSize.sm,
                        variant: UsaydButtonVariant.secondary,
                        loading: opening.data == i.id,
                        onPressed: readOnly || opening.data != null
                            ? null
                            : () => unawaited(_open(context, i)),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
