import 'dart:convert';

import '../models/carriage.dart';
import '../models/level_config.dart';
import '../models/unit.dart';
import '../models/unit_color.dart';

/// Parses and validates [LevelConfig] objects from JSON.
class LevelParser {
  const LevelParser._();

  /// Parses a level JSON string and validates color/capacity balance.
  static LevelConfig fromJsonString(
    String source, {
    bool validate = true,
  }) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Level JSON root must be an object.');
    }
    return fromJson(decoded, validate: validate);
  }

  /// Parses a decoded JSON map into a [LevelConfig].
  static LevelConfig fromJson(
    Map<String, dynamic> json, {
    bool validate = true,
  }) {
    final levelNumber = _readPositiveInt(json, 'levelNumber');
    final title = (json['title'] as String?)?.trim();
    final trayCapacity = _readPositiveInt(json, 'trayCapacity', fallback: 5);
    final defaultCarriageCapacity = _readPositiveInt(
      json,
      'carriageCapacity',
      fallback: Carriage.defaultCapacity,
    );
    final parMovesRaw = json['parMoves'];
    final parMoves = parMovesRaw == null ? null : _asPositiveInt(parMovesRaw, 'parMoves');

    final rawCarriages = json['carriages'];
    if (rawCarriages is! List || rawCarriages.isEmpty) {
      throw const FormatException('Level JSON requires a non-empty "carriages" list.');
    }

    final carriages = <Carriage>[];
    for (var i = 0; i < rawCarriages.length; i++) {
      carriages.add(
        _parseCarriage(
          rawCarriages[i],
          index: i,
          defaultCapacity: defaultCarriageCapacity,
        ),
      );
    }

    final rawLanes = json['lanes'];
    if (rawLanes is! List || rawLanes.isEmpty) {
      throw const FormatException('Level JSON requires a non-empty "lanes" list.');
    }

    final lanes = <List<Unit>>[];
    for (var laneIndex = 0; laneIndex < rawLanes.length; laneIndex++) {
      final rawLane = rawLanes[laneIndex];
      if (rawLane is! List) {
        throw FormatException('Lane $laneIndex must be a JSON array.');
      }
      final lane = <Unit>[];
      for (var pos = 0; pos < rawLane.length; pos++) {
        lane.add(_parseUnit(rawLane[pos], laneIndex: laneIndex, position: pos));
      }
      lanes.add(lane);
    }

    final config = LevelConfig(
      levelNumber: levelNumber,
      title: (title == null || title.isEmpty) ? 'Level $levelNumber' : title,
      trayCapacity: trayCapacity,
      lanes: lanes,
      carriages: carriages,
      parMoves: parMoves,
    );

    if (validate) {
      config.validateIntegrity();
    }

    return config;
  }

  static Carriage _parseCarriage(
    Object? raw, {
    required int index,
    required int defaultCapacity,
  }) {
    if (raw is String) {
      return Carriage(
        id: 'carriage_$index',
        color: UnitColor.fromJson(raw),
        capacity: defaultCapacity,
      );
    }
    if (raw is Map<String, dynamic>) {
      final colorValue = raw['color'];
      if (colorValue is! String) {
        throw FormatException('Carriage $index requires a string "color".');
      }
      final id = (raw['id'] as String?)?.trim();
      final capacity = raw['capacity'] == null
          ? defaultCapacity
          : _asPositiveInt(raw['capacity'], 'carriages[$index].capacity');
      return Carriage(
        id: (id == null || id.isEmpty) ? 'carriage_$index' : id,
        color: UnitColor.fromJson(colorValue),
        capacity: capacity,
      );
    }
    throw FormatException('Invalid carriage entry at index $index.');
  }

  static Unit _parseUnit(
    Object? raw, {
    required int laneIndex,
    required int position,
  }) {
    final defaultId = 'u_${laneIndex}_$position';
    if (raw is String) {
      return Unit(
        id: defaultId,
        color: UnitColor.fromJson(raw),
      );
    }
    if (raw is Map<String, dynamic>) {
      final colorValue = raw['color'];
      if (colorValue is! String) {
        throw FormatException(
          'Unit at lane $laneIndex[$position] requires a string "color".',
        );
      }
      final id = (raw['id'] as String?)?.trim();
      return Unit(
        id: (id == null || id.isEmpty) ? defaultId : id,
        color: UnitColor.fromJson(colorValue),
      );
    }
    throw FormatException('Invalid unit entry at lane $laneIndex[$position].');
  }

  static int _readPositiveInt(
    Map<String, dynamic> json,
    String key, {
    int? fallback,
  }) {
    final raw = json[key];
    if (raw == null) {
      if (fallback != null) return fallback;
      throw FormatException('Missing required integer field "$key".');
    }
    return _asPositiveInt(raw, key);
  }

  static int _asPositiveInt(Object? raw, String fieldName) {
    if (raw is! int || raw <= 0) {
      throw FormatException('Field "$fieldName" must be a positive integer.');
    }
    return raw;
  }
}
