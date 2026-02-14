import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../modern_widgets.dart';

// 🌧️ WEATHER OVERLAY
class WeatherOverlay extends StatelessWidget {
  final double timeModifier; // 1.0 = clear, < 1.0 = rain
  final bool lowGraphics;

  const WeatherOverlay({
    super.key,
    required this.timeModifier,
    this.lowGraphics = false,
  });

  @override
  Widget build(BuildContext context) {
    if (timeModifier >= 1.0 || lowGraphics) return const SizedBox.shrink();

    return IgnorePointer(
      child: Stack(
        children: [
          // 🌧️ Rain Effect
          ...List.generate(40, (index) => _RainDrop(
            index: index,
            speed: 1.0 + (math.Random().nextDouble() * 2),
          )),
          
          // 🌫️ Fog/Mist Effect
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.blueGrey.withOpacity(0.1),
                  Colors.transparent,
                  Colors.blueGrey.withOpacity(0.1),
                ],
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .fadeIn(duration: 3.seconds),
        ],
      ),
    );
  }
}

class _RainDrop extends StatelessWidget {
  final int index;
  final double speed;

  const _RainDrop({required this.index, required this.speed});

  @override
  Widget build(BuildContext context) {
    final random = math.Random(index);
    final startX = random.nextDouble();
    final delay = random.nextDouble() * 2;

    return Align(
      alignment: Alignment(startX * 2 - 1, -1.1),
      child: Container(
        width: 1.5,
        height: 15,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ).animate(onPlay: (c) => c.repeat())
     .moveY(
       begin: -100,
       end: 1000,
       delay: delay.seconds,
       duration: (1.5 / speed).seconds,
       curve: Curves.linear,
     );
  }
}

// 👻 GHOST INDICATOR (SHADOW RUN)
class GhostIndicator extends StatelessWidget {
  final int proTime;
  final int currentTime;
  final bool isArabic;

  const GhostIndicator({
    super.key,
    required this.proTime,
    required this.currentTime,
    this.isArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    bool isBeat = currentTime <= proTime;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isBeat ? Colors.greenAccent : Colors.white24,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.directions_run_rounded,
            color: Colors.white70,
            size: 16,
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .moveY(begin: 0, end: -3, duration: 800.ms),
          const SizedBox(width: 8),
          Text(
            isArabic ? 'هدف المحترف: ${proTime}ث' : 'Pro Ghost: ${proTime}s',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// 📜 BOUNTY CONTRACT
class BountyContract extends StatelessWidget {
  final bool isArabic;
  final String contract;

  const BountyContract({
    super.key,
    this.isArabic = true,
    required this.contract,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          const BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.assignment_turned_in_rounded, color: Colors.black87, size: 20),
          const SizedBox(width: 8),
          Text(
            isArabic ? 'عقد: $contract' : 'Bounty: $contract',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ).animate()
     .slideX(begin: 1.0, end: 0, duration: 800.ms, curve: Curves.easeOutBack)
     .shimmer(delay: 1.seconds, duration: 1.5.seconds);
  }
}

// 😎 STICKER SYSTEM
class StickerButton extends StatelessWidget {
  final Function(String) onStickerSelected;

  const StickerButton({super.key, required this.onStickerSelected});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showStickerSheet(context);
      },
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white30),
        ),
        child: const Icon(Icons.emoji_emotions_outlined, color: Colors.white, size: 24),
      ),
    );
  }

  void _showStickerSheet(BuildContext context) {
    final stickers = ['🔥', '😎', '💡', '🎉', '💪', '🧠', '⚡', '🏆', '💎', '🎨'];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
              ),
              itemCount: stickers.length,
              itemBuilder: (context, index) => GestureDetector(
                onTap: () {
                  onStickerSelected(stickers[index]);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(stickers[index], style: const TextStyle(fontSize: 30)),
                  ),
                ).animate().scale(delay: (index * 30).ms),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FloatingStickerOverlay extends StatelessWidget {
  final String sticker;
  const FloatingStickerOverlay({super.key, required this.sticker});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: Text(
            sticker,
            style: const TextStyle(fontSize: 100),
          ).animate()
           .scale(duration: 400.ms, curve: Curves.elasticOut)
           .moveY(begin: 0, end: -300, duration: 1.5.seconds, curve: Curves.easeIn)
           .fadeOut(delay: 1.seconds, duration: 500.ms),
        ),
      ),
    );
  }
}

