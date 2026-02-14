import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/modern_widgets.dart';
import '../../services/haptic_service.dart';

/// 🎮 Friend Challenge Widget - Displays active friend challenges on the map
/// Shows up to 3 recent friend challenges with ability to accept or decline
class FriendChallengeWidget extends StatelessWidget {
  final List<Map<String, dynamic>> challenges;
  final VoidCallback? onShowAll;

  const FriendChallengeWidget({
    super.key,
    required this.challenges,
    this.onShowAll,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    if (challenges.isEmpty) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 200,
      left: isRTL ? null : 16,
      right: isRTL ? 16 : null,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(20),
        color: Colors.deepPurple.withOpacity(0.3),
        borderColor: Colors.purpleAccent.withOpacity(0.3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purpleAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.emoji_events,
                    color: Colors.purpleAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isRTL ? 'تحديات الأصدقاء' : 'Friend Challenges',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (onShowAll != null)
                  GestureDetector(
                    onTap: onShowAll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        isRTL ? 'عرض الكل' : 'View All',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: Colors.purpleAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Challenge Cards (max 3)
            ...challenges.take(3).map((challenge) => 
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FriendChallengeCard(
                  challenge: challenge,
                  onAccept: () => _acceptChallenge(context, challenge),
                  onDecline: () => _declineChallenge(context, challenge),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().slideX(
      begin: isRTL ? 1.0 : -1.0,
      end: 0.0,
      duration: 500.ms,
      curve: Curves.easeOutCubic,
    ).fadeIn();
  }

  void _acceptChallenge(BuildContext context, Map<String, dynamic> challenge) {
    HapticService.selection();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Challenge accepted! Starting level ${challenge['level']}...',
                style: GoogleFonts.cairo(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    // Navigate to the challenge level
    // This would typically trigger navigation to the specific level
    // For now, we'll just show a notification
  }

  void _declineChallenge(BuildContext context, Map<String, dynamic> challenge) {
    HapticService.light();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.cancel, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Challenge declined',
                style: GoogleFonts.cairo(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

/// 🎴 Friend Challenge Card - Individual challenge display
class FriendChallengeCard extends StatelessWidget {
  final Map<String, dynamic> challenge;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const FriendChallengeCard({
    super.key,
    required this.challenge,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    final friendName = challenge['friendName'] ?? 'Friend';
    final friendAvatar = challenge['friendAvatar'] ?? '👤';
    final level = challenge['level'] ?? 1;
    final score = challenge['score'] ?? 0;
    final time = challenge['time'] ?? 0;
    final timestamp = challenge['timestamp'] as DateTime?;

    // Format time ago
    String timeAgo = 'Just now';
    if (timestamp != null) {
      final diff = DateTime.now().difference(timestamp);
      if (diff.inMinutes < 1) {
        timeAgo = 'Just now';
      } else if (diff.inMinutes < 60) {
        timeAgo = '${diff.inMinutes}m ago';
      } else if (diff.inHours < 24) {
        timeAgo = '${diff.inHours}h ago';
      } else {
        timeAgo = '${diff.inDays}d ago';
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.purpleAccent.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Friend Avatar
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purpleAccent.withOpacity(0.3),
                  Colors.blueAccent.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                friendAvatar,
                style: const TextStyle(fontSize: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          // Challenge Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      friendName,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Lvl $level',
                        style: GoogleFonts.cairo(
                          fontSize: 10,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.emoji_events, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Score: $score',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.timer, color: Colors.cyanAccent, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${time}s',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  timeAgo,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: Colors.white38,
                  ),
                ),
              ],
            ),
          ),
          
          // Action Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decline Button
              GestureDetector(
                onTap: onDecline,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.red,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Accept Button
              GestureDetector(
                onTap: onAccept,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.green,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 📊 Challenge Stats Widget - Shows challenge statistics
class ChallengeStatsWidget extends StatelessWidget {
  final int totalChallenges;
  final int acceptedChallenges;
  final int wonChallenges;
  final int lostChallenges;

  const ChallengeStatsWidget({
    super.key,
    required this.totalChallenges,
    required this.acceptedChallenges,
    required this.wonChallenges,
    required this.lostChallenges,
  });

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    final winRate = acceptedChallenges > 0 
        ? (wonChallenges / acceptedChallenges * 100).round() 
        : 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.purpleAccent.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Win Rate
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.trending_up, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Text(
                '$winRate%',
                style: GoogleFonts.cairo(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isRTL ? 'معدل الفوز' : 'Win Rate',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Stats Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.mail,
                label: isRTL ? 'الإجمالي' : 'Total',
                value: totalChallenges,
                color: Colors.blue,
              ),
              _buildStatItem(
                icon: Icons.check_circle,
                label: isRTL ? 'مقبول' : 'Accepted',
                value: acceptedChallenges,
                color: Colors.green,
              ),
              _buildStatItem(
                icon: Icons.emoji_events,
                label: isRTL ? 'فوز' : 'Won',
                value: wonChallenges,
                color: Colors.amber,
              ),
              _buildStatItem(
                icon: Icons.cancel,
                label: isRTL ? 'خسارة' : 'Lost',
                value: lostChallenges,
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 10,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }
}
