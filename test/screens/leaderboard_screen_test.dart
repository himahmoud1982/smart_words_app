import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/screens/leaderboard_screen.dart';
import 'package:smart_words/providers/leaderboard_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/providers/theme_provider.dart';
import 'package:smart_words/models/leaderboard_model.dart';
import 'package:smart_words/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ═════════════════════════════════════════════════════════════
// 🧪 LEADERBOARD SCREEN UNIT TESTS - اختبارات وحدة شاشة لوحة المتصدرين
// ═════════════════════════════════════════════════════════════

@GenerateMocks([
  LeaderboardProvider,
  UserProvider,
  ThemeProvider,
])
import 'leaderboard_screen_test.mocks.dart';

void main() {
  late MockLeaderboardProvider mockLeaderboardProvider;
  late MockUserProvider mockUserProvider;
  late MockThemeProvider mockThemeProvider;

  setUpAll(() async {
    // Initialize SharedPreferences for tests
    SharedPreferences.setMockInitialValues({});
    await SharedPreferences.getInstance();
    
    // Initialize Flutter test binding
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  void _setupDefaultMocks() {
    // Leaderboard Provider mocks
    when(mockLeaderboardProvider.selectedType).thenReturn(LeaderboardType.global);
    when(mockLeaderboardProvider.selectedCategory).thenReturn(LeaderboardCategory.totalScore);
    when(mockLeaderboardProvider.currentLeaderboard).thenReturn(_createTestLeaderboardData());
    when(mockLeaderboardProvider.seasonalLeaderboards).thenReturn(_createTestSeasonalLeaderboards());
    when(mockLeaderboardProvider.achievementLeaderboard).thenReturn([_createTestAchievementLeaderboard()]);
    when(mockLeaderboardProvider.isLoading).thenReturn(false);
    when(mockLeaderboardProvider.errorMessage).thenReturn(null);
    when(mockLeaderboardProvider.currentUserRank).thenReturn(15);
    when(mockLeaderboardProvider.activeSeasonalLeaderboard).thenReturn(_createTestSeasonalLeaderboards().first);
    when(mockLeaderboardProvider.refresh()).thenAnswer((_) async {});
    when(mockLeaderboardProvider.selectType(any)).thenAnswer((_) {});
    when(mockLeaderboardProvider.selectCategory(any)).thenAnswer((_) {});
    when(mockLeaderboardProvider.clearError()).thenAnswer((_) {});

    // User Provider mocks
    when(mockUserProvider.user).thenReturn(_createTestUserModel());

    // Theme Provider mocks
    when(mockThemeProvider.themeMode).thenReturn(ThemeMode.system);
    when(mockThemeProvider.lowGraphicsMode).thenReturn(false);
  }

  // Helper function to create test widget with all providers
  Widget _createTestWidget({Widget? child}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LeaderboardProvider>.value(value: mockLeaderboardProvider),
        ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
        ChangeNotifierProvider<ThemeProvider>.value(value: mockThemeProvider),
      ],
      child: MaterialApp(
        home: child ?? const LeaderboardScreen(),
      ),
    );
  }

  setUp(() {
    mockLeaderboardProvider = MockLeaderboardProvider();
    mockUserProvider = MockUserProvider();
    mockThemeProvider = MockThemeProvider();

    // Setup default mock behaviors
    _setupDefaultMocks();
  });

  group('LeaderboardScreen Widget Tests', () {
    testWidgets('LeaderboardScreen renders correctly with initial state', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Verify the leaderboard screen is rendered
      expect(find.byType(LeaderboardScreen), findsOneWidget);
      
      // Verify the title is displayed
      expect(find.text('لوحة المتصدرين'), findsOneWidget);
    });

    testWidgets('LeaderboardScreen displays subtitle correctly', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Verify the subtitle is displayed
      expect(find.text('تحدَّ مع أفضل اللاعبين'), findsOneWidget);
    });

    testWidgets('LeaderboardScreen shows loading state when isLoading is true', (WidgetTester tester) async {
      when(mockLeaderboardProvider.isLoading).thenReturn(true);

      await tester.pumpWidget(_createTestWidget());

      // Verify loading indicator is shown
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('LeaderboardScreen shows empty state when leaderboard is null', (WidgetTester tester) async {
      when(mockLeaderboardProvider.currentLeaderboard).thenReturn(null);

      await tester.pumpWidget(_createTestWidget());

      // Verify empty state message is shown
      expect(find.text('لا توجد بيانات'), findsOneWidget);
    });

    testWidgets('LeaderboardScreen displays tabs correctly', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Verify tabs are displayed
      expect(find.text('التصنيف العام'), findsOneWidget);
      expect(find.text('المواسم'), findsOneWidget);
    });

    testWidgets('LeaderboardScreen displays type selector', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Verify type selector is displayed (check for the first type)
      expect(find.text('عالمي'), findsOneWidget);
    });
  });

  group('LeaderboardScreen State Management Tests', () {
    testWidgets('LeaderboardScreen updates when provider changes', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Notify listeners to trigger rebuild
      mockLeaderboardProvider.notifyListeners();
      await tester.pump();

      // Verify the screen updates
      expect(find.byType(LeaderboardScreen), findsOneWidget);
    });

    testWidgets('LeaderboardScreen handles error state', (WidgetTester tester) async {
      when(mockLeaderboardProvider.errorMessage).thenReturn('Error loading leaderboard');

      await tester.pumpWidget(_createTestWidget());

      // Verify error is handled (screen still renders)
      expect(find.byType(LeaderboardScreen), findsOneWidget);
    });
  });

  group('LeaderboardScreen Integration Tests', () {
    testWidgets('LeaderboardScreen integrates with all providers correctly', (WidgetTester tester) async {
      await tester.pumpWidget(_createTestWidget());

      // Verify all providers are accessible
      expect(find.byType(LeaderboardScreen), findsOneWidget);
      expect(find.text('لوحة المتصدرين'), findsOneWidget);
    });
  });
}

