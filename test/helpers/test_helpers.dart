import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:smart_words/services/firebase_service.dart';
import 'package:smart_words/services/audio_service.dart';
import 'package:smart_words/models/user_model.dart';

// ═══════════════════════════════════════════════════════════════
// 🧪 TEST HELPERS - Mocks for Unit Testing
// ═══════════════════════════════════════════════════════════════

@GenerateMocks([
  SharedPreferences,
  FirebaseAuth,
  FirebaseFirestore,
  DocumentReference,
  CollectionReference,
  DocumentSnapshot,
  QuerySnapshot,
  Query,
  User,
  UserCredential,
  FirebaseAnalytics,
])
import 'test_helpers.mocks.dart';

// ═══════════════════════════════════════════════════════════════
// 🔥 MOCK FIREBASE SERVICE
// ═══════════════════════════════════════════════════════════════

class MockFirebaseService extends Mock implements FirebaseService {
  final MockFirebaseAuth _mockAuth = MockFirebaseAuth();
  final MockFirebaseFirestore _mockFirestore = MockFirebaseFirestore();
  final MockFirebaseAnalytics _mockAnalytics = MockFirebaseAnalytics();

  @override
  FirebaseAuth get auth => _mockAuth;

  @override
  FirebaseFirestore get firestore => _mockFirestore;

  @override
  FirebaseAnalytics get analytics => _mockAnalytics;

  @override
  bool get isInitialized => true;

  @override
  Future<void> initialize() async {
    // Mock initialization - no-op
  }

  @override
  Future<User?> signInAnonymously() async {
    final mockUser = MockUser();
    when(mockUser.uid).thenReturn('test_user_123');
    when(mockUser.isAnonymous).thenReturn(true);
    
    final mockCredential = MockUserCredential();
    when(mockCredential.user).thenReturn(mockUser);
    
    return mockUser;
  }

  @override
  Future<User?> signInWithEmail(String email, String password) async {
    final mockUser = MockUser();
    when(mockUser.uid).thenReturn('test_user_123');
    when(mockUser.email).thenReturn(email);
    
    final mockCredential = MockUserCredential();
    when(mockCredential.user).thenReturn(mockUser);
    
    return mockUser;
  }

  @override
  Future<User?> signUpWithEmail(String email, String password, String username) async {
    final mockUser = MockUser();
    when(mockUser.uid).thenReturn('test_user_123');
    when(mockUser.email).thenReturn(email);
    when(mockUser.displayName).thenReturn(username);
    
    final mockCredential = MockUserCredential();
    when(mockCredential.user).thenReturn(mockUser);
    
    return mockUser;
  }

  @override
  String? getCurrentUserId() => 'test_user_123';

  @override
  User? getCurrentUser() {
    final mockUser = MockUser();
    when(mockUser.uid).thenReturn('test_user_123');
    return mockUser;
  }

  @override
  bool isLoggedIn() => true;

  @override
  Future<void> signOut() async {
    // Mock sign out - no-op
  }

  @override
  Future<DocumentSnapshot?> getDocument(String collection, String docId) async {
    final mockDoc = MockDocumentSnapshot();
    when(mockDoc.id).thenReturn(docId);
    when(mockDoc.exists).thenReturn(true);
    when(mockDoc.data()).thenReturn({'test': 'data'});
    return mockDoc;
  }

