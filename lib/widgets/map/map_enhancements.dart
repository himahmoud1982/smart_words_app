import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import 'glass_dialog.dart';
import '../dialogs/quest_reward_dialog.dart'; // 🆕 Imported

/// 📜 Daily Quest Model
class DailyQuest {
  final String id;
  final String titleAr;
  final String titleEn;
  final String descAr;
  final String descEn;
  final IconData icon;
  final int target;
  int current;
  final int rewardCoins;
  final Color color;

  DailyQuest({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.icon,
    required this.target,
    this.current = 0,
    required this.rewardCoins,
    required this.color,
  });

  bool get isComplete => current >= target;
  double get progress => (current / target).clamp(0.0, 1.0);
}

/// 📜 Daily Quest Widget for Map Screen
class DailyQuestWidget extends StatefulWidget {
  const DailyQuestWidget({super.key});

  @override
  State<DailyQuestWidget> createState() => _DailyQuestWidgetState();
}

class _DailyQuestWidgetState extends State<DailyQuestWidget> {
  bool _isExpanded = false;
  
  final Map<String, Map<String, dynamic>> _questUiInfo = {
    'complete_levels': {
      'titleAr': 'إكمال المستويات',
      'titleEn': 'Complete Levels',
      'descAr': 'أكمل 3 مستويات اليوم',
      'descEn': 'Complete 3 levels today',
      'icon': Icons.flag_rounded,
      'color': Colors.greenAccent,
      'reward': 50,
    },
    'perfect_levels': {
      'titleAr': 'مستويات مثالية',
      'titleEn': 'Perfect Levels',
      'descAr': 'احصل على 3 نجوم في مستوى واحد',
      'descEn': 'Get 3 stars on any level',
      'icon': Icons.star_rounded,
      'color': Colors.amber,
      'reward': 30,
    },
    'solve_puzzles': {
      'titleAr': 'حل الألغاز',
      'titleEn': 'Solve Puzzles',
      'descAr': 'حل 5 ألغاز اليوم',
      'descEn': 'Solve 5 puzzles today',
      'icon': Icons.extension_rounded,
      'color': Colors.cyanAccent,
      'reward': 20,
    },
    'use_hints': { // 🆕 New Quest UI
      'titleAr': 'استخدام تلميحات',
      'titleEn': 'Use Hints',
      'descAr': 'استخدم 2 تلميحات اليوم',
      'descEn': 'Use 2 hints today',
      'icon': Icons.lightbulb_rounded,
      'color': Colors.amber,
      'reward': 20,
    },
  };

