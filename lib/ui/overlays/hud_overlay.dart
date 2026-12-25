import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/game_session_notifier.dart';

/// Top HUD overlay displaying current Level badge, Coin counter,
/// and Restart / Pause controls.
class HudOverlay extends ConsumerWidget {
  const HudOverlay({super.key});

  static const String id = 'hud_overlay';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    // Calculate progress: how many units have been cleared
    final board = session.boardState;
    final totalUnits = board != null
        ? board.lanes.fold<int>(0, (sum, lane) => sum + lane.length) +
              board.traySlots.where((u) => u != null).length +
              (board.activeCarriage?.loadedUnits.length ?? 0) +
              board.upcomingCarriages.fold<int>(
                0,
                (sum, c) => sum + c.loadedUnits.length,
              ) +
              board.completedCarriages.fold<int>(
                0,
                (sum, c) => sum + c.capacity,
              )
        : 0;

    final completedUnits = board != null
        ? board.completedCarriages.fold<int>(0, (sum, c) => sum + c.capacity)
        : 0;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Level Badge
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B2454).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF6B60AD),
                          width: 1.5,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x44000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEVEL ${session.levelNumber}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFD166),
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          Text(
                            session.levelTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Coin Counter
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2454).withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF6B60AD),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        color: Color(0xFFFFC93C),
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${session.coins}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Restart Button
                _HudIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Restart',
                  onPressed: session.isLoading ? null : notifier.restartLevel,
                ),
                const SizedBox(width: 6),

                // Pause Button
                _HudIconButton(
                  icon: Icons.pause_rounded,
                  tooltip: 'Pause',
                  onPressed: session.isLoading ? null : notifier.togglePause,
                ),
              ],
            ),
            // Progress bar showing completed units / total units
            if (totalUnits > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B2454).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF6B60AD),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '$completedUnits / $totalUnits',
                      style: const TextStyle(
                        color: Color(0xFFC8C2EB),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: totalUnits > 0
                              ? completedUnits / totalUnits
                              : 0.0,
                          backgroundColor: const Color(0xFF1A1730),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF2EE59D),
                          ),
                          minHeight: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  const _HudIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2B2454).withValues(alpha: 0.92),
      shape: const CircleBorder(
        side: BorderSide(color: Color(0xFF6B60AD), width: 1.5),
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        icon: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
