import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../services/audio_service.dart';
import 'user_provider.dart';
import 'config_provider.dart';
import 'package:provider/provider.dart';
import '../models/puzzle_model.dart';
import '../models/level_model.dart';
import '../models/game_config_model.dart';
import '../services/puzzle_repository.dart';
import '../services/config_repository.dart';
import '../utils/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../utils/text_normalizer.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import '../services/notification_service.dart';
import '../providers/language_provider.dart';
import '../services/security_service.dart';
import '../services/analytics_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🎮 GAME PROVIDER - إدارة حالة اللعبة
// ═══════════════════════════════════════════════════════════════

class GameProvider extends ChangeNotifier {
  final PuzzleRepository _puzzleRepo = PuzzleRepository();
  final SecurityService _security = SecurityService(); // 🔒 Security Service for passive audit logging

  // Current Game State
  Puzzle? _currentPuzzle;
  String? _currentLanguage;
  String? _currentDifficulty;
  GameState _gameState = GameState.idle;

  // Wave/Session Support
  List<Puzzle> _sessionQueue = [];
  int _currentWaveIndex = 0;

  // Timer
  Timer? _timer;
  int _timeElapsed = 0; // بالثواني
  int? _timeLimit; // null = unlimited

  // Input & Validation
  String _userInput = '';
  final List<String> _foundWords = []; // للـ Word Builder
  int _attempts = 0;
  int _maxAttempts = 0; // 0 = unlimited
  int _hintsUsed = 0;

  // Score
  int _currentScore = 0;
  int _basePoints = 10; // من إعدادات الأدمن
  int _bonusMultiplier = 1;
  
  // Dynamic Scoring Variables
  int _hintPenaltyPoints = 5;
  int _noHintBonusPoints = 20;
  int _bonusWordReward = 2;
  int _pointsPerWord = 10;
  int _diagonalBonusPoints = 10;
  List<int> _speedBonusTiers = [100, 75, 50, 25, 10]; // Default tiers

  // Combo Tracking
  int _comboCount = 0;
  int _scoreMultiplier = 1;
  String _comboMessage = '';
  DateTime? _lastWordTime; // Renamed from _lastWordSolvedTime for consistency with prompt
  bool _isComboActive = false;
  static const int _comboThresholdMs = 5000;
  
  int _totalSessionScore = 0; 
  int _saveCount = 0; // Tracks how many times user saved in one puzzle
  int? _levelNumber; // 🗺️ Current Level Number
  bool _resumedFromSession = false; // 🔄 Tracks if level was resumed
  bool _isDangerPath = false; // 🔥 Tracks if chosen path is danger
  double _timeModifier = 1.0; // 🌦️ Modifier for weather effects (e.g., 1.1 for rain)
  int? _ghostTime; // 👻 Best pro time for Shadow Run (in seconds)
  int _totalLevelTime = 0; // ⏱️ Total time across all waves in a level
  
  // 🔥 Hard Mode Tracking
  int _hardModeAttempts = 0; // Number of attempts in current hard mode session
  int _hardModeFailedPuzzles = 0; // Number of failed puzzles in hard mode
  DateTime? _hardModeStartTime; // When hard mode session started
  static const int _maxHardModeAttempts = 3; // Max attempts before showing difficulty choice

  // Session Tracking
  final Set<String> _playedPuzzleIds = {};

  // Getters
  Puzzle? get currentPuzzle => _currentPuzzle;
  GameState get gameState => _gameState;
  String get userInput => _userInput;
  int get currentScore => _currentScore;
  int get timeElapsed => _timeElapsed;
  int get comboCount => _comboCount;
  int get attempts => _attempts;
  int get maxAttempts => _maxAttempts;
  int get hintsUsed => _hintsUsed;
  int? get timeLimit => _timeLimit;
  
  // Wave Getters
  int get currentWave => _currentWaveIndex + 1;
  int get totalWaves => _sessionQueue.length;
  bool get isLastWave => _currentWaveIndex >= _sessionQueue.length - 1;
  int get currentWaveIndex => _currentWaveIndex;
  bool get hasMoreWaves => _currentWaveIndex < _sessionQueue.length - 1;

  // Session stats
  List<Puzzle> get sessionQueue => _sessionQueue;
  int get bonusWordReward => _bonusWordReward;
  int get noHintBonusPoints => _noHintBonusPoints;
  int get hintPenaltyPoints => _hintPenaltyPoints;
  int get pointsPerWord => _pointsPerWord;
  bool get isComboActive => _isComboActive;
  int get scoreMultiplier => _scoreMultiplier;
  String get comboMessage => _comboMessage;
  int get saveCount => _saveCount;
  bool get resumedFromSession => _resumedFromSession;
  int? get levelNumber => _levelNumber;
  bool get isDangerPath => _isDangerPath;
  int? _hintedIndex; // 💡 Index of the last hinted letter (for UI highlight)
  int? get hintedIndex => _hintedIndex;
  double get timeModifier => _timeModifier;
  int? get ghostTime => _ghostTime;
  int get totalLevelTime => _totalLevelTime; // ⏱️ Getter for total cumulative time
  bool get isShadowRun => _ghostTime != null;
  
  // 🔥 Hard Mode Getters
  int get hardModeAttempts => _hardModeAttempts;
  int get hardModeFailedPuzzles => _hardModeFailedPuzzles;
  bool get shouldShowDifficultyChoice => _hardModeAttempts >= _maxHardModeAttempts;

  /// 💾 حفظ التقدم يدوياً
  Future<void> saveProgress() async {
    // 🛡️ If failed, we should clear session instead of saving it
    if (_gameState == GameState.failed) {
      await _clearSession();
    } else {
      await _saveSession();
    }
  }