  @override
  Future<bool> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    return true;
  }

  @override
  Future<bool> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    return true;
  }

  @override
  Future<bool> deleteDocument(String collection, String docId) async {
    return true;
  }

  @override
  Query getCollection(String collection) {
    final mockQuery = MockQuery();
    return mockQuery;
  }

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    // Mock logging - no-op
  }

  @override
  Future<void> logScreenView(String screenName) async {
    // Mock logging - no-op
  }

  @override
  Future<void> setUserProperty(String name, String value) async {
    // Mock setting property - no-op
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔊 MOCK AUDIO SERVICE
// ═══════════════════════════════════════════════════════════════

class MockAudioService extends Mock implements AudioService {
  bool _isSoundEnabled = true;
  bool _isMusicEnabled = true;
  bool _isVibrateEnabled = true;
  double _soundVolume = 0.7;
  double _musicVolume = 0.3;

  @override
  bool get isSoundEnabled => _isSoundEnabled;

  @override
  bool get isMusicEnabled => _isMusicEnabled;

  @override
  bool get isVibrateEnabled => _isVibrateEnabled;

  @override
  double get soundVolume => _soundVolume;

  @override
  double get musicVolume => _musicVolume;

  @override
  Future<void> initialize() async {
    // Mock initialization - no-op
  }

  @override
  Future<void> playTap() async {
    // Mock play - no-op
  }

  @override
  Future<void> playCorrect() async {
    // Mock play - no-op
  }

  @override
  Future<void> playWrong() async {
    // Mock play - no-op
  }

  @override
  Future<void> playWin() async {
    // Mock play - no-op
  }

  @override
  Future<void> playSuccess() async {
    // Mock play - no-op
  }

  @override
  Future<void> playCoin() async {
    // Mock play - no-op
  }

  @override
  Future<void> playButton() async {
    // Mock play - no-op
  }

  @override
  Future<void> playHint() async {
    // Mock play - no-op
  }

  @override
  Future<void> playLevelUp() async {
    // Mock play - no-op
  }

  @override
  Future<void> playBackgroundMusic() async {
    // Mock play - no-op
  }

  @override
  Future<void> stopBackgroundMusic() async {
    // Mock stop - no-op
  }

  @override
  Future<void> pauseBackgroundMusic() async {
    // Mock pause - no-op
  }

  @override
  Future<void> resumeBackgroundMusic() async {
    // Mock resume - no-op
  }

  @override
  Future<void> toggleSound() async {
    _isSoundEnabled = !_isSoundEnabled;
  }

  @override
  Future<void> toggleMusic() async {
    _isMusicEnabled = !_isMusicEnabled;
  }

  @override
  Future<void> toggleVibrate() async {
    _isVibrateEnabled = !_isVibrateEnabled;
  }

  @override
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
  }

  @override
  Future<void> dispose() async {
    // Mock dispose - no-op
  }
}

// ═══════════════════════════════════════════════════════════════
// 📦 MOCK SHARED PREFERENCES HELPER
// ═══════════════════════════════════════════════════════════════

class MockSharedPreferencesHelper {
  final Map<String, dynamic> _data = {};

