import 'dart:collection';
import 'dart:math';

import '../models/board_event.dart';
import '../models/board_state.dart';
import '../models/carriage.dart';
import '../models/level_config.dart';
import '../models/unit.dart';

/// Pure Dart state controller for the sorting board, carriage dock,
/// waiting tray, win/loss evaluation, and undo stack.
///
/// Decoupled from Flutter and Flame so all core gameplay rules can be
/// unit-tested deterministically.
class BoardController {
  BoardController(
    this.config, {
    bool validateLevel = true,
  }) {
    if (validateLevel) {
      config.validateIntegrity();
    }
    _state = _buildInitialState(config);
  }

  final LevelConfig config;
  final List<BoardState> _undoStack = [];
  late BoardState _state;

  /// Current immutable snapshot of the board.
  BoardState get state => _state;

  /// Number of moves available to undo.
  int get undoCount => _undoStack.length;

  /// Whether an undo action can currently be performed.
  bool get canUndo =>
      _undoStack.isNotEmpty && _state.status != GameStatus.won;

  UnmodifiableListView<BoardState> get undoHistory =>
      UnmodifiableListView(_undoStack);

  /// Resets the board back to the initial configuration and clears undo history.
  void reset() {
    _undoStack.clear();
    _state = _buildInitialState(config);
  }

  /// Attempts to move the front-most unit from [laneIndex].
  ///
  /// Returns a [MoveResult] containing the updated [BoardState] and ordered
  /// [BoardEvent]s for Flame animations and effects.
  MoveResult tapLane(int laneIndex) {
    if (_state.status != GameStatus.playing) {
      return MoveResult(
        outcome: MoveOutcome.rejectedGameOver,
        state: _state,
      );
    }

    if (laneIndex < 0 || laneIndex >= _state.lanes.length) {
      return MoveResult(
        outcome: MoveOutcome.rejectedInvalidLane,
        state: _state,
      );
    }

    if (_state.lanes[laneIndex].isEmpty) {
      return MoveResult(
        outcome: MoveOutcome.rejectedEmptyLane,
        state: _state,
      );
    }

    final frontUnit = _state.lanes[laneIndex].first;
    final active = _state.activeCarriage;
    final canLoadDirectly = active != null && active.canAccept(frontUnit);

    if (!canLoadDirectly && _state.isTrayFull) {
      return MoveResult(
        outcome: MoveOutcome.rejectedTrayFull,
        state: _state,
      );
    }

    // Snapshot before mutating so undo restores the exact pre-move state
    // (including before any cascading carriage departures).
    _undoStack.add(_state);

    final lanes = _state.lanes.map((lane) => List<Unit>.from(lane)).toList();
    lanes[laneIndex].removeAt(0);

    final traySlots = List<Unit?>.from(_state.traySlots);
    var activeCarriage = _state.activeCarriage;
    final upcoming = List<Carriage>.from(_state.upcomingCarriages);
    final completed = List<Carriage>.from(_state.completedCarriages);
    final events = <BoardEvent>[];

    if (canLoadDirectly) {
      final slotIndex = activeCarriage!.loadedUnits.length;
      activeCarriage = activeCarriage.withAddedUnit(frontUnit);
      events.add(
        UnitBoardToCarriageEvent(
          unit: frontUnit,
          fromLaneIndex: laneIndex,
          toCarriageId: activeCarriage.id,
          toSlotIndex: slotIndex,
        ),
      );
    } else {
      final emptyTrayIndex = traySlots.indexOf(null);
      traySlots[emptyTrayIndex] = frontUnit;
      events.add(
        UnitBoardToTrayEvent(
          unit: frontUnit,
          fromLaneIndex: laneIndex,
          toTraySlotIndex: emptyTrayIndex,
        ),
      );
    }

    // Handle active carriage completion, next carriage arrival, and automatic
    // transfer of matching Waiting Tray units (including chain completions).
    while (activeCarriage != null && activeCarriage.isFull) {
      completed.add(activeCarriage);
      events.add(CarriageCompletedEvent(carriage: activeCarriage));

      if (upcoming.isEmpty) {
        activeCarriage = null;
        break;
      }

      activeCarriage = upcoming.removeAt(0);
      events.add(CarriageArrivedEvent(carriage: activeCarriage));

      for (var slotIndex = 0; slotIndex < traySlots.length; slotIndex++) {
        final trayUnit = traySlots[slotIndex];
        if (trayUnit != null && activeCarriage!.canAccept(trayUnit)) {
          final carriageSlotIndex = activeCarriage.loadedUnits.length;
          activeCarriage = activeCarriage.withAddedUnit(trayUnit);
          traySlots[slotIndex] = null;
          events.add(
            UnitTrayToCarriageEvent(
              unit: trayUnit,
              fromTraySlotIndex: slotIndex,
              toCarriageId: activeCarriage.id,
              toCarriageSlotIndex: carriageSlotIndex,
            ),
          );
          if (activeCarriage.isFull) {
            break;
          }
        }
      }
    }

    var nextState = BoardState(
      levelNumber: _state.levelNumber,
      lanes: lanes,
      traySlots: traySlots,
      activeCarriage: activeCarriage,
      upcomingCarriages: upcoming,
      completedCarriages: completed,
      status: GameStatus.playing,
      moveCount: _state.moveCount + 1,
    );

    final nextStatus = _evaluateStatus(nextState);
    if (nextStatus != GameStatus.playing) {
      nextState = BoardState(
        levelNumber: nextState.levelNumber,
        lanes: nextState.lanes,
        traySlots: nextState.traySlots,
        activeCarriage: nextState.activeCarriage,
        upcomingCarriages: nextState.upcomingCarriages,
        completedCarriages: nextState.completedCarriages,
        status: nextStatus,
        moveCount: nextState.moveCount,
      );
      events.add(
        nextStatus == GameStatus.won
            ? const GameWonEvent()
            : const GameLostEvent(),
      );
    }

    _state = nextState;
    return MoveResult(
      outcome: MoveOutcome.applied,
      state: _state,
      events: events,
    );
  }

