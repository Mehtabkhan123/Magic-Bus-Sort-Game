import 'carriage.dart';
import 'unit.dart';
import 'unit_color.dart';

/// Immutable configuration describing a single playable level.
class LevelConfig {
  LevelConfig({
    required this.levelNumber,
    required this.title,
    required this.trayCapacity,
    required List<List<Unit>> lanes,
    required List<Carriage> carriages,
    this.parMoves,
  })  : assert(levelNumber > 0, 'levelNumber must be positive.'),
        assert(trayCapacity > 0, 'trayCapacity must be positive.'),
        assert(lanes.isNotEmpty, 'Level must contain at least one lane.'),
        assert(carriages.isNotEmpty, 'Level must contain at least one carriage.'),
        lanes = List<List<Unit>>.unmodifiable(
          lanes.map((lane) => List<Unit>.unmodifiable(lane)),
        ),
        carriages = List<Carriage>.unmodifiable(carriages);

  /// 1-based level index.
  final int levelNumber;

  /// Human-readable level name shown in the HUD or level selector.
  final String title;

  /// Number of slots in the middle Waiting Tray (typically 5-7).
  final int trayCapacity;

  /// Initial queues of units. Index `0` in each lane is the front-most
  /// tappable unit; higher indices are queued behind it.
  final List<List<Unit>> lanes;

  /// Ordered sequence of carriages. Index `0` starts as the active carriage.
  final List<Carriage> carriages;

  /// Optional move target for star ratings / analytics.
  final int? parMoves;

  /// Total number of units across all lanes.
  int get totalUnits => lanes.fold(0, (sum, lane) => sum + lane.length);

  /// Validates that unit color counts match total carriage capacities per color.
  ///
  /// Throws a [FormatException] if the level cannot be completed due to
  /// mismatched unit and carriage totals.
  void validateIntegrity() {
    final unitCounts = <UnitColor, int>{};
    for (final lane in lanes) {
      for (final unit in lane) {
        unitCounts[unit.color] = (unitCounts[unit.color] ?? 0) + 1;
      }
    }

    final carriageSlots = <UnitColor, int>{};
    for (final carriage in carriages) {
      if (!carriage.isEmpty) {
        throw FormatException(
          'Level $levelNumber carriage ${carriage.id} must start empty.',
        );
      }
      carriageSlots[carriage.color] =
          (carriageSlots[carriage.color] ?? 0) + carriage.capacity;
    }

    for (final color in UnitColor.values) {
      final units = unitCounts[color] ?? 0;
      final slots = carriageSlots[color] ?? 0;
      if (units != slots) {
        throw FormatException(
          'Level $levelNumber color mismatch for ${color.name}: '
          '$units units vs $slots carriage slots.',
        );
      }
    }
  }
}
