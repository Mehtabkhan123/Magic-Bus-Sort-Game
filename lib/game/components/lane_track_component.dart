import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../board_layout.dart';
import '../unit_palette.dart';

/// Visual lane column that also acts as a generous tap target for
/// selecting the front-most unit in [laneIndex].
class LaneTrackComponent extends PositionComponent with TapCallbacks {
  LaneTrackComponent({
    required this.laneIndex,
    required BoardLayout layout,
    required this.onLaneTapped,
    super.priority = 1,
  })  : _layout = layout,
        super(
          position: layout.laneTrackTopLeft(laneIndex),
          size: Vector2(layout.laneWidth, layout.laneTrackHeight),
          anchor: Anchor.topLeft,
        );

  final int laneIndex;
  final void Function(int laneIndex) onLaneTapped;
  BoardLayout _layout;
  bool _hasUnits = true;

  void updateLayout(BoardLayout layout, {required bool hasUnits}) {
    _layout = layout;
    _hasUnits = hasUnits;
    position = layout.laneTrackTopLeft(laneIndex);
    size = Vector2(layout.laneWidth, layout.laneTrackHeight);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_hasUnits) {
      onLaneTapped(laneIndex);
      event.handled = true;
    }
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    canvas.drawRRect(rrect, Paint()..color = UnitPalette.laneTrackFill);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = UnitPalette.laneTrackBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Subtle front pedestal highlight where the tappable unit sits.
    if (_hasUnits) {
      final pedestalCenter = Offset(size.x * 0.5, _layout.unitRadius + 16);
      canvas.drawCircle(
        pedestalCenter,
        _layout.unitRadius + 4,
        Paint()..color = const Color(0x18FFFFFF),
      );
    }
  }
}
