import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/dialogs/game_failure_dialog.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import '../../providers/language_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/config_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/puzzle_model.dart';
import '../../models/level_model.dart';
import '../../utils/constants.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/progress_indicators.dart';
import '../../widgets/modern_widgets.dart';
import '../../widgets/save_me_dialog.dart';
import '../../widgets/combo_overlay.dart'; // Added this import
import '../../widgets/gameplay/wave_progress_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import '../shop_screen.dart';
import '../../services/haptic_service.dart';
import '../../utils/game_utils.dart';
import '../../widgets/dialogs/game_result_dialog.dart';
import '../../widgets/gameplay/advanced_game_widgets.dart'; // 🔄 Added this import

// ═══════════════════════════════════════════════════════════════
// 🎮 ANAGRAM SCREEN
// ═══════════════════════════════════════════════════════════════

class AnagramScreen extends StatefulWidget {
  final String language;
  final GameLevel? level;
  final String difficulty;
  final bool isDangerPath;
  final double weatherModifier;
  final int? ghostTime;

  AnagramScreen({
    super.key,
    required this.language,
    this.level,
    String? difficulty,
    this.isDangerPath = false,
    this.weatherModifier = 1.0,
    this.ghostTime,
    @Deprecated('Use level object instead') int? levelNumber,
  }) : difficulty = level?.difficulty ?? difficulty ?? GameConstants.diffEasy;

  @override
  State<AnagramScreen> createState() => _AnagramScreenState();
}

