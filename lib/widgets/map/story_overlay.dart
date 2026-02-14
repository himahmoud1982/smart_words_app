// ═══════════════════════════════════════════════════════════════
// 📖 STORY OVERLAY - تراكب القصة
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/story_model.dart';

/// Story overlay that appears when entering a new world or completing key levels
class StoryOverlay extends StatefulWidget {
  final StorySegment story;
  final VoidCallback onContinue;
  final VoidCallback? onSkip;

  const StoryOverlay({
    super.key,
    required this.story,
    required this.onContinue,
    this.onSkip,
  });

  @override
  State<StoryOverlay> createState() => _StoryOverlayState();
}

class _StoryOverlayState extends State<StoryOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _currentCharacterIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _nextCharacter() {
    if (_currentCharacterIndex < widget.story.characters.length - 1) {
      setState(() {
        _currentCharacterIndex++;
      });
    }
  }

  void _previousCharacter() {
    if (_currentCharacterIndex > 0) {
      setState(() {
        _currentCharacterIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    final currentCharacter = widget.story.characters[_currentCharacterIndex];

    return Material(
      color: Colors.black.withOpacity(0.9),
      child: SafeArea(
        child: Column(
          children: [
            // Header with chapter info
            _buildHeader(isRTL),
            
            // Story content
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Character display
                      _buildCharacterDisplay(currentCharacter),
                      const SizedBox(height: 32),
                      
                      // Story text
                      _buildStoryText(isRTL),
                      const SizedBox(height: 24),
                      
                      // Character navigation
                      if (widget.story.characters.length > 1)
                        _buildCharacterNavigation(isRTL),
                    ],
                  ),
                ),
              ),
            ),
            
            // Bottom actions
            _buildActions(isRTL),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isRTL) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withOpacity(0.3),
            Colors.blue.withOpacity(0.3),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'World ${widget.story.chapterNumber}',
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.story.getTitle(isRTL),
              style: GoogleFonts.cairo(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          if (widget.onSkip != null)
            TextButton(
              onPressed: widget.onSkip,
              child: Text(
                isRTL ? 'تخطي' : 'Skip',
                style: GoogleFonts.cairo(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCharacterDisplay(StoryCharacter character) {
    return Column(
      children: [
        // Character avatar
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Colors.purple.withOpacity(0.3),
                Colors.blue.withOpacity(0.3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Text(
              character.avatar,
              style: const TextStyle(fontSize: 60),
            ),
          ),
        ).animate(controller: _controller).scale(
          duration: 500.ms,
          curve: Curves.elasticOut,
        ),
        const SizedBox(height: 16),
        
        // Character name
        Text(
          character.getName(Directionality.of(context) == TextDirection.rtl),
          style: GoogleFonts.cairo(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ).animate(controller: _controller).fadeIn(delay: 200.ms),
        const SizedBox(height: 4),
        
        // Character role
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            character.getRole(Directionality.of(context) == TextDirection.rtl),
            style: GoogleFonts.cairo(
              fontSize: 12,
              color: Colors.white70,
              letterSpacing: 1,
            ),
          ),
        ).animate(controller: _controller).fadeIn(delay: 300.ms),
      ],
    );
  }

  Widget _buildStoryText(bool isRTL) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
      ),
      child: Text(
        widget.story.getContent(isRTL),
        style: GoogleFonts.cairo(
          fontSize: 16,
          color: Colors.white.withOpacity(0.9),
          height: 1.6,
        ),
        textAlign: TextAlign.center,
      ).animate(controller: _controller).fadeIn(delay: 400.ms),
    );
  }

  Widget _buildCharacterNavigation(bool isRTL) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Previous button
        IconButton(
          onPressed: _currentCharacterIndex > 0 ? _previousCharacter : null,
          icon: Icon(
            isRTL ? Icons.arrow_forward : Icons.arrow_back,
            color: Colors.white54,
          ),
        ),
        
        // Character indicators
        Row(
          children: List.generate(
            widget.story.characters.length,
            (index) => Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index == _currentCharacterIndex
                    ? Colors.purpleAccent
                    : Colors.white24,
              ),
            ),
          ),
        ),
        
        // Next button
        IconButton(
          onPressed: _currentCharacterIndex < widget.story.characters.length - 1
              ? _nextCharacter
              : null,
          icon: Icon(
            isRTL ? Icons.arrow_back : Icons.arrow_forward,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(bool isRTL) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.5),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: widget.onContinue,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  isRTL ? 'متابعة' : 'Continue',
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ).animate(controller: _controller).fadeIn(delay: 500.ms),
            ),
          ],
        ),
      ),
    );
  }
}

/// Story progress bar widget
class StoryProgressBar extends StatelessWidget {
  final StoryProgress progress;

  const StoryProgressBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Story Progress',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              Text(
                '${progress.completedStories}/${progress.totalStories}',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.progressPercentage,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.purpleAccent,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
