part of '../usayd_mobile_scaffold.dart';

class _RenderHeaderSheet extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeaderSheetParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeaderSheetParentData> {
  _RenderHeaderSheet({required double overlap, required double minHeight})
    : _overlap = overlap,
      _minHeight = minHeight;

  double _overlap;
  set overlap(double value) {
    if (value == _overlap) return;
    _overlap = value;
    markNeedsLayout();
  }

  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeaderSheetParentData) {
      child.parentData = _HeaderSheetParentData();
    }
  }

  @override
  void performLayout() {
    final header = firstChild!;
    final sheet = childAfter(header)!;
    final width = constraints.maxWidth;
    header.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final top = (header.size.height - _overlap).clamp(0.0, double.infinity);
    final finiteMin = _minHeight.isFinite ? _minHeight : 0.0;
    final sheetMin = (finiteMin - top).clamp(0.0, double.infinity);
    sheet.layout(
      BoxConstraints(minWidth: width, maxWidth: width, minHeight: sheetMin),
      parentUsesSize: true,
    );
    (header.parentData! as _HeaderSheetParentData).offset = Offset.zero;
    (sheet.parentData! as _HeaderSheetParentData).offset = Offset(0, top);
    size = constraints.constrain(Size(width, top + sheet.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