  MockSharedPreferences get mockPrefs {
    final mock = MockSharedPreferences();
    
    when(mock.getBool(any)).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return _data[key] as bool?;
    });
    
    when(mock.getInt(any)).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return _data[key] as int?;
    });
    
    when(mock.getDouble(any)).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return _data[key] as double?;
    });
    
    when(mock.getString(any)).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return _data[key] as String?;
    });
    
    when(mock.getStringList(any)).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      return _data[key] as List<String>?;
    });
    
    when(mock.setBool(any, any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as bool;
      _data[key] = value;
      return true;
    });
    
    when(mock.setInt(any, any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as int;
      _data[key] = value;
      return true;
    });
    
    when(mock.setDouble(any, any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as double;
      _data[key] = value;
      return true;
    });
    
    when(mock.setString(any, any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as String;
      _data[key] = value;
      return true;
    });
    
    when(mock.setStringList(any, any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as List<String>;
      _data[key] = value;
      return true;
    });
    
    when(mock.remove(any)).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      _data.remove(key);
      return true;
    });
    
    when(mock.clear()).thenAnswer((invocation) async {
      _data.clear();
      return true;
    });
    
    when(mock.getKeys()).thenReturn(_data.keys.toSet());
    
    return mock;
  }

  void clear() {
    _data.clear();
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧪 TEST DATA FACTORIES
// ═══════════════════════════════════════════════════════════════

class TestDataFactory {
  static Map<String, dynamic> createTestUserData({
    String uid = 'test_user_123',
    String username = 'TestPlayer',
    int level = 5,
    int currentXP = 250,
    int maxXP = 1000,
    int totalScore = 5000,
    int coins = 100,
    int diamonds = 10,
    int currentHearts = 5,
    int maxHearts = 5,
  }) {
    return {
      'uid': uid,
      'role': 'user',
      'profile': {
        'username': username,
        'level': level,
        'current_xp': currentXP,
        'max_xp': maxXP,
        'total_score': totalScore,
        'created_at': Timestamp.now(),
        'last_login': Timestamp.now(),
        'preferred_language': 'ar',
        'preferred_puzzle_lang': 'ar',
      },
      'currency': {
        'coins': coins,
        'diamonds': diamonds,
        'arena_tickets': 2,
        'last_updated': Timestamp.now(),
      },
      'energy': {
        'current_hearts': currentHearts,
        'max_hearts': maxHearts,
        'last_refill': Timestamp.now(),
        'next_refill': Timestamp.fromDate(DateTime.now().add(const Duration(minutes: 15))),
      },
      'progress': {
        'current_level': level,
        'xp_level': level,
        'total_puzzles_solved': 50,
        'total_puzzles_attempted': 55,
        'win_rate': 0.91,
        'average_time': 45.5,
        'total_hints_used': 10,
        'total_skips': 2,
        'best_streak': 10,
        'current_streak': 3,
        'last_played': Timestamp.now(),
        'level_stars': {},
        'level_high_scores': {},
        'level_best_times': {},
        'claimed_milestones': [],
        'active_level_sessions': {},
        'elo_rating': 1000,
        'chosen_paths': {},
        'victory_vault_progress': 0.0,
        'win_streak': 3,
        'rare_items': [],
        'world_events_seen': [],
        'daily_quests': {},
      },
    };
  }

  static Map<String, dynamic> createTestPuzzleData({
    String id = 'puzzle_123',
    String type = 'anagram',
    String difficulty = 'medium',
    String language = 'ar',
    String word = 'كلمة',
    List<String> hints = const ['حرف 1', 'حرف 2'],
    int points = 10,
  }) {
    return {
      'id': id,
      'type': type,
      'difficulty': difficulty,
      'language': language,
      'word': word,
      'scrambled': word.split('').reversed.join(),
      'hints': hints,
      'points': points,
      'created_at': Timestamp.now(),
    };
  }

  static Map<String, dynamic> createTestLevelData({
    int levelNumber = 1,
    String type = 'anagram',
    String difficulty = 'easy',
    int puzzlesCount = 3,
  }) {
    return {
      'level_number': levelNumber,
      'type': type,
      'difficulty': difficulty,
      'puzzles_count': puzzlesCount,
      'created_at': Timestamp.now(),
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 👤 MOCK USER PROVIDER
// ═══════════════════════════════════════════════════════════════

class MockUserProviderHelper {
  static void setupDefaultStubs(dynamic mock) {
    // Default stub for progress - returns a mock progress object
    when(mock.progress).thenReturn(UserProgress(
      currentLevel: 1,
      xpLevel: 0,
      totalPuzzlesSolved: 0,
      totalPuzzlesAttempted: 0,
      winRate: 0.0,
      averageTime: 0.0,
      totalHintsUsed: 0,
      totalSkips: 0,
      bestStreak: 0,
      currentStreak: 0,
      lastPlayed: null,
    ));
    
    // Default stub for getLevelSession - returns null by default
    when(mock.getLevelSession(any)).thenReturn(null);
    
    // Default stub for saveLevelSession - returns Future.value()
    when(mock.saveLevelSession(
      levelNumber: anyNamed('levelNumber'),
      currentWave: anyNamed('currentWave'),
      currentPuzzleId: anyNamed('currentPuzzleId'),
      userInput: anyNamed('userInput'),
      timeElapsed: anyNamed('timeElapsed'),
      score: anyNamed('score'),
      hintsUsed: anyNamed('hintsUsed'),
      attempts: anyNamed('attempts'),
      skippedPuzzles: anyNamed('skippedPuzzles'),
      timestamp: anyNamed('timestamp'),
    )).thenAnswer((_) async {});
    
    // Default stub for clearLevelSession - returns Future.value()
    when(mock.clearLevelSession(any)).thenAnswer((_) async {});
    
    // Default stub for recordPuzzleSolved - returns Future.value()
    when(mock.recordPuzzleSolved(
      scoreEarned: anyNamed('scoreEarned'),
      timeSpent: anyNamed('timeSpent'),
      hintsUsed: anyNamed('hintsUsed'),
      sagaLevel: anyNamed('sagaLevel'),
    )).thenAnswer((_) async {});
  }
}

// ═══════════════════════════════════════════════════════════════
// 🛠️ TEST SETUP HELPERS
// ═══════════════════════════════════════════════════════════════

class TestSetup {
  static MockFirebaseService createMockFirebaseService() {
    return MockFirebaseService();
  }

  static MockAudioService createMockAudioService() {
    return MockAudioService();
  }

  static MockSharedPreferencesHelper createMockSharedPreferences() {
    return MockSharedPreferencesHelper();
  }

  static void resetAllMocks() {
    // Reset any global state between tests
  }
}
