import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/game_session_notifier.dart';

/// Bottom booster bar overlay featuring Undo, Shuffle, and +1 Slot (Ad hook).
class BoosterBarOverlay extends ConsumerWidget {
  const BoosterBarOverlay({super.key});

  static const String id = 'booster_bar_overlay';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF262049).withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF5D5399), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _BoosterButton(
                  icon: Icons.undo_rounded,
                  label: 'Undo',
                  badge: session.undoCount > 0 ? '${session.undoCount}' : null,
                  accentColor: const Color(0xFF38B6FF),
                  enabled: session.canUndo,
                  onTap: notifier.undo,
                ),
                _BoosterButton(
                  icon: Icons.shuffle_rounded,
                  label: 'Shuffle',
                  accentColor: const Color(0xFFB36BFF),
                  enabled: session.canShuffle,
                  onTap: notifier.shuffleBoard,
                ),
                _BoosterButton(
                  icon: Icons.add_box_rounded,
                  label: '+1 Slot',
                  badge: 'AD',
                  accentColor: const Color(0xFF2EE59D),
                  enabled: session.canAddSlot,
                  onTap: notifier.addExtraSlot,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BoosterButton extends StatelessWidget {
  const _BoosterButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.enabled,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final bool enabled;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = enabled ? accentColor : Colors.white24;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: Material(
          color: enabled
              ? const Color(0xFF352D63)
              : const Color(0xFF1D1838),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: enabled
                      ? accentColor.withValues(alpha: 0.7)
                      : Colors.white12,
                  width: 1.4,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: effectiveColor, size: 24),
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: TextStyle(
                          color: enabled ? Colors.white : Colors.white38,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  if (badge != null)
                    Positioned(
                      top: -4,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: enabled ? accentColor : Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            color: Color(0xFF141029),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
