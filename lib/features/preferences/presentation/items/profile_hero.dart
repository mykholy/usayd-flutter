part of '../account_screen.dart';

/// Header hero: a yellow initial badge, the learner's name and how they sign
/// in. Real session data only; nothing is shown before it loads.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionCubit>().state.data.user;
    if (user == null) return const SizedBox.shrink();
    final c = context.tokens;
    final contact = user.email.isNotEmpty ? user.email : (user.phone ?? '');
    final name = user.name.trim();
    final initial = name.isEmpty ? '' : String.fromCharCode(name.runes.first);
    return Row(
      spacing: UsaydSpace.s14,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.lamp,
              shape: BoxShape.circle,
              border: Border.all(color: context.surfaceTx, width: 2.5),
            ),
            child: Text(
              initial.toUpperCase(),
              style: context.type.h2.copyWith(
                color: c.onLamp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s2,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.h2.copyWith(color: context.surfaceTx),
                ),
                if (contact.isNotEmpty)
                  Text(
                    UsaydFormat.ltr(contact),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyS.copyWith(
                      color: context.surfaceTx2,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
