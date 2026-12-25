import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/level_repository.dart';
import '../../game/sorting_game.dart';
import '../../logic/board_controller.dart';
import '../../models/board_state.dart';
import '../overlays/lose_overlay.dart';
import '../overlays/pause_overlay.dart';
import '../overlays/win_overlay.dart';
import 'game_session_state.dart';

final levelRepositoryProvider = Provider<LevelRepository>(
  (ref) => LevelRepository(),
);

final gameSessionProvider =
    NotifierProvider<GameSessionNotifier, GameSessionState>(
  GameSessionNotifier.new,
);

/// Bridges Riverpod high-level game state with [BoardController] and
/// Flame's [SortingGame] + `overlays` API.
class GameSessionNotifier extends Notifier<GameSessionState> {
  static const int _winCoinReward = 25;

  BoardController? _controller;
  SortingGame? _game;
  bool _rewardClaimedForCurrentLevel = false;

  @override
  GameSessionState build() {
    Future.microtask(() => loadLevel(1));
    return const GameSessionState(isLoading: true);
  }

  /// Binds the live [SortingGame] instance from [GameScreen].
  void attachGame(SortingGame game) {
    _game = game;
    final board = _controller?.state;
    if (board != null) {
      game.syncState(board, resetDepth: true);
    }
  }

  void detachGame(SortingGame game) {
    if (identical(_game, game)) {
      _game = null;
    }
  }

  Future<void> loadLevel(int levelNumber) async {
    state = state.copyWith(isLoading: true, isPaused: false, clearError: true);
    _clearModalOverlays();

    try {
      final repo = ref.read(levelRepositoryProvider);
      final config = await repo.loadLevel(levelNumber);
      final hasNext = await repo.hasLevel(levelNumber + 1);

      final controller = BoardController(config);
      _controller = controller;
      _rewardClaimedForCurrentLevel = false;

      state = state.copyWith(
        levelNumber: config.levelNumber,
        levelTitle: config.title,
        boardState: controller.state,
        isLoading: false,
        isBusy: false,
        isPaused: false,
        hasNextLevel: hasNext,
        undoCount: controller.undoCount,
        clearError: true,
      );

      _game?.syncState(controller.state, resetDepth: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load Level $levelNumber: $e',
      );
    }
  }

  void tapLane(int laneIndex) {
    final controller = _controller;
    if (controller == null || !state.canInteract) return;

    final result = controller.tapLane(laneIndex);
    if (!result.accepted) return;

    state = state.copyWith(
      boardState: result.state,
      undoCount: controller.undoCount,
    );
    _game?.playMoveResult(result);
  }

  void undo() {
    final controller = _controller;
    if (controller == null || !state.canUndo) return;

    final result = controller.undo();
    if (!result.accepted) return;

    _game?.overlays.remove(LoseOverlay.id);
    _game?.overlays.remove(PauseOverlay.id);

    state = state.copyWith(
      boardState: result.state,
      undoCount: controller.undoCount,
      isPaused: false,
    );
    _game?.playMoveResult(result);
  }

  void shuffleBoard() {
    final controller = _controller;
    if (controller == null || !state.canShuffle) return;

    final result = controller.shuffleBoard();
    if (!result.accepted) return;

    state = state.copyWith(
      boardState: result.state,
      undoCount: controller.undoCount,
    );
    _game?.playMoveResult(result);
  }

  /// Placeholder hook for rewarded-ad "+1 Slot" booster.
  void addExtraSlot() {
    final controller = _controller;
    if (controller == null || !state.canAddSlot) return;

    final result = controller.addExtraTraySlot();
    if (!result.accepted) return;

    _game?.overlays.remove(LoseOverlay.id);

    state = state.copyWith(
      boardState: result.state,
      undoCount: controller.undoCount,
    );
    _game?.playMoveResult(result);
  }

  void restartLevel() {
    final controller = _controller;
    if (controller == null) return;

    _clearModalOverlays();
    controller.reset();
    _rewardClaimedForCurrentLevel = false;

    state = state.copyWith(
      boardState: controller.state,
      undoCount: controller.undoCount,
      isPaused: false,
      isBusy: false,
    );
    _game?.syncState(controller.state, resetDepth: true);
  }

  Future<void> nextLevel() async {
    final next = state.hasNextLevel ? state.levelNumber + 1 : 1;
    await loadLevel(next);
  }

  void togglePause() {
    if (state.isLoading || state.boardState?.status != GameStatus.playing) {
      return;
    }
    if (state.isPaused) {
      resume();
    } else {
      state = state.copyWith(isPaused: true);
      _game?.overlays.add(PauseOverlay.id);
    }
  }

  void resume() {
    _game?.overlays.remove(PauseOverlay.id);
    state = state.copyWith(isPaused: false);
  }

  void setBusy(bool busy) {
    if (state.isBusy == busy) return;
    state = state.copyWith(isBusy: busy);
  }

  void onEndStatusReached(GameStatus status) {
    if (status == GameStatus.won) {
      var updatedCoins = state.coins;
      var updatedStars = state.stars;
      if (!_rewardClaimedForCurrentLevel) {
        updatedCoins += _winCoinReward;
        updatedStars = (updatedStars + 1) % (state.starGoal + 1);
        if (updatedStars == 0) {
          updatedCoins += 100; // Star chest milestone bonus
        }
        _rewardClaimedForCurrentLevel = true;
      }
      state = state.copyWith(
        coins: updatedCoins,
        stars: updatedStars,
        lastWinReward: _winCoinReward,
      );
      _game?.overlays.add(WinOverlay.id);
    } else if (status == GameStatus.lost) {
      _game?.overlays.add(LoseOverlay.id);
    }
  }

  void toggleSound() {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
  }

  void toggleHaptics() {
    state = state.copyWith(hapticsEnabled: !state.hapticsEnabled);
  }

  bool claimDailyReward({int amount = 150}) {
    if (state.dailyRewardClaimed) return false;
    state = state.copyWith(
      coins: state.coins + amount,
      dailyRewardClaimed: true,
    );
    return true;
  }

  void grantCoins(int amount) {
    state = state.copyWith(coins: state.coins + amount);
  }

  void _clearModalOverlays() {
    _game?.overlays.remove(WinOverlay.id);
    _game?.overlays.remove(LoseOverlay.id);
    _game?.overlays.remove(PauseOverlay.id);
  }
}
