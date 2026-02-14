import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../widgets/dialogs/game_failure_dialog.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import '../shop_screen.dart';
import '../../utils/game_utils.dart';
import '../../services/haptic_service.dart';

import '../../providers/language_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/config_provider.dart';
import '../../models/puzzle_model.dart';
import '../../models/level_model.dart';
import '../../utils/constants.dart';
import '../../services/ad_service.dart';
import '../../services/audio_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/progress_indicators.dart';
import '../../widgets/modern_widgets.dart';
import '../../widgets/save_me_dialog.dart';
import '../../widgets/combo_overlay.dart';
import '../../widgets/gameplay/wave_progress_bar.dart';
import '../../widgets/dialogs/game_result_dialog.dart';
import '../../widgets/gameplay/advanced_game_widgets.dart'; // 🔄 Added this import
import '../../providers/theme_provider.dart';

// ═══════════════════════════════════════════════════════════════
// 🏗️ WORD BUILDER SCREEN
// ═══════════════════════════════════════════════════════════════

class WordBuilderScreen extends StatefulWidget {
  final String language;
  final GameLevel? level;
  final String difficulty;
  final WordBuilderPuzzle? previewPuzzle;
  final bool isDangerPath;
  final double weatherModifier;
  final int? ghostTime;

  WordBuilderScreen({
    super.key,
    required this.language,
    this.level,
    String? difficulty,
    this.previewPuzzle,
    this.isDangerPath = false,
    this.weatherModifier = 1.0,
    this.ghostTime,
    @Deprecated('Use level object instead') int? levelNumber,
  }) : difficulty = level?.difficulty ?? difficulty ?? GameConstants.diffEasy;

  @override
  State<WordBuilderScreen> createState() => _WordBuilderScreenState();
}

