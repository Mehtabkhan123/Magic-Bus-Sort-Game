import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/animation.dart';

import '../../models/unit.dart';
import '../unit_palette.dart';

/// Vector-styled sortable unit (magical potion orb / spirit) with
/// drop shadow, specular highlight, front-most tappable aura, and
/// squash-and-stretch animations.
class UnitComponent extends PositionComponent with TapCallbacks {
  UnitComponent({
    required this.unit,
    required double radius,
    required this.onTapUnit,
    this.isFrontTappable = false,
    super.position,
    super.priority = 10,
  })  : _radius = radius,
        super(
          size: Vector2.all(radius * 2),
          anchor: Anchor.center,
        );

  final Unit unit;
  void Function(UnitComponent component) onTapUnit;

  double _radius;
  bool isFrontTappable;
  double _pulseTime = 0;

  double get radius => _radius;

  void updateMetrics({
    required double radius,
    required bool isFrontTappable,
  }) {
    _radius = radius;
    size = Vector2.all(radius * 2);
    this.isFrontTappable = isFrontTappable;
  }

  void setFrontTappable(bool value) {
    isFrontTappable = value;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isFrontTappable) {
      _pulseTime += dt;
    } else {
      _pulseTime = 0;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isFrontTappable) {
      onTapUnit(this);
      event.handled = true;
    }
  }

  /// Smoothly flies to [target] and plays a squash-and-stretch bounce on landing.
  void flyTo(
    Vector2 target, {
    double duration = 0.22,
    Curve curve = Curves.easeOutCubic,
    VoidCallback? onLanded,
    bool squashOnLand = true,
  }) {
    _clearTransformEffects();
    add(
      MoveEffect.to(
        target,
        EffectController(duration: duration, curve: curve),
        onComplete: () {
          if (squashOnLand) {
            playLandingSquash();
          }
          onLanded?.call();
        },
      ),
    );
  }

  /// Slides cleanly within a queue or lane without heavy squash.
  void slideTo(
    Vector2 target, {
    double duration = 0.16,
    VoidCallback? onComplete,
  }) {
    _clearTransformEffects();
    add(
      MoveEffect.to(
        target,
        EffectController(duration: duration, curve: Curves.easeOutQuad),
        onComplete: onComplete,
      ),
    );
  }

  /// Quick tactile squash-and-stretch bounce.
  void playLandingSquash() {
    scale = Vector2.all(1.0);
    add(
      SequenceEffect([
        ScaleEffect.to(
          Vector2(1.24, 0.78),
          EffectController(duration: 0.065, curve: Curves.easeOut),
        ),
        ScaleEffect.to(
          Vector2(0.91, 1.12),
          EffectController(duration: 0.075, curve: Curves.easeInOut),
        ),
        ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.08, curve: Curves.easeOut),
        ),
      ]),
    );
  }

  void _clearTransformEffects() {
    children.whereType<MoveEffect>().toList().forEach((e) => e.removeFromParent());
    children.whereType<SequenceEffect>().toList().forEach((e) => e.removeFromParent());
    children.whereType<ScaleEffect>().toList().forEach((e) => e.removeFromParent());
    scale = Vector2.all(1.0);
  }

  @override
  void render(Canvas canvas) {
    final style = UnitPalette.styleOf(unit.color);
    final center = Offset(size.x * 0.5, size.y * 0.5);
    final r = isFrontTappable ? _radius * 0.96 : _radius * 0.84;

    // Front-most unit outer pulsing halo.
    if (isFrontTappable) {
      final pulse = 0.5 + 0.5 * math.sin(_pulseTime * 5.0);
      final ringPaint = Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.45 + 0.35 * pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6;
      canvas.drawCircle(center, r + 3.5 + pulse * 1.5, ringPaint);
    }

    // Subtle ground drop shadow.
    final shadowPaint = Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center.translate(0, 3.5), r * 0.95, shadowPaint);

    // Lower darker rim for 3D pill/potion depth.
    final baseShadowPaint = Paint()..color = style.shadow;
    canvas.drawCircle(center.translate(0, 2), r, baseShadowPaint);

    // Main vibrant body.
    final bodyPaint = Paint()
      ..color = isFrontTappable
          ? style.fill
          : style.fill.withValues(alpha: 0.86);
    canvas.drawCircle(center, r * 0.95, bodyPaint);

    // Potion cork / cap accent at top.
    final capWidth = r * 0.56;
    final capHeight = r * 0.24;
    final capRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center.translate(0, -r * 0.84),
        width: capWidth,
        height: capHeight,
      ),
      Radius.circular(capHeight * 0.4),
    );
    canvas.drawRRect(capRect, Paint()..color = style.highlight);

    // Glossy upper-left specular highlight.
    final specularPaint = Paint()
      ..color = style.highlight.withValues(alpha: 0.72);
    canvas.save();
    canvas.translate(center.dx - r * 0.32, center.dy - r * 0.32);
    canvas.rotate(-0.55);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: r * 0.52,
        height: r * 0.26,
      ),
      specularPaint,
    );
    canvas.restore();

    // Subtle inner emblem for colorblind readability.
    final innerDot = Paint()
      ..color = const Color(0x40FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, r * 0.46, innerDot);
  }
}
