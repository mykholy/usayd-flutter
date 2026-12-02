part of '../app_style_screen.dart';

class _AppStyleBody extends StatelessWidget {
  const _AppStyleBody({required this.viewModel});

  final AppStyleViewModel viewModel;

  Future<void> _save(BuildContext context) async {
    if (viewModel.needsGuardian && !await GuardianPinDialog.show(context)) {
      return;
    }
    await viewModel.save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.styleHeading, style: context.type.h2),
            ),
            Text(
              l10n.styleSub,
              style: context.type.caption.copyWith(color: context.tokens.tx2),
            ),
          ],
        ),
        _ModeOptions(viewModel: viewModel),
        InlineAlert(title: l10n.styleUnder13Title, body: l10n.styleUnder13Body),
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: viewModel.saved,
          builder: (context, state) => UsaydButton(
            label: l10n.styleSave,
            size: UsaydButtonSize.lg,
            expand: true,
            loading: state is GenericLoadingState,
            onPressed: () => _save(context),
          ),
        ),
      ],
    );
  }
}