  /// 🧹 Clear current active session (manual)
  Future<void> clearActiveSession() async {
    print('🗑️ Manually clearing session for Level $_levelNumber');
    await _clearSession();
  }

  // Computed
  bool get isPlaying => _gameState == GameState.playing;
  bool get isPaused => _gameState == GameState.paused;
  bool get isCompleted => _gameState == GameState.completed;
  bool get isFailed => _gameState == GameState.failed;
  bool get isTimerRunning => _timer != null && _timer!.isActive;
  bool get hasTimeLimit => _timeLimit != null && _timeLimit! > 0;
  int get timeRemaining => hasTimeLimit ? (_timeLimit! - _timeElapsed).clamp(0, _timeLimit!) : 0;
  double get timeProgress => hasTimeLimit ? _timeElapsed / _timeLimit! : 0.0;

  // ═══════════════════════════════════════════════════════════
  // 🎯 START GAME & LEVELS
  // ═══════════════════════════════════════════════════════════

  /// 🗺️ بدء مستوى محدد (Deterministic & Sequential)
  Future<bool> startLevel({
    required BuildContext context,
    required GameLevel level,
    required String language,
    bool isDangerPath = false,
    double weatherModifier = 1.0,
    int? proGhostTime,
  }) async {
    final type = level.type;
    final difficulty = level.difficulty;
    final levelNumber = level.levelNumber;

    try {
      print('🔍 SEARCHING PUZZLES: Type=$type, Diff=$difficulty, Lang=$language, Level=$levelNumber');
      
      // Reset state for new level
      _reset();
      
      _levelNumber = levelNumber;
      _currentLanguage = language;
      _currentDifficulty = difficulty;
      _isDangerPath = isDangerPath;
      _timeModifier = weatherModifier;
      _ghostTime = proGhostTime;
      _resumedFromSession = false;
      _hintedIndex = null;
      _totalLevelTime = 0; // ⏱️ Reset total time for new level session
      
      // 🔥 Reset hard mode tracking for new level
      if (!isDangerPath) {
        resetHardModeTracking();
      } else if (_hardModeStartTime == null) {
        _hardModeStartTime = DateTime.now();
      }

      // 1. Get count and time limit from config
      final configProvider = Provider.of<ConfigProvider>(context, listen: false);
      _timeLimit = configProvider.getTimeLimit(difficulty);
      
      // 🚩 Danger Path Penalty: reduce time by 50% (HARDCORE)
      if (isDangerPath && _timeLimit != null) {
        _timeLimit = (_timeLimit! * 0.5).round();
      }
      
      // 🚀 Boss Level Logic: level % 10 == 0 -> 7 puzzles, else use config
      bool isBoss = levelNumber % 10 == 0;
      int puzzlesPerLevel = isBoss ? 7 : (configProvider.config?.gameSettings.puzzlesPerLevel ?? 3);
      if (puzzlesPerLevel <= 0) puzzlesPerLevel = 3;
      
      // 💀 Danger Path: Increase puzzle count by 1
      if (isDangerPath) {
        puzzlesPerLevel += 1;
      }
      
      print('📋 START LEVEL - puzzlesPerLevel: $puzzlesPerLevel (IsBoss: $isBoss, IsHard: $isDangerPath)');

      String activeDifficulty = difficulty;
      if (isDangerPath) {
        activeDifficulty = 'expert'; // Force expert for danger path hard collection
      }

      // 2. Calculate Offset (RE-NAMED TO calculatedOffset TO FIX BUILD ERROR)
      final calculatedOffset = (levelNumber - 1) * puzzlesPerLevel;

      // 3. Load Sequential Puzzles (BATCH) from Hard Collection if danger
      _sessionQueue = await _puzzleRepo.getSequentialPuzzles(
        language: language,
        type: type,
        difficulty: activeDifficulty,
        offset: calculatedOffset,
        limit: puzzlesPerLevel,
        isHard: isDangerPath, // 💀 TRIGGER HARD COLLECTION
      );

      if (_sessionQueue.isEmpty) {
        return false;
      }
      
      // 4. Load mode-specific settings
      await _loadGameSettings(type, difficulty);

      // 5. Check for saved session
      final savedData = await _loadSession(levelNumber);
      if (savedData != null) {
        _currentWaveIndex = (savedData['wave'] as int).clamp(0, _sessionQueue.length - 1);
        _currentScore = savedData['score'] as int;
        _totalSessionScore = _currentScore;
        _totalLevelTime = savedData['totalLevelTime'] as int? ?? 0; // ⏱️ Restore total time
        
        if (type == GameConstants.puzzleTypeWordBuilder && savedData['foundWords'] != null) {
          _foundWords.clear();
          _foundWords.addAll(List<String>.from(savedData['foundWords']));
        }
        
        _resumedFromSession = true;
        print('🔄 Resumed session for level $levelNumber at wave ${_currentWaveIndex + 1}');
      } else {
        _currentWaveIndex = 0;
        _currentScore = 0;
      }

      // 6. Initialize first wave with safety check
      if (_sessionQueue.isEmpty) {
        print('❌ ERROR: Session queue is empty when trying to initialize first wave');
        return false;
      }
      _currentWaveIndex = _currentWaveIndex.clamp(0, _sessionQueue.length - 1);
      _currentPuzzle = _sessionQueue[_currentWaveIndex];
      _gameState = GameState.playing;
      _startTimer();

      // 📊 Log level start analytics
      final analytics = AnalyticsService();
      await analytics.setLevelStart(levelNumber, type);

      notifyListeners();
      return true;
    } catch (e) {
      print('❌ Error starting level: $e');
      return false;
    }
  }

