part of '../dev_menu.dart';

/// Subscription journey tools (USYD-784): sample learners and the clock.
class _DevMenuJourney extends StatelessWidget {
  const _DevMenuJourney({required this.onAccount, required this.onClockMoved});

  final ValueChanged<SampleAccount> onAccount;
  final VoidCallback onClockMoved;

  @override
  Widget build(BuildContext context) {
    final clock = sl<Clock>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Text('Sample account (subscription)', style: context.type.title),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            for (final a in SampleAccount.values)
              ActionChip(label: Text(a.name), onPressed: () => onAccount(a)),
          ],
        ),
        Text('Sample payment result', style: context.type.title),
        StatefulBuilder(
          builder: (context, refresh) {
            final payments =
                sl<PaymentRemoteDataSource>() as FixturePaymentDataSource;
            return Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                for (final o in FixturePaymentOutcome.values)
                  ChoiceChip(
                    label: Text(o.name),
                    selected: payments.outcome == o,
                    onSelected: (_) => refresh(() => payments.outcome = o),
                  ),
              ],
            );
          },
        ),
        if (clock is DevClock) ...[
          Text(
            'Clock: ${clock.ahead.inMinutes} min ahead. A hold lasts 10 min, '
            'a quote 15.',
            style: context.type.bodyS,
          ),
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (final minutes in const [11, 16])
                ActionChip(
                  label: Text('+$minutes min'),
                  onPressed: () {
                    clock.advance(Duration(minutes: minutes));
                    onClockMoved();
                  },
                ),
              ActionChip(
                label: const Text('reset clock'),
                onPressed: () {
                  clock.reset();
                  onClockMoved();
                },
              ),
            ],
          ),
        ],
      ],
    );
  }
}
