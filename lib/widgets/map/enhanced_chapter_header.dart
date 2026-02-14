// ═══════════════════════════════════════════════════════════════
// 📖 ENHANCED CHAPTER HEADER - عنوان الفصل المحسن
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/chapter_model.dart';
import '../../models/story_model.dart';
import 'story_overlay.dart';

/// Enhanced chapter header with story progress and animations
class EnhancedChapterHeader extends StatelessWidget {
  final Chapter chapter;
  final StoryProgress? storyProgress;

  const EnhancedChapterHeader({
    super.key,
    required this.chapter,
    this.storyProgress,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 20),
      child: Stack(
        children: [
          // Background with gradient
          _buildBackground(),
          
          // Decorative elements
          _buildDecorativeElements(),
          
          // Chapter info
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Story progress indicator
                if (storyProgress != null)
                  StoryProgressBar(progress: storyProgress!)
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: -0.2, end: 0),
                const SizedBox(height: 20),
                
                // Chapter number badge
                _buildChapterNumberBadge(isRTL)
                    .animate()
                    .scale(duration: 500.ms, curve: Curves.elasticOut)
                    .then()
                    .shimmer(duration: 2.seconds),
                const SizedBox(height: 24),
                
                // Chapter title with animation
                _buildChapterTitle(isRTL)
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 500.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 16),
                
                // Chapter description
                _buildChapterDescription(isRTL)
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              chapter.themeColor.withOpacity(0.3),
              chapter.themeColor.withOpacity(0.1),
              Colors.transparent,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }

  Widget _buildDecorativeElements() {
    return Stack(
      children: [
        // Left decorative icon
        Positioned(
          left: 20,
          top: 50,
          child: Icon(
            Icons.auto_stories,
            size: 40,
            color: Colors.white.withOpacity(0.2),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .moveY(begin: -5, end: 5, duration: 2.seconds),
        ),
        
        // Right decorative icon
        Positioned(
          right: 20,
          top: 50,
          child: Icon(
            Icons.explore,
            size: 40,
            color: Colors.white.withOpacity(0.2),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
              .moveY(begin: 5, end: -5, duration: 2.seconds),
        ),
        
        // Floating particles
        ...List.generate(5, (index) {
          final left = 50.0 + (index * 70.0);
          final top = 80.0 + (index * 30.0);
          final delay = index * 100;
          
          return Positioned(
            left: left,
            top: top,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: chapter.themeColor.withOpacity(0.4),
              ),
            ).animate(onPlay: (controller) => controller.repeat())
                .fadeIn(duration: 1000.ms, delay: Duration(milliseconds: delay))
                .then()
                .fadeOut(duration: 1000.ms)
                .moveY(begin: 0, end: -30, duration: 2.seconds),
          );
        }),
      ],
    );
  }

  Widget _buildChapterNumberBadge(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            chapter.themeColor,
            chapter.themeColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: chapter.themeColor.withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.public,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            isRTL ? 'العالم ${chapter.chapterNumber}' : 'World ${chapter.chapterNumber}',
            style: GoogleFonts.cairo(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterTitle(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Text(
        chapter.title.toUpperCase(),
        style: GoogleFonts.cairo(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 3,
          height: 1.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildChapterDescription(bool isRTL) {
    final stories = StoryData.getStoriesForChapter(chapter.chapterNumber);
    final completedStories = stories.where((s) => s.isCompleted).length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: chapter.themeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: chapter.themeColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book,
            color: chapter.themeColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            isRTL 
              ? '$completedStories/${stories.length} قصص مكتملة'
              : '$completedStories/${stories.length} stories completed',
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact chapter header for smaller screens
class CompactChapterHeader extends StatelessWidget {
  final Chapter chapter;
  final VoidCallback? onTap;

  const CompactChapterHeader({
    super.key,
    required this.chapter,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              chapter.themeColor.withOpacity(0.2),
              chapter.themeColor.withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: chapter.themeColor.withOpacity(0.3), width: 2),
        ),
        child: Row(
          children: [
            // Chapter icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    chapter.themeColor,
                    chapter.themeColor.withOpacity(0.7),
                  ],
                ),
              ),
              child: Center(
                child: Text(
                  '${chapter.chapterNumber}',
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Chapter info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isRTL ? 'العالم ${chapter.chapterNumber}' : 'World ${chapter.chapterNumber}',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    chapter.title,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            // Arrow indicator
            Icon(
              isRTL ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
              color: Colors.white54,
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: isRTL ? 0.3 : -0.3, end: 0);
  }
}
