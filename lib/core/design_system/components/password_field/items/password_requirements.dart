part of '../password_field.dart';

/// Live requirements under a new password: a segmented meter (one segment
/// per rule, amber until every rule passes, then green) and a checklist.
class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({required this.rules, required this.value});

  final List<PasswordRule> rules;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final met = rules.map((r) => r.test(value)).toList();
    final count = met.where((m) => m).length;
    final done = count == rules.length;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s12),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        border: Border.all(color: done ? c.ok : c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: UsaydSpace.s4,
              children: [
                for (var i = 0; i < rules.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: context.motion.slow,
                      curve: Curves.easeOutCubic,
                      height: 4,
                      decoration: BoxDecoration(
                        color: i < count
                            ? (done ? c.ok : c.warn)
                            : c.lineStrong.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(UsaydRadius.full),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            context.l10n.passwordRulesTitle,
            style: context.type.caption.copyWith(color: c.tx2),
          ),
          for (var i = 0; i < rules.length; i++)
            _PasswordRuleRow(label: rules[i].label, met: met[i]),
        ],
      ),
    );
  }
}
