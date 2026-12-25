import 'dart:ui';

import '../models/unit_color.dart';

/// Visual styling tokens for a [UnitColor].
///
/// Centralized here so placeholder vector components can later be swapped
/// for sprite sheets without touching layout or game logic.
class UnitVisualStyle {
  const UnitVisualStyle({
    required this.fill,
    required this.highlight,
    required this.shadow,
    required this.glow,
    required this.glyph,
  });

  final Color fill;
  final Color highlight;
  final Color shadow;
  final Color glow;
  final String glyph;
}

/// High-contrast hybrid-casual color palette and board theme tokens.
class UnitPalette {
  const UnitPalette._();

  // Deep twilight workshop backdrop for strong foreground contrast.
  static const Color boardBackgroundTop = Color(0xFF1A1730);
  static const Color boardBackgroundBottom = Color(0xFF28224A);
  static const Color trackRailColor = Color(0xFF393263);
  static const Color trayPanelFill = Color(0xFF231E42);
  static const Color trayPanelBorder = Color(0xFF534A8A);
  static const Color traySlotFill = Color(0xFF17132E);
  static const Color traySlotBorder = Color(0xFF6B60AD);
  static const Color laneTrackFill = Color(0xFF211C3E);
  static const Color laneTrackBorder = Color(0xFF3E366D);

  static UnitVisualStyle styleOf(UnitColor color) {
    switch (color) {
      case UnitColor.crimson:
        return const UnitVisualStyle(
          fill: Color(0xFFFF4D6D),
          highlight: Color(0xFFFF9EB0),
          shadow: Color(0xFFB01E3A),
          glow: Color(0x66FF4D6D),
          glyph: '♥',
        );
      case UnitColor.azure:
        return const UnitVisualStyle(
          fill: Color(0xFF38B6FF),
          highlight: Color(0xFFA6E1FF),
          shadow: Color(0xFF136CA8),
          glow: Color(0x6638B6FF),
          glyph: '◆',
        );
      case UnitColor.emerald:
        return const UnitVisualStyle(
          fill: Color(0xFF2EE59D),
          highlight: Color(0xFFA5F7D5),
          shadow: Color(0xFF10915E),
          glow: Color(0x662EE59D),
          glyph: '♣',
        );
      case UnitColor.amber:
        return const UnitVisualStyle(
          fill: Color(0xFFFFBE2E),
          highlight: Color(0xFFFFE599),
          shadow: Color(0xFFB87900),
          glow: Color(0x66FFBE2E),
          glyph: '★',
        );
      case UnitColor.violet:
        return const UnitVisualStyle(
          fill: Color(0xFFB36BFF),
          highlight: Color(0xFFE0BFFF),
          shadow: Color(0xFF6F29BA),
          glow: Color(0x66B36BFF),
          glyph: '✦',
        );
      case UnitColor.teal:
        return const UnitVisualStyle(
          fill: Color(0xFF20E3E3),
          highlight: Color(0xFFA8FAFA),
          shadow: Color(0xFF0B8A8A),
          glow: Color(0x6620E3E3),
          glyph: '●',
        );
    }
  }
}
