import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/language_provider.dart';
import '../services/social_service.dart';
import '../utils/constants.dart';
import '../widgets/modern_widgets.dart';
import '../widgets/matchmaking_radar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'gameplay/battle_game_screen.dart'; // Correct Import
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';

class MultiplayerScreen extends StatefulWidget {
  const MultiplayerScreen({super.key});

  @override
  State<MultiplayerScreen> createState() => _MultiplayerScreenState();
}

class _MultiplayerScreenState extends State<MultiplayerScreen> {
  final SocialService _social = SocialService();
  bool _isSearching = false;
  String? _matchId;
  String? _opponentName;
  int _tipIndex = 0;
  Timer? _matchmakingTimer;
  int _countdownSeconds = 30;
  
  // Quick Challenge State
  String _currentChallengeWord = "";
  String _scrambledChallenge = "";
  final TextEditingController _challengeController = TextEditingController();
  bool _challengeSolved = false;

  final List<String> _challengeWords = ["APPLE", "BRAIN", "SMART", "WORLD", "GAMES", "FLUTTER"];

  final List<String> _tipsAr = [
    "الكلمات الطويلة تمنحك نقاطاً أكثر!",
    "استخدم التلميحات بذكاء في الأوقات الحرجة.",
    "السرعة هي مفتاح الفوز في التحدي المباشر.",
    "هل تعلم؟ يمكنك تغيير لغة اللعبة من الإعدادات.",
  ];

  final List<String> _tipsEn = [
    "Longer words give you more points!",
    "Use hints wisely during critical moments.",
    "Speed is the key to winning Live Challenges.",
    "Did you know? You can change the game language in settings.",
  ];

  @override
  void initState() {
    super.initState();
    _startTipTimer();
    _generateNewChallenge();
  }

  void _generateNewChallenge() {
    final random = (DateTime.now().millisecondsSinceEpoch % _challengeWords.length).toInt();
    String word = _challengeWords[random];
    List<String> letters = word.split('')..shuffle();
    setState(() {
      _currentChallengeWord = word;
      _scrambledChallenge = letters.join(' - ');
      _challengeController.clear();
      _challengeSolved = false;
    });
  }

