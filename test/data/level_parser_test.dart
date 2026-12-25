import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jam_sorting_game/data/level_parser.dart';
import 'package:jam_sorting_game/models/unit_color.dart';

void main() {
  group('LevelParser', () {
    test('parses bundled level_1.json with valid integrity', () {
      final jsonSource = File('assets/levels/level_1.json').readAsStringSync();
      final config = LevelParser.fromJsonString(jsonSource);

      expect(config.levelNumber, 1);
      expect(config.title, 'Potion Express');
      expect(config.trayCapacity, 5);
      expect(config.parMoves, 12);
      expect(config.lanes.length, 4);
      expect(config.carriages.length, 4);
      expect(config.totalUnits, 12);
      expect(config.carriages.first.color, UnitColor.crimson);
    });

    test('supports object syntax for carriages and units', () {
      const jsonSource = '''
      {
        "levelNumber": 2,
        "trayCapacity": 6,
        "carriages": [
          { "id": "boss_bus", "color": "violet", "capacity": 2 }
        ],
        "lanes": [
          [
            { "id": "spirit_a", "color": "violet" },
            { "id": "spirit_b", "color": "violet" }
          ]
        ]
      }
      ''';

      final config = LevelParser.fromJsonString(jsonSource);
      expect(config.carriages.single.id, 'boss_bus');
      expect(config.carriages.single.capacity, 2);
      expect(config.lanes.single[0].id, 'spirit_a');
      expect(config.lanes.single[1].id, 'spirit_b');
    });

    test('throws FormatException when unit counts do not match carriage slots', () {
      const brokenJson = '''
      {
        "levelNumber": 99,
        "trayCapacity": 5,
        "carriages": ["crimson"],
        "lanes": [
          ["crimson", "crimson", "azure"]
        ]
      }
      ''';

      expect(
        () => LevelParser.fromJsonString(brokenJson),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