  /// بدء لعبة جديدة (Random/Quick Play)
  Future<bool> startGame({
    required String language,
    required String type,
    required String difficulty,
    required BuildContext context, // Added context to access ConfigProvider
    int? timeLimit,
  }) async {
    try {
      print('🎮 Starting game: $language, $type, $difficulty');

      // إعادة تعيين الحالة
      _reset();
      _hintedIndex = null;
      _totalLevelTime = 0; // ⏱️ Reset total time

      // 1. Get Session Config (Puzzles per level)
      final configRepo = ConfigRepository();
      final config = await configRepo.getConfig();
      final puzzlesPerLevel = config.gameSettings.puzzlesPerLevel;

      // Log session start
      FirebaseAnalytics.instance.logEvent(
        name: 'game_start',
        parameters: {
          'language': language,
          'type': type,
          'difficulty': difficulty,
        },
      );

      // 2. Load puzzles for the session (Fetch batch size from config)
      // 🚀 RESTRICTION: Use batch size from config ONLY for Anagrams (Quick Play)
      // For Word Builder, we play one by one as requested.
      int batchSize = 1; 
      
      if (type == GameConstants.puzzleTypeAnagram) {
          try {
            final fullConfig = await configRepo.getConfig();
            batchSize = fullConfig.gameSettings.quickPlayBatchSize;
          } catch (e) {
            batchSize = 10; // Default fallback if config fails
            print('⚠️ Could not load batch size, using default 10');
          }
      }

      _sessionQueue = await _puzzleRepo.getRandomPuzzles(
        language: language,
        type: type,
        difficulty: difficulty,
        count: batchSize, 
        excludeIds: _playedPuzzleIds.toList(),
      );

      if (_sessionQueue.isEmpty) {
        print('🔄 Session pool empty, trying without exclusions');
        _sessionQueue = await _puzzleRepo.getRandomPuzzles(
          language: language,
          type: type,
          difficulty: difficulty,
          count: puzzlesPerLevel,
        );
      }

      if (_sessionQueue.isEmpty) {
        print('❌ No puzzles found');
        return false;
      }

      // 3. Initialize first puzzle with safety check
      if (_sessionQueue.isEmpty) {
        print('❌ ERROR: Session queue is empty when trying to initialize first puzzle');
        return false;
      }
      _currentWaveIndex = 0;
      _currentPuzzle = _sessionQueue[_currentWaveIndex];

      // Record played IDs
      for (var p in _sessionQueue) {
        _playedPuzzleIds.add(p.id);
      }
      if (_playedPuzzleIds.length > 50) {
        _playedPuzzleIds.removeAll(_playedPuzzleIds.take(_playedPuzzleIds.length - 50));
      }

      // تعيين المتغيرات
      _currentLanguage = language;
      _currentDifficulty = difficulty;
      _timeLimit = timeLimit;
      _gameState = GameState.playing;

      // 5. Load Settings
      await _loadGameSettings(type, difficulty);

      notifyListeners();
      print('✅ Game started: ${_currentPuzzle!.id}');
      return true;
    } catch (e) {
      print('❌ Error starting game: $e');
      return false;
    }
  }

  Future<void> _loadGameSettings(String type, String difficulty) async {
    final configRepo = ConfigRepository();
    
    // 1. Load Difficulty-based Points (Global Sync)
    try {
      final config = await configRepo.getConfig();
      final diffLevel = config.gameSettings.difficultySettings.getLevel(difficulty);
      _basePoints = diffLevel.points;
      _speedBonusTiers = config.gameSettings.speedBonusTiers; // Load Global Tiers
    } catch (e) {
      print('⚠️ Could not load difficulty points or global tiers: $e');
      _basePoints = _currentPuzzle?.points ?? 10;
    }

    // 2. Load mode-specific settings
    if (type == 'anagram') {
      try {
        final modeSettings = await configRepo.getGameModeSettings('anagram');
        if (modeSettings != null && modeSettings['settings'] != null) {
          final anagramSettings = modeSettings['settings'] as Map<String, dynamic>;
          _maxAttempts = anagramSettings['max_attempts'] ?? 0;
          _hintPenaltyPoints = anagramSettings['hint_penalty_points'] ?? 10;
          _noHintBonusPoints = anagramSettings['no_hint_bonus_points'] ?? 20;

          if (anagramSettings.containsKey('speed_bonus_tiers')) {
            final tiers = anagramSettings['speed_bonus_tiers'] as List<dynamic>;
            _speedBonusTiers = tiers.map<int>((e) => (e as num).toInt()).toList();
          }
        }
      } catch (e) {
        print('⚠️ Could not load anagram settings: $e');
      }
    } else if (type == GameConstants.puzzleTypeWordBuilder) {
      try {
        final settings = await configRepo.getGameModeSettings('word_builder');
        final wbSettings = settings?['settings'] as Map<String, dynamic>? ?? {};
        
        _hintPenaltyPoints = wbSettings['hint_penalty_points'] ?? 5;
        _noHintBonusPoints = wbSettings['no_hint_bonus_points'] ?? 20;
        _bonusWordReward = wbSettings['bonus_word_reward'] ?? 2;
        _pointsPerWord = wbSettings['points_per_word'] ?? 10;
        _diagonalBonusPoints = wbSettings['diagonal_bonus_points'] ?? 10;

        if (wbSettings.containsKey('speed_bonus_tiers')) {
          final tiers = wbSettings['speed_bonus_tiers'] as List<dynamic>;
          _speedBonusTiers = tiers.map<int>((e) => (e as num).toInt()).toList();
        }
      } catch (e) {
        print('⚠️ Could not load word builder settings: $e');
      }
    }
  }

