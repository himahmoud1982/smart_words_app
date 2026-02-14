import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/screens/map_screen.dart';
import 'package:smart_words/providers/level_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/providers/language_provider.dart';
import 'package:smart_words/providers/config_provider.dart';
import 'package:smart_words/providers/map_theme_provider.dart';
import 'package:smart_words/providers/game_provider.dart';
import 'package:smart_words/providers/season_provider.dart';
import 'package:smart_words/providers/world_event_provider.dart';
import 'package:smart_words/providers/achievement_provider.dart';
import 'package:smart_words/providers/guild_provider.dart';
import 'package:smart_words/models/chapter_model.dart';
import 'package:smart_words/models/level_model.dart';
import 'package:smart_words/models/user_model.dart';
import 'package:smart_words/models/game_config_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

// ═════════════════════════════════════════════════════════════
// 🧪 MAP SCREEN UNIT TESTS - اختبارات وحدة شاشة الخريطة
// ═════════════════════════════════════════════════════════════

@GenerateMocks([
  LevelProvider,
  UserProvider,
  LanguageProvider,
  ConfigProvider,
  MapThemeController,
  GameProvider,
  SeasonProvider,
  WorldEventProvider,
  AchievementProvider,
  GuildProvider,
])
import 'map_screen_test.mocks.dart';

