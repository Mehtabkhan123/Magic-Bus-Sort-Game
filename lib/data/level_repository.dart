import 'package:flutter/services.dart';

import '../models/level_config.dart';
import 'level_parser.dart';

/// Loads [LevelConfig] definitions from bundled JSON level assets.
class LevelRepository {
  LevelRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Asset path convention for numbered levels (e.g. `assets/levels/level_1.json`).
  static String assetPathForLevel(int levelNumber) =>
      'assets/levels/level_$levelNumber.json';

  /// Loads and validates [levelNumber] from the app's bundled assets.
  Future<LevelConfig> loadLevel(int levelNumber) async {
    final rawJson = await _bundle.loadString(assetPathForLevel(levelNumber));
    return LevelParser.fromJsonString(rawJson);
  }

  /// Returns `true` if the asset for [levelNumber] is bundled and readable.
  Future<bool> hasLevel(int levelNumber) async {
    try {
      await _bundle.loadString(assetPathForLevel(levelNumber));
      return true;
    } catch (_) {
      return false;
    }
  }
}
