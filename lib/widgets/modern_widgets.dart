// lib/widgets/modern_widgets.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/theme_provider.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../services/haptic_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🪟 GLASSMORPHISM CARD - بطاقة زجاجية عصرية
// ═══════════════════════════════════════════════════════════════

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? borderColor;
  final Color? color;
  final bool hasShadow;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 15,
    this.opacity = 0.9,
    this.borderRadius,
    this.padding,
    this.margin,
    this.borderColor,
    this.color,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    // 🚀 Performance Optimization: Disable expensive blur on low graphics devices
    final lowGraphics = context.watch<ThemeProvider>().lowGraphicsMode;
    
    final content = Container(
      padding: padding ?? const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: (color ?? Colors.white).withOpacity(opacity),
        borderRadius: borderRadius ?? BorderRadius.circular(25),
        border: Border.all(
          color: borderColor ?? Colors.white.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: child,
    );

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(25),
        boxShadow: hasShadow && !lowGraphics // Disable shadow on low graphics too
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(25),
        child: lowGraphics 
          ? content 
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: content,
            ),
      ),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: card);
    }
    return card;
  }
}

// ═══════════════════════════════════════════════════════════════
// 🌈 VIBRANT BACKGROUND - خلفية ملونة حيوية
// ═══════════════════════════════════════════════════════════════

class VibrantBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;

  const VibrantBackground({
    super.key,
    required this.child,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors ?? AppColors.bgGradient,
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ❤️ ANIMATED HEARTS ROW - قلوب متحركة أنيقة
// ═══════════════════════════════════════════════════════════════

class AnimatedHeartsRow extends StatefulWidget {
  final int current;
  final int max;
  final double size;

  const AnimatedHeartsRow({
    super.key,
    required this.current,
    required this.max,
    this.size = 18,
  });

  @override
  State<AnimatedHeartsRow> createState() => _AnimatedHeartsRowState();
}

class _AnimatedHeartsRowState extends State<AnimatedHeartsRow>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _scaleAnimations;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _controllers = List.generate(
      widget.max,
      (index) => AnimationController(
        duration: Duration(milliseconds: 300 + (index * 100)),
        vsync: this,
      ),
    );

    _scaleAnimations = _controllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.elasticOut),
      );
    }).toList();

    // Animate hearts sequentially
    for (int i = 0; i < widget.max; i++) {
      Future.delayed(Duration(milliseconds: i * 100), () {
        if (mounted) _controllers[i].forward();
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.max, (index) {
        final isFilled = index < widget.current;
        return ScaleTransition(
          scale: _scaleAnimations[index],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              isFilled ? Icons.favorite : Icons.favorite_border,
              size: widget.size,
              color: isFilled 
                  ? AppColors.energy 
                  : AppColors.energy.withOpacity(0.3),
            ),
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔘 BOUNCE BUTTON - زر بتأثير النبض
// ═══════════════════════════════════════════════════════════════

class BounceButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double scaleDown;

  const BounceButton({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleDown = 0.95,
  });

  @override
  State<BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<BounceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleDown,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    HapticService.selection(); // Added haptic
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎆 ANIMATED GRADIENT BACKGROUND - خلفية متحركة
// ═══════════════════════════════════════════════════════════════

class AnimatedGradientBackground extends StatefulWidget {
  final Widget child;
  final List<Color>? colors;
  final Duration duration;

  const AnimatedGradientBackground({
    super.key,
    required this.child,
    this.colors,
    this.duration = const Duration(seconds: 5),
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  final List<List<Color>> _gradients = [
    [const Color(0xFFF5F7FA), const Color(0xFFE4E9F2)],
    [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
    [const Color(0xFFFCE4EC), const Color(0xFFF8BBD9)],
    [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB)],
  ];

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % _gradients.length;
          });
          _controller.forward(from: 0);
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    if (themeProvider.lowGraphicsMode) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: widget.colors ?? _gradients[_currentIndex],
          ),
        ),
        child: widget.child,
      );
    }

    final nextIndex = (_currentIndex + 1) % _gradients.length;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(
                  _gradients[_currentIndex][0],
                  _gradients[nextIndex][0],
                  _controller.value,
                )!,
                Color.lerp(
                  _gradients[_currentIndex][1],
                  _gradients[nextIndex][1],
                  _controller.value,
                )!,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🌟 GLOW ICON - أيقونة متوهجة
// ═══════════════════════════════════════════════════════════════

class GlowIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final double glowRadius;

  const GlowIcon({
    super.key,
    required this.icon,
    this.size = 24,
    this.color = AppColors.primary,
    this.glowRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: glowRadius,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(icon, size: size, color: color),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 💫 COLORED SHADOW CARD - بطاقة بظل ملون
// ═══════════════════════════════════════════════════════════════

class ColoredShadowCard extends StatelessWidget {
  final Widget child;
  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  const ColoredShadowCard({
    super.key,
    required this.child,
    this.shadowColor = AppColors.primary,
    this.shadowBlur = 20,
    this.shadowOffset = const Offset(0, 8),
    this.borderRadius,
    this.padding,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.3),
            blurRadius: shadowBlur,
            offset: shadowOffset,
          ),
        ],
      ),
      child: child,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 MODERN CURRENCY DISPLAY - عرض عملات عصري
// ═══════════════════════════════════════════════════════════════

class ModernCurrencyDisplay extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isCompact;

  const ModernCurrencyDisplay({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredShadowCard(
      shadowColor: color,
      shadowBlur: 15,
      padding: EdgeInsets.all(isCompact ? AppSizes.paddingS : AppSizes.paddingM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlowIcon(icon: icon, color: color, size: isCompact ? 20 : 28),
          SizedBox(height: isCompact ? 4 : 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isCompact ? AppSizes.fontM : AppSizes.fontL,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (!isCompact) ...[
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: AppSizes.fontXS,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class JuicyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final IconData? icon;
  final double? width;

  const JuicyButton({
    super.key,
    required this.label,
    this.onPressed,
    this.color,
    this.icon,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? AppColors.primary;

    return Semantics(
      label: label,
      button: true,
      child: BounceButton(
        onTap: onPressed ?? () {},
        child: Container(
          width: width ?? double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                buttonColor.withOpacity(0.8),
                buttonColor,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.3),
                offset: const Offset(0, -4),
                blurRadius: 0,
                spreadRadius: -2,
              ),
              BoxShadow(
                color: buttonColor.withOpacity(0.5),
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 24),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// ═══════════════════════════════════════════════════════════════
// 🛑 INSUFFICIENT RESOURCES DIALOG - تنبيه نقص الموارد
// ═══════════════════════════════════════════════════════════════

class InsufficientResourcesDialog extends StatelessWidget {
  final bool isHearts; // true for Hearts, false for Coins
  final String title;
  final String message;
  final String shopButtonLabel;
  final String cancelButtonLabel;

  final VoidCallback? onShopTap;

  const InsufficientResourcesDialog({
    super.key,
    required this.isHearts,
    required this.title,
    required this.message,
    required this.shopButtonLabel,
    required this.cancelButtonLabel,
    this.onShopTap,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 💔 Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isHearts ? AppColors.energy : AppColors.coin).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isHearts ? Icons.favorite_rounded : Icons.monetization_on_rounded,
                size: 60,
                color: isHearts ? AppColors.energy : AppColors.coin,
              ).animate(onPlay: (c) => c.repeat(reverse: true))
               .scale(duration: 600.ms, begin: const Offset(1, 1), end: const Offset(1.1, 1.1)),
            ),
            
            const SizedBox(height: AppSizes.paddingM),
            
            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSizes.paddingXL),

            // 🛒 Go to Shop Button
            JuicyButton(
              label: shopButtonLabel,
              icon: Icons.shopping_cart_rounded,
              color: AppColors.primary,
              onPressed: () {
                if (onShopTap != null) {
                  onShopTap!();
                } else {
                  Navigator.pop(context); // Close dialog
                  // Standard navigation if no custom callback provided
                  Navigator.pushNamed(context, '/shop');
                }
              },
            ),

            const SizedBox(height: AppSizes.paddingM),

            // ❌ Cancel Button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                cancelButtonLabel,
                style: GoogleFonts.cairo(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ❓ MODERN CONFIRM DIALOG - حوار تأكيد عصري
// ═══════════════════════════════════════════════════════════════

class ModernConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onConfirm;
  final VoidCallback? onCancel;

  const ModernConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    this.onCancel,
    this.icon = Icons.help_outline_rounded,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ❓ Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: iconColor),
            ),
            
            const SizedBox(height: AppSizes.paddingM),
            
            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Message
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: AppSizes.paddingXL),

            // ✅ Confirm Button
            JuicyButton(
              label: confirmLabel,
              icon: Icons.check_rounded,
              color: iconColor,
              onPressed: () {
                Navigator.pop(context);
                onConfirm();
              },
            ),

            const SizedBox(height: AppSizes.paddingM),

            // ❌ Cancel Button
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (onCancel != null) onCancel!();
              },
              child: Text(
                cancelLabel,
                style: GoogleFonts.cairo(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// ═══════════════════════════════════════════════════════════════
// ⏱️ MATCH COUNTDOWN - عداد بدء المباراة
// ═══════════════════════════════════════════════════════════════

class MatchCountdown extends StatefulWidget {
  final VoidCallback onFinished;

  const MatchCountdown({super.key, required this.onFinished});

  @override
  State<MatchCountdown> createState() => _MatchCountdownState();
}

class _MatchCountdownState extends State<MatchCountdown> {
  int _count = 3;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() async {
    for (int i = 3; i > 0; i--) {
      if (!mounted) return;
      setState(() => _count = i);
      await Future.delayed(const Duration(milliseconds: 600)); // ⚡ Speed up
    }
    if (!mounted) return;
    
    // Final "GO!" state
    setState(() => _count = 0); 
    await Future.delayed(const Duration(milliseconds: 600)); // ⚡ Speed up
    
    if (mounted) {
      setState(() => _isVisible = false);
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final label = _count == 0 ? 'GO!' : '$_count';
    final color = _count == 0 ? AppColors.success : AppColors.primary;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 120,
            fontWeight: FontWeight.w900,
            color: color,
            shadows: [
              const Shadow(color: Colors.black26, offset: Offset(0, 10), blurRadius: 20),
            ],
          ),
        ).animate(key: ValueKey(_count))
         .scale(duration: 400.ms, begin: const Offset(0.5, 0.5), end: const Offset(1, 1), curve: Curves.easeOutBack)
         .fadeIn(duration: 200.ms)
         .then(delay: 400.ms)
         .fadeOut(duration: 200.ms),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🍬 JUICY SNACKBAR - إشعار منبثق عصري
// ═══════════════════════════════════════════════════════════════

class JuicySnackBar {
  static void show(
    BuildContext context, {
    required String message,
    Color? color,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    final themeColor = color ?? AppColors.primary;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height * 0.05,
          left: 20,
          right: 20,
        ),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [themeColor, themeColor.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: themeColor.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 28)
                    .animate(onPlay: (c) => c.repeat())
                    .shimmer(duration: 2.seconds),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ).animate().slideY(begin: 1.0, end: 0, duration: 500.ms, curve: Curves.easeOutBack),
      ),
    );
  }
}
