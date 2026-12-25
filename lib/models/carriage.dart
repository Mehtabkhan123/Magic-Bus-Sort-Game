import 'unit.dart';
import 'unit_color.dart';

/// A carriage (or bus) at the top dock that collects matching [Unit]s.
class Carriage {
  Carriage({
    required this.id,
    required this.color,
    this.capacity = defaultCapacity,
    List<Unit> loadedUnits = const [],
  })  : assert(capacity > 0, 'Carriage capacity must be positive.'),
        assert(
          loadedUnits.length <= capacity,
          'Loaded units cannot exceed carriage capacity.',
        ),
        loadedUnits = List<Unit>.unmodifiable(loadedUnits);

  static const int defaultCapacity = 3;

  /// Unique identifier for this carriage instance.
  final String id;

  /// Target color accepted by this carriage.
  final UnitColor color;

  /// Maximum number of matching units this carriage holds before departing.
  final int capacity;

  /// Units currently seated in this carriage, in arrival order.
  final List<Unit> loadedUnits;

  int get remainingSpace => capacity - loadedUnits.length;
  bool get isFull => loadedUnits.length >= capacity;
  bool get isEmpty => loadedUnits.isEmpty;

  /// Returns whether [unit] matches this carriage's color and fits inside.
  bool canAccept(Unit unit) => !isFull && unit.color == color;

  /// Returns a new [Carriage] with [unit] appended to [loadedUnits].
  Carriage withAddedUnit(Unit unit) {
    if (!canAccept(unit)) {
      throw StateError(
        'Cannot add ${unit.color.name} unit to ${color.name} carriage '
        '(${loadedUnits.length}/$capacity).',
      );
    }
    return Carriage(
      id: id,
      color: color,
      capacity: capacity,
      loadedUnits: [...loadedUnits, unit],
    );
  }

  Carriage copyWith({
    String? id,
    UnitColor? color,
    int? capacity,
    List<Unit>? loadedUnits,
  }) {
    return Carriage(
      id: id ?? this.id,
      color: color ?? this.color,
      capacity: capacity ?? this.capacity,
      loadedUnits: loadedUnits ?? this.loadedUnits,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Carriage) return false;
    if (other.id != id ||
        other.color != color ||
        other.capacity != capacity ||
        other.loadedUnits.length != loadedUnits.length) {
      return false;
    }
    for (var i = 0; i < loadedUnits.length; i++) {
      if (other.loadedUnits[i] != loadedUnits[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(id, color, capacity, Object.hashAll(loadedUnits));

  @override
  String toString() =>
      'Carriage(id: $id, color: ${color.name}, '
      'loaded: ${loadedUnits.length}/$capacity)';
}
