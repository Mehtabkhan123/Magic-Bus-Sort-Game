import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../level_map/level_map_screen.dart';
import '../state/game_session_notifier.dart';

/// Modal overlay displayed when the player clears all lanes and carriages.
/// Shows animated stars, rewards panel, and progression options.
class WinOverlay extends ConsumerStatefulWidget {
  const WinOverlay({super.key});

  static const String id = 'win_overlay';

  @override
  ConsumerState<WinOverlay> createState() => _WinOverlayState();
}

class _WinOverlayState extends ConsumerState<WinOverlay>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _starController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _starAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _starAnimation = CurvedAnimation(
      parent: _starController,
      curve: Curves.easeOut,
    );

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _starController.forward();
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    // Calculate stars based on moves (simple formula)
    final moves = session.boardState?.moveCount ?? 0;
    final stars = _calculateStars(moves);

    return ColoredBox(
      color: const Color(0xCC0C091C),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF28214D),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFFFD166), width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xBB000000),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                const Text(
                  'LEVEL COMPLETE!',
                  style: TextStyle(
                    color: Color(0xFFFFD166),
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    shadows: [
                      Shadow(
                        color: Color(0x88000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Animated Stars
                FadeTransition(
                  opacity: _starAnimation,
                  child: ScaleTransition(
                    scale: _starAnimation,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final isEarned = index < stars;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            isEarned ? Icons.star : Icons.star_border,
                            color: isEarned
                                ? const Color(0xFFFFD166)
                                : const Color(0xFF5A5068),
                            size: 56,
                            shadows: isEarned
                                ? const [
                                    Shadow(
                                      color: Color(0xFFFFD166),
                                      blurRadius: 16,
                                    ),
                                  ]
                                : null,
                          ),
                        );
                      }),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Rewards Panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1730),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF6B60AD),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildRewardRow(
                        Icons.monetization_on,
                        'Coins',
                        '+${session.lastWinReward}',
                        const Color(0xFFFFD166),
                      ),
                      const SizedBox(height: 8),
                      _buildRewardRow(
                        Icons.stars_rounded,
                        'Star XP',
                        '+100 XP',
                        const Color(0xFF2EE59D),
                      ),
                      const SizedBox(height: 8),
                      _buildRewardRow(
                        Icons.inventory_2_rounded,
                        'Bonus',
                        '1 Chest',
                        const Color(0xFF4CC9FF),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  'Completed in $moves moves',
                  style: const TextStyle(
                    color: Color(0xFFC8C2EB),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 24),

                // Buttons
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2EE59D),
                      foregroundColor: const Color(0xFF121026),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      if (session.hasNextLevel) {
                        notifier.nextLevel();
                      } else {
                        // Go to level map
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const LevelMapScreen(),
                          ),
                        );
                      }
                    },
                    child: Text(
                      session.hasNextLevel ? 'Continue' : 'Go to Map',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC8C2EB),
                          side: const BorderSide(
                            color: Color(0xFF6B60AD),
                            width: 2,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: notifier.restartLevel,
                        child: const Text(
                          'Replay',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFFFD166),
                          side: const BorderSide(
                            color: Color(0xFFFFD166),
                            width: 2,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          // TODO: Show rewarded ad, then multiply rewards by 2
                          _showAdRewardDialog(context);
                        },
                        icon: const Icon(Icons.play_circle_outline, size: 20),
                        label: const Text(
                          'Claim 2X',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRewardRow(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC8C2EB),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  int _calculateStars(int moves) {
    // Simple star calculation - can be customized per level
    if (moves <= 10) return 3;
    if (moves <= 20) return 2;
    return 1;
  }

  void _showAdRewardDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF28214D),
        title: const Row(
          children: [
            Icon(Icons.play_circle_outline, color: Color(0xFFFFD166)),
            SizedBox(width: 8),
            Text('Watch Ad', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Watch a short video to double your rewards!',
          style: TextStyle(color: Color(0xFFC8C2EB)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8B82C3)),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFD166),
              foregroundColor: const Color(0xFF121026),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Trigger rewarded ad
            },
            child: const Text('Watch'),
          ),
        ],
      ),
    );
  }
}