class _WordBuilderScreenState extends State<WordBuilderScreen> with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  
  // Interaction State
  final List<String> _selectedCells = []; // "row-col" format
  final Set<String> _foundWords = {};
  
  // Gesture & Visual State
  Offset? _currentDragPosition;
  String? _hoveredLetter; // 🔍 Floating Magnifier State
  final GlobalKey _gridKey = GlobalKey();
  final GlobalKey _walletKey = GlobalKey();
  bool _isSuccessAnimating = false; // ✨ Solved Animation State
  late ConfettiController _confettiController; // 🎉 Confetti Controller
  
  // 💡 Hint State
  String? _hintedCellKey; 
  bool _showCountdown = true;
  bool _isInteractionEnabled = false;
  bool _isDialogShowing = false; // 🛑 Flag to prevent duplicate dialogs
  bool _hasShownSuccessDialog = false; // 🛡️ Prevents dialog loops
  bool _canPop = false; // 🔓 Allow pop
  int _shakeTrigger = 0; 
  String _lastComboMessage = '';
  String? _activeSticker; // 😎 For social stickers

  // Audio
  final AudioPlayer _pitchPlayer = AudioPlayer(); // 🎵 Variable Pitch Player

  // Juicy Colors
  final Color _selectionColor = const Color(0xFFFF6B6B); // Pastel Red/Pink
  
  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    _initializeGame();
    _setSystemUI();
    // Preload sound for low latency
    _pitchPlayer.setSource(AssetSource('sounds/tap.mp3'));
  }

  @override
  void dispose() {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.removeListener(_onGameStateChanged);
    _pitchPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _setSystemUI() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ));
  }

  Future<void> _initializeGame() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    if (mounted && !_isLoading) setState(() => _isLoading = true);

    if (widget.previewPuzzle != null) {
      gameProvider.setPreviewPuzzle(widget.previewPuzzle!);
      setState(() => _isLoading = false);
      return;
    }

    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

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
          screenName: 'word_builder',
        );
        if (resumed && mounted) {
          setState(() => _isLoading = true); // ✨ Show loader
          _initializeGame(); // 🔄 Re-trigger
          return;
        }
        if (mounted) Navigator.pop(context);
      }
      return;
    }

    // Add listener for state changes
    gameProvider.addListener(_onGameStateChanged);

    // Get time limit
    final timeLimit = configProvider.getTimeLimit(widget.level?.difficulty ?? GameConstants.diffEasy);

    // Start game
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
        type: GameConstants.puzzleTypeWordBuilder,
        difficulty: widget.level?.difficulty ?? GameConstants.diffEasy,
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
        SnackBar(content: Text(lang.t('no_puzzles'))),
      );
      return;
    }

    setState(() {
      _isLoading = false;
      _showCountdown = true;
      _isInteractionEnabled = false;
    });
  }

  void _onCountdownFinished() {
    setState(() {
      _showCountdown = false;
      _isInteractionEnabled = true;
    });
    // Resume timer
    Provider.of<GameProvider>(context, listen: false).resumeTimer();
  }

  Future<void> _loadNextPuzzle() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    setState(() => _isLoading = true);

    // Smooth reset local state for next puzzle
    setState(() {
      _selectedCells.clear();
      _foundWords.clear();
      _hintedCellKey = null;
      _hasShownSuccessDialog = false; // 🔓 Very Important: Reset for next puzzle
      _isDialogShowing = false;
    });

    // ⚡ INSTANT TRANSITION: Check if we have more puzzles already buffered (from Quick Play 10-batch)
    if (gameProvider.hasMoreWaves) {
      gameProvider.nextWave(); // Already increments index and starts timer
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    // Fallback: Load new batch if queue is empty
    final success = await gameProvider.startGame(
      language: widget.language,
      type: GameConstants.puzzleTypeWordBuilder,
      difficulty: widget.level?.difficulty ?? GameConstants.diffEasy,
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

  void _onGameStateChanged() {
    if (!mounted) return;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    if (gameProvider.gameState == GameState.completed && !_hasShownSuccessDialog) {
      _hasShownSuccessDialog = true;
      _isDialogShowing = true;
      _confettiController.play();

      // 🗺️ Saga Mode: Close Screen -> Return to Map -> Show Result Delay
      if (widget.level != null) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        int stars = gameProvider.getStars();

        userProvider.completeLevel(
          levelNumber: widget.level!.levelNumber,
          stars: stars,
          score: gameProvider.currentScore,
          timeInSeconds: gameProvider.totalLevelTime, // ⏱️ Use cumulative level time
        );

        // 🗺️ Saga Mode: Show Result Dialog on Map (user controls when to close)
        // ❌ Removed auto-close delay - user will close manually
        // Result dialog will be shown by MapScreen after pop
      } 
      // 🎲 Random Mode: Show Result Dialog (Overlay)
      else {
        _showSuccessDialog();
      }
    } else if (gameProvider.gameState == GameState.failed && !_isDialogShowing) {
      setState(() => _isInteractionEnabled = false); // 🛑 Disable inputs immediately
      _isDialogShowing = true; // 🛑 Prevents duplicates
      // Show save me if it's the first failure for this puzzle (applies to both time and attempts)
      if (gameProvider.saveCount < 1) {
        _showSaveMeDialog();
      } else {
        _showFailureDialog();
      }
    }

    // 🌊 Handle Wave Transition
    if (gameProvider.gameState == GameState.waveCompleted) {
      _showWaveSuccessOverlay();
    }
  }

  void _showComboText(String text) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => Center(
        child: Material(
          color: Colors.transparent,
          child: Text(
            text,
            style: GoogleFonts.cairo(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.amber,
              shadows: [
                const Shadow(color: Colors.black45, blurRadius: 10, offset: Offset(2, 2)),
              ],
            ),
          ).animate()
           .scale(duration: 400.ms, curve: Curves.elasticOut)
           .fadeOut(delay: 1.seconds, duration: 500.ms),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(2.seconds, () => entry.remove());
  }

  void _showFailureDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final audioService = AudioService();
    
    audioService.playWrong(); // تشغيل صوت الخسارة

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 💔 Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sentiment_very_dissatisfied_rounded, 
                  size: 60, 
                  color: AppColors.error
                ).animate().shake(duration: 500.ms),
              ),
              
              const SizedBox(height: AppSizes.paddingM),
              
              // Title
              Text(
                lang.t('game_over') ?? 'Game Over',
                style: GoogleFonts.cairo(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.error,
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Subtitle
              Text(
                lang.t('time_up') ?? 'Time is up!',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // 🔄 Try Again Button
              JuicyButton(
                label: lang.t('retry') ?? 'Try Again',
                icon: Icons.refresh_rounded,
                color: AppColors.primary,
                onPressed: () {
                  setState(() => _isDialogShowing = false); // 🔓 Reset
                  Navigator.pop(context); // Close dialog
                  // ⚡ Clear local state for fresh start
                  setState(() {
                    _selectedCells.clear();
                    _foundWords.clear();
                    _hintedCellKey = null;
                  });
                  // ⚡ Re-initialize game (startGame handles resetting the game provider)
                  _initializeGame();
                },
              ),

              const SizedBox(height: AppSizes.paddingM),

              // 🏠 Home Button
              TextButton(
                onPressed: () async {
                   final gameProvider = Provider.of<GameProvider>(context, listen: false);
                   await gameProvider.saveProgress(); // 🧹 Will clear session if failed
                   gameProvider.endGame(); // 🛑 Reset game state
                   if (context.mounted) {
                     Navigator.pop(context); // Close dialog
                     Navigator.pop(context); // Close screen (Back to Setup)
                   }
                },
                child: Text(
                  lang.isRTL ? 'الرئيسية' : 'Home',
                  style: GoogleFonts.cairo(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 🖱️ GESTURE LOGIC (RTL AWARE + STRICT GAP CHECK)
  // ═══════════════════════════════════════════════════════════════

  void _onPanStart(DragStartDetails details, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    if (!_isInteractionEnabled) return;
    _handleGesture(details.localPosition, constraints, rows, cols, grid);
  }

  void _onPanUpdate(DragUpdateDetails details, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    if (!_isInteractionEnabled) return;
    // 🧲 MAGNETIC SNAP LOGIC
    Offset snappedPos = details.localPosition;
    
    // Check nearest cell center
    final stride = (constraints.maxWidth - (cols - 1) * AppSizes.paddingS) / cols + AppSizes.paddingS;
    final row = (details.localPosition.dy / stride).floor();
    final rawCol = (details.localPosition.dx / stride).floor();
    
    if (row >= 0 && row < rows && rawCol >= 0 && rawCol < cols) {
       final isRTL = Directionality.of(context) == TextDirection.rtl;
       final col = isRTL ? (cols - 1) - rawCol : rawCol;
       
       // Calculate center of this cell
       final cellWidth = (constraints.maxWidth - (cols - 1) * AppSizes.paddingS) / cols;
       final halfCell = cellWidth / 2;
       
       double centerX;
       if (isRTL) {
          centerX = constraints.maxWidth - ((col * cellWidth) + (col * AppSizes.paddingS) + halfCell);
       } else {
          centerX = (col * cellWidth) + (col * AppSizes.paddingS) + halfCell;
       }
       final centerY = (row * cellWidth) + (row * AppSizes.paddingS) + halfCell;
       
       final center = Offset(centerX, centerY);
       final distance = (details.localPosition - center).distance;
       
       if (distance < 30.0) { // Catchment area for "Snap"
          snappedPos = center;
       }
    }

    setState(() {
      _currentDragPosition = snappedPos;
    });
    _handleGesture(details.localPosition, constraints, rows, cols, grid);
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _currentDragPosition = null;
      _hoveredLetter = null; // Clear magnifier
    });
    if (_selectedCells.isNotEmpty) {
      _submitWord();
    }
  }

  void _handleGesture(Offset localPos, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    
    // 📐 Strict Hit-Testing (Ignore Gaps)
    double totalSpacing = (cols - 1) * AppSizes.paddingS;
    double actualCellSize = (constraints.maxWidth - totalSpacing) / cols;
    // We assume strict square 1:1, so height logic follows width
    double totalRowSpacing = (rows - 1) * AppSizes.paddingS;
    // Using actualCellSize for height too since aspect ratio is 1

    // 1. Calculate Logical Coordinates
    // The "stride" is cell + gap
    double stride = actualCellSize + AppSizes.paddingS;
    
    // Check which column/row we are generally in
    int rawCol = (localPos.dx / stride).floor();
    int row = (localPos.dy / stride).floor();

    // 2. Soft Gap Check (Relaxed for better UX)
    // Local position within the stride
    double localXInStride = localPos.dx % stride;
    double localYInStride = localPos.dy % stride;

    // 💅 Allowing a small "overflow" margin around the cell for easier hit-testing
    const double margin = 10.0; 
    if (localXInStride > actualCellSize + margin || localYInStride > actualCellSize + margin) {
       // Only ignore if truly in the middle of a large empty gap
       return;
    }

    // 3. Adjust for RTL
    int col = isRTL ? (cols - 1) - rawCol : rawCol;

    // 4. Boundary Checks
    if (row < 0 || row >= rows || col < 0 || col >= cols) {
       if (_hoveredLetter != null) setState(() => _hoveredLetter = null);
       return;
    }

    // 5. Content Check (Skip empty cells)
    final letter = grid[row][col];
    if (letter.trim().isEmpty) {
       if (_hoveredLetter != null) setState(() => _hoveredLetter = null);
       return;
    }

    // 🔍 Magnifier Update
    if (_hoveredLetter != letter) {
      setState(() => _hoveredLetter = letter);
    }

    final cellKey = '$row-$col';
    
    // 6. Selection Logic
    if (!_selectedCells.contains(cellKey)) {
      if (_selectedCells.isEmpty) {
        _addCell(cellKey);
      } else {
        final lastKey = _selectedCells.last;
        if (_isAdjacent(lastKey, cellKey)) {
          _addCell(cellKey);
        }
      }
    } 
    // 7. Backtracking
    else if (_selectedCells.length > 1 && cellKey == _selectedCells[_selectedCells.length - 2]) {
      setState(() {
        _selectedCells.removeLast();
        _triggerHaptic(light: true);
      });
    }
  }

  void _addCell(String cellKey) {
    setState(() {
      _selectedCells.add(cellKey);
    });

    // 📳 Haptic Feedback (Light)
    HapticFeedback.lightImpact();
    
    // 🎵 Variable Pitch Audio
    // Rate starts at 1.0 and increases by 0.1 for each cell in sequence
    // C -> D -> E musical scale effect
    final double pitch = 1.0 + (_selectedCells.length * 0.1);
    try {
      _pitchPlayer.setPlaybackRate(pitch);
      _pitchPlayer.resume(); // Use resume for overlapping low latency calls if possible, or play again
      // For AudioPlayers v5/v6:
      _pitchPlayer.play(AssetSource('sounds/tap.mp3'), mode: PlayerMode.lowLatency);
    } catch (e) {
      // Fallback
    }

    _triggerHaptic();
  }

  bool _isAdjacent(String key1, String key2) {
    final p1 = _parseKey(key1);
    final p2 = _parseKey(key2);
    final dr = (p1.row - p2.row).abs();
    final dc = (p1.col - p2.col).abs();
    return dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0);
  }

  ({int row, int col}) _parseKey(String key) {
    final parts = key.split('-');
    return (row: int.parse(parts[0]), col: int.parse(parts[1]));
  }

  Future<void> _triggerHaptic({bool light = false}) async {
    // Priority: Vibration package (for specific duration) -> HapticFeedback
    if (await Vibration.hasVibrator() ?? false) {
      if (light) {
        Vibration.vibrate(duration: 10);
      } else {
        Vibration.vibrate(duration: 15); // "Juicy" 15ms
      }
    } else {
      if (light) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }
  }

  // Helper to get current word from selection
  String _getCurrentWord(WordBuilderPuzzle puzzle) {
    if (_selectedCells.isEmpty) return '';
    return _selectedCells.map((key) {
      final p = _parseKey(key);
      return puzzle.grid[p.row][p.col];
    }).join(''); 
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final languageProvider = Provider.of<LanguageProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);
    final puzzle = gameProvider.currentPuzzle as WordBuilderPuzzle?;

    if (puzzle == null) return const Scaffold(body: Center(child: Text('Error loading puzzle')));

    final isRTL = languageProvider.isRTL;

    // 🚀 Performance Optimization: Centralized state selection
    final currentHearts = context.select<UserProvider, int>((p) => p.energy?.currentHearts ?? 0);
    final currentCoins = context.select<UserProvider, int>((p) => p.currency?.coins ?? 0);

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          final shouldPop = await _onBackPressed(context);
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: ComboOverlay(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final themeProvider = context.read<ThemeProvider>();
                
                return Stack(
                  children: [
                    VibrantBackground(
                      child: SafeArea(
                          child: Column(
                            children: [
                              const SizedBox(height: 185), // 📏 Reduced for better balance and clearance
                              _buildProgressBar(puzzle),
                              _buildInfoBottomBar(),
              
                              // ✨ Animated Content Area (Slide Transition)
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 600),
                                  switchInCurve: Curves.easeInOutCubic,
                                  switchOutCurve: Curves.easeInOutCubic,
                                  transitionBuilder: (Widget child, Animation<double> animation) {
                                    final isIncoming = child.key == ValueKey(puzzle.id);
                                    final beginOffset = isIncoming ? const Offset(1.0, 0.0) : const Offset(-1.0, 0.0);
                                    return SlideTransition(
                                      position: Tween<Offset>(
                                        begin: beginOffset,
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    key: ValueKey(puzzle.id),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Column(
                                      children: [
                                        _buildPuzzleQuestion(puzzle),
                                        const SizedBox(height: 16),
                                        _buildWordPreview(languageProvider),
                                        const SizedBox(height: 16),
                                        Expanded(
                                          child: Center(
                                            child: FittedBox(
                                              fit: BoxFit.contain,
                                              child: _buildInteractiveGrid(puzzle.grid),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
              
                              // Found words strip (Pinned to bottom of body)
                              SizedBox(height: 120, child: _buildFoundWords()),
                            ],
                          ).animate(target: _shakeTrigger.toDouble())
                           .shake(duration: 400.ms, hz: 10, curve: Curves.easeInOut),
                        ),
                      ),

                      // 🔴 RED PULSE OVERLAY (Time Urgency) - Disabled in Low Graphics
                      if (gameProvider.hasTimeLimit && gameProvider.timeRemaining < 10 && !themeProvider.lowGraphicsMode)
                        Positioned.fill(
                          child: Container(
                            color: Colors.red.withOpacity(0.1),
                          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                           .fadeIn(duration: 800.ms),
                        ),

                  // 💎 FLOATING GLASSMORPHIC HEADER
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: _buildTopHeader(context, currentHearts, currentCoins),
                  ),

                  // ✨ Confetti Overlay - Disabled in Low Graphics
                   if (!context.read<ThemeProvider>().lowGraphicsMode)
                    Align(
                      alignment: Alignment.topCenter,
                      child: ConfettiWidget(
                        confettiController: _confettiController,
                        blastDirection: math.pi / 2, // Down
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
                      child: IgnorePointer( // ⚡ Allow taps to pass to Home/Header buttons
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
          bottomNavigationBar: SafeArea(
            bottom: true,
            top: false,
            child: _buildGameControls(),
          ),
        ),
      ),
    );
  }

  // 🧼 Helper for cleaner build method
  Widget _buildWordPreview(LanguageProvider languageProvider) {
    final isRTL = languageProvider.isRTL;
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final currentPuzzle = gameProvider.currentPuzzle as WordBuilderPuzzle;
    final currentWord = _getCurrentWord(currentPuzzle);

    return AnimatedOpacity(
      opacity: _selectedCells.isNotEmpty ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: _selectionColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: _selectionColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          currentWord.split('').join(' - '), 
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            height: 1.2,
          ),
        ),
      ),
    );
  }

   // 🎮 GAME CONTROLS (Bottom Bar)
  Widget _buildGameControls() {
    final userProvider = Provider.of<UserProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);
    
    final hintCost = configProvider.hintCost;
    final canAfford = userProvider.currency?.coins != null && userProvider.currency!.coins >= hintCost;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0.0),
            Colors.white.withOpacity(0.9), // Fade in background for controls
          ],
          stops: const [0.0, 0.3],
        ),
      ),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 🧹 Clear Button
            Semantics(
              label: lang.isRTL ? 'مسح التحديد' : 'Clear Selection',
              button: true,
              child: FloatingActionButton(
                heroTag: 'clear_btn',
                onPressed: gameProvider.isPlaying ? () {
                  setState(() => _selectedCells.clear());
                  _triggerHaptic(light: true);
                } : null,
                backgroundColor: gameProvider.isPlaying ? Colors.white : Colors.grey[200],
                foregroundColor: gameProvider.isPlaying ? AppColors.error : Colors.grey[400],
                elevation: gameProvider.isPlaying ? 4 : 0,
                child: const Icon(Icons.close_rounded),
              ),
            ),

            // 💡 Hint Button
            Semantics(
              label: lang.isRTL ? 'تلميح' : 'Hint',
              button: true,
              child: FloatingActionButton.extended(
                heroTag: 'hint_btn',
                onPressed: gameProvider.isPlaying ? _useHint : null,
                backgroundColor: (gameProvider.isPlaying && canAfford) ? AppColors.coin : Colors.grey[400],
                foregroundColor: Colors.white,
                elevation: gameProvider.isPlaying ? 4 : 0,
                icon: const Icon(Icons.lightbulb_rounded),
                label: Text(
                  '$hintCost',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            // ⏭️ Skip/Next Button
            Semantics(
              label: lang.isRTL ? 'تخطي اللغز' : 'Skip Puzzle',
              button: true,
              child: FloatingActionButton(
                heroTag: 'next_btn',
                onPressed: gameProvider.isPlaying ? _skipPuzzle : null,
                backgroundColor: gameProvider.isPlaying ? AppColors.primary : Colors.grey[400],
                foregroundColor: Colors.white,
                elevation: gameProvider.isPlaying ? 4 : 0,
                child: const Icon(Icons.skip_next_rounded),
              ),
            ),
          ],
        ),
      );
  }

   // 💡 SMART HINT LOGIC
  Future<void> _useHint() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final puzzle = gameProvider.currentPuzzle as WordBuilderPuzzle;
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    final hintCost = configProvider.hintCost;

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

    // 1. Show Confirmation Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ModernConfirmDialog(
        title: languageProvider.isRTL ? 'استخدام تلميح' : 'Use Hint',
        message: languageProvider.isRTL 
            ? 'هل تريد استخدام تلميح مقابل $hintCost عملة؟'
            : 'Do you want to use a hint for $hintCost coins?',
        confirmLabel: languageProvider.isRTL ? 'استخدام' : 'Use',
        cancelLabel: languageProvider.isRTL ? 'إلغاء' : 'Cancel',
        icon: Icons.lightbulb_rounded,
        iconColor: AppColors.coin,
        onCancel: () {
          gameProvider.resumeTimer(); // 🎮 Resume
        },
        onConfirm: () async {
          // 2. Check Affordability
          if (!userProvider.canAfford(coins: hintCost)) {
             _showOutOfCoinsDialog(cost: hintCost);
             return;
          }

          // 3. Deduct Coins
          await userProvider.useHint(hintCost);
          
          // 4. Register Hint Usage
          final hintResult = gameProvider.useHintProfessional(); // Tracks stats
          
          if (hintResult != null && hintResult['type'] == 'error') {
            JuicySnackBar.show(
              context,
              message: hintResult['text'],
              icon: Icons.warning_amber_rounded,
              color: Colors.redAccent,
            );
            gameProvider.resumeTimer(); // 🎮 Resume
            return;
          }

          // 5. Find missing word
          String? targetWord;
          for (final word in puzzle.targetWords) {
            if (!_foundWords.contains(word)) {
              targetWord = word;
              break;
            }
          }

          if (targetWord == null) {
            _showFeedbackOverlay(languageProvider.t('all_found') ?? 'All words found!', AppColors.success, Icons.check_circle);
            gameProvider.resumeTimer(); // 🎮 Resume
            return;
          }

          // 6. Find the first letter of this word on the grid
          final firstLetter = targetWord[0];
          String? cellKey;
          
          // Scan grid
          for (int r = 0; r < puzzle.grid.length; r++) {
            for (int c = 0; c < puzzle.grid[r].length; c++) {
              if (puzzle.grid[r][c] == firstLetter) {
                cellKey = '$r-$c';
                break; 
              }
            }
            if (cellKey != null) break;
          }

          if (cellKey != null) {
            setState(() {
              _hintedCellKey = cellKey;
            });
            _triggerHaptic(light: false);

            // 🕒 Auto-clear hint highlight after 6 seconds (User requested longer visibility)
            Future.delayed(const Duration(seconds: 6), () {
              if (mounted) {
                 setState(() {
                   _hintedCellKey = null;
                 });
              }
            });
          }
          
          // 🎮 Resume
          gameProvider.resumeTimer();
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
      screenName: 'word_builder',
    );

    // 🎮 Resume
    if (mounted) {
      gameProvider.resumeTimer();
    }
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

    // 1. Show Confirmation Dialog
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
          // 2. Check Coins
          if (!userProvider.canAfford(coins: configProvider.skipCost)) {
            _showOutOfCoinsDialog(cost: configProvider.skipCost);
            return;
          }

          // 3. Deduct Coins
          await userProvider.spendCoins(configProvider.skipCost);
          await userProvider.recordPuzzleSkipped();
          
          // 4. Trigger Skip
          if (mounted) {
             gameProvider.skipPuzzle();
             _loadNextPuzzle();
             // _initializeGame will handle new state/timer
          }
        },
      ),
    );
  }

  // Updated Interactive Grid with Juicy Features
  Widget _buildInteractiveGrid(List<List<String>> grid) {
    if (grid.isEmpty || grid[0].isEmpty) return const SizedBox();

    final int rows = grid.length;
    final int cols = grid[0].length;
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final currentPuzzle = gameProvider.currentPuzzle as WordBuilderPuzzle;
    final currentWord = _getCurrentWord(currentPuzzle);

    final double spacing = AppSizes.paddingS;
    final double cellWidth = (MediaQuery.of(context).size.width - (AppSizes.paddingL * 2) - ((cols - 1) * spacing)) / cols;

    return Container(
      key: _gridKey,
      width: (cols * cellWidth) + ((cols - 1) * spacing),
      height: (rows * cellWidth) + ((rows - 1) * spacing),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Grid of Cells
          GridView.builder(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: spacing,
              mainAxisSpacing: spacing,
              childAspectRatio: 1,
            ),
            itemCount: rows * cols,
            itemBuilder: (context, index) {
              final lang = context.read<LanguageProvider>();
              final row = index ~/ cols;
              final col = index % cols;
              
              String letter = '';
              if (row < grid.length && col < grid[row].length) {
                 letter = grid[row][col];
              }

              if (letter.trim().isEmpty) {
                return const SizedBox();
              }

              final cellKey = '$row-$col';
              final isSelected = _selectedCells.contains(cellKey);
              final isHinted = _hintedCellKey == cellKey;

              return Animate(
                target: (_isSuccessAnimating && isSelected) || isHinted ? 1 : 0,
                effects: [
                  if (_isSuccessAnimating && isSelected) ...[
                    const ScaleEffect(begin: Offset(1,1), end: Offset(1.2, 1.2), duration: Duration(milliseconds: 200), curve: Curves.easeInOut),
                    const ShimmerEffect(duration: Duration(milliseconds: 300), color: Colors.white)
                  ] else if (isHinted) ...[
                    const ScaleEffect(begin: Offset(1,1), end: Offset(1.15, 1.15), duration: Duration(milliseconds: 500), curve: Curves.elasticOut),
                    ShimmerEffect(duration: const Duration(milliseconds: 1000), color: Colors.white.withOpacity(0.5)),
                  ]
                ],
                child: Animate(
                  // 🏁 Second animation pass for looping pulse (Only if hinted)
                  onPlay: (c) => isHinted ? c.repeat(reverse: true) : c.stop(),
                  effects: [
                     if (isHinted)
                       const ScaleEffect(begin: Offset(1,1), end: Offset(1.05, 1.05), duration: Duration(milliseconds: 800)),
                  ],
                  child: Semantics(
                    label: '${lang.isRTL ? "حرف" : "Letter"} $letter',
                    selected: isSelected,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? _selectionColor 
                            : (isHinted ? Colors.amber.withOpacity(0.8) : Colors.white),
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                        border: Border.all(
                          color: isSelected 
                              ? _selectionColor 
                              : (isHinted ? Colors.orange : AppColors.primary.withOpacity(0.3)),
                          width: isSelected || isHinted ? 3.5 : 2,
                        ),
                        boxShadow: [
                          if (isSelected || isHinted)
                            BoxShadow(
                              color: (isSelected ? _selectionColor : Colors.orange).withOpacity(0.4),
                              blurRadius: isHinted ? 12 : 8,
                              spreadRadius: 1,
                              offset: const Offset(0, 4),
                            )
                        ],
                      ),
                    child: Center(
                      child: Text(
                        letter,
                        style: GoogleFonts.cairo(
                          fontSize: (cols > 4 ? 22 : (cols > 3 ? 26 : 32)).toDouble(),
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : (isHinted ? Colors.white : AppColors.primary),
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ));
            },
          ),

          // 2. 🎨 Gradient Line Painter
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LinePainter(
                  selectedCells: _selectedCells,
                  currentDragPosition: _currentDragPosition,
                  cols: cols,
                  rows: rows,
                  spacing: spacing,
                  cellWidth: cellWidth,
                  isRTL: isRTL,
                  lineColor: _selectionColor,
                ),
              ),
            ),
          ),

          // 👆 Gesture Layer
          Positioned.fill(
            child: GestureDetector(
              onPanStart: (d) => _onPanStart(d, BoxConstraints(maxWidth: ((cols * cellWidth) + ((cols - 1) * spacing)).toDouble()), rows, cols, grid),
              onPanUpdate: (d) => _onPanUpdate(d, BoxConstraints(maxWidth: ((cols * cellWidth) + ((cols - 1) * spacing)).toDouble()), rows, cols, grid),
              onPanEnd: _onPanEnd,
              behavior: HitTestBehavior.opaque,
            ),
          ),

          // 🧐 Magnifier Widget (Top Layer of Grid Stack)
          if (_currentDragPosition != null && _hoveredLetter != null)
            Positioned(
              left: _currentDragPosition!.dx - 40,
              top: _currentDragPosition!.dy - 100,
              child: _MagnifierWidget(letter: _hoveredLetter!),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoBottomBar() {
     final lang = Provider.of<LanguageProvider>(context);
     return Container(
      padding: const EdgeInsets.all(16),
      child: SafeArea( 
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 👆 Animated Tutorial Hand
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app, color: Colors.white, size: 28)
                  .animate(onPlay: (controller) => controller.repeat())
                  .moveX(begin: -20, end: 20, duration: 1000.ms, curve: Curves.easeInOut)
                  .fadeOut(delay: 800.ms, duration: 200.ms),
                  
                const SizedBox(width: 8),

                Text(
                  lang.isRTL ? 'مرر إصبعك لتوصيل الحروف' : 'Swipe to connect letters',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildProgressBar(WordBuilderPuzzle puzzle) {
    final lang = Provider.of<LanguageProvider>(context);
    final progress = _foundWords.length / puzzle.minWords;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${lang.t('found_words') ?? 'Found'}: ${_foundWords.length} / ${puzzle.minWords}',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: (progress >= 1.0 ? AppColors.success : AppColors.primary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: progress >= 1.0 ? AppColors.success : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 🚀 Enhanced Thicker Bar
          Stack(
            children: [
              Container(
                height: 20,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
              ),
              AnimatedLinearProgress(
                progress: progress.clamp(0.0, 1.0),
                height: 20,
                color: progress >= 1.0 ? Colors.greenAccent[700]! : Colors.orangeAccent,
              ).animate(target: progress >= 1.0 ? 1 : 0)
               .shimmer(delay: 500.ms, color: Colors.white.withOpacity(0.5)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFoundWords() {
    if (_foundWords.isEmpty) return const SizedBox.shrink();

    return Card(
      color: AppColors.success.withOpacity(0.1),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Provider.of<LanguageProvider>(context).t('found_words'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSizes.paddingS),
              Wrap(
                spacing: AppSizes.paddingS,
                runSpacing: AppSizes.paddingS,
                children: _foundWords.map((word) {
                  return Chip(
                    label: Text(word),
                    backgroundColor: AppColors.success,
                    labelStyle: const TextStyle(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🎨 Custom Overlay Feedback
  void _showFeedbackOverlay(String message, Color color, IconData icon) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 60, 
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ).animate().slideY(begin: -1, end: 0, duration: 400.ms, curve: Curves.easeOutBack).fadeIn(),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      if (entry.mounted) entry.remove();
    });
  }

  Future<void> _submitWord() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final puzzle = gameProvider.currentPuzzle as WordBuilderPuzzle;

    final word = _selectedCells.map((cellKey) {
      final parts = cellKey.split('-');
      final row = int.parse(parts[0]);
      final col = int.parse(parts[1]);
      return puzzle.grid[row][col];
    }).join('');

    final result = gameProvider.addWord(word);

    if (result == ValidationResult.correct) {
      // 📳 Haptic Feedback (Medium)
      HapticFeedback.mediumImpact();

      // ✨ 1. Trigger Solved Animation & Confetti
      setState(() {
        _foundWords.add(word);
        _isSuccessAnimating = true; 
      });
      _confettiController.play(); // 🎉 Play Confetti
      
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      final points = gameProvider.pointsPerWord;
      _showFeedbackOverlay(
        lang.isRTL ? 'رائع! +$points نقاط' : 'Excellent! +$points Points', 
        AppColors.success, 
        Icons.star_rounded
      );
      
      // ✨ 2. Wait for animation
      await Future.delayed(const Duration(milliseconds: 500));

      if (puzzle.isSolved(_foundWords.toList())) {
        _onPuzzleCompleted();
      }

      // ✈️ 4. Visual Flight Animation (Optional but juicy)
      _triggerFlightAnimation();

      // Clear (after animation)
      if (mounted) {
         setState(() {
           _selectedCells.clear();
           _isSuccessAnimating = false;
         });
      }

    } else if (puzzle.isBonusWord(word)) { // 🏅 Bonus Word Feature
       final userProvider = Provider.of<UserProvider>(context, listen: false);
       final lang = Provider.of<LanguageProvider>(context, listen: false);
       final reward = gameProvider.bonusWordReward;
       
       // 📳 Haptic (Selection-like light impact or double light)
       HapticFeedback.lightImpact();
       
       await userProvider.addCoins(reward);
       _showFeedbackOverlay(
         lang.isRTL ? 'كلمة إضافية! +$reward عملة' : 'Bonus Word! +$reward Coins', 
         AppColors.coin, 
         Icons.military_tech_rounded
       );
       
       setState(() => _selectedCells.clear());

    } else if (result == ValidationResult.duplicate) {
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      _showFeedbackOverlay(lang.t('already_found'), AppColors.warning, Icons.history_rounded);
      setState(() => _selectedCells.clear());
    } else {
       setState(() => _selectedCells.clear());
       if (await Vibration.hasVibrator() ?? false) {
          Vibration.vibrate(duration: 50); 
       }
    }
  }


  void _onPuzzleCompleted() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // 🏆 Level Recording Logic (Only when all puzzles are done)
    if (!gameProvider.hasMoreWaves) {
      if (widget.level != null) {
        // Simple star logic: 3 stars if < 120s (2 mins), 2 if < 240s, else 1
        int stars = 1;
        if (gameProvider.timeElapsed < 120) stars = 3;
        else if (gameProvider.timeElapsed < 240) stars = 2;

        await userProvider.completeLevel(
          levelNumber: widget.level!.levelNumber,
          stars: stars,
          score: gameProvider.currentScore,
          timeInSeconds: gameProvider.totalLevelTime, // ⏱️ Use cumulative level time
        );

        // 💾 CRITICAL: Save progress explicitly
        await gameProvider.saveProgress();
        print('✅ WordBuilder: Progress saved explicitly');

        // 🧹 Session Management: Clear session ONLY after successful completion save
        await gameProvider.clearActiveSession();
        
        NotificationService().showLevelCompleted(
          levelNumber: widget.level!.levelNumber,
          score: gameProvider.currentScore,
          timeInSeconds: gameProvider.totalLevelTime, // ⏱️ Use cumulative level time
          isArabic: Provider.of<LanguageProvider>(context, listen: false).isRTL,
        );
      } else {
        // 🎲 Random/Quick Play Mode
        await userProvider.addCoins(gameProvider.currentScore);
      }
    }

    if (!mounted) return;
    
    if (widget.level != null) {
      // 🛑 REMOVED AUTOMATIC POP: Waiting for Player to click buttons in dialog
      _showSuccessDialog(); 
    } else {
      _showSuccessDialog();
    }
  }


  void _showSuccessDialog() {
    setState(() => _isDialogShowing = true);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameResultDialog(
        isLevelMode: widget.level != null,
        onNextLevel: () {
          setState(() => _canPop = true);
          Future.microtask(() {
            if (!mounted) return;
            final screenContext = this.context;
            Navigator.of(context).pop(); // Close dialog
            if (screenContext.mounted) {
              Navigator.of(screenContext).pop('next_level'); 
            }
          });
        },
        onNextPuzzle: () async {
          Navigator.pop(context);
          if (mounted) {
            setState(() => _isDialogShowing = false);
          }
          final adService = AdService();
          if (adService.shouldShowInterstitialAd()) {
            await adService.showInterstitialAd();
          }
          _loadNextPuzzle();
        },
        onMap: () {
          setState(() => _canPop = true);
          // Dialog pops itself in GameResultDialog.onMap
          Future.microtask(() {
            if (!mounted) return;
            final screenContext = this.context;
            if (screenContext.mounted) {
              Navigator.of(screenContext).pop(); // Go back to Map
            }
          });
        },
        onHome: () {
          setState(() => _canPop = true);
          Future.microtask(() {
            if (!mounted) return;
            final screenContext = this.context;
            Navigator.of(context).pop(); // Close dialog
            if (screenContext.mounted) {
              // If we are in level mode, this might take us to the map first, then we need another pop to go home?
              // But usually onHome should go straight back to main menu.
              Navigator.of(screenContext).popUntil((route) => route.isFirst);
            }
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

  Widget _buildDialogStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 36),
        const SizedBox(height: 4),
        Text(
          value, 
          style: GoogleFonts.cairo(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
        ).animate(delay: 1.seconds).shimmer(),
        Text(label, style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPrimaryButton({required String label, required IconData icon, required VoidCallback onPressed}) {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00D9A3), Color(0xFF00B894)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusRound),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00D9A3).withValues(alpha: 0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusRound),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
      begin: const Offset(1, 1), 
      end: const Offset(1.03, 1.03), 
      duration: 1.seconds,
      curve: Curves.easeInOut,
    );
  }

  Widget _buildSecondaryButton({required String label, required IconData icon, required VoidCallback onPressed}) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        foregroundColor: AppColors.textSecondary,
        side: BorderSide(color: Colors.grey[300]!),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusM)),
      ),
    );
  }

  Future<bool> _onBackPressed(BuildContext context) async {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    // ⏸️ Pause while dialog is visible
    gameProvider.pauseGame();

    final shouldPop = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(lang.t('exit_game')),
        content: Text(lang.t('exit_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(lang.t('cancel'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(lang.t('exit'))),
        ],
      ),
    );

    if (shouldPop == true) {
      await gameProvider.saveProgress(); // 💾 Save progress before exiting
      gameProvider.endGame(); // 🛑 Reset game state
    } else {
      // 🎮 Resume if user cancelled
      gameProvider.resumeTimer();
    }

    return shouldPop ?? false;
  }

  // ✈️ FLIGHT ANIMATION LOGIC
  void _triggerFlightAnimation() {
    if (_selectedCells.isEmpty) return;

    final overlay = Overlay.of(context);
    final List<OverlayEntry> entries = [];
    
    // Find destination (roughly bottom of screen where found words are)
    // For simplicity, we fly to the center of the bottom found words card
    final RenderBox? gridBox = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (gridBox == null) return;

    for (final cellKey in _selectedCells) {
      final p = _parseKey(cellKey);
      final letter = (Provider.of<GameProvider>(context, listen: false).currentPuzzle as WordBuilderPuzzle).grid[p.row][p.col];
      
      // Calculate start position in global coordinates
      final isRTL = Directionality.of(context) == TextDirection.rtl;
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      final puzzle = gameProvider.currentPuzzle as WordBuilderPuzzle;
      final cols = puzzle.grid[0].length;
      final spacing = AppSizes.paddingS;
      final cellWidth = (gridBox.size.width - (cols - 1) * spacing) / cols;
      final halfCell = cellWidth / 2;
      
      double lx;
      if (isRTL) {
          lx = gridBox.size.width - ((p.col * cellWidth) + (p.col * spacing) + halfCell);
      } else {
          lx = (p.col * cellWidth) + (p.col * spacing) + halfCell;
      }
      final ly = (p.row * cellWidth) + (p.row * spacing) + halfCell;
      
      final Offset startPos = gridBox.localToGlobal(Offset(lx, ly));
      final Offset endPos = Offset(MediaQuery.of(context).size.width / 2, MediaQuery.of(context).size.height - 150);

      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (context) => _FlightLetter(
          letter: letter,
          start: startPos,
          end: endPos,
          onComplete: () {
            if (entry.mounted) entry.remove();
          },
        ),
      );
      entries.add(entry);
      overlay.insert(entry);
    }
  }

  Widget _buildTopHeader(BuildContext context, int currentHearts, int currentCoins) {
    final lang = Provider.of<LanguageProvider>(context);
    final gameProvider = Provider.of<GameProvider>(context);

    return SafeArea(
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
                  label: lang.isRTL ? 'إغلاق' : 'Close',
                  button: true,
                  child: _HeaderActionCircle(
                    icon: Icons.close_rounded,
                    onTap: () async {
                      final shouldExit = await _onBackPressed(context);
                      if (shouldExit && context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    color: Colors.white,
                  ),
                ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    // border: Border.all(color: Colors.white.withOpacity(0.2)), 🛑 Removed line
                  ),
                  child: Text(
                    lang.t('word_builder') ?? 'Word Builder',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ).animate().fadeIn().slideY(begin: -0.5, end: 0),

                Semantics(
                  label: lang.isRTL ? 'مساعدة' : 'Help',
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
                        isArabic: lang.isRTL,
                      ).animate().fadeIn().slideX(begin: -0.5, end: 0),
                    
                    if (gameProvider.isShadowRun && gameProvider.isDangerPath)
                      const SizedBox(width: 8),

                    if (gameProvider.isDangerPath)
                      BountyContract(
                        isArabic: lang.isRTL,
                        contract: lang.isRTL ? 'نقاط مضاعفة بلا تلميحات' : '2x Points - No Hints',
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
                  // ❤️ Global Energy (Hearts)
                  _StatPill(
                    icon: Icons.favorite_rounded,
                    value: '$currentHearts',
                    color: Colors.redAccent,
                  ),

                  // Timer
                  if (gameProvider.hasTimeLimit)
                    _StatPill(
                      icon: Icons.timer_outlined,
                      value: '${gameProvider.timeRemaining}s',
                      color: gameProvider.timeRemaining < 10 ? Colors.redAccent : Colors.white,
                    ),
                  
                  // 💰 Wallet Balance (Total purchasing power)
                  _StatPill(
                    key: _walletKey,
                    icon: Icons.account_balance_wallet_rounded,
                    value: '$currentCoins',
                    color: Colors.amber,
                  ),

                  // Hints Used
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
    );
  }

  // 🎯 Puzzle Question Widget (Hint)
  Widget _buildPuzzleQuestion(WordBuilderPuzzle puzzle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2), // More glassmorphic
        borderRadius: BorderRadius.circular(25),
        // 🛑 REMOVED BORDER: to avoid horizontal lines
        // border: Border.all(color: Colors.white.withOpacity(0.2)), 

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
           Text(
            puzzle.hint,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(color: Colors.black26, offset: const Offset(0, 2), blurRadius: 4),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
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
            _showFailureDialog(); // Flag stays true
          }
        },
      ),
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
    // The original animation initialization logic is kept here.
    // The instruction's `_initializeGame()` call and the subsequent animation assignments
    // seem to be a misinterpretation or an incomplete instruction for a different context.
    // To maintain syntactic correctness and faithfulness to the existing structure,
    // the animation setup remains in initState.
    _controller = AnimationController(vsync: this, duration: 600.ms);
    _position = Tween<Offset>(begin: widget.start, end: widget.end).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInCirc));
    _scale = Tween<double>(begin: 1.2, end: 0.5).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInQuint));
    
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
          left: _position.value.dx - 20,
          top: _position.value.dy - 20,
          child: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: _opacity.value,
              child: Transform.scale(
                scale: _scale.value,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B6B),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.letter,
                      style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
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

// 🔢 COUNT UP TEXT WIDGET
class CountUpText extends StatefulWidget {
  final int value;
  final TextStyle style;
  final String prefix;
  final Duration delay;
  final Duration duration;

  const CountUpText({
    super.key,
    required this.value,
    required this.style,
    this.prefix = '',
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = IntTween(begin: 0, end: widget.value).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Text(
          '${widget.prefix}${_animation.value}',
          style: widget.style,
        );
      },
    );
  }
}

