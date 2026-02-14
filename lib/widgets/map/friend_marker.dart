import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../player_avatar.dart';

// ═══════════════════════════════════════════════════════════════
// 👥 FRIEND MARKER - علامة الصديق على الخريطة
// ═══════════════════════════════════════════════════════════════

class FriendMarker extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final String name;
  final int level;
  final bool isAhead; // هل الصديق متقدم عن اللاعب؟
  final VoidCallback? onTap;

  const FriendMarker({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    required this.name,
    required this.level,
    this.isAhead = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar with glow effect
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: isAhead 
                      ? Colors.green.withOpacity(0.5)
                      : Colors.blue.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: PlayerAvatar(
              photoURL: photoURL,
              fallbackEmoji: fallbackEmoji,
              size: 45,
              borderColor: isAhead ? Colors.green : Colors.blue,
              showBorder: true,
            ),
          )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .moveY(begin: 0, end: -5, duration: 2.seconds, curve: Curves.easeInOut),
          
          const SizedBox(height: 8),
          
          // Name tag with level
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isAhead 
                    ? [Colors.green[700]!, Colors.green[900]!]
                    : [Colors.blue[700]!, Colors.blue[900]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name
                Text(
                  name,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(width: 6),
                
                // Level badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Text(
                    'L$level',
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Status indicator (ahead/behind)
          if (isAhead)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'متقدم',
                      style: GoogleFonts.cairo(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ).animate(onPlay: (c) => c.repeat())
               .shimmer(duration: 2.seconds),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 CURRENT PLAYER MARKER - علامة اللاعب الحالي
// ═══════════════════════════════════════════════════════════════

class CurrentPlayerMarker extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final String name;
  final VoidCallback? onTap;

  const CurrentPlayerMarker({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    required this.name,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pulsing glow effect
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.amber.withOpacity(0.6),
                      Colors.amber.withOpacity(0.0),
                    ],
                  ),
                ),
              ).animate(onPlay: (c) => c.repeat())
               .scale(
                 begin: const Offset(0.8, 0.8),
                 end: const Offset(1.2, 1.2),
                 duration: 2.seconds,
               )
               .fadeIn(duration: 1.seconds),
              
              // Avatar
              PlayerAvatar(
                photoURL: photoURL,
                fallbackEmoji: fallbackEmoji,
                size: 55,
                isCurrentPlayer: true,
                borderColor: Colors.amber,
              ),
            ],
          ),
          
          const SizedBox(height: 10),
          
          // "أنت" badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber[700]!, Colors.orange[700]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_pin_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'أنت',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .shimmer(duration: 2.seconds),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏃 ANIMATED FRIEND INDICATOR - مؤشر متحرك للصديق
// ═══════════════════════════════════════════════════════════════

class AnimatedFriendIndicator extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final String name;
  final bool isMoving; // هل الصديق يلعب الآن؟

  const AnimatedFriendIndicator({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    required this.name,
    this.isMoving = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PlayerAvatar(
          photoURL: photoURL,
          fallbackEmoji: fallbackEmoji,
          size: 40,
          borderColor: isMoving ? Colors.greenAccent : Colors.blue,
        ),
        
        // Online/Playing indicator
        if (isMoving)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: Colors.greenAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.greenAccent.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ).animate(onPlay: (c) => c.repeat())
             .scale(
               begin: const Offset(1, 1),
               end: const Offset(1.3, 1.3),
               duration: 1.seconds,
             ),
          ),
      ],
    );
  }
}