  void _startTipTimer() {
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isSearching) {
        setState(() {
          _tipIndex = (_tipIndex + 1) % _tipsAr.length;
        });
        _startTipTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final up = Provider.of<UserProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          lp.isRTL ? 'تحدي مباشر' : 'Live Challenge',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.greenAccent,
                      shape: BoxShape.circle,
                    ),
                  ).animate(onPlay: (c) => c.repeat()).fade(duration: 1.seconds),
                  const SizedBox(width: 8),
                  StreamBuilder<int>(
                    stream: _social.getLivePlayersCount(),
                    builder: (context, snapshot) {
                      final count = snapshot.data ?? 0;
                      // Display count + baseline to make game feel active
                      final displayCount = count;
                      return Text(
                        lp.isRTL ? '$displayCount متصل' : '$displayCount Live',
                        style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: VibrantBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            child: GlassCard(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: _isSearching
                    ? _buildMatchmakingUI(lp)
                    : _buildStartUI(lp, up),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStartUI(LanguageProvider lp, UserProvider up) {
    return Column(
      key: const ValueKey('start'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const GlowIcon(
          icon: Icons.bolt_rounded,
          size: 80,
          color: Colors.amber,
          glowRadius: 15,
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
        const SizedBox(height: 20),
        _buildLeagueBadge(),
        const SizedBox(height: 10),
        Text(
          lp.isRTL ? 'مستعد للمواجهة؟' : 'Ready for Battle?',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          lp.isRTL
              ? 'تحدى لاعبين آخرين وأثبت مهارتك في بناء الكلمات'
              : 'Challenge others and prove your word-building skills',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 40),
        JuicyButton(
          label: lp.isRTL ? 'ابحث عن خصم' : 'Find Opponent',
          onPressed: () => _startMatchmaking(up),
          icon: Icons.search_rounded,
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildMatchmakingUI(LanguageProvider lp) {
    return SingleChildScrollView(
      child: Column(
        key: const ValueKey('searching'),
        mainAxisSize: MainAxisSize.min,
        children: [
        MatchmakingRadar(size: 160),
        const SizedBox(height: 30),
          Text(
            lp.isRTL ? 'جاري البحث عن خصم مناسب...' : 'Finding a worthy opponent...',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ).animate(onPlay: (c) => c.repeat()).fade(duration: 1.seconds),
          const SizedBox(height: 20),
          _buildMiniChallenge(lp),
          const SizedBox(height: 30),
          _buildTipSection(lp),
          const SizedBox(height: 30),
          TextButton.icon(
            onPressed: _cancelMatchmaking,
            icon: const Icon(Icons.close_rounded, color: Colors.redAccent),
            label: Text(
              lp.isRTL ? 'إلغاء البحث' : 'Cancel Search',
              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipSection(LanguageProvider lp) {
    final tip = lp.isRTL ? _tipsAr[_tipIndex] : _tipsEn[_tipIndex];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    ).animate(key: ValueKey(_tipIndex)).fadeIn().slideX(begin: 0.1, end: 0);
  }

  Widget _buildLeagueBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.amber.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events, color: Colors.amber, size: 16),
          const SizedBox(width: 6),
          const Text(
            'GOLD LEAGUE',
            style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ).animate().scale(delay: 500.ms);
  }

  Widget _buildMiniChallenge(LanguageProvider lp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lp.isRTL ? 'تحدي سريع: رتب الكلمة' : 'Quick Task: Unscramble',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
              ),
              if (_challengeSolved)
                Icon(Icons.check_circle, color: Colors.green, size: 20).animate().scale(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _scrambledChallenge,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2, color: AppColors.primary),
          ),
          const SizedBox(height: 15),
          if (!_challengeSolved)
            TextField(
              controller: _challengeController,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: lp.isRTL ? 'اكتب الحل هنا...' : 'Type answer...',
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
              onChanged: (val) {
                if (val.toUpperCase() == _currentChallengeWord) {
                  setState(() {
                    _challengeSolved = true;
                  });
                  Future.delayed(const Duration(seconds: 2), _generateNewChallenge);
                }
              },
            )
          else
            Text(
              lp.isRTL ? 'أحسنت! +1 ذهب' : 'Correct! +1 Coin',
              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ).animate().fadeIn().scale(),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2);
  }

  Widget _buildCountdownUI(LanguageProvider lp) {
    return Column(
      children: [
        Text(
          "00:${_countdownSeconds.toString().padLeft(2, '0')}",
          style: GoogleFonts.blackOpsOne(
            fontSize: 40,
            color: _countdownSeconds <= 5 ? Colors.redAccent : Colors.amber,
          ),
        ),
        Text(
          lp.isRTL ? 'الوقت المتبقي للعثور على لاعب' : 'Time remaining to find player',
          style: const TextStyle(fontSize: 10, color: Colors.white60),
        ),
      ],
    ).animate(target: _countdownSeconds <= 3 ? 1 : 0).shake(hz: 8, duration: 200.ms);
  }

  Future<void> _startMatchmaking(UserProvider up) async {
    setState(() {
      _isSearching = true;
      _tipIndex = 0;
      _challengeSolved = false;
      _countdownSeconds = 30; // START with 30s
    });
    _startTipTimer();
    final lp = context.read<LanguageProvider>();
    // Single call to start timer
    _startBotFallbackTimer(up, lp);
    
    // Listen for match status updates immediately
    final matchSubscription = _social.listenForMatch(up.user!.uid).listen((snapshot) {
      if (mounted && snapshot.exists && snapshot.data() != null) {
          final data = snapshot.data() as Map<String, dynamic>;
          if (data['status'] == 'matched' && _isSearching) {
            _onMatchFound(
              up, 
              data['matchId'], 
              data['opponentId'] ?? 'opp',
              data['opponentName'],
              data['opponentAvatar'] 
            );
          }
      }
    });

    // For now, ensuring we don't have multiple listeners is handled by _isSearching check and internal state
    
    final myElo = up.progress?.eloRating ?? 1000;
    final matchData = await _social.findMatch(up.user!.uid, up.profile!.username, up.profile!.avatar, myElo);
    
    if (matchData != null && mounted) {
      // Instant Match Found as Guest
      _onMatchFound(
        up, 
        matchData['matchId'], 
        matchData['opponentId'], 
        matchData['opponentName'], 
        matchData['opponentAvatar']
      );
    }
    // If matchData is null, we are "waiting" (Guest mode or simply waiting for Host), so listener stays active
    // The listener on the matchmaking document will trigger when a host is found.
  }

  void _startBotFallbackTimer(UserProvider up, LanguageProvider lp) {
    _matchmakingTimer?.cancel();
    _matchmakingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _isSearching) {
        setState(() {
          if (_countdownSeconds > 0) {
            _countdownSeconds--;
          } else {
            timer.cancel();
            _showBotTransitionSnackbar(lp);
            // Critical: Remove user from Firestore queue so others don't try to match with them
            _social.cancelMatchmaking(up.user!.uid);
            _onMatchFound(up, "bot_match_${DateTime.now().millisecondsSinceEpoch}", "bot", "SmartBot 🤖", null);
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _showBotTransitionSnackbar(LanguageProvider lp) {
    JuicySnackBar.show(
      context,
      message: lp.isRTL ? 'لم يتم العثور على لاعب، يتم تحويلك للمنافسة مع البوت...' : 'No player found, switching to Bot competition...',
      icon: Icons.smart_toy_rounded,
      color: Colors.blueAccent,
    );
  }

  void _onMatchFound(UserProvider up, String mid, String opId, String opName, String? opAvatar) {
    _matchmakingTimer?.cancel();
    if (mounted && _isSearching) {
      setState(() {
        _matchId = mid;
        _opponentName = opName;
        _isSearching = false;
      });
      _navigateToBattle(up, mid, opId, opName, opAvatar);
    }
  }

  void _navigateToBattle(UserProvider up, String matchId, String opponentId, String opponentName, String? opponentAvatar) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BattleGameScreen( // Use new screen
          matchId: matchId,
          opponentId: opponentId, 
          opponentName: opponentName,
          // My params
          playerAvatar: up.profile?.avatar,
          // Opponent avatar (Pass to screen)
          opponentAvatar: opponentAvatar, 
        ),
      ),
    );
  }

  void _cancelMatchmaking() {
    final up = context.read<UserProvider>();
    _matchmakingTimer?.cancel();
    _social.cancelMatchmaking(up.user!.uid);
    setState(() => _isSearching = false);
  }

  @override
  void dispose() {
    _matchmakingTimer?.cancel();
    _challengeController.dispose();
    super.dispose();
  }
}
