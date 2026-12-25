import 'board_state.dart';
import 'carriage.dart';
import 'unit.dart';

/// Ordered domain events emitted by [BoardController] for Flame animations,
/// sound triggers, and particle bursts.
sealed class BoardEvent {
  const BoardEvent();
}

/// Front-most unit moved directly from a board lane into the active carriage.
class UnitBoardToCarriageEvent extends BoardEvent {
  const UnitBoardToCarriageEvent({
    required this.unit,
    required this.fromLaneIndex,
    required this.toCarriageId,
    required this.toSlotIndex,
  });

  final Unit unit;
  final int fromLaneIndex;
  final String toCarriageId;
  final int toSlotIndex;
}

/// Front-most unit moved from a board lane into an empty Waiting Tray slot.
class UnitBoardToTrayEvent extends BoardEvent {
  const UnitBoardToTrayEvent({
    required this.unit,
    required this.fromLaneIndex,
    required this.toTraySlotIndex,
  });

  final Unit unit;
  final int fromLaneIndex;
  final int toTraySlotIndex;
}

/// Waiting Tray unit automatically flew into a newly arrived active carriage.
class UnitTrayToCarriageEvent extends BoardEvent {
  const UnitTrayToCarriageEvent({
    required this.unit,
    required this.fromTraySlotIndex,
    required this.toCarriageId,
    required this.toCarriageSlotIndex,
  });

  final Unit unit;
  final int fromTraySlotIndex;
  final String toCarriageId;
  final int toCarriageSlotIndex;
}

/// Active carriage reached capacity and slides out with a particle burst.
class CarriageCompletedEvent extends BoardEvent {
  const CarriageCompletedEvent({required this.carriage});

  final Carriage carriage;
}

/// Next carriage from the queue slid into the active dock slot.
class CarriageArrivedEvent extends BoardEvent {
  const CarriageArrivedEvent({required this.carriage});

  final Carriage carriage;
}

/// Level completed: all units cleared and all carriages filled.
class GameWonEvent extends BoardEvent {
  const GameWonEvent();
}

/// Level failed: Waiting Tray is full with no valid matches remaining.
class GameLostEvent extends BoardEvent {
  const GameLostEvent();
}

/// Previous move was reverted via the undo stack.
class MoveUndoneEvent extends BoardEvent {
  const MoveUndoneEvent();
}

/// Remaining units in board lanes were shuffled in place.
class BoardShuffledEvent extends BoardEvent {
  const BoardShuffledEvent();
}

/// A temporary extra slot was appended to the Waiting Tray.
class TraySlotAddedEvent extends BoardEvent {
  const TraySlotAddedEvent({required this.newCapacity});

  final int newCapacity;
}

/// Outcome of attempting a player action on [BoardController].
enum MoveOutcome {
  applied,
  undone,
  boosted,
  rejectedGameOver,
  rejectedInvalidLane,
  rejectedEmptyLane,
  rejectedTrayFull,
  rejectedNothingToUndo,
  rejectedBoosterUnavailable,
}

/// Result returned by [BoardController] methods containing the new [state]
/// and any [events] produced for visual/audio playback.
class MoveResult {
  MoveResult({
    required this.outcome,
    required this.state,
    List<BoardEvent> events = const [],
  }) : events = List<BoardEvent>.unmodifiable(events);

  final MoveOutcome outcome;
  final BoardState state;
  final List<BoardEvent> events;

  bool get accepted =>
      outcome == MoveOutcome.applied ||
      outcome == MoveOutcome.undone ||
      outcome == MoveOutcome.boosted;
}
