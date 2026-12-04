part of '../app_gate_screen.dart';

/// Shows the optional update sheet (USYD-755). “Later”, or closing the
/// sheet, hides it for this version for three days.
Future<void> showOptionalUpdateSheet(BuildContext context) async {
  final gate = sl<AppGateCubit>();
  final updated = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _OptionalUpdateSheet(value: gate.state.data),
  );
  if (updated != true) await gate.later();
}

class _OptionalUpdateSheet extends StatelessWidget {
  const _OptionalUpdateSheet({required this.value});

  final AppGateValue value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final t = context.type;
    final latest = value.status.latestVersion;
    final notes = value.status.releaseNotes;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          0,
          UsaydSpace.gutter,
          UsaydSpace.s16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            Row(
              spacing: UsaydSpace.s12,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgAccentSoft,
                    borderRadius: BorderRadius.circular(UsaydRadius.ico),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(UsaydSpace.s10),
                    child: UsaydIcon(UsaydIcons.sparkles, color: c.txAccent),
                  ),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(l10n.gateOptionalTitle, style: t.h3),
                  ),
                ),
              ],
            ),
            if (latest != null)
              Text(
                l10n.gateOptionalBody(UsaydFormat.ltr('$latest')),
                style: t.body.copyWith(color: c.tx2),
              ),
            if (notes != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  borderRadius: BorderRadius.circular(UsaydRadius.md),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(UsaydSpace.s14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: UsaydSpace.s4,
                    children: [
                      Text(l10n.gateWhatsNew, style: t.label),
                      Text(
                        context.loc(notes),
                        style: t.bodyS.copyWith(color: c.tx2),
                      ),
                    ],
                  ),
                ),
              ),
            _UpdateButton(
              storeUrl: value.status.storeUrl,
              size: UsaydButtonSize.md,
              onOpened: () {
                if (context.mounted) Navigator.of(context).pop(true);
              },
            ),
            UsaydButton(
              label: l10n.gateLater,
              onPressed: () => Navigator.of(context).pop(false),
              variant: UsaydButtonVariant.ghost,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
