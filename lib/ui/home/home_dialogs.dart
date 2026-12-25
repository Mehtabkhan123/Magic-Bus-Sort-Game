import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/game_session_notifier.dart';

/// Settings dialog toggled from the Home Page gear button.
void showHomeSettingsDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => const _HomeSettingsDialog(),
  );
}

/// Daily Rewards claim dialog toggled from the Home Page gift button.
void showDailyRewardsDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => const _DailyRewardsDialog(),
  );
}

/// Shop / Get Coins dialog toggled from the Home Page chest or `+` button.
void showShopDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (_) => const _ShopDialog(),
  );
}

/// Level / Challenge picker modal toggled from the Challenge button.
void showChallengePickerDialog(
  BuildContext context, {
  required VoidCallback onPlaySelected,
}) {
  showDialog<void>(
    context: context,
    builder: (_) => _ChallengeDialog(onPlaySelected: onPlaySelected),
  );
}

class _HomeSettingsDialog extends ConsumerWidget {
  const _HomeSettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    return AlertDialog(
      backgroundColor: const Color(0xFF28214D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFD9A76A), width: 2),
      ),
      title: const Text(
        'Settings',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            title: const Text('Sound Effects', style: TextStyle(color: Colors.white)),
            value: session.soundEnabled,
            activeThumbColor: const Color(0xFF2EE59D),
            onChanged: (_) => notifier.toggleSound(),
          ),
          SwitchListTile(
            title: const Text('Haptic Feedback', style: TextStyle(color: Colors.white)),
            value: session.hapticsEnabled,
            activeThumbColor: const Color(0xFF2EE59D),
            onChanged: (_) => notifier.toggleHaptics(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close', style: TextStyle(color: Color(0xFFFFD166))),
        ),
      ],
    );
  }
}

class _DailyRewardsDialog extends ConsumerWidget {
  const _DailyRewardsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(gameSessionProvider);
    final notifier = ref.read(gameSessionProvider.notifier);

    return AlertDialog(
      backgroundColor: const Color(0xFF28214D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFFFD166), width: 2),
      ),
      title: const Text(
        'Daily Rewards',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.card_giftcard_rounded,
            color: Color(0xFF38B6FF),
            size: 56,
          ),
          const SizedBox(height: 12),
          Text(
            session.dailyRewardClaimed
                ? 'Today\'s bonus has been claimed! Come back tomorrow.'
                : 'Claim your daily alchemist bonus: +150 Coins!',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFC8C2EB), fontSize: 14),
          ),
        ],
      ),
      actions: [
        if (!session.dailyRewardClaimed)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2EE59D),
              foregroundColor: const Color(0xFF141029),
            ),
            onPressed: () {
              notifier.claimDailyReward();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Claim +150',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close', style: TextStyle(color: Color(0xFFFFD166))),
        ),
      ],
    );
  }
}

class _ShopDialog extends ConsumerWidget {
  const _ShopDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameSessionProvider.notifier);

    return AlertDialog(
      backgroundColor: const Color(0xFF28214D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFD9A76A), width: 2),
      ),
      title: const Text(
        'Magic Shop',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.inventory_2_rounded,
            color: Color(0xFFFFC93C),
            size: 52,
          ),
          const SizedBox(height: 10),
          const Text(
            'Rewarded ad & IAP bundles plug in here. Test adding coins below:',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFC8C2EB), fontSize: 13),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFFC93C),
              foregroundColor: const Color(0xFF2B1805),
            ),
            onPressed: () {
              notifier.grantCoins(250);
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: const Text(
              'Watch Ad (+250 Coins)',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close', style: TextStyle(color: Color(0xFFFFD166))),
        ),
      ],
    );
  }
}

class _ChallengeDialog extends ConsumerWidget {
  const _ChallengeDialog({required this.onPlaySelected});

  final VoidCallback onPlaySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(gameSessionProvider.notifier);

    return AlertDialog(
      backgroundColor: const Color(0xFF28214D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF62A8F5), width: 2),
      ),
      title: const Text(
        'Select Level',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LevelOptionTile(
            levelNumber: 1,
            subtitle: 'Potion Express • 4 Lanes',
            onTap: () async {
              Navigator.of(context).pop();
              await notifier.loadLevel(1);
              onPlaySelected();
            },
          ),
          const SizedBox(height: 10),
          _LevelOptionTile(
            levelNumber: 2,
            subtitle: 'Alchemist\'s Rush • 5 Carriages',
            onTap: () async {
              Navigator.of(context).pop();
              await notifier.loadLevel(2);
              onPlaySelected();
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Color(0xFFFFD166))),
        ),
      ],
    );
  }
}

class _LevelOptionTile extends StatelessWidget {
  const _LevelOptionTile({
    required this.levelNumber,
    required this.subtitle,
    required this.onTap,
  });

  final int levelNumber;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF372F66),
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFFC93C),
          child: Text(
            '$levelNumber',
            style: const TextStyle(
              color: Color(0xFF2B1805),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        title: Text(
          'Level $levelNumber',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFFC8C2EB), fontSize: 12),
        ),
        trailing: const Icon(Icons.play_arrow_rounded, color: Color(0xFF2EE59D)),
        onTap: onTap,
      ),
    );
  }
}
