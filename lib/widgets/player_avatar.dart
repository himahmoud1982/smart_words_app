import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert'; // 🧩 Base64 Support

// ═══════════════════════════════════════════════════════════════
// 👤 PLAYER AVATAR WIDGET - عرض صور اللاعبين الحقيقية
// ═══════════════════════════════════════════════════════════════

class PlayerAvatar extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final double size;
  final bool isCurrentPlayer;
  final bool showBorder;
  final Color? borderColor;
  final VoidCallback? onTap;

  const PlayerAvatar({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    this.size = 50,
    this.isCurrentPlayer = false,
    this.showBorder = true,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: showBorder
              ? Border.all(
                  color: borderColor ?? 
                         (isCurrentPlayer ? Colors.amber : Colors.white),
                  width: isCurrentPlayer ? 3 : 2,
                )
              : null,
          boxShadow: [
            if (isCurrentPlayer)
              BoxShadow(
                color: Colors.amber.withOpacity(0.5),
                blurRadius: 15,
                spreadRadius: 2,
              )
            else
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: ClipOval(
          child: _buildAvatarContent(),
        ),
      ),
    ).animate(target: isCurrentPlayer ? 1 : 0)
     .shimmer(duration: 2.seconds, delay: 500.ms);
  }

  Widget _buildAvatarContent() {
    // إذا كان هناك رابط صورة حقيقي
    if (photoURL != null && photoURL!.isNotEmpty && photoURL!.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: photoURL!,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Colors.grey[800],
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
        errorWidget: (context, url, error) => _buildFallbackAvatar(),
      );
    }

    // 🧩 Base64 / Data URL Support
    if (photoURL != null && photoURL!.startsWith('data:image')) {
      try {
        final base64String = photoURL!.split(',').last;
        final bytes = base64Decode(base64String);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(),
        );
      } catch (e) {
        print('❌ Error decoding Base64 image: $e');
        return _buildFallbackAvatar();
      }
    }
    
    // 📂 Local File Support (Fix for local avatars)
    if (fallbackEmoji != null && (fallbackEmoji!.startsWith('/') || fallbackEmoji!.contains('\\'))) {
      try {
        final file = File(fallbackEmoji!);
        if (file.existsSync()) {
             return Image.file(
              file,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(),
            );
        }
      } catch (e) {
         print('❌ Error loading local avatar: $e');
      }
    }

    // إذا كان هناك emoji (Text)
    if (fallbackEmoji != null && fallbackEmoji!.isNotEmpty) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blue[700]!,
              Colors.purple[700]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            fallbackEmoji!,
            style: TextStyle(fontSize: size * 0.5),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    
    // الصورة الافتراضية
    return _buildFallbackAvatar();
  }

  Widget _buildFallbackAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.indigo[700]!,
            Colors.blue[700]!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: size * 0.6,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 👥 PLAYER AVATAR WITH NAME - صورة مع الاسم
// ═══════════════════════════════════════════════════════════════

class PlayerAvatarWithName extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final String name;
  final double size;
  final bool isCurrentPlayer;
  final VoidCallback? onTap;

  const PlayerAvatarWithName({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    required this.name,
    this.size = 50,
    this.isCurrentPlayer = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlayerAvatar(
            photoURL: photoURL,
            fallbackEmoji: fallbackEmoji,
            size: size,
            isCurrentPlayer: isCurrentPlayer,
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrentPlayer ? Colors.amber : Colors.white24,
                width: 1,
              ),
            ),
            child: Text(
              name,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isCurrentPlayer ? Colors.amber : Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏆 PLAYER AVATAR WITH LEVEL - صورة مع المستوى
// ═══════════════════════════════════════════════════════════════

class PlayerAvatarWithLevel extends StatelessWidget {
  final String? photoURL;
  final String? fallbackEmoji;
  final String name;
  final int level;
  final double size;
  final bool isCurrentPlayer;
  final VoidCallback? onTap;

  const PlayerAvatarWithLevel({
    super.key,
    this.photoURL,
    this.fallbackEmoji,
    required this.name,
    required this.level,
    this.size = 50,
    this.isCurrentPlayer = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerAvatar(
                photoURL: photoURL,
                fallbackEmoji: fallbackEmoji,
                size: size,
                isCurrentPlayer: isCurrentPlayer,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrentPlayer ? Colors.amber : Colors.white24,
                    width: 1,
                  ),
                ),
                child: Text(
                  name,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCurrentPlayer ? Colors.amber : Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          // Level Badge
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '$level',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 1.seconds),
          ),
        ],
      ),
    );
  }
}
