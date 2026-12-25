import '../../models/board_state.dart';

/// High-level UI & meta-game state managed by Riverpod separately from the
/// Flame game loop.
class GameSessionState {
  const GameSessionState({
    this.levelNumber = 1,
    this.levelTitle = 'Potion Express',
    this.coins = 1250,
    this.stars = 3,
    this.starGoal = 5,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.dailyRewardClaimed = false,
    this.boardState,
    this.isLoading = true,
    this.isBusy = false,
    this.isPaused = false,
    this.hasNextLevel = false,
    this.undoCount = 0,
    this.lastWinReward = 25,
    this.errorMessage,
  });

  final int levelNumber;
  final String levelTitle;
  final int coins;
  final int stars;
  final int starGoal;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool dailyRewardClaimed;
  final BoardState? boardState;
  final bool isLoading;
  final bool isBusy;
  final bool isPaused;
  final bool hasNextLevel;
  final int undoCount;
  final int lastWinReward;
  final String? errorMessage;

  double get starProgress => (stars / starGoal).clamp(0.0, 1.0);

  bool get canInteract =>
      !isLoading && !isBusy && !isPaused && boardState != null;

  bool get canUndo =>
      canInteract &&
      undoCount > 0 &&
      boardState?.status != GameStatus.won;

  bool get canShuffle {
    if (!canInteract || boardState?.status != GameStatus.playing) return false;
    final remaining = boardState!.lanes.fold<int>(
      0,
      (sum, lane) => sum + lane.length,
    );
    return remaining >= 2;
  }

  bool get canAddSlot =>
      !isLoading &&
      !isBusy &&
      boardState != null &&
      boardState!.status != GameStatus.won &&
      boardState!.trayCapacity < 7;

  GameSessionState copyWith({
    int? levelNumber,
    String? levelTitle,
    int? coins,
    int? stars,
    int? starGoal,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? dailyRewardClaimed,
    BoardState? boardState,
    bool? isLoading,
    bool? isBusy,
    bool? isPaused,
    bool? hasNextLevel,
    int? undoCount,
    int? lastWinReward,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GameSessionState(
      levelNumber: levelNumber ?? this.levelNumber,
      levelTitle: levelTitle ?? this.levelTitle,
      coins: coins ?? this.coins,
      stars: stars ?? this.stars,
      starGoal: starGoal ?? this.starGoal,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      dailyRewardClaimed: dailyRewardClaimed ?? this.dailyRewardClaimed,
      boardState: boardState ?? this.boardState,
      isLoading: isLoading ?? this.isLoading,
      isBusy: isBusy ?? this.isBusy,
      isPaused: isPaused ?? this.isPaused,
      hasNextLevel: hasNextLevel ?? this.hasNextLevel,
      undoCount: undoCount ?? this.undoCount,
      lastWinReward: lastWinReward ?? this.lastWinReward,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
