import 'package:flutter/material.dart';

/// Formats an integer with thousands commas (e.g. `1250` -> `1,250`).
String formatCoins(int value) {
  final str = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final reverseIndex = str.length - i;
    buffer.write(str[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write(',');
    }
  }
  return buffer.toString();
}

/// Top-left coin counter pill matching the reference's wooden-trimmed badge
/// with gold coin emblem and green `+` button.
class HomeCoinPill extends StatelessWidget {
  const HomeCoinPill({
    super.key,
    required this.coins,
    required this.onAddPressed,
  });

  final int coins;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAddPressed,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerLeft,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 14),
            padding: const EdgeInsets.fromLTRB(26, 4, 5, 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF6B472C), Color(0xFF472C1A)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD99A4E), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatCoins(coins),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Color(0xAA000000),
                        offset: Offset(0, 1.5),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF7CE85B), Color(0xFF2FA836)],
                    ),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ],
            ),
          ),
          // Overlapping gold coin stack on the left.
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF099), Color(0xFFF5A623)],
              ),
              border: Border.all(color: const Color(0xFF8C5314), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.monetization_on_rounded,
              color: Color(0xFF9C5B0B),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

/// Top-center purple star progress bar.
class HomeStarProgressBar extends StatelessWidget {
  const HomeStarProgressBar({
    super.key,
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerLeft,
      children: [
        Container(
          width: 118,
          height: 24,
          margin: const EdgeInsets.only(left: 16),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFF472C1A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD99A4E), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                const SizedBox.expand(
                  child: ColoredBox(color: Color(0xFF341E4A)),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.12, 1.0),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFD96BFF), Color(0xFF9E42F5)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Icon(
          Icons.star_rounded,
          color: Color(0xFFD16BFF),
          size: 38,
          shadows: [
            Shadow(color: Color(0xFF531A8C), offset: Offset(0, 2), blurRadius: 3),
          ],
        ),
      ],
    );
  }
}

/// Glossy blue-slate square icon button with warm tan rim (Settings / Sound).
class HomeSquareIconButton extends StatelessWidget {
  const HomeSquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isActive
                  ? const [Color(0xFF7FA6DB), Color(0xFF42679E)]
                  : const [Color(0xFF787E8C), Color(0xFF4A4E59)],
            ),
            border: Border.all(color: const Color(0xFFD9A76A), width: 2.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 2,
                left: 4,
                right: 4,
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              Icon(icon, color: Colors.white, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Embossed golden fantasy title logo ("MAGIC BUS SORT") with "JAM PUZZLE" ribbon.
class MagicBusSortLogo extends StatelessWidget {
  const MagicBusSortLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _EmbossedGoldText(
              text: 'MAGIC',
              fontSize: 44,
            ),
            Transform.translate(
              offset: const Offset(0, -8),
              child: const _EmbossedGoldText(
                text: 'BUS SORT',
                fontSize: 48,
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -6),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFE57F),
                      Color(0xFFF6B93B),
                      Color(0xFFD98829),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF5D2D6E),
                    width: 2.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x772C1242),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'JAM PUZZLE',
                  style: TextStyle(
                    color: Color(0xFF4F220E),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
              ),
            ),
          ],
        ),
        // Floating glowing purple potion accent matching the reference logo.
        Positioned(
          top: 6,
          right: -12,
          child: Transform.rotate(
            angle: 0.25,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFFE9A8FF), Color(0xFF8B2CF5)],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xAAAE52FF),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.science_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        // Twinkling sparkle stars.
        const Positioned(
          top: -4,
          left: 8,
          child: Icon(Icons.auto_awesome, color: Color(0xFFFFF59D), size: 22),
        ),
        const Positioned(
          bottom: 24,
          left: -10,
          child: Icon(Icons.auto_awesome, color: Color(0xFFFFF59D), size: 16),
        ),
      ],
    );
  }
}

class _EmbossedGoldText extends StatelessWidget {
  const _EmbossedGoldText({
    required this.text,
    required this.fontSize,
  });

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    const baseStyle = TextStyle(
      fontWeight: FontWeight.w900,
      letterSpacing: 1.4,
      height: 1.05,
    );

    return Stack(
      children: [
        // Deep drop shadow
        Transform.translate(
          offset: const Offset(0, 5),
          child: Text(
            text,
            style: baseStyle.copyWith(
              fontSize: fontSize,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 9
                ..color = const Color(0xFF391954),
            ),
          ),
        ),
        // Thick purple outline
        Text(
          text,
          style: baseStyle.copyWith(
            fontSize: fontSize,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7
              ..color = const Color(0xFF56287D),
          ),
        ),
        // Warm golden gradient fill
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8C9),
              Color(0xFFFFD54F),
              Color(0xFFF59E0B),
            ],
          ).createShader(bounds),
          child: Text(
            text,
            style: baseStyle.copyWith(
              fontSize: fontSize,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

/// Primary glossy golden-yellow PLAY button framed in a blue 3D bezel.
class HomePlayButton extends StatefulWidget {
  const HomePlayButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  State<HomePlayButton> createState() => _HomePlayButtonState();
}

class _HomePlayButtonState extends State<HomePlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final breathe = 1.0 + _pulseController.value * 0.025;
        final scale = _pressed ? 0.95 : breathe;
        return Transform.scale(scale: scale, child: child);
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        child: Container(
          width: 246,
          height: 74,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF70BAFF), Color(0xFF2B6CB0)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFF1A3E70), width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x88000000),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFEC8B),
                  Color(0xFFFFC93C),
                  Color(0xFFE89B1E),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFF6C2), width: 1.8),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Top glossy shine bar
                Positioned(
                  top: 4,
                  left: 14,
                  right: 14,
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF7EF261), Color(0xFF2CA835)],
                        ),
                        border: Border.all(color: const Color(0xFF145E1C), width: 2),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'PLAY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                            color: Color(0xFF7A4407),
                            offset: Offset(0, 2.5),
                            blurRadius: 1,
                          ),
                        ],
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
}

/// Level + Challenge pill button centered below PLAY.
class HomeChallengeButton extends StatelessWidget {
  const HomeChallengeButton({
    super.key,
    required this.levelNumber,
    required this.onTap,
  });

  final int levelNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.fromLTRB(22, 13, 22, 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE57F), Color(0xFFF3AC2B)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF6B3E14), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              'CHALLENGE',
              style: TextStyle(
                color: Color(0xFF4F2407),
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF62A8F5), Color(0xFF3674C4)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1E4378), width: 1.6),
            ),
            child: Text(
              'LEVEL $levelNumber',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular footer action button (Shop / Daily Rewards).
class HomeCircleMenuButton extends StatelessWidget {
  const HomeCircleMenuButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.showNotificationDot = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final bool showNotificationDot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF4C659C), Color(0xFF283A66)],
                  ),
                  border: Border.all(color: const Color(0xFFE0B46C), width: 2.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              if (showNotificationDot)
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4D6D),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              height: 1.05,
              shadows: [
                Shadow(
                  color: Color(0xDD000000),
                  offset: Offset(0, 1.5),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