  @override
  Widget build(BuildContext context) {
    final lp = context.watch<LanguageProvider>();
    final up = context.watch<UserProvider>();
    final dailyQuests = up.progress?.dailyQuests ?? {};
    
    // Sort quests to show incomplete ones first
    final questIds = _questUiInfo.keys.toList();
    
    int completedCount = dailyQuests.values.where((q) => q.currentProgress >= q.target).length;
    int totalReward = _questUiInfo.values.fold(0, (sum, q) => sum + (q['reward'] as int));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xF21E293B), // 0.95 opacity
            Color(0xFA0F172A), // 0.98 opacity
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0x4DFFC107), // amber with 0.3 opacity
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26FFC107), // amber with 0.15 opacity
            blurRadius: 15,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header - Always visible
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0x26FFC107), // amber 0.15
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.assignment_rounded, color: Colors.amber, size: 20),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lp.isRTL ? 'المهام اليومية' : 'Daily Quests',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '$completedCount/${_questUiInfo.length} ${lp.isRTL ? 'مكتمل' : 'completed'}',
                          style: const TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0x26FFC107), // amber 0.15
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '$totalReward',
                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white54,
                  ),
                ],
              ),
            ),
          ),
          
          // Quest List - Expandable
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _buildQuestList(lp, up, dailyQuests, questIds),
            crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestList(LanguageProvider lp, UserProvider up, Map<String, DailyQuestState> dailyQuests, List<String> questIds) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          const SizedBox(height: 10), // Replaced Divider with space to remove horizontal lines
          ...questIds.map((id) {
            final questState = dailyQuests[id];
            final uiInfo = _questUiInfo[id]!;
            return _buildQuestItem(id, questState, uiInfo, lp, up);
          }),
        ],
      ),
    );
  }

  Widget _buildQuestItem(String id, DailyQuestState? state, Map<String, dynamic> ui, LanguageProvider lp, UserProvider up) {
    if (state == null) return const SizedBox.shrink();

    final bool isComplete = state.currentProgress >= state.target;
    final bool isClaimed = state.isClaimed;
    final double progress = (state.currentProgress / state.target).clamp(0.0, 1.0);
    final Color color = ui['color'] as Color;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isComplete 
            ? color.withOpacity(0.1)
            : const Color(0x08FFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComplete 
              ? color.withOpacity(0.5)
              : Colors.white10,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(ui['icon'] as IconData, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lp.isRTL ? ui['titleAr'] : ui['titleEn'],
                  style: TextStyle(
                    color: isComplete ? color : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${state.currentProgress}/${state.target}',
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          
          if (isClaimed)
            const Icon(Icons.check_circle, color: Colors.greenAccent, size: 22)
          else if (isComplete)
            GestureDetector(
              onTap: () {
                // 🎁 Show Reward Dialog
                showDialog(
                  context: context,
                  builder: (ctx) => QuestRewardDialog(
                    title: lp.isRTL ? ui['titleAr'] : ui['titleEn'],
                    coins: ui['reward'],
                    isArabic: lp.isRTL,
                    onCollect: () {
                      up.claimQuestReward(id); // 💰 Claim logic
                      Navigator.pop(ctx); // Close dialog
                    },
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 4)],
                ),
                child: Text(
                  lp.isRTL ? 'استلام' : 'Claim',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ).animate(onPlay: (c) => c.repeat()).shimmer()
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x1AFFC107),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber, size: 12),
                  const SizedBox(width: 3),
                  Text(
                    '${ui['reward']}',
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 📍 Friend Position on Map
class FriendMapMarker extends StatelessWidget {
  final String name;
  final String avatar;
  final int level;
  final VoidCallback? onChallenge;

  const FriendMapMarker({
    super.key,
    required this.name,
    required this.avatar,
    required this.level,
    this.onChallenge,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFriendDialog(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.lightBlueAccent, width: 2),
              color: Colors.blueGrey,
              boxShadow: const [
                BoxShadow(color: Color(0x4D2196F3), blurRadius: 8), // blue 0.3
              ],
            ),
            alignment: Alignment.center,
            child: Text(avatar, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true))
     .moveY(begin: 0, end: -3, duration: 2.seconds);
  }

  void _showFriendDialog(BuildContext context) {
    final lp = context.read<LanguageProvider>();
    showDialog(
      context: context,
      builder: (ctx) => GlassDialog(
        title: name,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(avatar, style: const TextStyle(fontSize: 50)),
            const SizedBox(height: 10),
            Text(
              '${lp.isRTL ? 'المستوى' : 'Level'}: $level',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            if (onChallenge != null)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onChallenge!();
                },
                icon: const Icon(Icons.bolt),
                label: Text(lp.isRTL ? 'تحدي!' : 'Challenge!'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 🌦️ Weather Effect Widget for Map
class MapWeatherEffect extends StatelessWidget {
  final String weatherType; // 'sunny', 'rain', 'snow', 'clouds'
  
  const MapWeatherEffect({super.key, this.weatherType = 'sunny'});

  @override
  Widget build(BuildContext context) {
    switch (weatherType) {
      case 'rain':
        return _buildRainEffect();
      case 'snow':
        return _buildSnowEffect(context);
      case 'clouds':
        return _buildCloudsEffect();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildRainEffect() {
    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _RainPainter(),
        ),
      ),
    );
  }

  Widget _buildSnowEffect(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return IgnorePointer(
      child: SizedBox.expand(
        child: Stack(
          children: List.generate(30, (i) {
            return Positioned(
              left: (i * 37.0) % 400,
              top: 0,
              child: Text('❄️', style: TextStyle(fontSize: 12 + (i % 3) * 4.0))
                .animate(onPlay: (c) => c.repeat())
                .moveY(
                  begin: -50, 
                  end: screenHeight + 50,
                  duration: (3 + i % 3).seconds,
                  curve: Curves.linear,
                )
                .fadeIn(duration: 500.ms),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCloudsEffect() {
    return IgnorePointer(
      child: Positioned(
        top: 100,
        left: 0,
        right: 0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Text('☁️', style: TextStyle(fontSize: 40))
              .animate(onPlay: (c) => c.repeat())
              .moveX(begin: -100, end: 500, duration: 400.seconds), // 🐌 Slower: 400s
            const Text('☁️', style: TextStyle(fontSize: 30))
              .animate(onPlay: (c) => c.repeat())
              .moveX(begin: -50, end: 450, duration: 500.seconds), // 🐌 Slower: 500s
          ],
        ),
      ),
    );
  }
}

class _RainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Simple rain effect - could be animated with AnimationController
    final paint = Paint()
      ..color = const Color(0x4D40C4FF) // lightBlueAccent 0.3
      ..strokeWidth = 1.5;
    
    for (int i = 0; i < 100; i++) {
      final x = (i * 17.0) % size.width;
      final y = (i * 23.0) % size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 15), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
