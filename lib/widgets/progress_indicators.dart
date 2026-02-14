// lib/widgets/progress_indicators.dart
import 'package:flutter/material.dart';
import '../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// 📊 ANIMATED PROGRESS INDICATORS
// ═══════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════
// 1️⃣ CIRCULAR PROGRESS WITH PERCENTAGE
// ═══════════════════════════════════════════════════════════════

class AnimatedCircularProgress extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final double size;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final bool showPercentage;
  final TextStyle? textStyle;

  const AnimatedCircularProgress({
    super.key,
    required this.progress,
    this.size = 100,
    this.color = AppColors.primary,
    this.backgroundColor = Colors.grey,
    this.strokeWidth = 8,
    this.showPercentage = true,
    this.textStyle,
  });

  @override
  State<AnimatedCircularProgress> createState() => _AnimatedCircularProgressState();
}

class _AnimatedCircularProgressState extends State<AnimatedCircularProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: widget.progress).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: oldWidget.progress,
        end: widget.progress,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background Circle
              SizedBox(
                width: widget.size,
                height: widget.size,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: widget.strokeWidth,
                  valueColor: AlwaysStoppedAnimation(
                    widget.backgroundColor.withOpacity(0.2),
                  ),
                ),
              ),

              // Progress Circle
              SizedBox(
                width: widget.size,
                height: widget.size,
                child: CircularProgressIndicator(
                  value: _animation.value,
                  strokeWidth: widget.strokeWidth,
                  valueColor: AlwaysStoppedAnimation(widget.color),
                ),
              ),

              // Percentage Text
              if (widget.showPercentage)
                Text(
                  '${(_animation.value * 100).toInt()}%',
                  style: widget.textStyle ??
                      TextStyle(
                        fontSize: widget.size * 0.2,
                        fontWeight: FontWeight.bold,
                        color: widget.color,
                      ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 2️⃣ LINEAR PROGRESS BAR WITH ANIMATION
// ═══════════════════════════════════════════════════════════════

class AnimatedLinearProgress extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final Color color;
  final Color backgroundColor;
  final BorderRadius? borderRadius;
  final bool showLabel;
  final String? label;

  const AnimatedLinearProgress({
    super.key,
    required this.progress,
    this.height = 12,
    this.color = AppColors.primary,
    this.backgroundColor = Colors.grey,
    this.borderRadius,
    this.showLabel = false,
    this.label,
  });

  @override
  State<AnimatedLinearProgress> createState() => _AnimatedLinearProgressState();
}

class _AnimatedLinearProgressState extends State<AnimatedLinearProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: widget.progress).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedLinearProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: oldWidget.progress,
        end: widget.progress,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showLabel && widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              fontSize: AppSizes.fontS,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Stack(
              children: [
                // Background
                Container(
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: widget.backgroundColor.withOpacity(0.2),
                    borderRadius: widget.borderRadius ??
                        BorderRadius.circular(widget.height / 2),
                  ),
                ),

                // Progress
                FractionallySizedBox(
                  widthFactor: _animation.value,
                  child: Container(
                    height: widget.height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.color,
                          widget.color.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: widget.borderRadius ??
                          BorderRadius.circular(widget.height / 2),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 3️⃣ HEART/ENERGY PROGRESS
// ═══════════════════════════════════════════════════════════════

class HeartProgress extends StatelessWidget {
  final int current;
  final int max;
  final double size;
  final Color activeColor;
  final Color inactiveColor;

  const HeartProgress({
    super.key,
    required this.current,
    required this.max,
    this.size = 24,
    this.activeColor = AppColors.energy,
    this.inactiveColor = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(max, (index) {
        final isActive = index < current;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: Icon(
              isActive ? Icons.favorite : Icons.favorite_border,
              size: size,
              color: isActive ? activeColor : inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 4️⃣ STAR RATING PROGRESS
// ═══════════════════════════════════════════════════════════════

class StarProgress extends StatefulWidget {
  final int stars; // 0 to 3
  final double size;
  final Duration animationDuration;

  const StarProgress({
    super.key,
    required this.stars,
    this.size = 32,
    this.animationDuration = const Duration(milliseconds: 500),
  });

  @override
  State<StarProgress> createState() => _StarProgressState();
}

class _StarProgressState extends State<StarProgress>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final delay = index * 0.2;
        return ScaleTransition(
          scale: Tween<double>(begin: 0, end: 1).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(
                delay,
                delay + 0.3,
                curve: Curves.elasticOut,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              index < widget.stars ? Icons.star : Icons.star_border,
              size: widget.size,
              color: index < widget.stars ? AppColors.coin : Colors.grey,
            ),
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 5️⃣ LEVEL PROGRESS BAR
// ═══════════════════════════════════════════════════════════════

class LevelProgressBar extends StatelessWidget {
  final int currentLevel;
  final int currentXP;
  final int requiredXP;
  final Color color;
  final bool isRTL;

  const LevelProgressBar({
    super.key,
    required this.currentLevel,
    required this.currentXP,
    required this.requiredXP,
    this.color = AppColors.primary,
    this.isRTL = false,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentXP / requiredXP).clamp(0.0, 1.0);
    final levelText = isRTL ? 'المستوى $currentLevel' : 'Level $currentLevel';
    final xpText = isRTL ? '$currentXP / $requiredXP نقطة' : 'XP $currentXP / $requiredXP';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              levelText,
              style: const TextStyle(
                fontSize: AppSizes.fontM,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              xpText,
              style: const TextStyle(
                fontSize: AppSizes.fontS,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedLinearProgress(
          progress: progress,
          height: 10,
          color: color,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 6️⃣ COUNTDOWN TIMER CIRCULAR
// ═══════════════════════════════════════════════════════════════

class CountdownTimerCircular extends StatefulWidget {
  final int totalSeconds;
  final VoidCallback? onComplete;
  final double size;
  final Color color;

  const CountdownTimerCircular({
    super.key,
    required this.totalSeconds,
    this.onComplete,
    this.size = 80,
    this.color = AppColors.primary,
  });

  @override
  State<CountdownTimerCircular> createState() => _CountdownTimerCircularState();
}

class _CountdownTimerCircularState extends State<CountdownTimerCircular>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: widget.totalSeconds),
      vsync: this,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final remaining = widget.totalSeconds - (_controller.value * widget.totalSeconds).toInt();
        final progress = 1 - _controller.value;

        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Progress Circle
              SizedBox(
                width: widget.size,
                height: widget.size,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  valueColor: AlwaysStoppedAnimation(
                    remaining < 10 ? AppColors.error : widget.color,
                  ),
                  backgroundColor: Colors.grey.withOpacity(0.2),
                ),
              ),

              // Time Text
              Text(
                '$remaining',
                style: TextStyle(
                  fontSize: widget.size * 0.3,
                  fontWeight: FontWeight.bold,
                  color: remaining < 10 ? AppColors.error : widget.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 7️⃣ LOADING DOTS ANIMATION
// ═══════════════════════════════════════════════════════════════

class LoadingDots extends StatefulWidget {
  final Color color;
  final double size;

  const LoadingDots({
    super.key,
    this.color = AppColors.primary,
    this.size = 12,
  });

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final delay = index * 0.2;
            final value = Curves.easeInOut.transform(
              ((_controller.value - delay) % 1.0).clamp(0.0, 1.0),
            );

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.translate(
                offset: Offset(0, -10 * value),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}