class _AnagramScreenState extends State<AnagramScreen> {
  final GlobalKey<_AnswerInputState> _answerInputKey = GlobalKey<_AnswerInputState>();
  final GlobalKey _walletKey = GlobalKey();
  // 🔑 Keys for keyboard letters
  final Map<int, GlobalKey> _keyboardKeys = {};
  int _pendingLettersCount = 0; // ⚡ Track in-flight letters to prevent race conditions
  late ConfettiController _confettiController;
  bool _isLoading = true;
  bool _showCountdown = true;
  bool _isInteractionEnabled = false;
  bool _isDialogShowing = false; // 🛑 Flag to prevent duplicate dialogs
  bool _hasShownSuccessDialog = false; // 🛡️ Prevents dialog loops
  bool _canPop = false; // 🔓 Allow pop when handling next level/exit
  int _shakeTrigger = 0; // ⚡ Trigger for screen shake
  String _lastComboMessage = ''; // Track last message to prevent duplicates
  String? _activeSticker; // 😎 For social stickers

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _initializeGame();
    _setSystemUI();
  }

  void _setSystemUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light, 
      systemNavigationBarColor: Colors.transparent,
    ));
  }

  Future<void> _initializeGame() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (mounted && !_isLoading) setState(() => _isLoading = true);

    // Add listener for state changes
    gameProvider.addListener(_onGameStateChanged);

    // Use energy
    final hasEnergy = await userProvider.useHeart();
    if (!hasEnergy) {
      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        final resumed = await GameUtils.showResourceDialog(
          context: context,
          isHearts: true,
          userProvider: userProvider,
          lang: lang,
          walletKey: _walletKey,
          screenName: 'anagram',
        );
        if (resumed && mounted) {
          setState(() => _isLoading = true); // ✨ Show loader immediately
          _initializeGame(); // 🔄 Re-trigger
          return;
        }
        if (mounted) Navigator.pop(context);
      }
      return;
    }

    // Get time limit (still needed for random games)
    final timeLimit = configProvider.getTimeLimit(widget.difficulty);

    // Start game
    bool success;
    if (widget.level != null) {
      success = await gameProvider.startLevel(
        context: context,
        level: widget.level!,
        language: widget.language,
        isDangerPath: widget.isDangerPath,
        weatherModifier: widget.weatherModifier,
        proGhostTime: widget.ghostTime,
      );
    } else {
      // Fallback for random/home games if no level provided
      success = await gameProvider.startGame(
        language: widget.language,
        type: GameConstants.puzzleTypeAnagram,
        difficulty: widget.difficulty,
        context: context, // Pass context for config
        timeLimit: timeLimit > 0 ? timeLimit : null,
      );
    }

    if (success) {
      gameProvider.pauseGame(); // ⏸️ Pause while countdown is active
      
      // 🔄 Show resume message if applicable
      if (gameProvider.resumedFromSession && mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          JuicySnackBar.show(
            context,
            message: lang.isRTL 
                ? 'استكمال من اللغز رقم ${gameProvider.currentWaveIndex + 1}...' 
                : 'Resuming from Question ${gameProvider.currentWaveIndex + 1}...',
            icon: Icons.restore_rounded,
            color: Colors.blueAccent,
          );
        });
      }
    }

    if (!success && mounted) {
      Navigator.pop(context);
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(lang.t('no_puzzles') ?? 'No more puzzles available.')),
      );
      return;
    }

    setState(() {
      _isLoading = false;
      _showCountdown = true;
      _isInteractionEnabled = false;
      _hasShownSuccessDialog = false; // 🔄 Reset for new game
    });
  }

  void _onCountdownFinished() {
    setState(() {
      _showCountdown = false;
      _isInteractionEnabled = true;
    });
    // Start game timer if any
    Provider.of<GameProvider>(context, listen: false).resumeTimer();
  }

   void _onGameStateChanged() async {
    if (!mounted) return;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    // 🔴 Handle Failure
    if (gameProvider.gameState == GameState.failed && !_isDialogShowing) {
      setState(() => _isInteractionEnabled = false); // 🛑 Disable inputs immediately
      _isDialogShowing = true; // 🛑 Prevents duplicates
      // Show save me if it's the first failure for this puzzle (can be time or attempts)
      if (gameProvider.saveCount < 1) {
        _showSaveMeDialog();
      } else {
        _showFailureDialog();
      }
    } 
    // 🟢 Handle Success
    else if (gameProvider.gameState == GameState.completed && !_hasShownSuccessDialog) {
      _hasShownSuccessDialog = true; // ✅ Mark as shown instantly
      _isDialogShowing = true;
      _confettiController.play();

      // 🗺️ Record Level Completion
      if (widget.level != null) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        // Simple star logic: 3 stars if < 30s, 2 if < 60s, else 1
        int stars = 1;
        if (gameProvider.timeElapsed < 30) stars = 3;
        else if (gameProvider.timeElapsed < 60) stars = 2;

        await userProvider.completeLevel(
          levelNumber: widget.level!.levelNumber,
          stars: stars,
          score: gameProvider.currentScore,
          timeInSeconds: gameProvider.totalLevelTime, // ⏱️ Use cumulative level time
        );

        // 💾 CRITICAL: Save progress explicitly for saga mode
        await gameProvider.saveProgress();
        print('✅ Anagram: Progress saved explicitly');

        // 🧹 Session Management: Clear session ONLY after successful completion save
        await gameProvider.clearActiveSession();

        // 🔔 Notification
        NotificationService().showLevelCompleted(
          levelNumber: widget.level!.levelNumber,
          score: gameProvider.currentScore,
          timeInSeconds: gameProvider.totalLevelTime, // ⏱️ Use cumulative level time
          isArabic: Provider.of<LanguageProvider>(context, listen: false).isRTL,
        );
      }

      // 🏆 Show Result Dialog (Applicable for both Saga and Random modes)
      _showSuccessDialog();
    }
    // 🌊 Handle Wave Transition
    else if (gameProvider.gameState == GameState.waveCompleted) {
      _showWaveSuccessOverlay();
    }

    // ✨ Handle Combo Visuals
    if (gameProvider.comboMessage.isNotEmpty && gameProvider.comboMessage != _lastComboMessage) {
      setState(() {
        _lastComboMessage = gameProvider.comboMessage;
        _shakeTrigger++; // Shake screen
      });
      // _showComboText(gameProvider.comboMessage); // Removed this line
      
      // Reset message in provider after showing it
      Future.delayed(2.seconds, () => gameProvider.resetComboMessage());
    }
  }

  // Removed _showComboText method as it's replaced by ComboOverlay
  // void _showComboText(String text) {
  //   final overlay = Overlay.of(context);
  //   late OverlayEntry entry;

  //   entry = OverlayEntry(
  //     builder: (context) => Center(
  //       child: Material(
  //         color: Colors.transparent,
  //         child: Text(
  //           text,
  //           style: GoogleFonts.cairo(
  //             fontSize: 48,
  //             fontWeight: FontWeight.w900,
  //             color: Colors.amber,
  //             shadows: [
  //               const Shadow(color: Colors.black45, blurRadius: 10, offset: Offset(2, 2)),
  //             ],
  //           ),
  //         ).animate()
  //          .scale(duration: 400.ms, curve: Curves.elasticOut)
  //          .fadeOut(delay: 1.seconds, duration: 500.ms),
  //       ),
  //     ),
  //   );

  //   overlay.insert(entry);
  //   Future.delayed(2.seconds, () => entry.remove());
  // }

  Future<void> _loadNextPuzzle() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    setState(() {
      _isLoading = true;
      _isInteractionEnabled = true; // 🔓 CRITICAL: Re-enable interaction for next puzzle
    });

    // Reset local state for next puzzle
    _pendingLettersCount = 0;
    _answerInputKey.currentState?.reset();
    _hasShownSuccessDialog = false; // 🔓 Very Important: Reset for next puzzle
    _isDialogShowing = false; 

    // ⚡ INSTANT TRANSITION: Check if we have more puzzles already buffered
    if (gameProvider.hasMoreWaves) {
      gameProvider.nextWave(); // Already increments index and starts timer
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    // Fallback: Load new batch if queue is empty
    final success = await gameProvider.startGame(
      language: widget.language,
      type: GameConstants.puzzleTypeAnagram,
      difficulty: widget.difficulty,
      context: context,
      timeLimit: gameProvider.timeLimit,
    );

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(lang.t('no_puzzles') ?? 'No more puzzles available.')),
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  // ✈️ FLIGHT ANIMATION LOGIC
  void _triggerFlightAnimation(String letter, GlobalKey sourceKey) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final puzzle = gameProvider.currentPuzzle as AnagramPuzzle?;
    if (puzzle == null) return;

    // ⚡ Rapid Typing Fix: Calculate index based on current length + pending count
    final targetIndex = gameProvider.userInput.length + _pendingLettersCount;

    // Prevent flying more letters than the word length
    if (targetIndex >= puzzle.word.length) return;

    final targetKey = _answerInputKey.currentState?._slotKeys[targetIndex];
    if (targetKey == null) return;

    final RenderBox? sourceBox = sourceKey.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? targetBox = targetKey.currentContext?.findRenderObject() as RenderBox?;

    if (sourceBox == null || targetBox == null) return;

    // Increment pending count immediately
    setState(() => _pendingLettersCount++);

    // ⚡ FIX: Add letter immediately so validation works even if animation is flying
    gameProvider.addLetter(letter);

    final Offset startPos = sourceBox.localToGlobal(Offset.zero);
    final Offset endPos = targetBox.localToGlobal(Offset.zero);

    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _FlightLetter(
        letter: letter,
        start: startPos,
        end: endPos,
        onComplete: () {
          if (entry.mounted) entry.remove();

          if (mounted) {
            // Only decrement pending count, letter is already added
            setState(() => _pendingLettersCount--);
          }
        },
      ),
    );

    overlay.insert(entry);
  }




  void _triggerCoinLossAnimation() {
    final RenderBox? walletBox = _walletKey.currentContext?.findRenderObject() as RenderBox?;
    if (walletBox == null) return;

    final Offset walletCenter = walletBox.localToGlobal(walletBox.size.center(Offset.zero));
    final overlay = Overlay.of(context);

    // Spawn 10 particles
    for (int i = 0; i < 10; i++) {
      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (context) => _CoinParticle(
          startPos: walletCenter,
          onComplete: () {
            if (entry.mounted) entry.remove();
          },
        ),
      );
      overlay.insert(entry);
    }
  }

  void _showWaveSuccessOverlay() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final theme = Theme.of(context);
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    // 🔊 Effect Sound
    AudioService().playSuccess(); 
    HapticService.light();

    entry = OverlayEntry(
      builder: (context) => Material(
        color: Colors.transparent,
        child: Container(
          color: Colors.black.withOpacity(0.3), // Darken background slightly
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🌟 Animated Icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.greenAccent.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      )
                    ]
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.green, size: 60)
                ).animate()
                 .scale(duration: 400.ms, curve: Curves.elasticOut)
                 .shimmer(delay: 200.ms, duration: 1000.ms),

                const SizedBox(height: 24),

                // 📝 Encouraging Text
                Text(
                  lang.isRTL ? 'ممتاز! اللغز التالي...' : 'Great! Next Puzzle...',
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 2)),
                    ],
                  ),
                ).animate()
                 .slideY(begin: 0.5, end: 0, duration: 400.ms, curve: Curves.easeOutBack)
                 .fadeIn(duration: 300.ms),
                 
                const SizedBox(height: 8),
                
                // 🪙 Coin Hint (Visual Only)
                // Text(
                //   '+10', // Just a visual indicator of progress
                //   style: GoogleFonts.cairo(
                //     fontSize: 20, 
                //     fontWeight: FontWeight.bold,
                //     color: Colors.amberAccent
                //   ),
                // ).animate().fadeIn(delay: 200.ms).moveY(begin: 0, end: -20, duration: 800.ms),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    // Auto-remove after 1.2s (slightly faster than 1.5s to keep flow)
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (entry.mounted) entry.remove();
    });
  }

