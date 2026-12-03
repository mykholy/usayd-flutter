part of '../usayd_mobile_scaffold.dart';

/// Lays the header out first, then the sheet [overlap] px over its bottom.
/// The sheet is at least [minHeight] minus the visible header height so the
/// parchment always reaches the bottom of the viewport.
class _HeaderSheetLayout extends MultiChildRenderObjectWidget {
  _HeaderSheetLayout({
    required Widget header,
    required Widget sheet,
    required this.overlap,
    required this.minHeight,
  }) : super(children: [header, sheet]);

  final double overlap;
  final double minHeight;

  @override
  _RenderHeaderSheet createRenderObject(BuildContext context) =>
      _RenderHeaderSheet(overlap: overlap, minHeight: minHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderHeaderSheet render) {
    render
      ..overlap = overlap
      ..minHeight = minHeight;
  }
}
