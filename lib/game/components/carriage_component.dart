import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import '../../models/carriage.dart';
import '../unit_palette.dart';

/// Vector-styled carriage / magical bus showing its target color,
/// capacity sockets (`0/3`), arrival/departure slides, and particle bursts.
class CarriageComponent extends PositionComponent {
  CarriageComponent({
    required this.carriage,
    required Vector2 size,
    required this.isActive,
    super.position,
    super.priority = 5,
  }) : super(size: size, anchor: Anchor.center);

  Carriage carriage;
  bool isActive;
  int _visualFilledCount = 0;

  int get visualFilledCount => _visualFilledCount;

  void setActive(bool active) {
    isActive = active;
  }

  void setVisualFilledCount(int count) {
    _visualFilledCount = count.clamp(0, carriage.capacity);
  }

  /// World coordinates for seat socket [slotIndex] inside this carriage.
  Vector2 slotWorldPosition(int slotIndex) {
    final localOffset = slotLocalOffset(slotIndex);
    return position + localOffset;
  }

  /// Local offset relative to carriage center for seat socket [slotIndex].
  Vector2 slotLocalOffset(int slotIndex) {
    final count = math.max(1, carriage.capacity);
    final pitch = (size.x - 28) / count;
    final startX = -pitch * (count - 1) * 0.5;
    return Vector2(startX + slotIndex * pitch, size.y * 0.08);
  }

  double get slotRadius => math.min(size.y * 0.24, (size.x - 36) / (carriage.capacity * 2.4));

  void slideTo(
    Vector2 targetPosition, {
    Vector2? targetSize,
    double duration = 0.28,
    Curve curve = Curves.easeOutCubic,
    VoidCallback? onComplete,
  }) {
    children.whereType<MoveEffect>().toList().forEach((e) => e.removeFromParent());
    children.whereType<SizeEffect>().toList().forEach((e) => e.removeFromParent());

    add(
      MoveEffect.to(
        targetPosition,
        EffectController(duration: duration, curve: curve),
        onComplete: onComplete,
      ),
    );
    if (targetSize != null) {
      add(
        SizeEffect.to(
          targetSize,
          EffectController(duration: duration, curve: curve),
        ),
      );
    }
  }

  void departRight(
    Vector2 exitPosition, {
    double duration = 0.30,
    VoidCallback? onComplete,
  }) {
    children.whereType<MoveEffect>().toList().forEach((e) => e.removeFromParent());
    add(
      MoveEffect.to(
        exitPosition,
        EffectController(duration: duration, curve: Curves.easeInBack),
        onComplete: onComplete,
      ),
    );
  }

  /// Emits celebratory sparkles in the carriage's color + gold.
  ParticleSystemComponent createBurstParticles(math.Random rng) {
    final style = UnitPalette.styleOf(carriage.color);
    return ParticleSystemComponent(
      position: position.clone(),
      priority: 120,
      particle: Particle.generate(
        count: 24,
        lifespan: 0.6,
        generator: (i) {
          final angle = (i / 24) * math.pi * 2 + rng.nextDouble() * 0.3;
          final speed = 90 + rng.nextDouble() * 140;
          final color = i.isEven ? style.fill : const Color(0xFFFFE066);
          return AcceleratedParticle(
            acceleration: Vector2(0, 260),
            speed: Vector2(math.cos(angle) * speed, math.sin(angle) * speed - 60),
            child: CircleParticle(
              radius: 3.0 + rng.nextDouble() * 3.5,
              paint: Paint()..color = color,
            ),
          );
        },
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    final style = UnitPalette.styleOf(carriage.color);
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final radius = Radius.circular(size.y * 0.24);
    final rrect = RRect.fromRectAndRadius(rect, radius);

    // Ground shadow.
    canvas.drawRRect(
      rrect.shift(const Offset(0, 5)),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Active glow behind docked carriage.
    if (isActive) {
      canvas.drawRRect(
        rrect.inflate(3),
        Paint()..color = style.glow,
      );
    }

    // Main carriage body.
    final bodyColor = isActive
        ? const Color(0xFF332B5E)
        : const Color(0xFF28224B);
    canvas.drawRRect(rrect, Paint()..color = bodyColor);

    // Colored roof stripe / canopy.
    final canopyRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.x, size.y * 0.28),
      topLeft: radius,
      topRight: radius,
    );
    canvas.drawRRect(
      canopyRect,
      Paint()
        ..color = isActive ? style.fill : style.fill.withValues(alpha: 0.72),
    );

    // Crisp outer border.
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = isActive
            ? style.highlight
            : style.fill.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 2.4 : 1.5,
    );

    // Wheels / hover pods at bottom.
    final wheelY = size.y + 1;
    final wheelPaint = Paint()..color = const Color(0xFF141029);
    final hubPaint = Paint()..color = style.highlight.withValues(alpha: 0.8);
    for (final wx in [size.x * 0.22, size.x * 0.78]) {
      canvas.drawCircle(Offset(wx, wheelY), size.y * 0.09, wheelPaint);
      canvas.drawCircle(Offset(wx, wheelY), size.y * 0.04, hubPaint);
    }

    // Seat sockets inside the carriage.
    final center = Offset(size.x * 0.5, size.y * 0.5);
    final socketR = slotRadius;
    for (var i = 0; i < carriage.capacity; i++) {
      final offset = slotLocalOffset(i);
      final socketCenter = center + Offset(offset.x, offset.y);
      canvas.drawCircle(
        socketCenter,
        socketR,
        Paint()..color = const Color(0xFF16122E),
      );
      canvas.drawCircle(
        socketCenter,
        socketR,
        Paint()
          ..color = style.fill.withValues(alpha: isActive ? 0.65 : 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    // Active carriage "filled/capacity" counter pill on the canopy.
    if (isActive) {
      final tp = TextPainter(
        text: TextSpan(
          text: '$_visualFilledCount/${carriage.capacity}',
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset((size.x - tp.width) * 0.5, (size.y * 0.28 - tp.height) * 0.5),
      );
    }
  }
}
