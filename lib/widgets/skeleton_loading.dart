import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
    ).animate(onPlay: (c) => c.repeat())
     .shimmer(
       duration: 1500.ms,
       color: Colors.white.withOpacity(0.2),
     );
  }
}

class SkeletonLevelNode extends StatelessWidget {
  const SkeletonLevelNode({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SkeletonLoader(width: 80, height: 80, borderRadius: BorderRadius.all(Radius.circular(40))),
          const SizedBox(height: 8),
          const SkeletonLoader(width: 40, height: 16),
        ],
      ),
    );
  }
}
