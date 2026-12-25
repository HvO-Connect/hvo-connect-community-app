import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Header row of a field card with actions on the left and right.
// If both do not fit in one line, the left one moves below.
class FieldHeaderRow extends MultiChildRenderObjectWidget {
  FieldHeaderRow({super.key, Widget? leading, Widget? trailing, this.gap = 8})
      : _hasLeading = leading != null,
        super(children: [?leading, ?trailing]);

  final bool _hasLeading;

  // Minimum horizontal space between both, and vertical space when stacked.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFieldHeaderRow(hasLeading: _hasLeading, gap: gap);

  @override
  void updateRenderObject(BuildContext context, RenderFieldHeaderRow renderObject) {
    renderObject
      ..hasLeading = _hasLeading
      ..gap = gap;
  }
}

class _HeaderRowParentData extends ContainerBoxParentData<RenderBox> {}

class RenderFieldHeaderRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HeaderRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HeaderRowParentData> {
  RenderFieldHeaderRow({required bool hasLeading, required double gap})
      : _hasLeading = hasLeading,
        _gap = gap;

  bool _hasLeading;
  set hasLeading(bool value) {
    if (value == _hasLeading) return;
    _hasLeading = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => _hasLeading ? firstChild : null;
  RenderBox? get _trailing => _hasLeading ? (firstChild == null ? null : childAfter(firstChild!)) : firstChild;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HeaderRowParentData) child.parentData = _HeaderRowParentData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final childConstraints = BoxConstraints(maxWidth: width);
    final leading = _leading;
    final trailing = _trailing;
    leading?.layout(childConstraints, parentUsesSize: true);
    trailing?.layout(childConstraints, parentUsesSize: true);

    final leadingSize = leading?.size ?? Size.zero;
    final trailingSize = trailing?.size ?? Size.zero;
    final fits = leading == null || trailing == null || leadingSize.width + _gap + trailingSize.width <= width;

    if (fits) {
      final height = math.max(leadingSize.height, trailingSize.height);
      if (leading != null) _offset(leading, Offset(0, (height - leadingSize.height) / 2));
      if (trailing != null) _offset(trailing, Offset(width - trailingSize.width, (height - trailingSize.height) / 2));
      size = constraints.constrain(Size(width, height));
    } else {
      _offset(trailing, Offset(width - trailingSize.width, 0));
      _offset(leading, Offset(0, trailingSize.height + _gap));
      size = constraints.constrain(Size(width, trailingSize.height + _gap + leadingSize.height));
    }
  }

  void _offset(RenderBox child, Offset offset) => (child.parentData! as _HeaderRowParentData).offset = offset;

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
