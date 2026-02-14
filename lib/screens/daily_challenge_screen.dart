// lib/screens/daily_challenge_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/language_provider.dart';
import '../providers/config_provider.dart';
import '../providers/user_provider.dart';
import '../models/puzzle_model.dart';
import '../services/puzzle_repository.dart';
import '../utils/constants.dart';
import '../widgets/shimmer_loading.dart';

// ═══════════════════════════════════════════════════════════════
// 🎯 DAILY CHALLENGE SCREEN
// ═══════════════════════════════════════════════════════════════

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  final PuzzleRepository _puzzleRepo = PuzzleRepository();
  Puzzle? _todaysPuzzle;
  bool _isLoading = true;
  final List<String> _currentGuess = [];
  final List<List<String>> _previousAttempts = [];
  int _attemptsLeft = 5;
  int _maxAttempts = 5;
  bool _isGameOver = false;
  bool _isWin = false;
  bool _hasCompleted = false;
  int _streakDays = 0;

  @override
  void initState() {
    super.initState();
    _initializeChallenge();
  }

  Future<void> _initializeChallenge() async {
    final config = Provider.of<ConfigProvider>(context, listen: false);
    _maxAttempts = config.dailyChallengeAttempts;
    
    await _loadAttempts();
    _fetchPuzzle(); // Renamed from _loadDailyChallenge to avoid confusion with the new _loadDailyChallenge method in the instruction
  }

  Future<void> _loadAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userId = userProvider.user?.uid ?? 'guest';
      final today = DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD

      final lastDate = prefs.getString('dc_last_date_$userId');
      
      if (lastDate == today) {
        setState(() {
          _attemptsLeft = prefs.getInt('dc_attempts_$userId') ?? _maxAttempts;
          
          // Check if already completed today
          final completed = prefs.getBool('dc_completed_$userId') ?? false;
          if (completed) {
            _isGameOver = true;
            _isWin = true; // Or load status
          }
        });
      } else {
        // New day, reset
        setState(() {
          _attemptsLeft = _maxAttempts;
        });
        await prefs.setString('dc_last_date_$userId', today);
        await prefs.setInt('dc_attempts_$userId', _maxAttempts);
        await prefs.setBool('dc_completed_$userId', false);
      }
    } catch (e) {
      print('❌ Error loading daily challenge attempts: $e');
    }
  }

  Future<void> _saveAttempts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final userId = userProvider.user?.uid ?? 'guest';
      
      await prefs.setInt('dc_attempts_$userId', _attemptsLeft);
      if (_isGameOver && _isWin) {
        await prefs.setBool('dc_completed_$userId', true);
      }
    } catch (e) {
      print('❌ Error saving daily challenge attempts: $e');
    }
  }

  Future<void> _fetchPuzzle() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // Get daily puzzle based on date seed
    final today = DateTime.now();
    final seed = today.year * 10000 + today.month * 100 + today.day;

    // Fetch from Firebase with daily seed
    final puzzle = await _puzzleRepo.getRandomPuzzle(
      language: languageProvider.getActualPuzzleLanguage(),
      type: GameConstants.puzzleTypeAnagram,
      difficulty: GameConstants.diffHard,
      seed: seed,
    );

    setState(() {
      _todaysPuzzle = puzzle;
      _isLoading = false;
      _streakDays = 7; // Load from user progress
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.isRTL;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_todaysPuzzle == null) {
      return Scaffold(
        appBar: AppBar(title: Text(languageProvider.t('daily_challenge'))),
        body: Center(child: Text(languageProvider.t('no_daily_challenge'))),
      );
    }

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.t('daily_challenge')),
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.help_outline),
              onPressed: _showHowToPlay,
            ),
          ],
        ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary.withOpacity(0.1), Colors.white],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildStatsBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(
                        left: AppSizes.paddingL,
                        right: AppSizes.paddingL,
                        top: AppSizes.paddingL,
                        bottom: AppSizes.paddingL + MediaQuery.of(context).padding.bottom + 80,
                      ),
                      child: Column(
                        children: [
                          // 📋 Challenge Info Card
                          _buildChallengeInfoCard(languageProvider),
                          const SizedBox(height: AppSizes.paddingL),
                          _buildAttemptsGrid(),
                          const SizedBox(height: AppSizes.paddingXL),
                          if (!_hasCompleted && _attemptsLeft > 0) _buildKeyboard(),
                          const SizedBox(height: AppSizes.paddingXL), // Extra space
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
      ),
    );
  }

  /// 📋 Challenge Info Card - يوضح للاعب ماذا يفعل
  Widget _buildChallengeInfoCard(LanguageProvider lang) {
    final puzzle = _todaysPuzzle as AnagramPuzzle;
    // Scramble the letters for the hint
    final scrambledLetters = puzzle.scrambled.split('');
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Title
          Text(
            lang.t('guess_the_word'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          
          // Description
          Text(
            lang.t('daily_challenge_desc'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Scrambled Letters Hint
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  lang.t('letters_hint'),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: scrambledLetters.map((letter) => Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Win/Lose Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lang.t('win_reward'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lang.t('lose_penalty'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingM),
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // 🔥 Streak with pulse
          PulseAnimation(
            child: _buildStatItem('🔥', '$_streakDays', Provider.of<LanguageProvider>(context).t('streak')),
          ),
          _buildStatItem('🎯', '$_attemptsLeft', Provider.of<LanguageProvider>(context).t('left')),
          _buildStatItem('⏰', _getTimeUntilMidnight(), Provider.of<LanguageProvider>(context).t('next')),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 30)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildAttemptsGrid() {
    final puzzle = _todaysPuzzle as AnagramPuzzle;
    final wordLength = puzzle.word.length;

    return Column(
      children: List.generate(5, (attemptIndex) {
        if (attemptIndex < _previousAttempts.length) {
          return _buildAttemptRow(_previousAttempts[attemptIndex], wordLength, attemptIndex);
        } else if (attemptIndex == _previousAttempts.length && !_hasCompleted) {
          return _buildCurrentRow(wordLength);
        } else {
          return _buildEmptyRow(wordLength);
        }
      }),
    );
  }

  Widget _buildAttemptRow(List<String> attempt, int length, int attemptIndex) {
    final puzzle = _todaysPuzzle as AnagramPuzzle;
    final screenWidth = MediaQuery.of(context).size.width;
    final cellSize = _calculateCellSize(screenWidth, length);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(length, (i) {
          final color = _getLetterColor(attempt[i], i, puzzle.word);
          return Container(
            width: cellSize,
            height: cellSize,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Center(
              child: Text(
                attempt[i],
                style: TextStyle(color: Colors.white, fontSize: cellSize * 0.4, fontWeight: FontWeight.bold),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCurrentRow(int length) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cellSize = _calculateCellSize(screenWidth, length);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(length, (i) {
          return Container(
            width: cellSize,
            height: cellSize,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i < _currentGuess.length ? AppColors.primary.withOpacity(0.2) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Center(
              child: Text(
                i < _currentGuess.length ? _currentGuess[i] : '',
                style: TextStyle(fontSize: cellSize * 0.4, fontWeight: FontWeight.bold),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyRow(int length) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cellSize = _calculateCellSize(screenWidth, length);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(length, (i) {
          return Container(
            width: cellSize,
            height: cellSize,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
          );
        }),
      ),
    );
  }

  // Helper method to calculate responsive cell size
  double _calculateCellSize(double screenWidth, int wordLength) {
    // Available width = screen width - padding (2 * 24) - horizontal gap (wordLength * 2 * 3)
    final horizontalPadding = 48.0;
    final totalGap = (wordLength * 6.0);
    final availableWidth = screenWidth - horizontalPadding - totalGap;
    
    final calculatedSize = availableWidth / wordLength;
    
    // For words longer than 8 letters, we need to allow smaller cells
    // but we shouldn't go below 30.0 for usability
    return calculatedSize.clamp(30.0, 60.0);
  }

  Widget _buildKeyboard() {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isArabic = languageProvider.appLanguage == GameConstants.langArabic;

    final keys = isArabic
        ? [
      ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح'],
      ['ش', 'س', 'ي', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ك', 'ج'],
      ['ذ', 'ء', 'ؤ', 'ر', 'ى', 'ة', 'و', 'ز', 'ظ', 'ط'],
    ]
        : [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final keyPadding = 1.0;
        
        return Column(
          children: [
            // Keyboard Rows
            ...keys.map((row) {
              final maxKeysInRow = keys.map((r) => r.length).reduce((a, b) => a > b ? a : b);
              final keyWidth = ((availableWidth - (maxKeysInRow * keyPadding * 2)) / maxKeysInRow).clamp(22.0, 46.0);
              final rowHeight = keyWidth * 1.5 > 60 ? 60.0 : keyWidth * 1.5;
              
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: row.map((letter) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: keyPadding),
                      child: SizedBox(
                        width: keyWidth,
                        height: rowHeight,
                        child: Material(
                          color: AppColors.primary,
                          elevation: 2,
                          borderRadius: BorderRadius.circular(4),
                          child: InkWell(
                            onTap: () => _onLetterTap(letter),
                            borderRadius: BorderRadius.circular(4),
                            child: Center(
                              child: Text(
                                letter,
                                style: TextStyle(
                                  fontSize: keyWidth > 32 ? 18 : 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }),

            const SizedBox(height: 16),

            // Action Buttons Row - More modern look
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                   // Delete Button
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.error, Colors.red.shade800]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: AppColors.error.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _deleteLetter,
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.backspace_outlined, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                languageProvider.t('delete'),
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Submit Button
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.success, Colors.green.shade700]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(color: AppColors.success.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _submitGuess,
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                languageProvider.t('submit'),
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Bottom Safe Area
            SizedBox(height: MediaQuery.of(context).padding.bottom + 10),
          ],
        );
      },
    );
  }

  void _onLetterTap(String letter) {
    final puzzle = _todaysPuzzle as AnagramPuzzle;
    if (_currentGuess.length < puzzle.word.length) {
      setState(() => _currentGuess.add(letter));
    }
  }

  void _deleteLetter() {
    if (_currentGuess.isNotEmpty) {
      setState(() => _currentGuess.removeLast());
    }
  }

  void _submitGuess() {
    final puzzle = _todaysPuzzle as AnagramPuzzle;

    if (_currentGuess.length < puzzle.word.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete the word!')),
      );
      return;
    }

    final word = _currentGuess.join('');

    setState(() {
      _previousAttempts.add(List.from(_currentGuess));
      _attemptsLeft--;
      _saveAttempts();

      if (puzzle.checkAnswer(word)) {
        _hasCompleted = true;
        _showSuccessDialog();
      } else if (_attemptsLeft == 0) {
        _showFailureDialog();
      }

      _currentGuess.clear();
    });
  }

  Color _getLetterColor(String letter, int position, String targetWord) {
    if (position < targetWord.length && targetWord[position] == letter) {
      return AppColors.success;
    } else if (targetWord.contains(letter)) {
      return AppColors.warning;
    }
    return Colors.grey;
  }

  void _showHowToPlay() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.t('how_to_play')),
        content: Text(lang.t('how_to_play_desc')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(lang.t('got_it')))],
      ),
    );
  }

  void _showSuccessDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.success, Color(0xFF1B5E20)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🎉 Celebration Icon
              const Text('🎉', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 16),
              
              // Title
              Text(
                lang.t('challenge_complete'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              // Stats Row
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildResultStat('🔥', '$_streakDays', lang.t('streak')),
                    Container(width: 1, height: 40, color: Colors.white30),
                    _buildResultStat('🎯', '${6 - _attemptsLeft}/5', lang.t('attempts_info')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Reward
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.coin,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      '+50 ${lang.isRTL ? 'ذهب' : 'coins'}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Home Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(dialogContext); // Close dialog
                    Navigator.pop(context); // Go to home
                  },
                  icon: const Icon(Icons.home, color: AppColors.success),
                  label: Text(
                    lang.isRTL ? 'العودة للرئيسية' : 'Back to Home',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFailureDialog() {
    final puzzle = _todaysPuzzle as AnagramPuzzle;
    final lang = Provider.of<LanguageProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.error, Color(0xFFB71C1C)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 😞 Sad Icon
              const Text('😔', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 16),
              
              // Title
              Text(
                lang.t('failed'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              
              // The Word Was
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      lang.t('the_word_was'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      puzzle.word,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Streak Lost Message
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  lang.isRTL ? '💔 انتهت سلسلتك!' : '💔 Streak ended!',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Try Tomorrow + Home Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        lang.isRTL ? 'إغلاق' : 'Close',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.home, size: 18),
                      label: Text(lang.isRTL ? 'الرئيسية' : 'Home'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.error,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  String _getTimeUntilMidnight() {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final diff = midnight.difference(now);
    return '${diff.inHours}:${(diff.inMinutes % 60).toString().padLeft(2, '0')}';
  }
}