  /// Reverts the most recent accepted move, restoring lanes, tray slots,
  /// carriages, move count, and game status (unless the level is already won).
  MoveResult undo() {
    if (_state.status == GameStatus.won) {
      return MoveResult(
        outcome: MoveOutcome.rejectedGameOver,
        state: _state,
      );
    }
    if (_undoStack.isEmpty) {
      return MoveResult(
        outcome: MoveOutcome.rejectedNothingToUndo,
        state: _state,
      );
    }

    _state = _undoStack.removeLast();
    return MoveResult(
      outcome: MoveOutcome.undone,
      state: _state,
      events: const [MoveUndoneEvent()],
    );
  }

  /// Shuffles all remaining units on the board while preserving lane lengths.
  MoveResult shuffleBoard({Random? random}) {
    if (_state.status != GameStatus.playing) {
      return MoveResult(
        outcome: MoveOutcome.rejectedGameOver,
        state: _state,
      );
    }

    final pooled = <Unit>[
      for (final lane in _state.lanes) ...lane,
    ];
    if (pooled.length < 2) {
      return MoveResult(
        outcome: MoveOutcome.rejectedBoosterUnavailable,
        state: _state,
      );
    }

    _undoStack.add(_state);
    pooled.shuffle(random ?? Random());

    var offset = 0;
    final shuffledLanes = <List<Unit>>[];
    for (final lane in _state.lanes) {
      shuffledLanes.add(pooled.sublist(offset, offset + lane.length));
      offset += lane.length;
    }

    _state = BoardState(
      levelNumber: _state.levelNumber,
      lanes: shuffledLanes,
      traySlots: _state.traySlots,
      activeCarriage: _state.activeCarriage,
      upcomingCarriages: _state.upcomingCarriages,
      completedCarriages: _state.completedCarriages,
      status: _state.status,
      moveCount: _state.moveCount,
    );

    return MoveResult(
      outcome: MoveOutcome.boosted,
      state: _state,
      events: const [BoardShuffledEvent()],
    );
  }

  /// Appends one temporary empty slot to the Waiting Tray up to [maxCapacity].
  ///
  /// Can also revive from [GameStatus.lost] if the tray was previously full.
  MoveResult addExtraTraySlot({int maxCapacity = 7}) {
    if (_state.status == GameStatus.won) {
      return MoveResult(
        outcome: MoveOutcome.rejectedGameOver,
        state: _state,
      );
    }
    if (_state.trayCapacity >= maxCapacity) {
      return MoveResult(
        outcome: MoveOutcome.rejectedBoosterUnavailable,
        state: _state,
      );
    }

    _undoStack.add(_state);
    final expandedTray = [..._state.traySlots, null];
    _state = BoardState(
      levelNumber: _state.levelNumber,
      lanes: _state.lanes,
      traySlots: expandedTray,
      activeCarriage: _state.activeCarriage,
      upcomingCarriages: _state.upcomingCarriages,
      completedCarriages: _state.completedCarriages,
      status: GameStatus.playing,
      moveCount: _state.moveCount,
    );

    return MoveResult(
      outcome: MoveOutcome.boosted,
      state: _state,
      events: [TraySlotAddedEvent(newCapacity: expandedTray.length)],
    );
  }

  static BoardState _buildInitialState(LevelConfig config) {
    final activeCarriage = config.carriages.first;
    final upcomingCarriages = config.carriages.skip(1).toList();

    return BoardState(
      levelNumber: config.levelNumber,
      lanes: config.lanes,
      traySlots: List<Unit?>.filled(config.trayCapacity, null),
      activeCarriage: activeCarriage,
      upcomingCarriages: upcomingCarriages,
      completedCarriages: const [],
      status: GameStatus.playing,
      moveCount: 0,
    );
  }

  static GameStatus _evaluateStatus(BoardState state) {
    final isWon = state.isBoardCleared &&
        state.isTrayEmpty &&
        state.activeCarriage == null &&
        state.upcomingCarriages.isEmpty;
    if (isWon) {
      return GameStatus.won;
    }

    final isLost = state.isTrayFull && !state.hasDirectBoardMatch;
    if (isLost) {
      return GameStatus.lost;
    }

    return GameStatus.playing;
  }
}
