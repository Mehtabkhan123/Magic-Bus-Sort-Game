import 'unit_color.dart';

/// A single sortable unit (e.g., magical spirit or potion) on the board,
/// in the waiting tray, or loaded inside a carriage.
class Unit {
  const Unit({
    required this.id,
    required this.color,
  });

  /// Unique identifier within a level instance (used to track animations).
  final String id;

  /// Color used for matching against the active carriage.
  final UnitColor color;

  Unit copyWith({
    String? id,
    UnitColor? color,
  }) {
    return Unit(
      id: id ?? this.id,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Unit && other.id == id && other.color == color;
  }

  @override
  int get hashCode => Object.hash(id, color);

  @override
  String toString() => 'Unit(id: $id, color: ${color.name})';
}