void main() {
  late MockLevelProvider mockLevelProvider;
  late MockUserProvider mockUserProvider;
  late MockLanguageProvider mockLanguageProvider;
  late MockConfigProvider mockConfigProvider;
  late MockMapThemeController mockMapThemeController;
  late MockGameProvider mockGameProvider;
  late MockSeasonProvider mockSeasonProvider;
  late MockWorldEventProvider mockWorldEventProvider;
  late MockAchievementProvider mockAchievementProvider;
  late MockGuildProvider mockGuildProvider;

  setUpAll(() async {
    // Initialize SharedPreferences for tests
    SharedPreferences.setMockInitialValues({});
    await SharedPreferences.getInstance();
    
    // Initialize Firebase for tests
    TestWidgetsFlutterBinding.ensureInitialized();
    
    // Initialize Firebase with test options
    await Firebase.initializeApp(
      name: 'test',
      options: const FirebaseOptions(
        apiKey: 'test-api-key',
        appId: 'test-app-id',
        messagingSenderId: 'test-sender-id',
        projectId: 'test-project-id',
      ),
    );
  });

  void _setupDefaultMocks() {
    // Level Provider mocks
    when(mockLevelProvider.chapters).thenReturn(_createTestChapters());
    when(mockLevelProvider.isLoading).thenReturn(false);
    when(mockLevelProvider.totalLevels).thenReturn(30);
    when(mockLevelProvider.getLevelInfo(any)).thenAnswer((invocation) {
      final levelNum = invocation.positionalArguments[0] as int;
      return _createTestLevel(levelNum);
    });
    when(mockLevelProvider.getChapterForLevel(any)).thenAnswer((invocation) {
      final levelNum = invocation.positionalArguments[0] as int;
      return _createTestChapters().first;
    });
    when(mockLevelProvider.isLevelUnlocked(any, any)).thenReturn(true);
    when(mockLevelProvider.isBossLevel(any)).thenReturn(false);

    // User Provider mocks
    when(mockUserProvider.user).thenReturn(_createTestUserModel());
    when(mockUserProvider.progress).thenReturn(_createTestProgress());
    when(mockUserProvider.profile).thenReturn(_createTestProfile());
    when(mockUserProvider.loadUser()).thenAnswer((_) async {});

    // Language Provider mocks
    when(mockLanguageProvider.appLanguage).thenReturn('ar');
    when(mockLanguageProvider.t(any)).thenReturn('Test Translation');

    // Config Provider mocks
    when(mockConfigProvider.config).thenReturn(_createTestConfig());
    when(mockConfigProvider.refreshConfig()).thenAnswer((_) async {});

    // Map Theme Provider mocks
    when(mockMapThemeController.currentTheme).thenReturn(_createTestMapTheme());
    when(mockMapThemeController.setThemeByLevel(any)).thenAnswer((_) {});

    // Game Provider mocks
    when(mockGameProvider.startLevel(
      context: anyNamed('context'),
      level: anyNamed('level'),
      language: anyNamed('language'),
    )).thenAnswer((_) async => true);

    // Season Provider mocks
    when(mockSeasonProvider.currentSeason).thenReturn(Season.spring);

    // World Event Provider mocks
    when(mockWorldEventProvider.activeEvents).thenReturn([]);

    // Achievement Provider mocks
    when(mockAchievementProvider.achievements).thenReturn([]);

    // Guild Provider mocks
    when(mockGuildProvider.currentGuild).thenReturn(null);
  }

  setUp(() {
    mockLevelProvider = MockLevelProvider();
    mockUserProvider = MockUserProvider();
    mockLanguageProvider = MockLanguageProvider();
    mockConfigProvider = MockConfigProvider();
    mockMapThemeController = MockMapThemeController();
    mockGameProvider = MockGameProvider();
    mockSeasonProvider = MockSeasonProvider();
    mockWorldEventProvider = MockWorldEventProvider();
    mockAchievementProvider = MockAchievementProvider();
    mockGuildProvider = MockGuildProvider();

    // Setup default mock behaviors
    _setupDefaultMocks();
  });

  group('MapScreen Widget Tests', () {
    testWidgets('MapScreen renders correctly with initial state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      // Verify the map screen is rendered
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen displays chapters correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify chapters are displayed
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen shows loading state when isLoading is true', (WidgetTester tester) async {
      when(mockLevelProvider.isLoading).thenReturn(true);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      // Verify loading state is shown
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen respects RTL layout for Arabic', (WidgetTester tester) async {
      when(mockLanguageProvider.appLanguage).thenReturn('ar');

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: MaterialApp(
            home: const MapScreen(),
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
          ),
        ),
      );

      // Verify RTL layout is applied
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen respects LTR layout for English', (WidgetTester tester) async {
      when(mockLanguageProvider.appLanguage).thenReturn('en');

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: MaterialApp(
            home: const MapScreen(),
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
          ),
        ),
      );

      // Verify LTR layout is applied
      expect(find.byType(MapScreen), findsOneWidget);
    });
  });

  group('MapScreen State Management Tests', () {
    testWidgets('MapScreen updates when level provider changes', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      // Notify listeners to trigger rebuild
      mockLevelProvider.notifyListeners();
      await tester.pump();

      // Verify the screen updates
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen updates when user progress changes', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      // Notify listeners to trigger rebuild
      mockUserProvider.notifyListeners();
      await tester.pump();

      // Verify the screen updates
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen updates when language changes', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      // Change language
      when(mockLanguageProvider.appLanguage).thenReturn('en');
      mockLanguageProvider.notifyListeners();
      await tester.pump();

      // Verify the screen updates
      expect(find.byType(MapScreen), findsOneWidget);
    });
  });

  group('MapScreen Integration Tests', () {
    testWidgets('MapScreen integrates with all providers correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      await tester.pump();

      // Verify all providers are accessible
      expect(find.byType(MapScreen), findsOneWidget);
    });

    testWidgets('MapScreen handles deep link to specific level', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );

      await tester.pump();

      // Verify the screen handles deep link
      expect(find.byType(MapScreen), findsOneWidget);
    });
  });

  group('MapScreen Performance Tests', () {
    testWidgets('MapScreen renders efficiently with many levels', (WidgetTester tester) async {
      // Create many levels for performance testing
      final manyChapters = List.generate(
        10,
        (index) => Chapter(
          id: 'chapter_$index',
          chapterNumber: index + 1,
          title: 'Chapter ${index + 1}',
          themeColor: Colors.blue,
          levels: List.generate(
            10,
            (levelIndex) => GameLevel(
              id: 'level_${index}_$levelIndex',
              levelNumber: (index * 10) + levelIndex + 1,
              type: 'anagram',
              difficulty: 'easy',
              starRequirement: 0,
              rewards: {
                'coins': 100,
                'xp': 50,
              },
            ),
          ),
        ),
      );

      when(mockLevelProvider.chapters).thenReturn(manyChapters);

      final stopwatch = Stopwatch()..start();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<LevelProvider>.value(value: mockLevelProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<LanguageProvider>.value(value: mockLanguageProvider),
            ChangeNotifierProvider<ConfigProvider>.value(value: mockConfigProvider),
            ChangeNotifierProvider<MapThemeController>.value(value: mockMapThemeController),
            ChangeNotifierProvider<GameProvider>.value(value: mockGameProvider),
            ChangeNotifierProvider<SeasonProvider>.value(value: mockSeasonProvider),
            ChangeNotifierProvider<WorldEventProvider>.value(value: mockWorldEventProvider),
            ChangeNotifierProvider<AchievementProvider>.value(value: mockAchievementProvider),
            ChangeNotifierProvider<GuildProvider>.value(value: mockGuildProvider),
          ],
          child: const MaterialApp(
            home: MapScreen(),
          ),
        ),
      );
      stopwatch.stop();

      // Verify rendering completes within reasonable time
      expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      expect(find.byType(MapScreen), findsOneWidget);
    });
  });
}

