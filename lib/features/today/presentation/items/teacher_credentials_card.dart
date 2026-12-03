part of '../teacher_profile_screen.dart';

/// Credentials: ijazah and chain (issuer/date are owner content, shown only
/// once verified) and the safeguarding check. Each status says its state in
/// words, never by colour alone; chips sit under the text so rows wrap at
/// large text sizes instead of overflowing.
class _TeacherCredentialsCard extends StatelessWidget {
  const _TeacherCredentialsCard({required this.teacher});

  final FeaturedTeacher teacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final ijazah = teacher.ijazahDetail;
    final showIjazah = ijazah != null || teacher.ijazahTrack;
    return UsaydCard(
      title: l10n.teacherCredentials,
      icon: UsaydIcons.award,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          if (showIjazah) ...[
            _CredentialRow(
              icon: UsaydIcons.scrollText,
              title: l10n.teacherIjazahChain,
              detail: ijazah == null
                  ? l10n.teacherIjazahPending
                  : context.loc(ijazah),
              status: ijazah == null
                  ? null
                  : StatusChip(
                      label: l10n.teacherVerifiedChip,
                      tone: ChipTone.ok,
                      icon: UsaydIcons.badgeCheck,
                    ),
            ),
            Container(height: UsaydSize.hairline, color: c.line),
          ],
          _CredentialRow(
            icon: UsaydIcons.shieldCheck,
            title: l10n.teacherSafeguardingCheck,
            status: teacher.safeguardingDone
                ? StatusChip(
                    label: l10n.teacherCompleted,
                    tone: ChipTone.ok,
                    icon: UsaydIcons.check,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({
    required this.icon,
    required this.title,
    this.detail,
    this.status,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final text = detail;
    final chip = status;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s12,
      children: [
        ExcludeSemantics(
          child: Container(
            width: UsaydSize.iconBox,
            height: UsaydSize.iconBox,
            decoration: BoxDecoration(
              color: c.bgBrandSoft,
              borderRadius: BorderRadius.circular(UsaydRadius.ico),
            ),
            child: Icon(icon, size: UsaydSize.iconM, color: c.txBrand),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s4,
            children: [
              Text(title, style: context.type.title),
              if (text != null)
                Text(text, style: context.type.bodyS.copyWith(color: c.tx2)),
              ?chip,
            ],
          ),
        ),
      ],
    );
  }
}
