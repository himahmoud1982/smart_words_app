import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/game_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/puzzle_model.dart';
import '../../utils/constants.dart';
import '../../widgets/modern_widgets.dart';
import '../../services/puzzle_repository.dart'; // Added
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/map/glass_dialog.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firebase_service.dart';
import '../../services/realtime_game_service.dart';
import '../../services/social_share_service.dart';

class BattleGameScreen extends StatefulWidget {
  final String matchId;
  final String opponentId; // Added
  final String opponentName;
  final bool isBot;
  final String? playerAvatar;
  final String? opponentAvatar;

  const BattleGameScreen({
    super.key,
    required this.matchId,
    required this.opponentId, // Added
    required this.opponentName,
    this.isBot = false,
    this.playerAvatar,
    this.opponentAvatar,
  });

  @override
  State<BattleGameScreen> createState() => _BattleGameScreenState();
}

class _BattleGameScreenState extends State<BattleGameScreen> {
  int _playerScore = 0;
  int _opponentScore = 0;
  int _timeLeft = 60;
  Timer? _gameTimer;
  Timer? _opponentTimer;
  bool _isGameOver = false;
  Map<String, dynamic>? _opponentProfile;
  
  // Gameplay State
  List<String> _letters = [];
  String _userInput = "";
  String _targetWord = "";
  String _hint = "";
  bool _isLoadingPuzzle = true;
  late math.Random _rng;
  
  // 🔥 COMBO SYSTEM
  int _comboCount = 0;
  double _comboMultiplier = 1.0;
  Timer? _comboTimer;
  bool _isOnFire = false;
  
  // ⚡ POWER-UP SYSTEM
  int _powerUpTimeBonus = 1;   // +10 seconds
  int _powerUpHint = 1;        // Reveal letter
  int _powerUpFreeze = 1;      // Freeze opponent
  int _powerUpBomb = 0;        // Clear opponent input
  bool _opponentFrozen = false;
  Timer? _freezeTimer;
  String? _activePowerUp;
  
  StreamSubscription? _matchSubscription;
  StreamSubscription? _scoreSubscription;
  StreamSubscription? _emoteSubscription;
  final FirebaseFirestore _firestore = FirebaseService().firestore;
  final RealtimeGameService _realtime = RealtimeGameService();
  
  // Emote State
  String? _lastOpponentEmote;
  Timer? _emoteTimer;
  String _opponentStatus = 'online'; // Added Presence state
  StreamSubscription? _statusSubscription;

  @override
  void initState() {
    super.initState();
    _rng = math.Random(widget.matchId.hashCode);
    final up = Provider.of<UserProvider>(context, listen: false);
    _realtime.initMatch(widget.matchId, up.user!.uid);
    _loadNextPuzzle();
    _startGameTimer();
    _startOpponentSimulation();
    _listenToRealtimeData();
  }

