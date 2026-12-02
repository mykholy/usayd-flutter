part of '../content_sheet.dart';

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: Container(
        width: UsaydSize.grabHandleWidth,
        height: UsaydSize.grabHandleHeight,
        margin: const EdgeInsets.only(bottom: UsaydSpace.s6),
        decoration: BoxDecoration(
          color: context.tokens.lineStrong.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(UsaydRadius.full),
        ),
      ),
    ),
  );
}
