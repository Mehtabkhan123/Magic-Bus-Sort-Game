import 'carriage.dart';
import 'unit.dart';

/// High-level lifecycle status of an active board session.
enum GameStatus {
  playing,
  won,
  lost,
}

/// Immutable snapshot of the entire puzzle board at a point in time.
class BoardState {
  BoardState({
    required this.levelNumber,
    required List<List<Unit>> lanes,
    required List<Unit?> traySlots,
    required this.activeCarriage,
    required List<Carriage> upcomingCarriages,
    required List<Carriage> completedCarriages,
    required this.status,
    required this.moveCount,
  })  : lanes = List<List<Unit>>.unmodifiable(
          lanes.map((lane) => List<Unit>.unmodifiable(lane)),
        ),
        traySlots = List<Unit?>.unmodifiable(traySlots),
        upcomingCarriages = List<Carriage>.unmodifiable(upcomingCarriages),
        completedCarriages = List<Carriage>.unmodifiable(completedCarriages);

  final int levelNumber;

  /// Bottom board queues. `lanes[i].first` is the front-most tappable unit.
  final List<List<Unit>> lanes;

  /// Fixed-size Waiting Tray slots (`null` represents an empty slot).
  final List<Unit?> traySlots;

  /// Currently docked carriage accepting matching units (`null` once all finish).
  final Carriage? activeCarriage;

  /// Queue of carriages waiting behind [activeCarriage].
  final List<Carriage> upcomingCarriages;

  /// Carriages that have been filled and departed.
  final List<Carriage> completedCarriages;

  final GameStatus status;
  final int moveCount;

  int get trayCapacity => traySlots.length;

  int get emptyTraySlotCount =>
      traySlots.where((slot) => slot == null).length;

  bool get isTrayFull => !traySlots.contains(null);

  bool get isBoardCleared => lanes.every((lane) => lane.isEmpty);

  bool get isTrayEmpty => traySlots.every((slot) => slot == null);

  /// Returns the front-most unit in [laneIndex], or `null` if the lane is empty.
  Unit? frontUnitAt(int laneIndex) {
    if (laneIndex < 0 || laneIndex >= lanes.length) return null;
    final lane = lanes[laneIndex];
    return lane.isEmpty ? null : lane.first;
  }

  /// Returns `true` if tapping [laneIndex] can currently move a unit.
  bool canTapLane(int laneIndex) {
    if (status != GameStatus.playing) return false;
    final front = frontUnitAt(laneIndex);
    if (front == null) return false;
    if (activeCarriage != null && activeCarriage!.canAccept(front)) {
      return true;
    }
    return !isTrayFull;
  }

  /// Returns `true` if at least one lane's front-most unit matches
  /// [activeCarriage].
  bool get hasDirectBoardMatch {
    final carriage = activeCarriage;
    if (carriage == null || carriage.isFull) return false;
    for (final lane in lanes) {
      if (lane.isNotEmpty && carriage.canAccept(lane.first)) {
        return true;
      }
    }
    return false;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! BoardState) return false;
    if (other.levelNumber != levelNumber ||
        other.activeCarriage != activeCarriage ||
        other.status != status ||
        other.moveCount != moveCount ||
        other.lanes.length != lanes.length ||
        other.traySlots.length != traySlots.length ||
        other.upcomingCarriages.length != upcomingCarriages.length ||
        other.completedCarriages.length != completedCarriages.length) {
      return false;
    }
    for (var i = 0; i < lanes.length; i++) {
      if (other.lanes[i].length != lanes[i].length) return false;
      for (var j = 0; j < lanes[i].length; j++) {
        if (other.lanes[i][j] != lanes[i][j]) return false;
      }
    }
    for (var i = 0; i < traySlots.length; i++) {
      if (other.traySlots[i] != traySlots[i]) return false;
    }
    for (var i = 0; i < upcomingCarriages.length; i++) {
      if (other.upcomingCarriages[i] != upcomingCarriages[i]) return false;
    }
    for (var i = 0; i < completedCarriages.length; i++) {
      if (other.completedCarriages[i] != completedCarriages[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        levelNumber,
        activeCarriage,
        status,
        moveCount,
        Object.hashAll(lanes.map(Object.hashAll)),
        Object.hashAll(traySlots),
        Object.hashAll(upcomingCarriages),
        Object.hashAll(completedCarriages),
      );
}
