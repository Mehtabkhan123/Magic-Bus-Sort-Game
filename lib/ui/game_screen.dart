import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../game/sorting_game.dart';
import 'overlays/booster_bar_overlay.dart';
import 'overlays/hud_overlay.dart';
import 'overlays/lose_overlay.dart';
import 'overlays/pause_overlay.dart';
import 'overlays/win_overlay.dart';
import 'state/game_session_notifier.dart';

/// Hosts the Flame [GameWidget] and registers all Flutter HUD/modal overlays.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late final GameSessionNotifier _notifier;
  late final SortingGame _game;

  @override
  void initState() {
    super.initState();
    _notifier = ref.read(gameSessionProvider.notifier);
    _game = SortingGame(
      onLaneTapped: _notifier.tapLane,
      onBusyChanged: _notifier.setBusy,
      onEndStatusReached: _notifier.onEndStatusReached,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _notifier.attachGame(_game);
      }
    });
  }

  @override
  void dispose() {
    _notifier.detachGame(_game);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1730),
      body: Stack(
        children: [
          GameWidget<SortingGame>(
            game: _game,
            initialActiveOverlays: const [
              HudOverlay.id,
              BoosterBarOverlay.id,
            ],
            overlayBuilderMap: {
              HudOverlay.id: (context, game) => const HudOverlay(),
              BoosterBarOverlay.id: (context, game) =>
                  const BoosterBarOverlay(),
              PauseOverlay.id: (context, game) => const PauseOverlay(),
              WinOverlay.id: (context, game) => const WinOverlay(),
              LoseOverlay.id: (context, game) => const LoseOverlay(),
            },
          ),
          if (session.isLoading)
            const ColoredBox(
              color: Color(0xCC1A1730),
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFFFD166)),
              ),
            ),
          if (session.errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  session.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