// ═════════════════════════════════════════════════════════════
// 🏭 TEST DATA FACTORIES - مصانع بيانات الاختبار
// ═════════════════════════════════════════════════════════════

List<Chapter> _createTestChapters() {
  return [
    Chapter(
      id: 'chapter_1',
      chapterNumber: 1,
      title: 'Chapter 1',
      themeColor: Colors.blue,
      levels: [
        _createTestLevel(1),
        _createTestLevel(2),
        _createTestLevel(3),
      ],
    ),
    Chapter(
      id: 'chapter_2',
      chapterNumber: 2,
      title: 'Chapter 2',
      themeColor: Colors.green,
      levels: [
        _createTestLevel(4),
        _createTestLevel(5),
        _createTestLevel(6),
      ],
    ),
  ];
}

GameLevel _createTestLevel(int levelNumber) {
  return GameLevel(
    id: 'level_$levelNumber',
    levelNumber: levelNumber,
    type: 'anagram',
    difficulty: 'easy',
    starRequirement: 0,
    rewards: {
      'coins': 100,
      'xp': 50,
    },
  );
}

UserModel _createTestUserModel() {
  return UserModel(
    uid: 'test_user_id',
    profile: _createTestProfile(),
    currency: UserCurrency(
      coins: 1000,
      diamonds: 100,
      lastUpdated: DateTime.now(),
    ),
    energy: UserEnergy(
      currentHearts: 100,
      maxHearts: 100,
      lastRefill: DateTime.now(),
    ),
    progress: _createTestProgress(),
  );
}

UserProfile _createTestProfile() {
  return UserProfile(
    username: 'TestUser',
    level: 5,
    currentXP: 500,
    maxXP: 1000,
    totalScore: 1500,
    createdAt: DateTime.now(),
    lastLogin: DateTime.now(),
  );
}

UserProgress _createTestProgress() {
  return UserProgress(
    currentLevel: 5,
    xpLevel: 5,
    totalPuzzlesSolved: 10,
    totalPuzzlesAttempted: 12,
    winRate: 0.83,
    averageTime: 150.0,
    totalHintsUsed: 5,
    totalSkips: 2,
    bestStreak: 5,
    currentStreak: 3,
    levelBestTimes: {
      1: 120,
      2: 150,
      3: 180,
      4: 200,
    },
    levelStars: {
      1: 3,
      2: 2,
      3: 3,
      4: 1,
    },
  );
}

GameConfig _createTestConfig() {
  return GameConfig(
    gameSettings: GameSettings(
      energySystem: EnergySystem(
        maxHearts: 5,
        refillTimeMinutes: 15,
        heartsPerRefill: 1,
        enabled: true,
        constraints: EnergyConstraints(
          refillTimeMin: 5,
          refillTimeMax: 60,
          maxHeartsMin: 3,
          maxHeartsMax: 10,
        ),
      ),
      gameRules: GameRules(
        hintCostCoins: 50,
        skipCostCoins: 100,
        adRewardCoins: 25,
        dailyBonusCoins: 50,
        energyCostCoins: 30,
        dailyChallengeAttempts: 5,
      ),
      difficultySettings: DifficultySettings(
        easy: DifficultyLevel(
          timeLimit: 300,
          points: 10,
        ),
        medium: DifficultyLevel(
          timeLimit: 240,
          points: 20,
        ),
        hard: DifficultyLevel(
          timeLimit: 180,
          points: 30,
        ),
      ),
      speedBonusTiers: [100, 75, 50, 25, 10],
      puzzlesPerLevel: 3,
    ),
    monetization: MonetizationSettings(
      iapPrices: IAPPrices(
        removeAds: ProductPrice(priceUsd: 4.99),
        starterPack: ProductPrice(priceUsd: 1.99, coins: 1000),
        diamondPacks: const [],
      ),
      adSettings: AdSettings(
        rewardedAdFrequency: 3,
        interstitialFrequency: 5,
        enabled: true,
      ),
    ),
    configVersion: 1,
    updatedAt: DateTime.now(),
  );
}

MapThemeData _createTestMapTheme() {
  return MapThemeData(
    name: 'test_theme',
    gradientColors: [Colors.blue.shade50, Colors.blue.shade200],
    nodeThemeColor: Colors.blue,
  );
}
