part of '../consultation_booking_screen.dart';

/// Teacher header, then the length pills with their prices.
class _BookingLengths extends StatelessWidget {
  const _BookingLengths({required this.setup, required this.viewModel});

  final BookingSetup setup;
  final ConsultationBookingViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<BookingSelection>,
        GenericCubitState<BookingSelection>
      >(
        bloc: viewModel.selection,
        builder: (context, sel) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s10,
          children: [
            Semantics(
              header: true,
              child: Text(
                context.l10n.consultationLengthTitle,
                style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                for (final o in setup.teacher.options)
                  _BookingPill(
                    label: consultationLength(context, o.minutes),
                    sub: consultationMoney(context, o.price),
                    selected: sel.data.minutes == o.minutes,
                    onTap: () => unawaited(viewModel.chooseMinutes(o.minutes)),
                  ),
              ],
            ),
          ],
        ),
      );
}