// ═════════════════════════════════════════════════════════════
// 🏭 TEST DATA FACTORIES - مصانع بيانات الاختبار
// ═════════════════════════════════════════════════════════════

LeaderboardData _createTestLeaderboardData() {
  final entries = <LeaderboardEntry>[];
  final names = [
    {'en': 'Ahmed', 'ar': 'أحمد'},
    {'en': 'Fatima', 'ar': 'فاطمة'},
    {'en': 'Omar', 'ar': 'عمر'},
    {'en': 'Layla', 'ar': 'ليلى'},
    {'en': 'Youssef', 'ar': 'يوسف'},
    {'en': 'Nour', 'ar': 'نور'},
    {'en': 'Karim', 'ar': 'كريم'},
    {'en': 'Amina', 'ar': 'أمينة'},
    {'en': 'Hassan', 'ar': 'حسن'},
    {'en': 'Sarah', 'ar': 'سارة'},
  ];

  for (int i = 0; i < names.length; i++) {
    final name = names[i];
    entries.add(LeaderboardEntry(
      userId: 'user_$i',
      username: name['en']!,
      usernameAr: name['ar']!,
      avatarUrl: null,
      rank: i + 1,
      score: 10000 - (i * 500),
      level: 50 - i,
      stars: 150 - (i * 10),
    ));
  }

  return LeaderboardData(
    category: LeaderboardCategory.totalScore,
    type: LeaderboardType.global,
    entries: entries,
    lastUpdated: DateTime.now(),
    totalPlayers: 100,
  );
}

List<SeasonalLeaderboard> _createTestSeasonalLeaderboards() {
  return [
    SeasonalLeaderboard(
      id: 'season_1',
      name: 'Season 1',
      nameAr: 'الموسم الأول',
      theme: 'الصحراء الذهبية',
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now().add(const Duration(days: 30)),
      entries: _createTestLeaderboardData().entries,
      seasonNumber: 1,
    ),
    SeasonalLeaderboard(
      id: 'season_2',
      name: 'Season 2',
      nameAr: 'الموسم الثاني',
      theme: 'المحيط الأزرق',
      startDate: DateTime.now().add(const Duration(days: 31)),
      endDate: DateTime.now().add(const Duration(days: 90)),
      entries: [],
      seasonNumber: 2,
    ),
  ];
}

AchievementLeaderboardEntry _createTestAchievementLeaderboard() {
  return AchievementLeaderboardEntry(
    userId: 'user_0',
    username: 'Ahmed',
    usernameAr: 'أحمد',
    rank: 1,
    totalAchievements: 20,
    achievementPoints: 5000,
    rareAchievements: 10,
    legendaryAchievements: 5,
  );
}

UserModel _createTestUserModel() {
  return UserModel(
    uid: 'test_user_id',
    role: UserRole.user,
    profile: UserProfile(
      username: 'Test User',
      photoURL: null,
      currentXP: 1000,
      maxXP: 2000,
      level: 5,
      totalScore: 5000,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    ),
    currency: UserCurrency(
      coins: 1000,
      diamonds: 50,
      arenaTickets: 10,
      lastUpdated: DateTime.now(),
    ),
    energy: UserEnergy(
      currentHearts: 5,
      maxHearts: 10,
      lastRefill: DateTime.now(),
      nextRefill: DateTime.now().add(const Duration(minutes: 15)),
    ),
    progress: UserProgress(
      currentLevel: 25,
      xpLevel: 5,
      totalPuzzlesSolved: 50,
      totalPuzzlesAttempted: 60,
      winRate: 0.83,
      averageTime: 120.5,
      totalHintsUsed: 10,
      totalSkips: 5,
      bestStreak: 15,
      currentStreak: 8,
      maxComboCount: 5,
      lastPlayed: DateTime.now(),
      levelStars: {1: 3, 2: 2, 3: 3},
      levelHighScores: {1: 1000, 2: 800, 3: 1200},
      levelBestTimes: {1: 60, 2: 90, 3: 45},
      claimedMilestones: [1, 5],
      activeLevelSessions: {},
      currentArenaRun: null,
      eloRating: 1500,
      chosenPaths: {},
      victoryVaultProgress: 0.5,
      winStreak: 8,
      rareItems: ['golden_star'],
      worldEventsSeen: [],
      dailyQuests: {},
      lastQuestReset: DateTime.now(),
      starterPackAvailable: true,
      starterPackExpiresAt: DateTime.now().add(const Duration(days: 7)),
    ),
  );
}