void _showSaveMeDialog() {
  final gameProvider = Provider.of<GameProvider>(context, listen: false);
  final userProvider = Provider.of<UserProvider>(context, listen: false);
  final adService = AdService();

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => SaveMeDialog(
      gemCost: 100,
      onExit: () {
        if (mounted) {
          Navigator.pop(context);
          _showFailureDialog(); // Dialog showing flag stays true
        }
      },
    ),
  );
}

  @override
  void dispose() {
    _confettiController.dispose();
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.removeListener(_onGameStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final languageProvider = Provider.of<LanguageProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);
    final puzzle = gameProvider.currentPuzzle as AnagramPuzzle?;

    // 🚀 Performance Optimization: Centralized state selection
    final currentHearts = context.select<UserProvider, int>((p) => p.energy?.currentHearts ?? 0);
    final currentCoins = context.select<UserProvider, int>((p) => p.currency?.coins ?? 0);

    if (puzzle == null) {
      return const Scaffold(
        body: Center(child: Text('Error loading puzzle')),
      );
    }

    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final shouldPop = await _onBackPressed();
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
        body: ComboOverlay(
          child: VibrantBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                  final themeProvider = context.read<ThemeProvider>();
                  
                  return Stack(
                    children: [
                      // Puzzle Content and Body
                      // Wrap in SingleChildScrollView to handle overflow
                      Positioned.fill(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSizes.paddingL),
                          child: Column(
                            children: [
                              const SizedBox(height: 190), // 📏 Reduced spacing as requested for better balance

                              // Hint Card (Glass)
                              _buildJuicyHintCard(puzzle.hint),

                              const SizedBox(height: AppSizes.paddingXL),

                              // Answer Input (White Glass Cards)
                              _AnswerInput(
                                key: _answerInputKey,
                                targetLength: puzzle.word.length,
                              ),

                              const SizedBox(height: AppSizes.paddingXL),

                              // Letter Keyboard
                              _LetterKeyboard(
                                letters: puzzle.scrambled.split(''),
                                letterKeys: _keyboardKeys,
                                onLetterTap: (letter, key) {
                                  if (!_isInteractionEnabled) return;
                                  audioService.playTap();
                                  GameUtils.triggerHaptic(light: true);
                                  _triggerFlightAnimation(letter, key);
                                },
                              ),

                              const SizedBox(height: AppSizes.paddingXL * 1.5),

                              // Action Buttons
                              _ActionButtons(
                                onSubmit: _submitAnswer,
                                onHint: _useHint,
                                onSkip: _skipPuzzle,
                              ),

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ).animate(target: _shakeTrigger.toDouble())
                       .shake(duration: 400.ms, hz: 10, curve: Curves.easeInOut),

                      // 🔴 RED PULSE OVERLAY (Time Urgency) - Disabled in Low Graphics
                      if (gameProvider.hasTimeLimit && gameProvider.timeRemaining < 10 && !themeProvider.lowGraphicsMode)
                        IgnorePointer(
                          child: Container(
                            color: Colors.red.withOpacity(0.1),
                          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                           .fadeIn(duration: 800.ms),
                        ),

                      // 🌦️ WEATHER OVERLAY
                      WeatherOverlay(
                        timeModifier: gameProvider.timeModifier,
                        lowGraphics: themeProvider.lowGraphicsMode,
                      ),

                      // 😎 FLOATING STICKER
                      if (_activeSticker != null)
                        FloatingStickerOverlay(sticker: _activeSticker!),

                    // 💎 MODERN UNIFIED HEADER
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Column(
                            children: [
                              // 1. Top Navigation Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Semantics(
                                    label: languageProvider.isRTL ? 'إغلاق' : 'Close',
                                    button: true,
                                    child: _HeaderActionCircle(
                                      icon: Icons.close_rounded,
                                      onTap: () => _onBackPressed(),
                                      color: Colors.white,
                                    ),
                                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),

                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(30),
                                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                                    ),
                                      child: Text(
                                        languageProvider.t('anagram_title'),
                                        style: GoogleFonts.cairo(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                  ).animate().fadeIn().slideY(begin: -0.5, end: 0),

                                  Semantics(
                                    label: languageProvider.isRTL ? 'مساعدة' : 'Help',
                                    button: true,
                                    child: _HeaderActionCircle(
                                      icon: Icons.help_outline_rounded,
                                      onTap: _useHint,
                                      color: AppColors.coin,
                                    ),
                                  ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                                ],
                              ),

                              // 👻 GHOST INDICATOR & BOUNTY
                              if (gameProvider.isShadowRun || gameProvider.isDangerPath)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (gameProvider.isShadowRun)
                                        GhostIndicator(
                                          proTime: gameProvider.ghostTime!,
                                          currentTime: gameProvider.timeElapsed,
                                          isArabic: languageProvider.isRTL,
                                        ).animate().fadeIn().slideX(begin: -0.5, end: 0),
                                      
                                      if (gameProvider.isShadowRun && gameProvider.isDangerPath)
                                        const SizedBox(width: 8),

                                      if (gameProvider.isDangerPath)
                                        BountyContract(
                                          isArabic: languageProvider.isRTL,
                                          contract: languageProvider.isRTL ? 'نقاط مضاعفة بلا تلميحات' : '2x Points - No Hints',
                                        ),
                                    ],
                                  ),
                                ),

                              const SizedBox(height: 12),

                              // 2. Beautiful Stats Bar (Glass)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    // Timer
                                    if (gameProvider.hasTimeLimit)
                                      Semantics(
                                        label: languageProvider.isRTL ? 'الوقت المتبقي' : 'Time Remaining',
                                        child: _StatPill(
                                          icon: Icons.timer_outlined,
                                          value: '${gameProvider.timeRemaining}s',
                                          color: gameProvider.timeRemaining < 10 ? Colors.redAccent : Colors.white,
                                        ),
                                      ),

                                    // ❤️ Global Energy (Hearts)
                                    Semantics(
                                      label: languageProvider.isRTL ? 'الطاقة' : 'Energy',
                                      child: _StatPill(
                                        icon: Icons.favorite_rounded,
                                        value: '$currentHearts',
                                        color: Colors.redAccent,
                                      ),
                                    ),

                                    // Attempts (Lives/Tries)
                                    if (gameProvider.maxAttempts > 0)
                                      Semantics(
                                        label: languageProvider.isRTL ? 'المحاولات المتبقية' : 'Attempts Remaining',
                                        child: _StatPill(
                                          icon: Icons.repeat_rounded,
                                          value: '${gameProvider.maxAttempts - gameProvider.attempts}',
                                          color: Colors.orangeAccent,
                                        ),
                                      ),

                                    // Score
                                    Semantics(
                                      label: languageProvider.isRTL ? 'النقاط' : 'Score',
                                      child: _StatPill(
                                        icon: Icons.stars_rounded,
                                        value: '${gameProvider.currentScore}',
                                        color: AppColors.coin,
                                      ),
                                    ),

                                    // 💰 Wallet Balance
                                    Semantics(
                                      label: languageProvider.isRTL ? 'الرصيد' : 'Balance',
                                      child: _StatPill(
                                        key: _walletKey,
                                        icon: Icons.account_balance_wallet_rounded,
                                        value: '$currentCoins',
                                        color: Colors.amber,
                                      ),
                                    ),

                                      // Hints Left
                                    _StatPill(
                                      icon: Icons.lightbulb_rounded,
                                      value: '${gameProvider.hintsUsed}',
                                      color: Colors.cyanAccent,
                                    ),

                                    // 😎 STICKER BUTTON
                                    StickerButton(
                                      onStickerSelected: (sticker) {
                                        setState(() => _activeSticker = sticker);
                                        Future.delayed(2.seconds, () {
                                          if (mounted) setState(() => _activeSticker = null);
                                        });
                                      },
                                    ).animate().scale(delay: 400.ms),
                                  ],
                                ),
                              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                              
                              if (widget.level != null) ...[
                                const SizedBox(height: 12),
                                WaveProgressBar(
                                  currentWave: gameProvider.currentWave,
                                  totalWaves: gameProvider.totalWaves,
                                ).animate().fadeIn(delay: 300.ms),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                      // ✨ Confetti Overlay - Disabled in Low Graphics
                      if (!context.read<ThemeProvider>().lowGraphicsMode)
                        Align(
                          alignment: Alignment.topCenter,
                          child: ConfettiWidget(
                            confettiController: _confettiController,
                            blastDirection: math.pi / 2, // Downwards
                            maxBlastForce: 5,
                            minBlastForce: 2,
                            emissionFrequency: 0.05,
                            numberOfParticles: 20,
                            gravity: 0.1,
                          ),
                        ),

                    // ⏱️ MATCH START COUNTDOWN
                    if (_showCountdown)
                      Positioned.fill(
                        child: IgnorePointer( // ⚡ Allow taps to pass to Home/Close buttons
                          child: Container(
                            color: Colors.black26,
                            child: MatchCountdown(onFinished: _onCountdownFinished),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildJuicyHintCard(String hint) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: AppColors.glassWhite,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: AppColors.info),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Text(
              hint,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontM,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Future<bool> _onBackPressed() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    // ⏸️ Pause while dialog is visible
    gameProvider.pauseGame();

    final shouldPop = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.t('exit_game')),
        content: Text(languageProvider.t('exit_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(languageProvider.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(languageProvider.t('exit')),
          ),
        ],
      ),
    );

    if (shouldPop == true) {
      await gameProvider.saveProgress(); // 💾 Save progress before exiting
      gameProvider.endGame();
    } else {
      // 🎮 Resume if user cancelled
      gameProvider.resumeTimer();
    }

    return shouldPop ?? false;
  }

  Future<void> _submitAnswer() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    final result = await gameProvider.submitAnswer();

    if (!mounted) return;

    if (result == ValidationResult.correct) {
      _confettiController.play();
      await audioService.playCorrect();

      if (gameProvider.hasMoreWaves) {
        // 🛑 REMOVED AUTOMATIC TRANSITION: Wait for player or standard flow without pop
        // The game should stay on screen until player interacts or dialog shows.
        return;
      }

      // 🏆 Final Reward and session cleanup
      await userProvider.addCoins(gameProvider.currentScore);
      await audioService.playCoin();
      
      // Note: _showSuccessDialog() is now handled by _onGameStateChanged listener
      // to avoid duplication and ensure consistent flow.
    } else {
      await audioService.playWrong();
      _answerInputKey.currentState?._shake();
      
      // 🔴 RED FLASH EFFECT
      if (mounted) {
        showDialog(
          context: context,
          barrierColor: Colors.red.withOpacity(0.3),
          barrierDismissible: false,
          builder: (context) {
            Future.delayed(150.ms, () => Navigator.pop(context));
            return const SizedBox.shrink();
          },
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageProvider.t('wrong')),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameResultDialog(
        isLevelMode: widget.level != null,
        onNextLevel: () {
          Future.microtask(() {
            if (!mounted) return;
            final screenContext = this.context;
            Navigator.of(context, rootNavigator: true).pop(); // Close dialog
            if (screenContext.mounted) {
              Navigator.of(screenContext).pop('next_level'); 
            }
          });
        },
        onNextPuzzle: () async {
            Navigator.of(context, rootNavigator: true).pop();
            final adService = AdService();
            if (adService.shouldShowInterstitialAd()) {
              await adService.showInterstitialAd();
            }
            if (mounted) {
              setState(() => _isDialogShowing = false);
            }
            _loadNextPuzzle();
        },
        onMap: () {
            // Dialog pops itself in GameResultDialog.onMap
            Future.delayed(const Duration(milliseconds: 100), () {
               if(mounted) Navigator.of(this.context).pop(); // Close screen (Back to Map)
            });
        },
        onHome: () {
            Navigator.of(context, rootNavigator: true).pop(); // Close dialog
            Future.delayed(const Duration(milliseconds: 100), () {
               if(mounted) Navigator.of(this.context).popUntil((route) => route.isFirst); 
            });
        },
      ),
    );
  }

  Widget _buildJuicyScoreRow(String label, int points, Color color, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            '${points >= 0 && !isTotal ? '+' : ''}$points',
            style: GoogleFonts.cairo(
              fontSize: isTotal ? 22 : 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _useHint() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // 🚩 Danger Path Restriction: No hints
    if (widget.isDangerPath) {
      JuicySnackBar.show(
        context,
        message: languageProvider.isRTL ? 'لا يسمح بالتلميحات في مسار الخطر!' : 'No hints allowed on danger paths!',
        icon: Icons.block_rounded,
        color: Colors.redAccent,
      );
      return;
    }

    // ⏸️ Pause
    gameProvider.pauseGame();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModernConfirmDialog(
        title: languageProvider.isRTL ? 'استخدام تلميح' : 'Use Hint',
        message: languageProvider.isRTL 
            ? 'هل تريد استخدام تلميح مقابل ${configProvider.hintCost} عملة؟'
            : 'Do you want to use a hint for ${configProvider.hintCost} coins?',
        confirmLabel: languageProvider.isRTL ? 'استخدام' : 'Use',
        cancelLabel: languageProvider.isRTL ? 'إلغاء' : 'Cancel',
        icon: Icons.lightbulb_rounded,
        iconColor: AppColors.coin,
        onCancel: () {
          gameProvider.resumeTimer(); // 🎮 Resume
        },
        onConfirm: () async {
          print('🐛 DEBUG: Hint Confirmed');
          if (userProvider.canAfford(coins: configProvider.hintCost)) {
            await userProvider.useHint(configProvider.hintCost);
            
            // 💡 Professional Hint
            print('🐛 DEBUG: Calling useHintProfessional');
            final hintResult = gameProvider.useHintProfessional();
            print('🐛 DEBUG: hintResult type: ${hintResult?['type']}');
            
            gameProvider.resumeTimer(); // 🎮 Resume
            _triggerHaptic(light: true);
            
            if (hintResult != null && hintResult['type'] == 'error') {
               // Show error (Danger Path restriction)
               JuicySnackBar.show(
                 context,
                 message: hintResult['text'],
                 icon: Icons.warning_amber_rounded,
                 color: Colors.redAccent,
               );
            } else if (hintResult != null && hintResult['type'] == 'letter') {
              // ✨ Professional Reveal Animation
              final index = hintResult['index'] as int;
              print('🐛 DEBUG: Visualizing hint at index $index');
              _triggerHaptic(light: true);
              
              // Trigger a small "highlight" on the slot
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(languageProvider.isRTL ? 'تم كشف حرف (لاحظ المربع الملون)!' : 'Letter Revealed (Check the highlighted slot)!'),
                  duration: const Duration(seconds: 4), // 🕒 Longer duration
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            } else if (hintResult != null && hintResult['type'] == 'text') {
              // Fallback to text hint
              JuicySnackBar.show(
                context,
                message: hintResult['text'],
                icon: Icons.lightbulb_rounded,
                color: AppColors.info,
                duration: const Duration(seconds: 6), // 🕒 Much longer for reading
              );
            }
          } else {
             _showOutOfCoinsDialog(cost: configProvider.hintCost);
          }
        },
      ),
    );
  }


  Future<void> _skipPuzzle() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // 🚩 Danger Path Restriction: No skips
    if (widget.isDangerPath) {
      JuicySnackBar.show(
        context,
        message: languageProvider.isRTL ? 'لا يسمح بالتخطي في مسار الخطر!' : 'No skips allowed on danger paths!',
        icon: Icons.block_rounded,
        color: Colors.redAccent,
      );
      return;
    }

    // ⏸️ Pause
    gameProvider.pauseGame();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModernConfirmDialog(
        title: languageProvider.isRTL ? 'تخطي اللغز' : 'Skip Puzzle',
        message: languageProvider.isRTL 
            ? 'هل تريد تخطي هذا اللغز مقابل ${configProvider.skipCost} عملة؟'
            : 'Do you want to skip this puzzle for ${configProvider.skipCost} coins?',
        confirmLabel: languageProvider.isRTL ? 'تخطي' : 'Skip',
        cancelLabel: languageProvider.isRTL ? 'إلغاء' : 'Cancel',
        icon: Icons.skip_next_rounded,
        iconColor: AppColors.primary,
        onCancel: () {
          gameProvider.resumeTimer(); // 🎮 Resume
        },
        onConfirm: () async {
          if (userProvider.canAfford(coins: configProvider.skipCost)) {
            await userProvider.spendCoins(configProvider.skipCost);
            await userProvider.recordPuzzleSkipped();
            gameProvider.skipPuzzle();
            _loadNextPuzzle();
            // _initializeGame will handle new state/timer
          } else {
            _showOutOfCoinsDialog(cost: configProvider.skipCost);
          }
        },
      ),
    );
  }

  void _showOutOfCoinsDialog({int? cost}) async {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    // ⏸️ Ensure paused
    gameProvider.pauseGame();

    await GameUtils.showResourceDialog(
      context: context,
      isHearts: false,
      userProvider: userProvider,
      lang: lang,
      cost: cost,
      walletKey: _walletKey,
      screenName: 'anagram',
    );

    // 🎮 Resume regardless of result (since dialog closed)
    if (mounted) {
      gameProvider.resumeTimer();
    }
  }

  Future<void> _triggerHaptic({bool light = false}) async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: light ? 10 : 15);
    } else {
      if (light) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }
  }
  void _showFailureDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameFailureDialog(
        isDangerPath: widget.isDangerPath,
        onRetry: () {
          Navigator.pop(context);
          _loadNextPuzzle();
        },
        onMap: () {
          Navigator.pop(context); // Close dialog
          Navigator.pop(context, 'level_failed'); // Back to map
        },
        onHome: () => Navigator.popUntil(context, (route) => route.isFirst),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎨 HEADER HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _HeaderActionCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _HeaderActionCircle({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _StatPill({
    super.key,
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(
          value,
          style: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔤 SCRAMBLED LETTER TILES
// ═══════════════════════════════════════════════════════════════

class _ScrambledLetterTiles extends StatelessWidget {
  final String scrambled;

  const _ScrambledLetterTiles({required this.scrambled});

  @override
  Widget build(BuildContext context) {
    final letters = scrambled.split('');
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: letters.asMap().entries.map((entry) {
        final index = entry.key;
        final letter = entry.value;

        return Semantics(
          label: 'Letter $letter',
          button: true,
          child: Container(
            width: 55,
            height: 65,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                letter,
                style: GoogleFonts.cairo(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ).animate().scale(
          duration: 400.ms,
          delay: (index * 50).ms,
          curve: Curves.elasticOut,
        ).fadeIn(
          duration: 400.ms,
          delay: (index * 50).ms,
        );
      }).toList().cast<Widget>(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ✍️ ANSWER INPUT (Grid Style)
// ═══════════════════════════════════════════════════════════════

class _AnswerInput extends StatefulWidget {
  final int targetLength;

  const _AnswerInput({super.key, required this.targetLength});

  @override
  State<_AnswerInput> createState() => _AnswerInputState();
}

class _AnswerInputState extends State<_AnswerInput> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  // 🔑 Keys for slots
  final List<GlobalKey> _slotKeys = [];

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0.0, end: 40.0) // Increased intensity
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);
        
    _shakeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _shakeController.reset();
      }
    });

    // Initialize slot keys
    _slotKeys.addAll(List.generate(widget.targetLength, (index) => GlobalKey()));
  }

  @override
  void didUpdateWidget(_AnswerInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetLength != widget.targetLength) {
      setState(() {
        _slotKeys.clear();
        _slotKeys.addAll(List.generate(widget.targetLength, (index) => GlobalKey()));
      });
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _shake() {
    _shakeController.forward(from: 0);
  }

  void reset() {
    setState(() {
      _slotKeys.clear();
      _slotKeys.addAll(List.generate(widget.targetLength, (index) => GlobalKey()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final userInput = gameProvider.userInput;

    // Listen for wrong answer to shake
    // Note: In a real app, you might want to trigger this via a dedicated event
    // but here we'll simplify and just check if attempts increased
    
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value * ( (userInput.length % 2 == 0) ? 1 : -1 ), 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(widget.targetLength, (index) {
              final letter = index < userInput.length ? userInput[index] : '';
              final isHinted = gameProvider.hintedIndex == index;

              return Container(
                key: _slotKeys[index],
                width: 45,
                height: 55,
                decoration: BoxDecoration(
                  color: isHinted ? Colors.amber.withOpacity(0.3) : AppColors.glassWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isHinted ? Colors.orange : (letter.isNotEmpty ? AppColors.primary : Colors.grey.withOpacity(0.2)),
                    width: isHinted ? 3.5 : 2,
                  ),
                  boxShadow: [
                    if (isHinted)
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.4),
                        blurRadius: 15,
                        spreadRadius: 2,
                      )
                    else 
                      BoxShadow(
                        color: (letter.isNotEmpty ? AppColors.primary : Colors.black).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: GoogleFonts.cairo(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isHinted ? Colors.orange[900] : AppColors.textPrimary,
                    ),
                  ),
                ),
              ).animate(target: isHinted ? 1 : 0)
               .shimmer(duration: 1200.ms, color: Colors.white.withOpacity(0.6))
               .scale(begin: const Offset(1,1), end: const Offset(1.15, 1.15), duration: 600.ms, curve: Curves.elasticOut)
               .then()
               .animate(onPlay: (c) => isHinted ? c.repeat(reverse: true) : c.stop())
               .scale(begin: const Offset(1,1), end: const Offset(1.05, 1.05), duration: 800.ms);
            }),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ⌨️ LETTER KEYBOARD
// ═══════════════════════════════════════════════════════════════

class _LetterKeyboard extends StatelessWidget {
  final List<String> letters;
  final Map<int, GlobalKey> letterKeys;
  final Function(String, GlobalKey) onLetterTap;

  const _LetterKeyboard({
    required this.letters,
    required this.letterKeys,
    required this.onLetterTap,
  });

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        ...letters.asMap().entries.map((entry) {
          final index = entry.key;
          final letter = entry.value;
          final key = letterKeys.putIfAbsent(index, () => GlobalKey());

          return BounceButton(
            key: key,
            onTap: () => onLetterTap(letter, key),
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF817AFF), Color(0xFF6C63FF)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  letter,
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
        
        // 🔴 Delete Button
        BounceButton(
          onTap: () {
             audioService.playTap();
             gameProvider.removeLetter();
          },
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: AppColors.error.withOpacity(0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.backspace_rounded, color: Colors.white, size: 28),
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 ACTION BUTTONS
// ═══════════════════════════════════════════════════════════════

class _ActionButtons extends StatelessWidget {
  final VoidCallback onSubmit;
  final VoidCallback onHint;
  final VoidCallback onSkip;

  const _ActionButtons({
    required this.onSubmit,
    required this.onHint,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);

    final isInteractionLocked = !gameProvider.isPlaying || !gameProvider.isTimerRunning && gameProvider.hasTimeLimit && gameProvider.timeRemaining <= 0;

    return Column(
      children: [
        JuicyButton(
          label: languageProvider.t('submit'),
          onPressed: (gameProvider.isPlaying && gameProvider.userInput.isNotEmpty) ? onSubmit : null,
          color: AppColors.success,
        ),
        const SizedBox(height: AppSizes.paddingL),
        Row(
          children: [
            Expanded(
              child: JuicyButton(
                label: '${languageProvider.t('hint')} (${configProvider.hintCost}💰)',
                onPressed: gameProvider.isPlaying ? onHint : null,
                color: AppColors.primary,
                icon: Icons.lightbulb_outline,
              ),
            ),
            const SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: JuicyButton(
                label: '${languageProvider.t('skip')} (${configProvider.skipCost}💰)',
                onPressed: gameProvider.isPlaying ? onSkip : null,
                color: AppColors.accent,
                icon: Icons.skip_next,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ✈️ FLIGHT LETTER WIDGET
class _FlightLetter extends StatefulWidget {
  final String letter;
  final Offset start;
  final Offset end;
  final VoidCallback onComplete;

  const _FlightLetter({
    required this.letter,
    required this.start,
    required this.end,
    required this.onComplete,
  });

  @override
  State<_FlightLetter> createState() => _FlightLetterState();
}

class _FlightLetterState extends State<_FlightLetter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _position;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 400.ms);
    _position = Tween<Offset>(begin: widget.start, end: widget.end).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _scale = Tween<double>(begin: 1.2, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _opacity = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 1.0)),
    );
    
    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: _position.value.dx,
          top: _position.value.dy,
          child: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: _opacity.value,
              child: Transform.scale(
                scale: _scale.value,
                child: Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF817AFF), Color(0xFF6C63FF)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.letter,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
class _CoinParticle extends StatefulWidget {
  final Offset startPos;
  final VoidCallback onComplete;

  const _CoinParticle({required this.startPos, required this.onComplete});

  @override
  State<_CoinParticle> createState() => _CoinParticleState();
}

class _CoinParticleState extends State<_CoinParticle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Offset _randomOffset;
  late double _randomRotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 800.ms);
    
    // Random direction for "exploding" coins
    final random = math.Random();
    final angle = random.nextDouble() * 2 * math.pi;
    final distance = 100 + random.nextDouble() * 150;
    _randomOffset = Offset(math.cos(angle) * distance, math.sin(angle) * distance);
    _randomRotation = (random.nextDouble() - 0.5) * 4 * math.pi;

    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        final position = Offset.lerp(widget.startPos, widget.startPos + _randomOffset, progress)!;
        final opacity = 1.0 - progress;
        final scale = 1.0 - (progress * 0.5);

        return Positioned(
          left: position.dx - 15,
          top: position.dy - 15,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: _randomRotation * progress,
              child: Transform.scale(
                scale: scale,
                child: const Icon(Icons.monetization_on, color: Colors.amber, size: 30),
              ),
            ),
          ),
        );
      },
    );
  }
}
