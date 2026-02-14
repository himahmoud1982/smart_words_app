import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/arena_provider.dart';
import '../providers/user_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/modern_widgets.dart';

class ArenaScreen extends StatefulWidget {
  const ArenaScreen({super.key});

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  @override
  Widget build(BuildContext context) {
    final arenaProvider = context.watch<ArenaProvider>();
    final userProvider = context.watch<UserProvider>();
    final lp = context.watch<LanguageProvider>();
    final isRTL = lp.isRTL;

    final currentRun = arenaProvider.currentRun;
    final wins = currentRun?.currentWins ?? 0;
    final losses = currentRun?.currentLosses ?? 0;
    final isActive = arenaProvider.isInRun;

    return Scaffold(
      body: VibrantBackground(
        colors: const [Color(0xFF1A1A2E), Color(0xFF16213E)],
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, userProvider, lp),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildArenaCard(context, wins, losses, isActive, lp),
                      const SizedBox(height: 30),
                      if (!isActive)
                        _buildEntrySection(context, arenaProvider, userProvider, lp)
                      else
                        _buildActiveSection(context, arenaProvider, lp),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserProvider user, LanguageProvider lp) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            lp.isRTL ? 'الساحة' : 'ARENA',
            style: GoogleFonts.blackOpsOne(fontSize: 28, color: Colors.amber),
          ),
          Row(
            children: [
              _buildCurrencyChip(Icons.monetization_on, Colors.amber, user.currency?.coins ?? 0),
              const SizedBox(width: 8),
              _buildCurrencyChip(Icons.confirmation_num, Colors.blueAccent, user.currency?.arenaTickets ?? 0),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyChip(IconData icon, Color color, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text('$value', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildArenaCard(BuildContext context, int wins, int losses, bool isActive, LanguageProvider lp) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            lp.isRTL ? 'تحدي الانتصار' : 'VICTORY CHALLENGE',
            style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const SizedBox(height: 20),
          // Wins Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              bool isWon = index < wins;
              return Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isWon ? Colors.amber : Colors.white10,
                  shape: BoxShape.circle,
                  border: Border.all(color: isWon ? Colors.orange : Colors.white24, width: 2),
                  boxShadow: isWon ? [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 10)] : [],
                ),
                child: Icon(
                  isWon ? Icons.emoji_events : Icons.emoji_events_outlined,
                  color: isWon ? Colors.white : Colors.white24,
                ),
              ).animate(target: isWon ? 1 : 0).scale(duration: 400.ms, curve: Curves.elasticOut);
            }),
          ),
          const SizedBox(height: 10),
          Text(
            lp.isRTL ? '$wins من 5 انتصارات' : '$wins of 5 Wins',
            style: const TextStyle(color: Colors.white70),
          ),
          const Divider(height: 40, color: Colors.white10),
          // Losses/Hearts
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              bool isLost = index < losses;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(
                  isLost ? Icons.heart_broken : Icons.favorite,
                  color: isLost ? Colors.grey : Colors.redAccent,
                  size: 40,
                ).animate(target: isLost ? 1 : 0).shake(duration: 500.ms).tint(color: isLost ? Colors.black26 : Colors.redAccent),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            lp.isRTL ? 'المحاولات المتبقية' : 'Lives Remaining',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildEntrySection(BuildContext context, ArenaProvider arena, UserProvider user, LanguageProvider lp) {
    return Column(
      children: [
        Text(
          lp.isRTL ? 'اربح 5 جولات واصعد للقمة!' : 'Win 5 games to reach the Top!',
          style: const TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 20),
        JuicyButton(
          label: lp.isRTL ? 'دخول (500 عملة)' : 'Enter (500 Coins)',
          onPressed: () async {
            bool success = await arena.startRun(useTicket: false);
            if (!success && mounted) {
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(lp.isRTL ? 'رصيد غير كافٍ' : 'Not enough coins')),
               );
            }
          },
          color: Colors.greenAccent,
          icon: Icons.monetization_on,
        ),
        const SizedBox(height: 12),
        JuicyButton(
          label: lp.isRTL ? 'دخول باستخدام تذكرة' : 'Enter with Ticket',
          onPressed: () async {
            bool success = await arena.startRun(useTicket: true);
             if (!success && mounted) {
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(lp.isRTL ? 'لا توجد تذاكر!' : 'No tickets available!')),
               );
            }
          },
          color: Colors.blueAccent,
          icon: Icons.confirmation_num,
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _buildActiveSection(BuildContext context, ArenaProvider arena, LanguageProvider lp) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              const Icon(Icons.flash_on, color: Colors.amber, size: 40),
              const SizedBox(height: 10),
              Text(
                lp.isRTL ? 'أنت في الوضع القتالي!' : 'YOU ARE IN BATTLE MODE!',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              JuicyButton(
                label: lp.isRTL ? 'العب الآن' : 'PLAY NOW',
                onPressed: () {
                   // Navigate to Battle Screen
                   // For now, let's assume we go to Multiplayer Screen or directly start a match
                   Navigator.pushNamed(context, '/multiplayer');
                },
                color: Colors.amber,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => arena.endRun(),
          child: Text(
            lp.isRTL ? 'إنهاء التحدي (للمطورين)' : 'Force End (Debug)',
            style: const TextStyle(color: Colors.white24),
          ),
        ),
      ],
    ).animate().fadeIn().scale();
  }
}
