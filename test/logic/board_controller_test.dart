import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:jam_sorting_game/data/level_parser.dart';
import 'package:jam_sorting_game/logic/board_controller.dart';
import 'package:jam_sorting_game/models/board_event.dart';
import 'package:jam_sorting_game/models/board_state.dart';
import 'package:jam_sorting_game/models/carriage.dart';
import 'package:jam_sorting_game/models/level_config.dart';
import 'package:jam_sorting_game/models/unit.dart';
import 'package:jam_sorting_game/models/unit_color.dart';

void main() {
  group('BoardController', () {
    test('plays Level 1 to victory and triggers tray auto-fill', () {
      const level1Json = '''
      {
        "levelNumber": 1,
        "title": "Potion Express",
        "trayCapacity": 5,
        "carriageCapacity": 3,
        "parMoves": 12,
        "carriages": ["crimson", "azure", "emerald", "amber"],
        "lanes": [
          ["crimson", "azure", "amber"],
          ["azure", "crimson", "emerald"],
          ["crimson", "emerald", "azure"],
          ["amber", "emerald", "amber"]
        ]
      }
      ''';

      final config = LevelParser.fromJsonString(level1Json);
      final controller = BoardController(config);

      expect(controller.state.status, GameStatus.playing);
      expect(controller.state.activeCarriage?.color, UnitColor.crimson);
      expect(controller.state.upcomingCarriages.length, 3);

      // Move 1 & 2: two direct crimson matches.
      expect(controller.tapLane(0).outcome, MoveOutcome.applied);
      expect(controller.tapLane(2).outcome, MoveOutcome.applied);
      expect(controller.state.activeCarriage?.loadedUnits.length, 2);

      // Move 3: azure goes into tray slot 0.
      final trayMove = controller.tapLane(1);
      expect(trayMove.events.single, isA<UnitBoardToTrayEvent>());
      expect(controller.state.traySlots[0]?.color, UnitColor.azure);

      // Move 4: final crimson fills carriage 0 -> azure carriage arrives
      // and automatically pulls azure from tray slot 0.
      final cascadeMove = controller.tapLane(1);
      expect(cascadeMove.events, hasLength(4));
      expect(cascadeMove.events[0], isA<UnitBoardToCarriageEvent>());
      expect(cascadeMove.events[1], isA<CarriageCompletedEvent>());
      expect(cascadeMove.events[2], isA<CarriageArrivedEvent>());
      expect(cascadeMove.events[3], isA<UnitTrayToCarriageEvent>());

      expect(controller.state.activeCarriage?.color, UnitColor.azure);
      expect(controller.state.activeCarriage?.loadedUnits.length, 1);
      expect(controller.state.traySlots[0], isNull);
      expect(controller.state.completedCarriages.length, 1);

      // Remaining moves to clear Level 1.
      controller.tapLane(0); // azure -> carriage (2/3)
      controller.tapLane(2); // emerald -> tray[0]
      controller.tapLane(2); // azure -> carriage (3/3), emerald arrives + pulls tray[0]
      controller.tapLane(1); // emerald -> carriage (2/3)
      controller.tapLane(3); // amber -> tray[0]
      controller.tapLane(3); // emerald -> carriage (3/3), amber arrives + pulls tray[0]
      controller.tapLane(0); // amber -> carriage (2/3)
      final winningMove = controller.tapLane(3); // amber -> carriage (3/3) -> win

      expect(winningMove.events.last, isA<GameWonEvent>());
      expect(controller.state.status, GameStatus.won);
      expect(controller.state.isBoardCleared, isTrue);
      expect(controller.state.isTrayEmpty, isTrue);
      expect(controller.state.activeCarriage, isNull);
      expect(controller.state.completedCarriages.length, 4);
      expect(controller.state.moveCount, 12);
    });

    test('places unmatched units into the first empty Waiting Tray slot', () {
      final config = LevelConfig(
        levelNumber: 2,
        title: 'Tray Slot Reuse',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.azure),
            const Unit(id: 'u1', color: UnitColor.emerald),
            const Unit(id: 'u2', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'u3', color: UnitColor.crimson),
            const Unit(id: 'u4', color: UnitColor.crimson),
            const Unit(id: 'u5', color: UnitColor.azure),
          ],
          [
            const Unit(id: 'u6', color: UnitColor.azure),
            const Unit(id: 'u7', color: UnitColor.emerald),
            const Unit(id: 'u8', color: UnitColor.emerald),
          ],
        ],
        carriages: [
          Carriage(id: 'c0', color: UnitColor.crimson),
          Carriage(id: 'c1', color: UnitColor.azure),
          Carriage(id: 'c2', color: UnitColor.emerald),
        ],
      );

      final controller = BoardController(config);

      controller.tapLane(0); // azure -> tray[0]
      controller.tapLane(0); // emerald -> tray[1]
      expect(controller.state.traySlots[0]?.id, 'u0');
      expect(controller.state.traySlots[1]?.id, 'u1');

      // Complete crimson carriage so azure carriage arrives and frees tray[0].
      controller.tapLane(0); // crimson -> c0 (1/3)
      controller.tapLane(1); // crimson -> c0 (2/3)
      controller.tapLane(1); // crimson -> c0 (3/3) -> c1 arrives & pulls tray[0]
      expect(controller.state.traySlots[0], isNull);
      expect(controller.state.traySlots[1]?.id, 'u1');

      // Next unmatched emerald from lane 2 (after azure u6 matches c1)
      // Wait: tap u6 (azure) -> c1 (2/3), then u7 (emerald) should go to tray[0]!
      controller.tapLane(2); // azure -> c1 (2/3)
      final move = controller.tapLane(2); // emerald -> should occupy tray[0]
      final trayEvent = move.events.single as UnitBoardToTrayEvent;
      expect(trayEvent.toTraySlotIndex, 0);
      expect(controller.state.traySlots[0]?.id, 'u7');
    });

    test('handles cascading carriage completions from Waiting Tray', () {
      final config = LevelConfig(
        levelNumber: 3,
        title: 'Cascade',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'a1', color: UnitColor.azure),
            const Unit(id: 'a2', color: UnitColor.azure),
            const Unit(id: 'a3', color: UnitColor.azure),
            const Unit(id: 'c1', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'c2', color: UnitColor.crimson),
            const Unit(id: 'c3', color: UnitColor.crimson),
          ],
        ],
        carriages: [
          Carriage(id: 'car_crimson', color: UnitColor.crimson),
          Carriage(id: 'car_azure', color: UnitColor.azure),
        ],
      );

      final controller = BoardController(config);

      // Put all 3 azure units into the Waiting Tray first.
      controller.tapLane(0);
      controller.tapLane(0);
      controller.tapLane(0);

      // Fill crimson carriage -> departs -> azure carriage arrives ->
      // immediately fills with 3 azure tray units -> departs -> win!
      controller.tapLane(0);
      controller.tapLane(1);
      final finalMove = controller.tapLane(1);

      expect(controller.state.status, GameStatus.won);
      expect(controller.state.completedCarriages.length, 2);
      expect(
        finalMove.events.whereType<UnitTrayToCarriageEvent>().length,
        3,
      );
      expect(
        finalMove.events.whereType<CarriageCompletedEvent>().length,
        2,
      );
      expect(finalMove.events.last, isA<GameWonEvent>());
    });

    test('stays playing when tray is full if a valid board match exists', () {
      final config = LevelConfig(
        levelNumber: 4,
        title: 'Full Tray With Match',
        trayCapacity: 2,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.azure),
            const Unit(id: 'u1', color: UnitColor.azure),
            const Unit(id: 'u2', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'u3', color: UnitColor.azure),
            const Unit(id: 'u4', color: UnitColor.crimson),
            const Unit(id: 'u5', color: UnitColor.crimson),
          ],
        ],
        carriages: [
          Carriage(id: 'c0', color: UnitColor.crimson),
          Carriage(id: 'c1', color: UnitColor.azure),
        ],
      );

      final controller = BoardController(config);
      controller.tapLane(0); // azure -> tray[0]
      final fullMove = controller.tapLane(0); // azure -> tray[1], lane 0 front is crimson

      expect(fullMove.state.isTrayFull, isTrue);
      expect(fullMove.state.status, GameStatus.playing);
      expect(controller.tapLane(1).outcome, MoveOutcome.rejectedTrayFull);
      expect(controller.tapLane(0).outcome, MoveOutcome.applied);
    });

    test('triggers loss when tray is full and no front unit matches', () {
      final config = LevelConfig(
        levelNumber: 5,
        title: 'Guaranteed Loss',
        trayCapacity: 2,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.azure),
            const Unit(id: 'u1', color: UnitColor.azure),
            const Unit(id: 'u2', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'u3', color: UnitColor.azure),
            const Unit(id: 'u4', color: UnitColor.emerald),
            const Unit(id: 'u5', color: UnitColor.crimson),
            const Unit(id: 'u6', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'u7', color: UnitColor.emerald),
            const Unit(id: 'u8', color: UnitColor.emerald),
          ],
        ],
        carriages: [
          Carriage(id: 'c0', color: UnitColor.crimson),
          Carriage(id: 'c1', color: UnitColor.azure),
          Carriage(id: 'c2', color: UnitColor.emerald),
        ],
      );

      final controller = BoardController(config);
      controller.tapLane(0); // azure -> tray[0]
      final end = controller.tapLane(1); // azure -> tray[1], fronts: azure, emerald, emerald

      expect(end.state.status, GameStatus.lost);
      expect(end.events.last, isA<GameLostEvent>());
      expect(controller.tapLane(2).outcome, MoveOutcome.rejectedGameOver);

      // Undo from lost state restores playable board.
      final undoResult = controller.undo();
      expect(undoResult.outcome, MoveOutcome.undone);
      expect(controller.state.status, GameStatus.playing);
      expect(controller.state.traySlots[1], isNull);
    });

    test('undo reverts carriage completion and tray auto-fill cleanly', () {
      final config = LevelConfig(
        levelNumber: 8,
        title: 'Undo Cascade',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'a1', color: UnitColor.azure),
            const Unit(id: 'c1', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'c2', color: UnitColor.crimson),
            const Unit(id: 'c3', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'a2', color: UnitColor.azure),
            const Unit(id: 'a3', color: UnitColor.azure),
          ],
        ],
        carriages: [
          Carriage(id: 'car_crimson', color: UnitColor.crimson),
          Carriage(id: 'car_azure', color: UnitColor.azure),
        ],
      );

      final controller = BoardController(config);
      controller.tapLane(0); // a1 -> tray[0]
      controller.tapLane(0); // c1 -> car_crimson (1/3)
      controller.tapLane(1); // c2 -> car_crimson (2/3)

      final preCascadeState = controller.state;
      controller.tapLane(1); // c3 -> completes car_crimson, arrives car_azure, pulls a1

      expect(controller.state.activeCarriage?.color, UnitColor.azure);
      expect(controller.state.traySlots[0], isNull);

      final undoResult = controller.undo();
      expect(undoResult.outcome, MoveOutcome.undone);
      expect(undoResult.events.single, isA<MoveUndoneEvent>());
      expect(controller.state, preCascadeState);
    });

    test('undo returns rejectedNothingToUndo when stack is empty', () {
      final config = LevelConfig(
        levelNumber: 9,
        title: 'Empty Undo',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.crimson),
            const Unit(id: 'u1', color: UnitColor.crimson),
            const Unit(id: 'u2', color: UnitColor.crimson),
          ],
        ],
        carriages: [Carriage(id: 'c0', color: UnitColor.crimson)],
      );

      final controller = BoardController(config);
      expect(controller.canUndo, isFalse);
      expect(controller.undo().outcome, MoveOutcome.rejectedNothingToUndo);

      // Complete level and verify undo is rejected after winning.
      controller.tapLane(0);
      controller.tapLane(0);
      controller.tapLane(0);
      expect(controller.state.status, GameStatus.won);
      expect(controller.canUndo, isFalse);
      expect(controller.undo().outcome, MoveOutcome.rejectedGameOver);
    });

    test('shuffleBoard preserves lane lengths, color counts, and undo', () {
      final config = LevelConfig(
        levelNumber: 10,
        title: 'Shuffle Test',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.crimson),
            const Unit(id: 'u1', color: UnitColor.azure),
          ],
          [
            const Unit(id: 'u2', color: UnitColor.crimson),
            const Unit(id: 'u3', color: UnitColor.azure),
          ],
          [
            const Unit(id: 'u4', color: UnitColor.crimson),
            const Unit(id: 'u5', color: UnitColor.azure),
          ],
        ],
        carriages: [
          Carriage(id: 'c0', color: UnitColor.crimson),
          Carriage(id: 'c1', color: UnitColor.azure),
        ],
      );

      final controller = BoardController(config);
      final before = controller.state;
      final result = controller.shuffleBoard(random: Random(42));

      expect(result.outcome, MoveOutcome.boosted);
      expect(result.events.single, isA<BoardShuffledEvent>());
      expect(result.state.lanes.map((l) => l.length), [2, 2, 2]);
      expect(result.state.moveCount, 0);

      final allIds = result.state.lanes.expand((l) => l.map((u) => u.id)).toSet();
      expect(allIds, {'u0', 'u1', 'u2', 'u3', 'u4', 'u5'});

      expect(controller.undo().outcome, MoveOutcome.undone);
      expect(controller.state, before);
    });

    test('addExtraTraySlot expands tray up to maxCapacity and revives loss', () {
      final config = LevelConfig(
        levelNumber: 11,
        title: 'Extra Slot',
        trayCapacity: 5,
        lanes: [
          [
            const Unit(id: 'u0', color: UnitColor.azure),
            const Unit(id: 'u1', color: UnitColor.azure),
            const Unit(id: 'u2', color: UnitColor.crimson),
          ],
          [
            const Unit(id: 'u3', color: UnitColor.azure),
            const Unit(id: 'u4', color: UnitColor.crimson),
            const Unit(id: 'u5', color: UnitColor.crimson),
          ],
        ],
        carriages: [
          Carriage(id: 'c0', color: UnitColor.crimson),
          Carriage(id: 'c1', color: UnitColor.azure),
        ],
      );

      final controller = BoardController(config);
      expect(controller.addExtraTraySlot().state.trayCapacity, 6);
      expect(controller.addExtraTraySlot().state.trayCapacity, 7);
      expect(
        controller.addExtraTraySlot().outcome,
        MoveOutcome.rejectedBoosterUnavailable,
      );
    });
  });
}
