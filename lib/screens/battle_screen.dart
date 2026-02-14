import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/language_provider.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../widgets/modern_widgets.dart';
import 'gameplay/battle_game_screen.dart';

class BattleScreen extends StatefulWidget {
  final String matchId;
  final String opponentId; // Added
  final String playerName;
  final String opponentName;
  final String? playerAvatar;
  final String? opponentAvatar;

  const BattleScreen({
    super.key,
    required this.matchId,
    required this.opponentId, // Added
    required this.playerName,
    required this.opponentName,
    this.playerAvatar,
    this.opponentAvatar,
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen> {
  @override
  void initState() {
    super.initState();
    // Start game after intro animation
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BattleGameScreen(
              matchId: widget.matchId,
              opponentId: widget.opponentId, // Pass ID
              opponentName: widget.opponentName,
              playerAvatar: widget.playerAvatar,
              opponentAvatar: widget.opponentAvatar,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: Directionality(
        textDirection: lp.isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: VibrantBackground(
          colors: const [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF01579B)],
          child: Stack(
            children: [
            // VS Text Background
            Center(
              child: Opacity(
                opacity: 0.1,
                child: Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 300,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ).animate().scale(duration: 2.seconds, begin: const Offset(0.5, 0.5), end: const Offset(1, 1)),
            ),

            Column(
              children: [
                const SizedBox(height: 60),
                _buildPhaseHeader(lp),
                const Spacer(),
                _buildVersusSection(lp),
                const Spacer(),
                _buildMatchInfo(lp),
                const SizedBox(height: 40),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildPhaseHeader(LanguageProvider lp) {
    return Column(
      children: [
        Text(
          lp.isRTL ? 'اكتشاف المعركة' : 'BATTLE REVEALED',
          style: const TextStyle(
            color: Colors.white70,
            letterSpacing: 4,
            fontWeight: FontWeight.bold,
          ),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: -1),
        const SizedBox(height: 10),
        Container(
          height: 2,
          width: 100,
          color: Colors.amber,
        ).animate().scaleX(delay: 700.ms),
      ],
    );
  }

  Widget _buildVersusSection(LanguageProvider lp) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Player
        _buildAvatar(widget.playerName, widget.playerAvatar, isLeft: true, lp: lp)
            .animate()
            .slideX(begin: -1, duration: 800.ms, curve: Curves.easeOutBack),

        // VS Logo
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Colors.amber, Colors.orange],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black45,
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Text(
            'VS',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ).animate()
         .scale(delay: 1.seconds, duration: 500.ms, begin: const Offset(0, 0), end: const Offset(1, 1))
         .shimmer(delay: 1.5.seconds, duration: 2.seconds),

        // Opponent
        _buildAvatar(widget.opponentName, widget.opponentAvatar, isLeft: false, lp: lp)
            .animate()
            .slideX(begin: 1, duration: 800.ms, curve: Curves.easeOutBack),
      ],
    );
  }

  Widget _buildAvatar(String name, String? avatarUrl, {required bool isLeft, required LanguageProvider lp}) {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: isLeft ? Colors.blue.withOpacity(0.5) : Colors.red.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: CircleAvatar(
            backgroundColor: Colors.white24,
            child: avatarUrl != null
                ? ClipOval(child: Image.network(avatarUrl, fit: BoxFit.cover))
                : const Icon(Icons.person, size: 60, color: Colors.white),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          isLeft ? (lp.isRTL ? 'أنت' : 'YOU') : (lp.isRTL ? 'المنافس' : 'CHALLENGER'),
          style: TextStyle(
            color: isLeft ? Colors.blueAccent : Colors.redAccent,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _buildMatchInfo(LanguageProvider lp) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      color: Colors.black.withOpacity(0.3),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_outlined, color: Colors.amber, size: 20),
              const SizedBox(width: 10),
              Text(
                lp.isRTL ? 'الوقت المحدد: 60 ثانية' : 'TIME LIMIT: 60s',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            lp.isRTL ? 'جائزة الفوز: +100 ذهب' : 'WIN REWARD: +100 COINS',
            style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 2.seconds).slideY(begin: 0.5);
  }
}