// 🧐 MAGNIFIER WIDGET (POLISHED)
class _MagnifierWidget extends StatelessWidget {
  final String letter;

  const _MagnifierWidget({required this.letter});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B6B).withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
        border: Border.all(color: const Color(0xFFFF6B6B), width: 4),
      ),
      child: Center(
        child: Text(
          letter,
          style: GoogleFonts.cairo(
            fontSize: 44, 
            fontWeight: FontWeight.w900,
            color: const Color(0xFFFF6B6B),
            height: 1.1,
          ),
        ),
      ),
    ).animate()
     .scale(duration: 150.ms, curve: Curves.easeOutBack, begin: const Offset(0.5, 0.5))
     .shimmer(duration: 800.ms, color: Colors.white.withOpacity(0.2));
  }
}

// 🎨 CUSTOM PAINTER FOR GRADIENT LINES (RTL SUPPORTED)
class LinePainter extends CustomPainter {
  final List<String> selectedCells;
  final Offset? currentDragPosition;
  final int rows;
  final int cols;
  final double spacing;
  final double cellWidth;
  final bool isRTL;
  final Color lineColor;

  LinePainter({
    required this.selectedCells,
    required this.currentDragPosition,
    required this.rows,
    required this.cols,
    required this.spacing,
    required this.cellWidth,
    required this.isRTL,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedCells.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    Offset? firstCenter;
    Offset? lastCenter;

    // Draw connected path from cell to cell
    for (int i = 0; i < selectedCells.length; i++) {
        final center = _getCenter(selectedCells[i], size.width);
        if (i == 0) {
          path.moveTo(center.dx, center.dy);
          firstCenter = center;
        } else {
          path.lineTo(center.dx, center.dy);
        }
        lastCenter = center;
    }

    // Draw line to finger
    if (currentDragPosition != null && lastCenter != null) {
      path.lineTo(currentDragPosition!.dx, currentDragPosition!.dy);
    }
    
    // 🎨 APPLY GRADIENT SHADER for Comet Tail Effect
    // Fade out towards finger (Start = Opaque, Finger = Transparent/Faded)
    if (firstCenter != null) {
       final endPoint = currentDragPosition ?? lastCenter ?? firstCenter;
       
       // Dynamic Thickness based on length
       final double thickness = (12 + (selectedCells.length * 1.5)).clamp(12.0, 24.0);
       paint.strokeWidth = thickness;

       // Calculate gradient bounding rect or just linear from start to end
       paint.shader = ui.Gradient.linear(
         firstCenter,
         endPoint,
         [
           lineColor.withValues(alpha: 1.0),
           lineColor.withValues(alpha: 0.1), // Fade out at tip
         ],
       );
    }

    canvas.drawPath(path, paint);
  }

  Offset _getCenter(String cellKey, double totalWidth) {
    final parts = cellKey.split('-');
    final r = int.parse(parts[0]);
    final col = int.parse(parts[1]);

    final halfCell = cellWidth / 2;

    // 📐 PRECISE FORMULAS
    late double x;
    
    if (isRTL) {
        // RTL Formula: x = size.width - ((col * cellWidth) + (col * spacing) + (cellWidth / 2));
        x = totalWidth - ((col * cellWidth) + (col * spacing) + halfCell);
    } else {
        // LTR Formula: x = (col * cellWidth) + (col * spacing) + (cellWidth / 2);
        x = (col * cellWidth) + (col * spacing) + halfCell;
    }

    // Y is consistent
    final y = (r * cellWidth) + (r * spacing) + halfCell; // Note: using cellWidth for Y because aspect ratio 1:1

    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant LinePainter oldDelegate) {
    return oldDelegate.selectedCells != selectedCells ||
           oldDelegate.currentDragPosition != currentDragPosition ||
           oldDelegate.isRTL != isRTL;
  }
}

// 🎨 HEADER HELPER WIDGETS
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _InfoChip({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 4),
        Text(value, style: TextStyle(fontSize: AppSizes.fontM, fontWeight: FontWeight.bold, color: color)),
      ],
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

extension WordBuilderExtras on _WordBuilderScreenState {
  void _showWaveSuccessOverlay() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    // 🔊 Effect Sound
    AudioService().playSuccess();
    HapticService.light();

    entry = OverlayEntry(
      builder: (context) => Material(
        color: Colors.transparent,
        child: Container(
          color: Colors.black.withOpacity(0.3),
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
                        color: Colors.blueAccent.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      )
                    ]
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.blue, size: 60)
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
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (entry.mounted) entry.remove();
    });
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
          Navigator.pop(context, 'level_failed'); // Back to map with failure signal
        },
        onHome: () => Navigator.popUntil(context, (route) => route.isFirst),
      ),
    );
  }
}
