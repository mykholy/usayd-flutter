part of '../usayd_button.dart';

class _ButtonLoading extends StatelessWidget {
  const _ButtonLoading({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: UsaydSize.iconM,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: color,
      semanticsLabel: context.l10n.stateLoading,
    ),
  );
}
