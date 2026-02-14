// lib/widgets/shimmer_loading.dart
import 'package:flutter/material.dart';
import '../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// ✨ SHIMMER LOADING EFFECT
// ═══════════════════════════════════════════════════════════════

class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final Color baseColor;
  final Color highlightColor;
  final Duration duration;

  const ShimmerLoading({
    super.key,
    required this.child,
    this.isLoading = true,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
              stops: [
                _animation.value - 1,
                _animation.value,
                _animation.value + 1,
              ],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎴 SKELETON CARD - جاهز للاستخدام
// ═══════════════════════════════════════════════════════════════

class SkeletonCard extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonCard({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: borderRadius ?? BorderRadius.circular(12),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📝 SKELETON TEXT LINE
// ═══════════════════════════════════════════════════════════════

class SkeletonLine extends StatelessWidget {
  final double width;
  final double height;

  const SkeletonLine({
    super.key,
    this.width = double.infinity,
    this.height = 16,
  });

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(height / 2),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎮 GAME CARD SKELETON - مثال للاستخدام
// ═══════════════════════════════════════════════════════════════

class GameCardSkeleton extends StatelessWidget {
  const GameCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Skeleton
            Center(
              child: SkeletonCard(
                width: 60,
                height: 60,
                borderRadius: BorderRadius.circular(30),
              ),
            ),

            const SizedBox(height: AppSizes.paddingM),

            // Title Skeleton
            const SkeletonLine(width: 120, height: 20),

            const SizedBox(height: AppSizes.paddingS),

            // Subtitle Skeleton
            const SkeletonLine(width: 80, height: 14),

            const SizedBox(height: AppSizes.paddingM),

            // Button Skeleton
            const SkeletonCard(
              width: double.infinity,
              height: 40,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📱 HOME SCREEN SKELETON - مثال كامل
// ═══════════════════════════════════════════════════════════════

class HomeScreenSkeleton extends StatelessWidget {
  const HomeScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            children: [
              // User Info Card Skeleton
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  child: Row(
                    children: [
                      // Avatar
                      SkeletonCard(
                        width: 60,
                        height: 60,
                        borderRadius: BorderRadius.circular(30),
                      ),

                      const SizedBox(width: AppSizes.paddingM),

                      // User Info
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLine(width: 120, height: 20),
                            SizedBox(height: 8),
                            SkeletonLine(width: 80, height: 14),
                          ],
                        ),
                      ),

                      // Score
                      const SkeletonLine(width: 60, height: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.paddingL),

              // Currency Row Skeleton
              const Row(
                children: [
                  Expanded(child: SkeletonCard(width: 100, height: 80)),
                  SizedBox(width: AppSizes.paddingM),
                  Expanded(child: SkeletonCard(width: 100, height: 80)),
                  SizedBox(width: AppSizes.paddingM),
                  Expanded(child: SkeletonCard(width: 100, height: 80)),
                ],
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // Play Button Skeleton
              const SkeletonCard(
                width: double.infinity,
                height: 120,
              ),

              const SizedBox(height: AppSizes.paddingL),

              // Quick Actions Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSizes.paddingM,
                  crossAxisSpacing: AppSizes.paddingM,
                  children: const [
                    GameCardSkeleton(),
                    GameCardSkeleton(),
                    GameCardSkeleton(),
                    GameCardSkeleton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔄 PULSE ANIMATION - للأزرار والعناصر التفاعلية
// ═══════════════════════════════════════════════════════════════

class PulseAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double minScale;
  final double maxScale;

  const PulseAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.minScale = 0.95,
    this.maxScale = 1.05,
  });

  @override
  State<PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: widget.child,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ✨ FADE IN ANIMATION - للعناصر عند الظهور
// ═══════════════════════════════════════════════════════════════

class FadeInAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset? slideOffset;

  const FadeInAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.delay = Duration.zero,
    this.slideOffset,
  });

  @override
  State<FadeInAnimation> createState() => _FadeInAnimationState();
}

class _FadeInAnimationState extends State<FadeInAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  Animation<Offset>? _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    if (widget.slideOffset != null) {
      _slideAnimation = Tween<Offset>(
        begin: widget.slideOffset!,
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
    }

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget result = FadeTransition(
      opacity: _fadeAnimation,
      child: widget.child,
    );

    if (_slideAnimation != null) {
      result = SlideTransition(
        position: _slideAnimation!,
        child: result,
      );
    }

    return result;
  }
}