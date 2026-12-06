part of '../app_gate_screen.dart';

/// Force update: the two versions, the release notes, “Update now”.
class _ForceUpdateContent extends StatelessWidget {
  const _ForceUpdateContent({required this.value});

  final AppGateValue value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minimum = value.minimum;
    final notes = value.status.releaseNotes;
    return _GateLayout(
      icon: UsaydIcons.download,
      title: l10n.gateUpdateTitle,
      body: l10n.gateUpdateBody,
      details: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            _GatePill(
              label: l10n.gateYourVersion(UsaydFormat.ltr('${value.current}')),
            ),
            if (minimum != null)
              _GatePill(
                label: l10n.gateRequiredVersion(UsaydFormat.ltr('$minimum')),
                strong: true,
              ),
          ],
        ),
        if (notes != null) _ReleaseNotes(notes: context.loc(notes)),
      ],
      action: _UpdateButton(storeUrl: value.status.storeUrl),
    );
  }
}

/// “What's new”: glass on night, a white card on paper.
class _ReleaseNotes extends StatelessWidget {
  const _ReleaseNotes({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return GlassSummaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s4,
        children: [
          Row(
            spacing: UsaydSpace.s8,
            children: [
              UsaydIcon(
                UsaydIcons.sparkles,
                size: UsaydSize.iconS,
                color: context.onNight ? c.lamp : c.txAccent,
              ),
              Flexible(
                child: Text(
                  context.l10n.gateWhatsNew,
                  style: context.type.label.copyWith(color: context.surfaceTx),
                ),
              ),
            ],
          ),
          Text(
            notes,
            style: context.type.bodyS.copyWith(color: context.surfaceTx2),
          ),
        ],
      ),
    );
  }
}
