import 'dart:math' as math;

import 'package:flame/components.dart';

/// Responsive portrait layout calculator dividing the screen into:
/// 1. Top Carriage Dock (active + upcoming carriage conveyor)
/// 2. Middle Waiting Tray (5-7 slots)
/// 3. Bottom Multi-Lane Queue Board
class BoardLayout {
  BoardLayout({
    required this.screenSize,
    required this.laneCount,
    required this.maxLaneDepth,
    required this.trayCapacity,
    required this.carriageCapacity,
  }) {
    _compute();
  }

  final Vector2 screenSize;
  final int laneCount;
  final int maxLaneDepth;
  final int trayCapacity;
  final int carriageCapacity;

  // Reserved vertical regions for Flutter HUD & Booster overlays.
  static const double topHudReserved = 96;
  static const double bottomBoosterReserved = 108;

  late final double safeTop;
  late final double safeBottom;
  late final double horizontalMargin;
  late final double usableWidth;

  // Top Carriage Dock metrics
  late final Vector2 activeCarriagePosition;
  late final Vector2 activeCarriageSize;
  late final Vector2 upcomingCarriageSize;
  late final double dockRailY;

  // Middle Waiting Tray metrics
  late final Vector2 trayCenter;
  late final Vector2 traySize;
  late final double traySlotRadius;

  // Bottom Lanes metrics
  late final double lanesTopY;
  late final double lanesBottomY;
  late final double laneWidth;
  late final double laneSpacing;
  late final double unitRadius;
  late final double laneStepY;

  void _compute() {
    final w = screenSize.x;
    final h = screenSize.y;

    horizontalMargin = math.max(16, w * 0.045);
    usableWidth = math.max(200, w - horizontalMargin * 2);

    safeTop = math.max(topHudReserved, h * 0.115);
    safeBottom = h - math.max(bottomBoosterReserved, h * 0.13);
    final playHeight = math.max(320.0, safeBottom - safeTop);

    // 1) Top Zone (~24% of play area)
    final dockHeight = playHeight * 0.23;
    final dockCenterY = safeTop + dockHeight * 0.52;
    final activeW = math.min(usableWidth * 0.48, 196.0);
    final activeH = math.min(dockHeight * 0.72, 92.0);
    activeCarriageSize = Vector2(activeW, activeH);
    activeCarriagePosition = Vector2(w * 0.62, dockCenterY);

    upcomingCarriageSize = Vector2(activeW * 0.62, activeH * 0.68);
    dockRailY = dockCenterY + activeH * 0.44;

    // 2) Middle Zone (~17% of play area)
    final trayZoneTop = safeTop + dockHeight + 6;
    final trayZoneHeight = playHeight * 0.16;
    trayCenter = Vector2(w * 0.5, trayZoneTop + trayZoneHeight * 0.5);

    final maxSlotDiameter = (usableWidth - 28) / math.max(trayCapacity, 5) - 8;
    final trayHeight = math.min(trayZoneHeight * 0.78, 72.0);
    traySlotRadius = math.min(maxSlotDiameter * 0.5, trayHeight * 0.36);
    final trayWidth = math.min(
      usableWidth,
      trayCapacity * (traySlotRadius * 2 + 10) + 22,
    );
    traySize = Vector2(trayWidth, trayHeight);

    // 3) Bottom Zone (remaining ~59% of play area)
    lanesTopY = trayZoneTop + trayZoneHeight + 14;
    lanesBottomY = safeBottom - 8;
    final lanesHeight = math.max(140.0, lanesBottomY - lanesTopY);

    final count = math.max(1, laneCount);
    laneSpacing = count <= 4 ? 14.0 : 10.0;
    laneWidth = math.min(
      84.0,
      (usableWidth - laneSpacing * (count - 1)) / count,
    );

    final depth = math.max(3, maxLaneDepth);
    final maxUnitByWidth = laneWidth * 0.38;
    final maxUnitByTray = traySlotRadius * 0.94;
    final maxUnitByHeight = (lanesHeight - 28) / (depth * 1.95 + 0.4);
    unitRadius = math.max(
      16.0,
      math.min(maxUnitByWidth, math.min(maxUnitByTray, maxUnitByHeight)),
    );

    final availableStep = (lanesHeight - unitRadius * 2 - 24) /
        math.max(1, depth - 1);
    laneStepY = math.min(unitRadius * 2.18, math.max(unitRadius * 1.45, availableStep));
  }

  /// Center position of an upcoming carriage at [queueIndex] (`0` is next up).
  Vector2 upcomingCarriagePosition(int queueIndex) {
    final gap = 14.0;
    final firstCenterX = activeCarriagePosition.x -
        activeCarriageSize.x * 0.5 -
        upcomingCarriageSize.x * 0.5 -
        20.0;
    final x = firstCenterX - queueIndex * (upcomingCarriageSize.x + gap);
    return Vector2(x, activeCarriagePosition.y + 4);
  }

  /// Offscreen origin for newly spawned upcoming carriages on the far left.
  Vector2 get leftSpawnPosition =>
      Vector2(-upcomingCarriageSize.x, activeCarriagePosition.y + 4);

  /// Offscreen exit target on the far right for completed carriages.
  Vector2 get rightExitPosition =>
      Vector2(screenSize.x + activeCarriageSize.x, activeCarriagePosition.y);

  /// Center position of Waiting Tray slot [slotIndex] in world coordinates.
  Vector2 traySlotPosition(int slotIndex) {
    final slotPitch = (traySize.x - 20) / math.max(1, trayCapacity);
    final startX = trayCenter.x - (slotPitch * (trayCapacity - 1)) * 0.5;
    return Vector2(startX + slotIndex * slotPitch, trayCenter.y);
  }

  /// Top-left origin and size of lane track [laneIndex].
  Vector2 laneTrackTopLeft(int laneIndex) {
    final totalWidth =
        laneCount * laneWidth + (laneCount - 1) * laneSpacing;
    final startX = (screenSize.x - totalWidth) * 0.5;
    return Vector2(
      startX + laneIndex * (laneWidth + laneSpacing),
      lanesTopY,
    );
  }

  double get laneTrackHeight => math.max(120.0, lanesBottomY - lanesTopY);

  /// World center of the unit at `[laneIndex][positionIndex]`.
  Vector2 laneUnitPosition(int laneIndex, int positionIndex) {
    final topLeft = laneTrackTopLeft(laneIndex);
    final centerX = topLeft.x + laneWidth * 0.5;
    final firstY = topLeft.y + unitRadius + 16;
    return Vector2(centerX, firstY + positionIndex * laneStepY);
  }
}