  /// إعداد لغز للمعاينة (Admin Preview)
  void setPreviewPuzzle(Puzzle puzzle) {
    _reset();
    _currentPuzzle = puzzle;
    _gameState = GameState.playing;
    _startTimer();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // ⏱️ TIMER
  // ═══════════════════════════════════════════════════════════

  void _startTimer({bool reset = true}) {
    _timer?.cancel();
    if (reset) _timeElapsed = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // 🌦️ Weather Effect: Time flows differently
      // If modifier is 1.1, each real second counts as 1.1 "game seconds" (slower clock)
      // Actually the prompt says "time speed shrinks by 10%", so time elapsed should increase slower.
      // Or time limit expands. Let's make time_elapsed increment by (1.0 / modifier).
      
      _timeElapsed++; // Standard increment

      // فحص إذا انتهى الوقت
      if (hasTimeLimit) {
        // Adjust check based on modifier
        // If _timeModifier is 0.9 (rain), the effective time limit is reduced OR time feels slower.
        // User request: "If it rains, time speed shrinks by 10%" -> Puzzle timer lasts 10% LONGER? 
        // Or puzzles become harder? "تقلص سرعة الوقت في الألغاز بنسبة 10%" usually means things slow down.
        // So the player has 10% MORE real time to solve.
        
        double effectiveTimeLimit = _timeLimit! * _timeModifier;
        if (_timeElapsed >= effectiveTimeLimit.round()) {
           _onTimeUp();
        }
      }

      notifyListeners();
    });
  }

  /// ⏱️ Resume Timer manually (e.g. after countdown)
  void resumeTimer() {
    _gameState = GameState.playing; // 🎮 Ensure state is active
    _startTimer(reset: false);
    notifyListeners();
  }

  void saveGame({int additionalSeconds = 15}) {
    print('🐛 DEBUG: saveGame START | added=$additionalSeconds | state=$_gameState');
    
    // Always force setting state to playing to permit updates
    _gameState = GameState.playing; 
    
    if (hasTimeLimit) {
      // 🛡️ STRONG FIX v2: 
      // Ensure we add exactly 'additionalSeconds' to the CURRENT elapsed time.
      // This means Time Remaining = (TimeElapsed + 15) - TimeElapsed = 15.
      
      final currentElapsed = _timeElapsed;
      // We ignore the old limit. The new target is simply "Now + 15s"
      final newLimit = currentElapsed + additionalSeconds;

      print('🐛 DEBUG: Time Fix | Elapsed: $currentElapsed | NewLimit: $newLimit (Delta: ${newLimit - currentElapsed})');
      
      _timeLimit = newLimit;
    }
    
    _attempts = 0; 
    _saveCount++;
    
    // Restart timer cleanly
    _timer?.cancel();
    _startTimer(reset: false);
    
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // 🦸‍♂️ WIN STREAK SAVIOR
  // ═══════════════════════════════════════════════════════════

  /// Save streak using gems
  /// Returns true if successful, false otherwise
  Future<bool> saveStreakWithGems({
    required int gemCost,
    required BuildContext context,
  }) async {
    if (_userProvider == null) {
      print('❌ UserProvider not available');
      return false;
    }

    // Check if user has enough gems
    if (_userProvider!.currency?.diamonds == null || _userProvider!.currency!.diamonds < gemCost) {
      print('❌ Not enough gems. Required: $gemCost, Have: ${_userProvider!.currency?.diamonds ?? 0}');
      return false;
    }

    try {
      // Deduct gems
      final success = await _userProvider!.spendDiamonds(gemCost);
      
      if (!success) {
        print('❌ Failed to deduct gems');
        return false;
      }

      // Reset level state without resetting streak
      _resetLevelState();
      
      // Add bonus time
      saveGame(additionalSeconds: 30);
      
      print('✅ Streak saved with $gemCost gems');
      return true;
    } catch (e) {
      print('❌ Error saving streak with gems: $e');
      return false;
    }
  }

  /// Save streak by watching an ad
  /// Returns true if successful, false otherwise
  Future<bool> saveStreakWithAd({
    required BuildContext context,
  }) async {
    try {
      // TODO: Integrate with AdService to show rewarded ad
      // For now, we'll simulate a successful ad watch
      print('📺 Showing rewarded ad...');
      
      // Simulate ad watch delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Reset level state without resetting streak
      _resetLevelState();
      
      // Add bonus time (less than gem option)
      saveGame(additionalSeconds: 15);
      
      print('✅ Streak saved by watching ad');
      return true;
    } catch (e) {
      print('❌ Error saving streak with ad: $e');
      return false;
    }
  }

  /// Reset level state without resetting streak
  /// This is called when user uses Win Streak Savior
  void _resetLevelState() {
    // Reset attempts
    _attempts = 0;
    
    // Reset input
    _userInput = '';
    
    // Reset hints used
    _hintsUsed = 0;
    
    // Reset combo
    _resetCombo();
    
    // Set game state to playing
    _gameState = GameState.playing;
    
    // For Word Builder, we might want to keep found words
    // For Anagram, we reset everything
    
    notifyListeners();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _onTimeUp() {
    _stopTimer();
    
    // 🚩 Danger Path Special: Fixed 15s time up is an immediate failure
    if (_isDangerPath) {
      _gameState = GameState.failed;
      incrementHardModeAttempts(); // 🔥 Increment hard mode attempts
      HapticService.error();
      print('🔥 Danger Path: Time is up! Immediate failure.');
    } else {
      _gameState = GameState.failed;
      if (_currentDifficulty == GameConstants.diffHard) {
        incrementHardModeAttempts(); // 🔥 Increment hard mode attempts for hard difficulty too
      }
      HapticService.error();
    }
    
    // 📊 Log level fail analytics (time_up)
    final analytics = AnalyticsService();
    analytics.logLevelFail(_levelNumber ?? 0, 'time_up');
    
    notifyListeners();
    print('⏰ Time up!');
  }

  /// إيقاف مؤقت
  void pauseGame() {
    if (_gameState != GameState.playing) return;
    _stopTimer();
    _gameState = GameState.paused;
    notifyListeners();
  }

  /// استئناف
  void resumeGame() {
    if (_gameState != GameState.paused) return;
    _startTimer();
    _gameState = GameState.playing;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // ✍️ INPUT HANDLING
  // ═══════════════════════════════════════════════════════════

  /// تحديث إدخال المستخدم
  void updateInput(String input) {
    _userInput = input;
    notifyListeners();
  }

  /// مسح الإدخال
  void clearInput() {
    _userInput = '';
    notifyListeners();
  }

  void addLetter(String letter) {
    _userInput += letter;
    _hintedIndex = null; // 🧹 Clear hint when user interacts
    notifyListeners();
  }

  void removeLetter() {
    if (_userInput.isNotEmpty) {
      _userInput = _userInput.substring(0, _userInput.length - 1);
      _hintedIndex = null; // 🧹 Clear hint when user interacts
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ✅ VALIDATION
  // ═══════════════════════════════════════════════════════════

  /// فحص الإجابة (Anagram)
  Future<ValidationResult> submitAnswer() async {
    if (_currentPuzzle == null || !isPlaying) {
      return ValidationResult.invalid;
    }

    // 🛡️ Extra check: if attempts exhausted, don't proceed
    if (_maxAttempts > 0 && _attempts >= _maxAttempts) {
      _gameState = GameState.failed;
      
      // 📊 Log level fail analytics (wrong_words)
      final analytics = AnalyticsService();
      analytics.logLevelFail(_levelNumber ?? 0, 'wrong_words');
      
      notifyListeners();
      return ValidationResult.invalid;
    }

    _attempts++;
    notifyListeners();

    if (_currentPuzzle is AnagramPuzzle) {
      final puzzle = _currentPuzzle as AnagramPuzzle;
      // 🔤 Normalize both for strict/clean Arabic matching
      // 🛡️ Anti-Cheat: basic solving time check
      if (_timeElapsed < 1) {
        print('🛡️ Anti-Cheat: Puzzle solved too fast ($_timeElapsed s). Potential automation.');
        return ValidationResult.wrong;
      }

      final isCorrect = TextNormalizer.normalize(_userInput, _currentLanguage ?? 'ar') == 
                       TextNormalizer.normalize(puzzle.word, _currentLanguage ?? 'ar');

      // 🔐 Check for Secret Power-up Keywords
      final normalizedInput = TextNormalizer.normalize(_userInput, _currentLanguage ?? 'ar');
      if (normalizedInput == 'فريز' || normalizedInput == 'freeze') {
        _applyFreezePowerUp();
        _userInput = '';
        notifyListeners();
        return ValidationResult.invalid; // Not a correct answer, but triggered powerup
      }

      if (isCorrect) {
        HapticService.success();
        _registerSuccess();
        await _onPuzzleCompleted();
        return ValidationResult.correct;
      } else {
        HapticService.light();
        // Check if attempts exceeded
        if (_maxAttempts > 0 && _attempts >= _maxAttempts) {
          _gameState = GameState.failed;
          if (_isDangerPath || _currentDifficulty == GameConstants.diffHard) {
            incrementHardModeAttempts(); // 🔥 Increment hard mode attempts
          }
          HapticService.error();
          _stopTimer();
          notifyListeners();
        }
        return ValidationResult.wrong;
      }
    }

    return ValidationResult.invalid;
  }

  /// إضافة كلمة (Word Builder)
  ValidationResult addWord(String word) {
    if (_currentPuzzle == null || !isPlaying) {
      return ValidationResult.invalid;
    }

    if (_currentPuzzle is WordBuilderPuzzle) {
      final puzzle = _currentPuzzle as WordBuilderPuzzle;

      // فحص إذا كانت الكلمة صحيحة (Target Word)
      if (puzzle.isValidWord(word)) {
        // فحص إذا كانت مكررة
        if (_foundWords.contains(word.toLowerCase())) {
          return ValidationResult.duplicate;
        }

        // إضافة الكلمة
        _foundWords.add(word.toLowerCase());
        _currentScore += _pointsPerWord;

        // فحص إذا تم حل اللغز
        if (puzzle.isSolved(_foundWords)) {
          _registerSuccess();
          _onPuzzleCompleted();
        } else {
          _saveSession(); // 💾 Save progress after each word
        }

        notifyListeners();
        return ValidationResult.correct;
      }

      // فحص إذا كانت كلمة إضافية (Bonus Word)
      if (puzzle.isBonusWord(word)) {
        if (_foundWords.contains(word.toLowerCase())) {
          return ValidationResult.duplicate;
        }
        
        _foundWords.add(word.toLowerCase());
        // Bonus words typically give the bonus reward immediately or at the end
        // Here we add it to the score
        _currentScore += _bonusWordReward;
        
        notifyListeners();
        return ValidationResult.correct;
      }

      return ValidationResult.wrong;
    }

    return ValidationResult.invalid;
  }

  // ═══════════════════════════════════════════════════════════
  // 🏆 COMPLETION
  // ═══════════════════════════════════════════════════════════

  Future<void> _onPuzzleCompleted() async {
    _stopTimer();
    _totalLevelTime += _timeElapsed; // ⏱️ Accumulate time spent in this wave
    
    int oldScore = _totalSessionScore;
    _calculateScore(); // Calculate score for this wave
    int waveScore = _currentScore - oldScore;

    // 🔒 SECURITY: Verify level completion before awarding rewards (Passive Mode)
    // This logs suspicious activity but does NOT block rewards to avoid false positives
    await _security.verifyLevelCompletion(
      levelId: _currentPuzzle?.id ?? 'unknown',
      levelNumber: _levelNumber ?? 0,
      score: _currentScore,
      maxPossibleScore: _calculateMaxScore(),
      timeSpent: _totalLevelTime,
      hintsUsed: _hintsUsed,
    );

    // 🏆 Victory Vault Streak Bonus: Double XP if streak is high
    if (_userProvider != null && _userProvider!.progress!.winStreak >= 3) {
      print('🔥 STREAK BONUS: Doubling wave score!');
      _currentScore += waveScore;
      _totalSessionScore = _currentScore;
      waveScore *= 2; // For recording purposes
    }

    // 🎯 Record Puzzle Solved (XP, Quests, Stats)
    if (_userProvider != null) {
      _userProvider!.recordPuzzleSolved(
        scoreEarned: waveScore,
        timeSpent: _timeElapsed,
        hintsUsed: _hintsUsed,
        sagaLevel: _levelNumber,
      ).catchError((e) => print('❌ Error recording puzzle: $e'));
    }
    
    print('🏆 Wave Completed: $currentWave / $totalWaves (Index: $_currentWaveIndex)');
    
    if (hasMoreWaves) {
      print('➡️ Moving to next wave...');
      _gameState = GameState.waveCompleted;
      notifyListeners();
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        nextWave(); // Using the updated nextWave logic
      });
    } else {
      print('🏁 No more waves (Last Wave: $isLastWave). Completing level.');
      _completeLevel();
    }
  }

  void nextWave() {
    // 🛡️ SAFETY CHECK: Ensure we have puzzles in the queue
    if (_sessionQueue.isEmpty) {
      print('❌ ERROR: Cannot advance to next wave - session queue is empty');
      _completeLevel();
      return;
    }
    
    // 🛡️ SAFETY CHECK: Ensure current index is within valid range
    if (_currentWaveIndex < 0 || _currentWaveIndex >= _sessionQueue.length) {
      print('❌ ERROR: Current wave index $_currentWaveIndex is out of bounds (queue length: ${_sessionQueue.length})');
      _currentWaveIndex = 0;
    }
    
    if (_currentWaveIndex < _sessionQueue.length - 1) {
      _currentWaveIndex++;
      _currentPuzzle = _sessionQueue[_currentWaveIndex];
      
      // Reset puzzle-specific state but keep score/session tracking
      _userInput = '';
      _foundWords.clear();
      _attempts = 0;
      _hintsUsed = 0;
      _saveCount = 0;
      _timeElapsed = 0;
      _hintedIndex = null;
      
      _gameState = GameState.playing;
      _startTimer();
      
      // 💾 Save Session immediately when starting new wave
      // This ensures Skips are persisted, and regular progression is checkpointed
      _saveSession();
      
      notifyListeners();
    } else {
      print('🏁 No more waves available (Index: $_currentWaveIndex, Queue Length: ${_sessionQueue.length})');
      _completeLevel();
    }
  }

  void _completeLevel() {
    _stopTimer();
    
    // 📊 Log level complete analytics
    final analytics = AnalyticsService();
    analytics.logLevelComplete(
      _levelNumber ?? 0,
      _totalLevelTime,
      _hintsUsed,
    );

    // Legacy Firebase Analytics (keep for backward compatibility)
    FirebaseAnalytics.instance.logLevelEnd(
      levelName: 'Level_$levelNumber',
      success: 1,
    );

    _gameState = GameState.completed;
    // 🧹 REMOVED: _clearSession(); // Moved to manual call in UI to ensure progression save first
    
    // 🔥 Schedule Streak Reminder for tomorrow 8 PM
    NotificationService().scheduleStreakReminder(
      days: 0, // In a real app, calculate actual streak days from UserProvider
      isArabic: true, // Should be based on LanguageProvider
    );

    notifyListeners();
    print('🎉 Level completed! Score: $_currentScore');
  }

  void _registerSuccess() {
    final now = DateTime.now();
    
    if (_lastWordTime != null) {
      final difference = now.difference(_lastWordTime!).inMilliseconds;
      
      if (difference <= _comboThresholdMs) {
        _comboCount++;
        if (_comboCount >= 2) {
          _isComboActive = true;
          _scoreMultiplier = 2; // Fixed x2 multiplier for combo phase as per prompt earlier logic
          _comboMessage = _getComboText();
          _triggerComboEffects();
        }
      } else {
        _comboCount = 1;
        _isComboActive = false;
        _scoreMultiplier = 1;
      }
    } else {
      _comboCount = 1;
    }
    
    _lastWordTime = now;
    
    // Auto-reset _isComboActive and multiplier after 3 seconds of inactivity
    Future.delayed(const Duration(seconds: 3), () {
      if (DateTime.now().difference(_lastWordTime!).inMilliseconds >= 3000) {
        _isComboActive = false;
        _scoreMultiplier = 1;
        _comboMessage = '';
        notifyListeners();
      }
    });

    notifyListeners();
  }

  void _triggerComboEffects() {
    if (_comboCount >= 3) {
      HapticFeedback.heavyImpact();
      AudioService().playSuccess();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _resetCombo() {
    _comboCount = 0;
    _scoreMultiplier = 1;
    _isComboActive = false;
    _comboMessage = '';
    _lastWordTime = null;
  }

  String _getComboText() {
    if (_comboCount >= 10) return "UNSTOPPABLE!";
    if (_comboCount >= 7) return "AMAZING!";
    if (_comboCount >= 5) return "FANTASTIC!";
    return "AWESOME!";
  }

  void resetComboMessage() {
    _comboMessage = '';
    notifyListeners();
  }

  // Score Breakdown
  int _lastBasePoints = 0;
  int _lastSpeedBonus = 0;
  int _lastNoHintBonus = 0;
  int _lastHintPenalty = 0;
  int _lastBonusWordPoints = 0;

  int get lastBasePoints => _lastBasePoints;
  int get lastSpeedBonus => _lastSpeedBonus;
  int get lastNoHintBonus => _lastNoHintBonus;
  int get lastHintPenalty => _lastHintPenalty;
  int get lastBonusWordPoints => _lastBonusWordPoints;

  void _calculateScore() {
    if (_currentPuzzle == null) return;

    // Use difficulty-based base points for both modes to ensure consistency with Admin settings
    _lastBasePoints = _basePoints;
    
    if (_currentPuzzle is WordBuilderPuzzle) {
      final puzzle = _currentPuzzle as WordBuilderPuzzle;
      final bonusWordsFound = _foundWords.where((w) => puzzle.isBonusWord(w)).length;
      _lastBonusWordPoints = bonusWordsFound * _bonusWordReward;
    } else {
      _lastBonusWordPoints = 0;
    }

    _lastSpeedBonus = 0;
    _lastNoHintBonus = 0;
    _lastHintPenalty = 0;

    // 🚀 5-Tier Speed Bonus Logic (20% intervals)
    if (hasTimeLimit && _speedBonusTiers.length >= 5) {
      final timeUsedPercentage = _timeElapsed / _timeLimit!;
      
      int bucketIndex = (timeUsedPercentage * 5).floor().clamp(0, 4);
      
      double bonusPct = _speedBonusTiers[bucketIndex].toDouble();
      _lastSpeedBonus = (_lastBasePoints * (bonusPct / 100)).round();
      print('⏱️ Speed Bonus: Bucket $bucketIndex | BonusPct $bonusPct% | Bonus $_lastSpeedBonus');
    } else if (hasTimeLimit) {
      // Legacy / Fallback
      final timeUsedPercentage = _timeElapsed / _timeLimit!;
      if (timeUsedPercentage < 0.5) {
        _lastSpeedBonus = (_lastBasePoints * 0.5).round();
      } else if (timeUsedPercentage < 0.75) {
        _lastSpeedBonus = (_lastBasePoints * 0.25).round();
      }
    }

    // Hint Penalty
    _lastHintPenalty = _hintsUsed * _hintPenaltyPoints;

    // No Hint Bonus (Intelligence Reward)
    if (_hintsUsed == 0) {
      _lastNoHintBonus = _noHintBonusPoints;
    }

    // 🚩 Danger Path Bonus: 2x everything
    int waveScore = (_lastBasePoints + _lastSpeedBonus + _lastNoHintBonus + _lastBonusWordPoints) - _lastHintPenalty;
    
    // Check if we are in danger path from level number or a new flag
    // For now, let's use a flag that should be saved in GameProvider
    if (_isDangerPath) {
       waveScore *= 2;
    }
    
    if (waveScore < 0) waveScore = 0;
    
    // التحديث التراكمي للسكور الإجمالي
    _currentScore += waveScore;
    _totalSessionScore = _currentScore;
    
    print('📊 Wave Score: $waveScore | Total Score: $_currentScore');
  }

  /// 🔒 Calculate maximum possible score for security verification
  /// This estimates the theoretical maximum score a player could achieve
  int _calculateMaxScore() {
    if (_currentPuzzle == null) return 0;

    // Base points from difficulty
    int maxScore = _basePoints;

    // Add maximum speed bonus (100% of base points)
    maxScore += _basePoints;

    // Add no-hint bonus
    maxScore += _noHintBonusPoints;

    // Add bonus word points for Word Builder
    if (_currentPuzzle is WordBuilderPuzzle) {
      final puzzle = _currentPuzzle as WordBuilderPuzzle;
      final maxBonusWords = puzzle.bonusWords?.length ?? 0;
      maxScore += maxBonusWords * _bonusWordReward;
    }

    // Danger Path doubles everything
    if (_isDangerPath) {
      maxScore *= 2;
    }

    return maxScore;
  }

  /// الحصول على عدد النجوم (1-3)
  int getStars() {
    if (_currentPuzzle is WordBuilderPuzzle) {
      final puzzle = _currentPuzzle as WordBuilderPuzzle;
      return puzzle.calculateStars(_foundWords);
    }

    // للـ Anagram
    if (_hintsUsed == 0 && _attempts == 1) return 3;
    if (_hintsUsed <= 1 && _attempts <= 2) return 2;
    return 1;
  }

  // ═══════════════════════════════════════════════════════════
  // 💡 HINTS
  // ═══════════════════════════════════════════════════════════

  /// 💡 Professional Hint Logic
  /// Returns the character that should be revealed at a specific position
  Map<String, dynamic>? useHintProfessional() {
    print('🐛 DEBUG: useHintProfessional called. Puzzle: $_currentPuzzle, isPlaying: $isPlaying, State: $_gameState');
    
    // 🛡️ Fix: Allow hints even if paused (dialogs pause the game)
    if (_currentPuzzle == null || (_gameState != GameState.playing && _gameState != GameState.paused)) {
      print('❌ Hint rejected due to invalid state: $_gameState');
      return null;
    }

    // 🚩 Danger Path Restriction
    if (_isDangerPath) {
       print('🔥 No hints allowed on danger paths!');
       return {
         'text': 'لا يسمح بالمساعدة في طريق الخطر!',
         'type': 'error'
       };
    }

    _hintsUsed++;
    
    if (_currentPuzzle is AnagramPuzzle) {
      final puzzle = _currentPuzzle as AnagramPuzzle;
      final targetWord = TextNormalizer.normalize(puzzle.word, _currentLanguage ?? 'ar');
      
      // Find first empty or incorrect position
      int hintIndex = -1;
      for (int i = 0; i < targetWord.length; i++) {
        final userInputChar = i < _userInput.length 
            ? TextNormalizer.normalize(_userInput[i], _currentLanguage ?? 'ar') 
            : '';
        final targetChar = targetWord[i];
        
        if (i >= _userInput.length || userInputChar != targetChar) {
          hintIndex = i;
          print('🐛 DEBUG: Hint target found at index $i (Need "$targetChar", Have "$userInputChar")');
          break;
        }
      }

      if (hintIndex != -1) {
        String hintChar = targetWord[hintIndex];
        print('🐛 DEBUG: Hint found - index: $hintIndex, char: $hintChar');
        
        // Update user input to include the correct char at that position
        if (hintIndex < _userInput.length) {
          // Replace character
          List<String> chars = _userInput.split('');
          chars[hintIndex] = hintChar;
          _userInput = chars.join('');
        } else {
          // Append if out of bounds
          _userInput += hintChar;
        }

        _hintedIndex = hintIndex;
        print('🐛 DEBUG: _hintedIndex set to: $_hintedIndex');
        
        notifyListeners();
        return {
          'index': hintIndex,
          'char': hintChar,
          'type': 'letter'
        };
      } else {
        print('🐛 DEBUG: No hint index found (word might be fully correct/normalized match issue)');
      }
    }

    notifyListeners();
    return {
      'text': _currentPuzzle!.hint,
      'type': 'text'
    };
  }

  /// تخطي اللغز - Skip Puzzle (with logic for session handling)
  void skipPuzzle() {
    if (_gameState != GameState.playing) return;
    
    // 🚩 Danger Path Restriction
    if (_isDangerPath) {
       print('🔥 No skips allowed on danger paths!');
       return;
    }
    
    _stopTimer();
    _gameState = GameState.skipped;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 RESET
  // ═══════════════════════════════════════════════════════════

  void _reset() {
    _stopTimer();
    _currentPuzzle = null;
    _gameState = GameState.idle;
    _timeElapsed = 0;
    _timeLimit = null;
    _userInput = '';
    _foundWords.clear();
    _attempts = 0;
    _hintsUsed = 0;
    _currentScore = 0;
    _bonusMultiplier = 1;
    _hintedIndex = null;
    _timeModifier = 1.0;
    _ghostTime = null;
    _resetCombo();
  }

  /// ❄️ Power-up: Freeze Time for 5 seconds
  void _applyFreezePowerUp() {
    print('🧊 FREEZE POWER-UP ACTIVATED');
    _stopTimer();
    HapticService.heavy();
    Future.delayed(const Duration(seconds: 5), () {
      if (_gameState == GameState.playing) {
        _startTimer(reset: false);
      }
    });
  }

  /// إنهاء اللعبة (Reset only)
  void endGame() {
    // _clearSession(); // ❌ Don't clear session on quit, we want to resume!
    _reset();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // 💾 PERSISTENCE (Resume Feature)
  // ═══════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════
  // 💾 PERSISTENCE (Firestore)
  // ═══════════════════════════════════════════════════════════

  UserProvider? _userProvider;
  
  // Call this to injecting UserProvider instance (usually in change notifier proxy provider or init)
  void updateUserProvider(UserProvider userProvider) {
    _userProvider = userProvider;
    notifyListeners();
  }

  Future<void> _saveSession() async {
    if (_levelNumber == null || _userProvider == null) return;
    
    // 🛡️ ONLY save session if it's the player's CURRENT progress level
    // This prevents creating active sessions when the player is re-playing old levels.
    final currentSagaLevel = _userProvider!.progress?.currentLevel ?? 1;
    if (_levelNumber != currentSagaLevel) {
      print('ℹ️ Skipping session save for Level $_levelNumber (Re-playing old level)');
      return;
    }

    // Save current session to Firestore
    await _userProvider!.saveLevelSession(
      levelNumber: _levelNumber!, 
      waveIndex: _currentWaveIndex, // Current wave (or next if updated)
      currentScore: _currentScore,
      totalLevelTime: _totalLevelTime, // ⏱️ Persist it
      foundWords: _foundWords // Save found words for Word Builder
    );
  }

  Future<Map<String, dynamic>?> _loadSession(int levelNumber) async {
    if (_userProvider == null) return null;

    // 🛡️ ONLY load session if it's the current saga level
    final currentSagaLevel = _userProvider!.progress?.currentLevel ?? 1;
    if (levelNumber != currentSagaLevel) {
      print('ℹ️ Skipping session load for Level $levelNumber (NOT current progression level)');
      return null;
    }

    return _userProvider!.getLevelSession(levelNumber);
  }

  Future<bool> hasSavedSession(int levelNumber) async {
    if (_userProvider == null) return false;
    final session = _userProvider!.getLevelSession(levelNumber);
    return session != null;
  }

  Future<void> _clearSession() async {
    if (_levelNumber == null || _userProvider == null) return;
    await _userProvider!.clearLevelSession(_levelNumber!);
  }
  
  // ═══════════════════════════════════════════════════════════
  // 🔥 HARD MODE TRACKING METHODS
  // ═══════════════════════════════════════════════════════════
  
  /// Reset hard mode tracking (called on success or mode change)
  void resetHardModeTracking() {
    _hardModeAttempts = 0;
    _hardModeFailedPuzzles = 0;
    _hardModeStartTime = null;
    notifyListeners();
  }
  
  /// Increment hard mode attempts (called on level failure)
  void incrementHardModeAttempts() {
    _hardModeAttempts++;
    notifyListeners();
    print('🔥 Hard Mode Attempts: $_hardModeAttempts/$_maxHardModeAttempts');
  }
  
  /// Increment failed puzzles count
  void incrementHardModeFailedPuzzles() {
    _hardModeFailedPuzzles++;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 ENUMS
// ═══════════════════════════════════════════════════════════════

enum GameState {
  idle,
  playing,
  paused,
  completed,
  waveCompleted, // 🌊 Added for multi-wave transitions
  failed,
  skipped,
}

enum ValidationResult {
  correct,
  wrong,
  duplicate,
  invalid,
}