  void _listenToRealtimeData() {
    if (widget.isBot || widget.matchId.startsWith('bot_')) {
      _opponentProfile = {'username': widget.opponentName, 'eloRating': 1000};
      return;
    }
    
    // Fetch opponent info from matchmaking doc or social service
    _firestore.collection('matchmaking').doc(widget.matchId.split('_').firstWhere((id) => id != Provider.of<UserProvider>(context, listen: false).user?.uid, orElse: () => ''))
      .get().then((doc) {
        if (doc.exists && mounted) {
          setState(() => _opponentProfile = doc.data());
        }
      });

    _scoreSubscription = _realtime.getScoresStream().listen((scores) {
      final up = Provider.of<UserProvider>(context, listen: false);
      final currentUserId = up.user!.uid;

      scores.forEach((key, value) {
        if (key != currentUserId && mounted) {
          setState(() => _opponentScore = value);
        }
      });
    });

    _emoteSubscription = _realtime.getEmotesStream().listen((emoteData) {
      final up = Provider.of<UserProvider>(context, listen: false);
      if (emoteData['senderId'] != up.user!.uid && mounted) {
        setState(() {
          _lastOpponentEmote = emoteData['emoteId'];
        });
        _emoteTimer?.cancel();
        _emoteTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _lastOpponentEmote = null);
        });
      }
    });

    // 🌐 Presence Listener
    final opponentId = widget.opponentId;
    if (opponentId.isNotEmpty && !widget.isBot) {
      _statusSubscription = _realtime.getOpponentStatusStream(opponentId).listen((status) {
        if (mounted) setState(() => _opponentStatus = status);
      });
    }
  }

  // Puzzle Queue
  List<Puzzle> _battleQueue = [];
  int _queueIndex = 0;
  Puzzle? _currentPuzzle;
  
  // Word Builder State
  List<String> _selectedCells = []; // "row-col" format
  final List<String> _foundBattleWords = []; // For WB mode

  void _loadNextPuzzle() async {
    setState(() => _isLoadingPuzzle = true);
    final lp = Provider.of<LanguageProvider>(context, listen: false);

    // 1. Initial Load if queue is empty
    if (_battleQueue.isEmpty) {
      final repo = PuzzleRepository(); // Singleton
      
      // Fetch batch of Anagrams
      final anagrams = await repo.getPuzzles(
        language: lp.puzzleLanguage, 
        type: GameConstants.puzzleTypeAnagram, 
        difficulty: GameConstants.diffMedium, // Standard battle diff
        limit: 10
      );
      
      // Fetch batch of Word Builders
      final wordBuilders = await repo.getPuzzles(
        language: lp.puzzleLanguage, 
        type: GameConstants.puzzleTypeWordBuilder, 
        difficulty: GameConstants.diffMedium,
        limit: 10
      );

      // Combine
      List<Puzzle> pool = [...anagrams, ...wordBuilders];
      
      // Fallback if DB is empty
      if (pool.isEmpty) {
         // Create dummy puzzles
         pool = [
           AnagramPuzzle(
             id: 'dummy1', language: lp.puzzleLanguage, difficulty: 'medium', 
             word: 'BATTLE', scrambled: 'TTELBA', hint: 'Fight', points: 10, hash: '1', category: 'gen', createdAt: DateTime.now()
           ),
           WordBuilderPuzzle(
             id: 'dummy2', language: lp.puzzleLanguage, difficulty: 'medium',
             grid: [['W','A','R'],['T','O','P'],['S','E','T']],
             targetWords: ['WAR', 'TOP', 'SET', 'WARS', 'POT'],
             totalPossible: 5, // ADDED: Missing required parameter
             hint: 'Conflict', points: 15, hash: '2', minWords: 3, category: 'gen', isActive: true, createdAt: DateTime.now()
           )
         ];
      }

      // SHUFFLE DETERMINISTICALLY using matchId seed
      // 1. Sort by ID (Stable order)
      pool.sort((a, b) => a.id.compareTo(b.id));

      // 2. Shuffle with seeded RNG
      pool.shuffle(_rng);
      _battleQueue = pool;
    }

    // 2. Pick next
    if (_queueIndex < _battleQueue.length) {
      _currentPuzzle = _battleQueue[_queueIndex];
      _queueIndex++;
      
      // Setup UI/Logic based on type
      _userInput = "";
      _selectedCells = [];
      _foundBattleWords.clear();

      if (_currentPuzzle is AnagramPuzzle) {
        final p = _currentPuzzle as AnagramPuzzle;
        _targetWord = p.word;
        _hint = p.hint;
        _letters = p.scrambled.split(''); // Already scrambled from DB, or we can re-scramble
      } else if (_currentPuzzle is WordBuilderPuzzle) {
        final p = _currentPuzzle as WordBuilderPuzzle;
        _targetWord = "BUILD ${p.minWords} WORDS"; // Prompt
        _hint = p.hint;
        _letters = []; // Clear for WB
      }
    } else {
      // Loop or fetch more? For now loop
      _queueIndex = 0;
      _loadNextPuzzle(); // Recursive to pick first
      return;
    }

    setState(() => _isLoadingPuzzle = false);
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _endGame();
      }
    });
  }

  void _startOpponentSimulation() {
    // If it's a BOT, use the simulated valid timer
    if (widget.isBot || widget.matchId.startsWith('bot_')) {
      _runBotLogic();
    } else {
      // RTDB listener handled in _listenToRealtimeData
    }
  }

  /// BOT HUMANIZATION LOGIC
  void _runBotLogic() async {
    while (!_isGameOver && mounted) {
      // 1. Variable delay based on word length/difficulty
      // Average human speed: 2-5 seconds per word
      int baseDelay = 3000; 
      int randomDelay = _rng.nextInt(2000);
      await Future.delayed(Duration(milliseconds: baseDelay + randomDelay));

      if (_isGameOver || !mounted) break;

      // 2. 15% Chance to make a mistake
      bool makeMistake = _rng.nextDouble() < 0.15;
      
      if (makeMistake) {
        // "Think" then "Select wrong" then "Delete"
        await Future.delayed(const Duration(milliseconds: 1000));
        // (Visual feedback not implemented for bot path, just simulated delay)
        await Future.delayed(const Duration(milliseconds: 1000)); // Correction time
      }

      // 3. Score Gain
      setState(() {
        _opponentScore += 10 + (_rng.nextInt(10));
      });

      // 4. Occasional Emote from bot
      if (_rng.nextDouble() < 0.1) {
        String botEmote = ['smile', 'angry', 'gg', 'laugh'][_rng.nextInt(4)];
        setState(() => _lastOpponentEmote = botEmote);
        _emoteTimer?.cancel();
        _emoteTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _lastOpponentEmote = null);
        });
      }
    }
  }

  Future<void> _updateScoreInFirestore() async {
    final up = Provider.of<UserProvider>(context, listen: false);
    
    // Sync to Realtime DB (Primary for active game)
    _realtime.updateScore(_playerScore);

    // Keep Firestore updated at the end or occasionally (Optional)
    if (widget.isBot || widget.matchId.startsWith('bot_')) return;
    try {
      await _firestore.collection('matches').doc(widget.matchId).update({
        'scores.${up.user!.uid}': _playerScore
      });
    } catch (e) {
      print("Error updating score: $e");
    }
  }

  void _onLetterTap(String letter, int index) {
    if (_isGameOver) return;
    
    // ANAGRAM MODE LOGIC
    if (_currentPuzzle is AnagramPuzzle) {
        setState(() {
          _userInput += letter;
          if (_userInput.length == _targetWord.length) {
            // Normalize for comparison
            if (_userInput.toUpperCase() == _targetWord.toUpperCase()) {
              // 🔥 Use combo system instead of direct scoring
              final basePoints = 10 + (_timeLeft ~/ 2);
              _onCorrectAnswer(basePoints);
              _loadNextPuzzle();
            } else {
              _userInput = ""; // Clear on wrong guess
              // Reset combo on wrong answer
              _comboCount = 0;
              _comboMultiplier = 1.0;
              _isOnFire = false;
            }
          }
        });
    }
  }

  // WORD BUILDER GESTURE HANDLERS
  void _onPanStart(DragStartDetails details, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    _selectedCells.clear();
    _handleGesture(details.localPosition, constraints, rows, cols, grid);
  }

  void _onPanUpdate(DragUpdateDetails details, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    _handleGesture(details.localPosition, constraints, rows, cols, grid);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_selectedCells.isNotEmpty && _currentPuzzle is WordBuilderPuzzle) {
      _submitWordBuilderAttempt();
    }
    setState(() {
      _selectedCells.clear(); // Visual clear, logic submit happened
    });
  }

  void _handleGesture(Offset localPos, BoxConstraints constraints, int rows, int cols, List<List<String>> grid) {
    final double padding = 10;
    final double totalWidth = constraints.maxWidth;
    final double cellSize = (totalWidth - (cols - 1) * padding) / cols;
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    int col = (localPos.dx / (cellSize + padding)).floor();
    int row = (localPos.dy / (cellSize + padding)).floor();

    if (row >= 0 && row < rows && col >= 0 && col < cols) {
       // Correct for RTL
       final int actualCol = isRTL ? (cols - 1 - col) : col;
       final key = "$row-$actualCol";
       
       if (!_selectedCells.contains(key)) {
         if (_selectedCells.isEmpty || _isAdjacent(_selectedCells.last, key)) {
            setState(() {
               _selectedCells.add(key);
               // Update visual input from selection
               final puzzle = _currentPuzzle as WordBuilderPuzzle;
               final p = _parseKey(key);
               _userInput += puzzle.grid[p.row][p.col];
            });
         }
       }
    }
  }

  bool _isAdjacent(String k1, String k2) {
    final p1 = _parseKey(k1);
    final p2 = _parseKey(k2);
    return (p1.row - p2.row).abs() <= 1 && (p1.col - p2.col).abs() <= 1;
  }
  
  ({int row, int col}) _parseKey(String k) {
     final s = k.split('-');
     return (row: int.parse(s[0]), col: int.parse(s[1]));
  }

  void _submitWordBuilderAttempt() {
    if (_userInput.isEmpty) return;
    
    final puzzle = _currentPuzzle as WordBuilderPuzzle;
    final word = _userInput;
    
    bool isValid = puzzle.targetWords.contains(word) && !_foundBattleWords.contains(word);
    
    if (isValid) {
       _foundBattleWords.add(word);
       // 🔥 Use combo system
       _onCorrectAnswer(5);
       _userInput = ""; // Clear input preview
       
       // Check if level complete (Min words reached)
       if (_foundBattleWords.length >= puzzle.minWords) {
          _onCorrectAnswer(10); // Completion bonus with combo
          Future.delayed(const Duration(milliseconds: 500), _loadNextPuzzle);
       }
    } else {
       _userInput = ""; // Failed
       // Reset combo on invalid word
       setState(() {
         _comboCount = 0;
         _comboMultiplier = 1.0;
         _isOnFire = false;
       });
    }
  }

  void _onDeleteTap() {
    if (_userInput.isNotEmpty && !_isGameOver) {
      setState(() {
        _userInput = _userInput.substring(0, _userInput.length - 1);
      });
    }
  }

  // 🔀 SHUFFLE LETTERS
  void _shuffleLetters() {
    if (_isGameOver) return;
    setState(() {
      _letters.shuffle();
    });
  }

  // 🔥 COMBO SYSTEM - Call this on every correct answer
  void _onCorrectAnswer(int basePoints) {
    setState(() {
      _comboCount++;
      
      // Calculate multiplier based on combo streak
      if (_comboCount >= 5) {
        _comboMultiplier = 3.0;
        _isOnFire = true;
      } else if (_comboCount >= 3) {
        _comboMultiplier = 2.0;
        _isOnFire = false;
      } else if (_comboCount >= 2) {
        _comboMultiplier = 1.5;
        _isOnFire = false;
      } else {
        _comboMultiplier = 1.0;
        _isOnFire = false;
      }
      
      // Apply multiplier to score
      final finalPoints = (basePoints * _comboMultiplier).round();
      _playerScore += finalPoints;
      
      // Reset combo timer (5 seconds to maintain combo)
      _comboTimer?.cancel();
      _comboTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          setState(() {
            _comboCount = 0;
            _comboMultiplier = 1.0;
            _isOnFire = false;
          });
        }
      });
    });
    
    _updateScoreInFirestore();
  }

  // ⚡ POWER-UP SYSTEM
  void _usePowerUp(String type) {
    if (_isGameOver) return;
    
    setState(() {
      switch (type) {
        case 'time':
          if (_powerUpTimeBonus > 0) {
            _powerUpTimeBonus--;
            _timeLeft += 10;
            _activePowerUp = 'time';
          }
          break;
        case 'hint':
          if (_powerUpHint > 0 && _currentPuzzle is AnagramPuzzle) {
            _powerUpHint--;
            // Reveal first missing letter
            if (_userInput.length < _targetWord.length) {
              _userInput += _targetWord[_userInput.length];
            }
            _activePowerUp = 'hint';
          }
          break;
        case 'freeze':
          if (_powerUpFreeze > 0) {
            _powerUpFreeze--;
            _opponentFrozen = true;
            _activePowerUp = 'freeze';
            // Slow down bot for 5 seconds
            _freezeTimer?.cancel();
            _freezeTimer = Timer(const Duration(seconds: 5), () {
              if (mounted) setState(() => _opponentFrozen = false);
            });
          }
          break;
        case 'bomb':
          if (_powerUpBomb > 0) {
            _powerUpBomb--;
            // Visual bomb effect (opponent's UI resets)
            _activePowerUp = 'bomb';
          }
          break;
      }
    });
    
    // Clear active power-up indicator after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _activePowerUp = null);
    });
  }

  void _endGame() {
    setState(() {
      _isGameOver = true;
      _gameTimer?.cancel();
      _opponentTimer?.cancel();
    });
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    bool won = _playerScore > _opponentScore;
    // ⚔️ Update ELO
    final opponentElo = _opponentProfile?['eloRating'] ?? 1000;
    userProvider.updateEloRating(opponentElo, won);
    
    // 📝 Finalize match in Firestore
    if (!widget.matchId.startsWith('bot_')) {
      bool isDraw = _playerScore == _opponentScore;
      _firestore.collection('matches').doc(widget.matchId).update({
        'status': 'finished',
        'finalScores': {
          '${userProvider.user!.uid}': _playerScore,
          '${_opponentProfile?['userId'] ?? 'opponent'}': _opponentScore,
        },
        'winnerId': won ? userProvider.user!.uid : (isDraw ? 'draw' : (_opponentProfile?['userId'] ?? 'opponent')),
        'finishedAt': FieldValue.serverTimestamp(),
      }).catchError((e) => print("Error finalizing match: $e"));
    }
    
    _showResultDialog();
  }

  void _showResultDialog() {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    bool isDraw = _playerScore == _opponentScore;
    bool won = _playerScore > _opponentScore;
    
    // Determine visuals
    Color primaryColor;
    String title;
    IconData icon;
    
    if (isDraw) {
      primaryColor = Colors.grey;
      title = lp.isRTL ? 'تعادل!' : 'Draw!';
      icon = Icons.balance_rounded;
    } else if (won) {
      primaryColor = Colors.amber;
      title = lp.isRTL ? 'تهانينا! لقد فزت' : 'VICTORY!';
      icon = Icons.emoji_events;
    } else {
      primaryColor = Colors.redAccent;
      title = lp.isRTL ? 'حظاً أوفر المرة القادمة' : 'DEFEAT!';
      icon = Icons.sentiment_dissatisfied;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1E1E2C), // Dark background for contrast
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primaryColor, width: 2),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF2C3E50),
                const Color(0xFF000000),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 80,
                color: primaryColor,
              ).animate().shake(),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                '${lp.isRTL ? 'نقاطك' : 'Your Score'}: $_playerScore',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                '${widget.opponentName}: $_opponentScore',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              if (won)
                JuicyButton(
                  label: lp.isRTL ? 'مشاركة الفوز' : 'Share Victory',
                  onPressed: () {
                    SocialShareService.shareVictory(
                      context: context,
                      playerName: lp.isRTL ? 'أنا' : 'Me',
                      playerScore: _playerScore,
                      opponentName: widget.opponentName,
                      opponentScore: _opponentScore,
                      message: '${won ? (lp.isRTL ? "انتصار! 🔥" : "VICTORY!") : (lp.isRTL ? "فشل ❌" : "FAILED")}',
                    );
                  },
                  color: Colors.blueAccent,
                  icon: Icons.share,
                ),
              const SizedBox(height: 12),
              JuicyButton(
                label: lp.isRTL ? 'العودة للرئيسية' : 'Back to Home',
                onPressed: () {
                  // ✅ FIXED: Safe navigation that works regardless of stack depth
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _opponentTimer?.cancel();
    _emoteTimer?.cancel();
    _comboTimer?.cancel();
    _freezeTimer?.cancel();
    _matchSubscription?.cancel();
    _scoreSubscription?.cancel();
    _emoteSubscription?.cancel();
    _statusSubscription?.cancel();
    _realtime.disposeMatch();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final shouldExit = await _showExitConfirmation(context, lp);
        if (shouldExit && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        body: Directionality(
          textDirection: lp.isRTL ? TextDirection.rtl : TextDirection.ltr,
          child: VibrantBackground(
            colors: const [Color(0xFF1565C0), Color(0xFF0D47A1)],
            child: Column(
              children: [
                _buildScoreBoard(lp),
                Expanded(
                  child: _isLoadingPuzzle 
                    ? const Center(child: CircularProgressIndicator())
                    : _buildGamePlayUI(lp),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat, // Bottom Left
        floatingActionButton: Padding(
           padding: const EdgeInsets.only(bottom: 20),
           child: FloatingActionButton(
             backgroundColor: Colors.redAccent,
             onPressed: () async {
               final shouldExit = await _showExitConfirmation(context, lp);
               if (shouldExit && context.mounted) {
                 Navigator.pop(context);
               }
             },
             child: const Icon(Icons.exit_to_app_rounded, color: Colors.white),
           ),
        ),
      ),
    );
  }

  Future<bool> _showExitConfirmation(BuildContext context, LanguageProvider lp) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1E1E2C), // Dark background
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.orangeAccent, width: 2),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C3E50), Color(0xFF000000)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 60),
              const SizedBox(height: 15),
              Text(
                lp.isRTL ? 'هل أنت متأكد من الخروج؟' : 'Are you sure?',
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                lp.isRTL 
                  ? 'سيتم احتساب النتيجة كخسارة ولن تسترجع رسوم الدخول.' 
                  : 'This will be counted as a loss and entry fee will not be returned.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                   Expanded(
                    child: JuicyButton(
                      label: lp.isRTL ? 'إلغاء' : 'Cancel',
                      onPressed: () => Navigator.pop(context, false),
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: JuicyButton(
                      label: lp.isRTL ? 'خروج' : 'Exit',
                      onPressed: () => Navigator.pop(context, true),
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    ) ?? false;
  }

  Widget _buildScoreBoard(LanguageProvider lp) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: BoxDecoration(
        color: Colors.black26,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildScoreItem(
            label: lp.isRTL ? "أنت" : "YOU", 
            score: _playerScore, 
            color: Colors.blueAccent,
            avatar: widget.playerAvatar,
            isMe: true,
          ),
          _buildTimer(),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _buildScoreItem(
                label: widget.opponentName.toUpperCase(), 
                score: _opponentScore, 
                color: Colors.redAccent,
                avatar: widget.opponentAvatar,
                isMe: false,
              ),
              if (_lastOpponentEmote != null)
                Positioned(
                  top: -20, right: -20,
                  child: _buildEmoteDisplay(_lastOpponentEmote!),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmoteDisplay(String emoteId) {
    String emote = "😃";
    switch(emoteId) {
      case 'smile': emote = "😊"; break;
      case 'laugh': emote = "😂"; break;
      case 'angry': emote = "😡"; break;
      case 'gg': emote = "🤝"; break;
      case 'cry': emote = "😭"; break;
    }
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Text(emote, style: const TextStyle(fontSize: 24)),
    ).animate().scale().fadeIn().shake();
  }

  Widget _buildScoreItem({
    required String label, 
    required int score, 
    required Color color,
    String? avatar,
    bool isMe = false,
  }) {
    ImageProvider? imageProvider;
    Widget? childWidget;

    if (avatar != null && avatar.isNotEmpty) {
       if (avatar.startsWith('http')) {
          imageProvider = NetworkImage(avatar);
       } else if (avatar.contains('/') || avatar.contains('\\')) {
          // Local File Path
          if (isMe) {
             // Only I can see my local file
             imageProvider = FileImage(File(avatar));
          } else {
             // Opponent cannot see my local file -> Show generic
             childWidget = const Icon(Icons.person, color: Colors.white70);
          }
       } else {
          // Likely Emoji or Initials
          childWidget = Text(avatar, style: const TextStyle(fontSize: 18));
       }
    } else {
       childWidget = const Icon(Icons.person, color: Colors.white70);
    }

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 5),
          decoration: BoxDecoration(
            shape: BoxShape.circle, 
            border: Border.all(color: color, width: 2),
            color: Colors.white10,
          ),
          width: 34, height: 34,
          alignment: Alignment.center,
          child: imageProvider != null 
             ? CircleAvatar(radius: 15, backgroundImage: imageProvider)
             : childWidget,
        ),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
        Text(
          score.toString(),
          style: GoogleFonts.blackOpsOne(
            color: color,
            fontSize: 24,
            shadows: [Shadow(color: color.withOpacity(0.5), blurRadius: 10)],
          ),
        ),
      ],
    );
  }

  Widget _buildTimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _timeLeft <= 10 ? Colors.redAccent : Colors.white24),
      ),
      child: Row(
        children: [
          Icon(Icons.timer, color: _timeLeft <= 10 ? Colors.redAccent : Colors.amber, size: 16),
          const SizedBox(width: 5),
          Text(
            "00:${_timeLeft.toString().padLeft(2, '0')}",
            style: TextStyle(
              color: _timeLeft <= 10 ? Colors.redAccent : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18
            ),
          ),
        ],
      ),
    ).animate(target: _timeLeft <= 10 ? 1 : 0).shake();
  }

  Widget _buildGamePlayUI(LanguageProvider lp) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 100), // Extra bottom padding for buttons
          child: Column(
            children: [
              // 🔥 COMBO INDICATOR
              if (_comboCount > 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isOnFire 
                        ? [Colors.orange, Colors.red]
                        : [Colors.amber.withOpacity(0.8), Colors.orange.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      if (_isOnFire)
                        BoxShadow(color: Colors.orange.withOpacity(0.5), blurRadius: 15, spreadRadius: 2),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isOnFire ? Icons.local_fire_department : Icons.bolt,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isOnFire 
                          ? (lp.isRTL ? 'مشتعل! x${_comboMultiplier.toStringAsFixed(1)}' : 'ON FIRE! x${_comboMultiplier.toStringAsFixed(1)}')
                          : 'x${_comboMultiplier.toStringAsFixed(1)} COMBO',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ).animate(onPlay: (c) => _isOnFire ? c.repeat() : null)
                 .shimmer(duration: 1.seconds)
                 .shake(hz: _isOnFire ? 3 : 0),
              
              const SizedBox(height: 10),
              
              // ⚡ POWER-UP BAR
              _buildPowerUpBar(lp),
              
              const SizedBox(height: 15),
              
              _buildHintCard(lp),
              const SizedBox(height: 20),
              
              if (_currentPuzzle is WordBuilderPuzzle) ...[
                 // Word Builder specific UI
                 Text(
                   '${_foundBattleWords.length} / ${(_currentPuzzle as WordBuilderPuzzle).minWords} Words',
                   style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                 ),
                 Container(
                   height: 50,
                   alignment: Alignment.center,
                   child: Text(
                     _userInput, // Live preview of draft word
                     style: GoogleFonts.cairo(fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold),
                   ),
                 ),
                 const SizedBox(height: 20),
                 _buildInteractiveGrid(),
                 const SizedBox(height: 20),
              ] else ...[
                 // Anagram specific UI
                 const SizedBox(height: 10),
                 _buildAnswerInput(),
                 const SizedBox(height: 20),
                 // 🔀 SHUFFLE BUTTON
                 Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     IconButton(
                       onPressed: _shuffleLetters,
                       icon: const Icon(Icons.shuffle_rounded, color: Colors.white70, size: 28),
                       style: IconButton.styleFrom(
                         backgroundColor: Colors.white10,
                         padding: const EdgeInsets.all(10),
                       ),
                       tooltip: lp.isRTL ? 'خلط الأحرف' : 'Shuffle',
                     ),
                   ],
                 ),
                 const SizedBox(height: 15),
                 _buildLetterGrid(), // This is the simple Wrap grid for Anagrams
                 const SizedBox(height: 30),
              ],

              _buildInstructions(lp),
            ],
          ),
        ),
        
        // Emote Button - Positioned correctly inside Stack
        _buildEmoteButton(lp),
      ],
    );
  }
  
  // ⚡ POWER-UP BAR WIDGET
  Widget _buildPowerUpBar(LanguageProvider lp) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPowerUpButton(
            icon: Icons.timer_outlined,
            label: '+10s',
            count: _powerUpTimeBonus,
            color: Colors.cyanAccent,
            isActive: _activePowerUp == 'time',
            onTap: () => _usePowerUp('time'),
          ),
          const SizedBox(width: 12),
          _buildPowerUpButton(
            icon: Icons.lightbulb_outline,
            label: lp.isRTL ? 'تلميح' : 'Hint',
            count: _powerUpHint,
            color: Colors.amber,
            isActive: _activePowerUp == 'hint',
            onTap: () => _usePowerUp('hint'),
          ),
          const SizedBox(width: 12),
          _buildPowerUpButton(
            icon: Icons.ac_unit_rounded,
            label: lp.isRTL ? 'تجميد' : 'Freeze',
            count: _powerUpFreeze,
            color: Colors.lightBlueAccent,
            isActive: _activePowerUp == 'freeze',
            onTap: () => _usePowerUp('freeze'),
          ),
          if (_powerUpBomb > 0) ...[
            const SizedBox(width: 12),
            _buildPowerUpButton(
              icon: Icons.flash_on_rounded,
              label: lp.isRTL ? 'قنبلة' : 'Bomb',
              count: _powerUpBomb,
              color: Colors.redAccent,
              isActive: _activePowerUp == 'bomb',
              onTap: () => _usePowerUp('bomb'),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildPowerUpButton({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: count > 0 ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.3) : (count > 0 ? Colors.white10 : Colors.white.withOpacity(0.03)),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive ? color : (count > 0 ? color.withOpacity(0.5) : Colors.white10),
            width: isActive ? 2 : 1,
          ),
          boxShadow: isActive ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10)] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: count > 0 ? color : Colors.white24, size: 18),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                color: count > 0 ? Colors.white : Colors.white24,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ).animate(target: isActive ? 1 : 0).scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1));
  }

  Widget _buildEmoteButton(LanguageProvider lp) {
    // ✅ FIXED: Hide emotes in bot mode (they don't do anything)
    if (widget.isBot || widget.matchId.startsWith('bot_')) {
      return const SizedBox.shrink();
    }
    
    return Positioned(
      bottom: 0, right: 0,
      child: PopupMenuButton<String>(
        icon: const Icon(Icons.emoji_emotions, color: Colors.amber, size: 30),
        onSelected: (String emoteId) {
          // ✅ FIXED: Only send emotes for real matches
          _realtime.sendEmote(emoteId);
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          const PopupMenuItem<String>(value: 'smile', child: Text("😊")),
          const PopupMenuItem<String>(value: 'laugh', child: Text("😂")),
          const PopupMenuItem<String>(value: 'angry', child: Text("😡")),
          const PopupMenuItem<String>(value: 'gg', child: Text("🤝")),
          const PopupMenuItem<String>(value: 'cry', child: Text("😭")),
        ],
      ),
    );
  }
  
  Widget _buildInteractiveGrid() {
    if (_currentPuzzle is! WordBuilderPuzzle) return const SizedBox.shrink();
    final puzzle = _currentPuzzle as WordBuilderPuzzle;
    final grid = puzzle.grid;
    final rows = grid.length;
    final cols = grid[0].length;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onPanStart: (d) => _onPanStart(d, constraints, rows, cols, grid),
          onPanUpdate: (d) => _onPanUpdate(d, constraints, rows, cols, grid),
          onPanEnd: _onPanEnd,
          child: Container(
            color: Colors.transparent, // Hit test target
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(rows, (r) => 
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(cols, (c) {
                    final isSelected = _selectedCells.contains("$r-$c");
                    return Container(
                      margin: const EdgeInsets.all(4),
                      width: 50, height: 50,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.amber : Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        grid[r][c],
                        style: TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.bold, 
                          color: isSelected ? Colors.black : Colors.white
                        ),
                      ),
                    );
                  }),
                )
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _buildHintCard(LanguageProvider lp) {
    return GlassCard(
      padding: const EdgeInsets.all(15),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lightbulb_outline, color: Colors.amber),
          const SizedBox(width: 10),
          Expanded( // ADDED: Overflow fix
            child: Text(
              _hint,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 2, // Limit lines
              overflow: TextOverflow.ellipsis, // Handle overflow
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildAnswerInput() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_targetWord.length, (index) {
            String displayChar = "";
            if (index < _userInput.length) displayChar = _userInput[index];
            
            return Container(
              width: 45,
              height: 55,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
              ),
              alignment: Alignment.center,
              child: Text(
                displayChar,
                style: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ).animate(key: ValueKey("input_$index")).scale();
          }),
        ),
        const SizedBox(height: 20),
        IconButton(
          onPressed: _onDeleteTap,
          icon: const Icon(Icons.backspace_rounded, color: Colors.white, size: 28),
          style: IconButton.styleFrom(
            backgroundColor: Colors.redAccent, // Red background
            padding: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 4,
            shadowColor: Colors.redAccent.withOpacity(0.4),
          ),
        )
      ],
    );
  }

  Widget _buildLetterGrid() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: _letters.asMap().entries.map((entry) {
        return GestureDetector(
          onTap: () => _onLetterTap(entry.value, entry.key),
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF64B5F6), Color(0xFF2196F3)]),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: const Offset(0, 4))],
            ),
            alignment: Alignment.center,
            child: Text(
              entry.value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ).animate().fadeIn(delay: (entry.key * 50).ms).scale(),
        );
      }).toList(),
    );
  }

  Widget _buildInstructions(LanguageProvider lp) {
    return Text(
      lp.isRTL ? 'رتب الحروف لتكوين الكلمة!' : 'Arrange letters to form the word!',
      style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 3.seconds);
  }
}
