import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../game_screen.dart';
import '../state/game_session_notifier.dart';
import 'level_node_widget.dart';

/// Level Map / Progression Screen showing winding path through themed zones.
/// Displays completed, active (pulsing), and locked level nodes with star badges.
class LevelMapScreen extends ConsumerWidget {
  const LevelMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    return Scaffold(
      body: Stack(
        children: [
          // Fantasy map background with zones
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4A5D7E),
                  Color(0xFF2B3A52),
                  Color(0xFF1A2332),
                ],
              ),
            ),
          ),

          // Scrollable level path
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  backgroundColor: Colors.transparent,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: const Text(
                    'LEVEL MAP',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      letterSpacing: 1.2,
                    ),
                  ),
                  actions: [
                    // Coins display
                    Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD166),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on,
                            color: Color(0xFF121026),
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${session.coins}',
                            style: const TextStyle(
                              color: Color(0xFF121026),
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final levelNumber = index + 1;
                        return _buildLevelNode(
                          context,
                          ref,
                          levelNumber,
                          session.levelNumber,
                          notifier,
                        );
                      },
                      childCount: 20, // Show levels 1-20
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom navigation bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNavBar(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelNode(
    BuildContext context,
    WidgetRef ref,
    int levelNumber,
    int currentLevel,
    GameSessionNotifier notifier,
  ) {
    final isCompleted = levelNumber < currentLevel;
    final isCurrent = levelNumber == currentLevel;
    final isLocked = levelNumber > currentLevel;
    final isBoss = levelNumber % 10 == 0; // Every 10th level is a boss

    // Zone theming
    String zoneName = '';
    if (levelNumber <= 10) {
      zoneName = 'Sprout Valley';
    } else if (levelNumber <= 20) {
      zoneName = 'Wizard Academy';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          // Zone header
          if (levelNumber == 1 || levelNumber == 11)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B60AD),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x44000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  zoneName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),

          // Level node
          LevelNodeWidget(
            levelNumber: levelNumber,
            isCompleted: isCompleted,
            isCurrent: isCurrent,
            isLocked: isLocked,
            isBoss: isBoss,
            stars: isCompleted ? 3 : 0, // TODO: Track actual stars
            onTap: () {
              if (isLocked) {
                _showLockedDialog(context);
              } else {
                _playLevel(context, ref, levelNumber, notifier);
              }
            },
          ),
        ],
      ),
    );
  }

  void _playLevel(
    BuildContext context,
    WidgetRef ref,
    int levelNumber,
    GameSessionNotifier notifier,
  ) {
    final session = ref.read(gameSessionProvider);
    if (session.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }

    // Load the level and navigate
    notifier.loadLevel(levelNumber);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GameScreen(),
      ),
    );
  }

  void _showLockedDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF28214D),
        title: const Text(
          'Level Locked',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Complete the previous level to unlock this one!',
          style: TextStyle(color: Color(0xFFC8C2EB)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'OK',
              style: TextStyle(color: Color(0xFF2EE59D)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, WidgetRef ref) {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Color(0xFF28214D),
        border: Border(
          top: BorderSide(color: Color(0xFF6B60AD), width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _NavBarItem(
              icon: Icons.home_rounded,
              label: 'Depot',
              onTap: () => Navigator.of(context).pop(),
            ),
            _NavBarItem(
              icon: Icons.map_rounded,
              label: 'Map',
              isActive: true,
              onTap: () {},
            ),
            _NavBarItem(
              icon: Icons.play_circle_filled_rounded,
              label: 'Play',
              onTap: () {
                final notifier = ref.read(gameSessionProvider.notifier);
                final session = ref.read(gameSessionProvider);
                notifier.loadLevel(session.levelNumber);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const GameScreen(),
                  ),
                );
              },
            ),
            _NavBarItem(
              icon: Icons.collections_bookmark_rounded,
              label: 'Collection',
              onTap: () {
                // TODO: Implement collection screen
              },
            ),
            _NavBarItem(
              icon: Icons.shopping_bag_rounded,
              label: 'Shop',
              onTap: () {
                // TODO: Implement shop screen
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive
                  ? const Color(0xFF2EE59D)
                  : const Color(0xFF8B82C3),
              size: 28,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive
                    ? const Color(0xFF2EE59D)
                    : const Color(0xFF8B82C3),
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
