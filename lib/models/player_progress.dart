/// Persistent player progression data across all levels.
class PlayerProgress {
  const PlayerProgress({
    this.currentLevel = 1,
    this.maxUnlockedLevel = 1,
    this.coins = 1250,
    this.stars = 3,
    this.completedLevels = const {},
    this.levelStars = const {},
  });

  final int currentLevel;
  final int maxUnlockedLevel;
  final int coins;
  final int stars;
  final Set<int> completedLevels;
  final Map<int, int> levelStars; // levelNumber -> star count (1-3)

  int getStarsForLevel(int levelNumber) => levelStars[levelNumber] ?? 0;

  bool isLevelCompleted(int levelNumber) =>
      completedLevels.contains(levelNumber);

  bool isLevelUnlocked(int levelNumber) => levelNumber <= maxUnlockedLevel;

  PlayerProgress copyWith({
    int? currentLevel,
    int? maxUnlockedLevel,
    int? coins,
    int? stars,
    Set<int>? completedLevels,
    Map<int, int>? levelStars,
  }) {
    return PlayerProgress(
      currentLevel: currentLevel ?? this.currentLevel,
      maxUnlockedLevel: maxUnlockedLevel ?? this.maxUnlockedLevel,
      coins: coins ?? this.coins,
      stars: stars ?? this.stars,
      completedLevels: completedLevels ?? this.completedLevels,
      levelStars: levelStars ?? this.levelStars,
    );
  }
}
