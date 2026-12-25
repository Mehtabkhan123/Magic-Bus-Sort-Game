import 'package:flutter/material.dart';

/// Individual level node on the map showing status, stars, and lock state.
class LevelNodeWidget extends StatefulWidget {
  const LevelNodeWidget({
    required this.levelNumber,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLocked,
    required this.isBoss,
    required this.stars,
    required this.onTap,
    super.key,
  });

  final int levelNumber;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLocked;
  final bool isBoss;
  final int stars; // 0-3
  final VoidCallback onTap;

  @override
  State<LevelNodeWidget> createState() => _LevelNodeWidgetState();
}

class _LevelNodeWidgetState extends State<LevelNodeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isCurrent) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(LevelNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrent && !oldWidget.isCurrent) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isCurrent && oldWidget.isCurrent) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.isBoss ? 90.0 : 70.0;

    Widget node = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getGradientColors(),
          ),
          border: Border.all(
            color: _getBorderColor(),
            width: widget.isBoss ? 4 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: _getShadowColor(),
              blurRadius: widget.isCurrent ? 16 : 8,
              spreadRadius: widget.isCurrent ? 2 : 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Level number or lock icon
            if (widget.isLocked)
              Icon(
                Icons.lock_rounded,
                color: Colors.white.withOpacity(0.6),
                size: widget.isBoss ? 36 : 28,
              )
            else
              Text(
                '${widget.levelNumber}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.isBoss ? 28 : 22,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(
                      color: Color(0x88000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),

            // Boss crown
            if (widget.isBoss && !widget.isLocked)
              Positioned(
                top: 4,
                child: Icon(
                  Icons.emoji_events_rounded,
                  color: const Color(0xFFFFD166),
                  size: 20,
                  shadows: const [
                    Shadow(
                      color: Color(0x88000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),

            // Star badge for completed levels
            if (widget.isCompleted && widget.stars > 0)
              Positioned(
                bottom: -4,
                child: _buildStarBadge(widget.stars),
              ),
          ],
        ),
      ),
    );

    // Pulsing animation for current level
    if (widget.isCurrent) {
      node = ScaleTransition(
        scale: _pulseAnimation,
        child: node,
      );
    }

    return node;
  }

  List<Color> _getGradientColors() {
    if (widget.isLocked) {
      return const [Color(0xFF5A5A5A), Color(0xFF3A3A3A)];
    } else if (widget.isCompleted) {
      return const [Color(0xFF2EE59D), Color(0xFF1BB87A)];
    } else if (widget.isCurrent) {
      return const [Color(0xFFFFD166), Color(0xFFFFB84D)];
    } else {
      return const [Color(0xFF6B60AD), Color(0xFF4A4178)];
    }
  }

  Color _getBorderColor() {
    if (widget.isLocked) {
      return const Color(0xFF7A7A7A);
    } else if (widget.isCompleted) {
      return const Color(0xFF4DFFB8);
    } else if (widget.isCurrent) {
      return const Color(0xFFFFF4D9);
    } else {
      return const Color(0xFF9B8FDE);
    }
  }

  Color _getShadowColor() {
    if (widget.isCurrent) {
      return const Color(0x88FFD166);
    } else if (widget.isCompleted) {
      return const Color(0x662EE59D);
    } else {
      return const Color(0x44000000);
    }
  }

  Widget _buildStarBadge(int stars) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD166),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF121026), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (index) => Icon(
            index < stars ? Icons.star : Icons.star_border,
            color: const Color(0xFF121026),
            size: 12,
          ),
        ),
      ),
    );
  }
}
