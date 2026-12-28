/// Tiles beside each other that look like one set, whatever is on them.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Its children beside each other over the whole width, all as wide as
/// each other and as tall as the tallest: in one language a word is on two
/// lines where its neighbours are on one.
///
/// (`IntrinsicHeight` would do the same for children that can say how tall
/// they would be. Words that find their own size, like `TightLabel`,
/// cannot.)
class EvenRow extends MultiChildRenderObjectWidget {
  const EvenRow({required this.spacing, required super.children, super.key});

  final double spacing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenRow(spacing);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEvenRow).spacing = spacing;
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  _RenderEvenRow(this._spacing);

  double _spacing;
  set spacing(double value) {
    if (value != _spacing) {
      _spacing = value;
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) {
      child.parentData = _Place();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final each = math.max<double>(
      0,
      (width - _spacing * (childCount - 1)) / math.max(1, childCount),
    );
    var tallest = 0.0;
    var left = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(BoxConstraints.tightFor(width: each), parentUsesSize: true);
      tallest = math.max(tallest, child.size.height);
      (child.parentData! as _Place).offset = Offset(left, 0);
      left += each + _spacing;
    }
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child.size.height < tallest) {
        child.layout(
          BoxConstraints.tight(Size(each, tallest)),
          parentUsesSize: true,
        );
      }
    }
    size = constraints.constrain(Size(width, tallest));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
