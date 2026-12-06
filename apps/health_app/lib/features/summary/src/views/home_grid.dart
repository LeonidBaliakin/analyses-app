import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Packs each tile into the first available position across its columns.
class HomeGrid extends MultiChildRenderObjectWidget {
  const HomeGrid({
    required this.columns,
    required this.spacing,
    required super.children,
    super.key,
  });

  final int columns;
  final double spacing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderHomeGrid(columns, spacing);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final grid = renderObject as _RenderHomeGrid;
    if (grid.columns == columns && grid.spacing == spacing) {
      return;
    }
    grid
      ..columns = columns
      ..spacing = spacing
      ..markNeedsLayout();
  }
}

class HomeGridTile extends ParentDataWidget<_HomeGridData> {
  const HomeGridTile({required this.columns, required super.child, super.key});

  final int columns;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _HomeGridData;
    if (data.columns == columns) return;
    data.columns = columns;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => HomeGrid;
}

class _HomeGridData extends ContainerBoxParentData<RenderBox> {
  int columns = 1;
}

class _RenderHomeGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _HomeGridData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _HomeGridData> {
  _RenderHomeGrid(this.columns, this.spacing);
  int columns;
  double spacing;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _HomeGridData) child.parentData = _HomeGridData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final gap = math.min(spacing, width / columns);
    final columnWidth = (width - (columns - 1) * gap) / columns;
    final occupied = List.generate(
      columns,
      (_) => <({double top, double bottom})>[],
    );
    var height = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      final data = child.parentData! as _HomeGridData;
      final span = math.min(data.columns, columns);
      child.layout(
        BoxConstraints.tightFor(width: span * columnWidth + (span - 1) * gap),
        parentUsesSize: true,
      );
      final tileHeight = child.size.height;
      var top = double.infinity;
      var left = 0;
      for (var column = 0; column + span <= columns; column++) {
        final slots =
            occupied.skip(column).take(span).expand((slots) => slots).toList()
              ..sort((a, b) => a.top.compareTo(b.top));
        var candidate = 0.0;
        for (final slot in slots) {
          if (candidate + tileHeight + gap <= slot.top) break;
          candidate = math.max(candidate, slot.bottom);
        }
        if (candidate < top) {
          top = candidate;
          left = column;
        }
      }
      final bottom = top + tileHeight;
      for (var column = left; column < left + span; column++) {
        occupied[column].add((top: top, bottom: bottom + gap));
      }
      data.offset = Offset(left * (columnWidth + gap), top);
      height = math.max(height, bottom);
      child = data.nextSibling;
    }
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