// 🏆 VICTORY VAULT BUTTON
class VictoryVaultButton extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final VoidCallback onTap;

  final bool isArabic;

  const VictoryVaultButton({
    super.key,
    required this.progress,
    required this.onTap,
    this.isArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isReady = progress >= 1.0;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isReady ? Colors.amberAccent : Colors.white.withOpacity(0.2),
            width: 2,
          ),
          boxShadow: [
            if (isReady)
              BoxShadow(
                color: Colors.amberAccent.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white10,
                    color: isReady ? Colors.amber : Colors.cyanAccent,
                    strokeWidth: 4,
                  ),
                ),
                Icon(
                  isReady ? Icons.lock_open_rounded : Icons.lock_rounded,
                  color: isReady ? Colors.amber : Colors.white70,
                  size: 24,
                ).animate(target: isReady ? 1 : 0).shake(duration: 500.ms),
              ],
            ),
            if (isReady)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  isArabic ? 'الصندوق جاهز!' : 'VAULT READY!',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
              ),
          ],
        ),
      ),
    );
  }
}

// 🎁 VICTORY VAULT REWARD DIALOG
class VictoryVaultRewardDialog extends StatefulWidget {
  final int coins;
  final int diamonds;

  final bool isArabic;

  const VictoryVaultRewardDialog({
    super.key, 
    required this.coins, 
    required this.diamonds,
    this.isArabic = true,
  });

  @override
  State<VictoryVaultRewardDialog> createState() => _VictoryVaultRewardDialogState();
}

class _VictoryVaultRewardDialogState extends State<VictoryVaultRewardDialog> {
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(500.ms, () {
      if (mounted) setState(() => _isOpen = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo[900]!, Colors.blue[900]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isArabic ? 'خزنة النصر' : 'VICTORY VAULT',
              style: GoogleFonts.blackOpsOne(
                fontSize: 32,
                color: Colors.amberAccent,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),
            
            // 📦 The Vault Box
            Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  _isOpen ? Icons.inventory_2_outlined : Icons.inventory_2_rounded,
                  size: 140,
                  color: Colors.amber,
                ).animate(target: _isOpen ? 1 : 0)
                 .shake(duration: 800.ms)
                 .scale(begin: const Offset(1,1), end: const Offset(1.2, 1.2)),
                 
                if (_isOpen)
                  const Icon(Icons.star, size: 80, color: Colors.white)
                    .animate().scale(duration: 400.ms, curve: Curves.elasticOut).shimmer(),
              ],
            ),
            
            const SizedBox(height: 32),
            
            if (_isOpen) ...[
              Text(
                widget.isArabic ? 'جائزتك' : 'YOUR REWARD',
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
              ).animate().fadeIn(delay: 400.ms),
              
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RewardPill(icon: Icons.monetization_on, value: '+${widget.coins}', color: Colors.amber),
                  const SizedBox(width: 16),
                  _RewardPill(icon: Icons.diamond, value: '+${widget.diamonds}', color: Colors.cyanAccent),
                ],
              ).animate().slideY(begin: 0.5, end: 0, delay: 600.ms).fadeIn(),
            ],
            
            const SizedBox(height: 32),
            
            JuicyButton(
              onPressed: () => Navigator.pop(context),
              label: widget.isArabic ? 'رائع!' : 'AWESOME!',
              color: Colors.amber,
            ).animate().fadeIn(delay: 1.seconds),
          ],
        ),
      ),
    );
  }
}

class _RewardPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _RewardPill({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

