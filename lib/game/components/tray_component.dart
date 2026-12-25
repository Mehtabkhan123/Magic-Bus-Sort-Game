import 'dart:ui';

import 'package:flame/components.dart';

import '../board_layout.dart';
import '../unit_palette.dart';

/// Middle Waiting Tray panel showing 5-7 recessed slots.
class TrayComponent extends PositionComponent {
  TrayComponent({
    required BoardLayout layout,
    super.priority = 2,
  })  : _layout = layout,
        super(
          position: layout.trayCenter,
          size: layout.traySize,
          anchor: Anchor.center,
        );

  BoardLayout _layout;

  void updateLayout(BoardLayout layout) {
    _layout = layout;
    position = layout.trayCenter;
    size = layout.traySize;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    // Tray shadow & backdrop.
    canvas.drawRRect(
      rrect.shift(const Offset(0, 4)),
      Paint()..color = const Color(0x4D000000),
    );
    canvas.drawRRect(rrect, Paint()..color = UnitPalette.trayPanelFill);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = UnitPalette.trayPanelBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Individual recessed slots.
    final slotR = _layout.traySlotRadius;
    final topLeftWorld = position - size * 0.5;
    for (var i = 0; i < _layout.trayCapacity; i++) {
      final slotCenter = _layout.traySlotPosition(i) - topLeftWorld;
      final center = Offset(slotCenter.x, slotCenter.y);
      canvas.drawCircle(
        center,
        slotR,
        Paint()..color = UnitPalette.traySlotFill,
      );
      canvas.drawCircle(
        center,
        slotR,
        Paint()
          ..color = UnitPalette.traySlotBorder
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }
}
