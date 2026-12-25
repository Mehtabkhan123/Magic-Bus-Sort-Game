import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game_screen.dart';
import '../level_map/level_map_screen.dart';
import '../state/game_session_notifier.dart';
import 'home_dialogs.dart';
import 'home_widgets.dart';

/// Hybrid-casual stylized Home Screen matching the Magic Bus Sort plaza theme.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openGame(BuildContext context, WidgetRef ref) {
    final session = ref.read(gameSessionProvider);
    if (session.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const GameScreen()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Full-bleed painterly fantasy plaza background.
          Image.asset(
            'assets/images/home_bg.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),

          // Subtle top & bottom gradient scrims for crisp UI contrast.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0x331B3568),
                    Colors.transparent,
                    Colors.transparent,
                    const Color(0x55121B3A),
                  ],
                  stops: const [0.0, 0.22, 0.72, 1.0],
                ),
              ),
            ),
          ),

          // Foreground interactive HUD, Title Logo, and Action Dock.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  // Top Bar: Coins + Star Progress + Settings/Sound stack
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: HomeCoinPill(
                                    coins: session.coins,
                                    onAddPressed: () => showShopDialog(context),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: HomeStarProgressBar(
                                    progress: session.starProgress,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HomeSquareIconButton(
                            icon: Icons.settings_rounded,
                            tooltip: 'Settings',
                            onTap: () => showHomeSettingsDialog(context),
                          ),
                          const SizedBox(height: 8),
                          HomeSquareIconButton(
                            icon: session.soundEnabled
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            tooltip: session.soundEnabled
                                ? 'Mute Sound'
                                : 'Unmute Sound',
                            isActive: session.soundEnabled,
                            onTap: () {
                              if (session.hapticsEnabled) {
                                HapticFeedback.selectionClick();
                              }
                              notifier.toggleSound();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Hero Logo ("MAGIC BUS SORT" + "JAM PUZZLE" ribbon)
                  const MagicBusSortLogo(),

                  // Open middle zone showcases the magical bus & queuing spirits.
                  const Spacer(),

                  // Primary PLAY CTA
                  HomePlayButton(onTap: () => _openGame(context, ref)),

                  const SizedBox(height: 10),

                  // Bottom Footer Dock: left Map + center Level + right Shop & Rewards
                  SizedBox(
                    width: double.infinity,
                    height: 82,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        // Left: Map button
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: HomeCircleMenuButton(
                            icon: Icons.map_rounded,
                            iconColor: const Color(0xFF6B60AD),
                            label: 'MAP',
                            onTap: () {
                              if (session.hapticsEnabled) {
                                HapticFeedback.lightImpact();
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const LevelMapScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        // Center: Current Level
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: HomeChallengeButton(
                            levelNumber: session.levelNumber,
                            onTap: () => showChallengePickerDialog(
                              context,
                              onPlaySelected: () => _openGame(context, ref),
                            ),
                          ),
                        ),
                        // Right: Shop & Daily Rewards
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              HomeCircleMenuButton(
                                icon: Icons.inventory_2_rounded,
                                iconColor: const Color(0xFFFFC93C),
                                label: 'SHOP',
                                onTap: () => showShopDialog(context),
                              ),
                              const SizedBox(width: 8),
                              HomeCircleMenuButton(
                                icon: Icons.card_giftcard_rounded,
                                iconColor: const Color(0xFF4CC9FF),
                                label: 'DAILY\nREWARDS',
                                showNotificationDot:
                                    !session.dailyRewardClaimed,
                                onTap: () => showDailyRewardsDialog(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
