import 'package:flutter/foundation.dart';
import 'package:smart_words/models/leaderboard_model.dart';
import 'package:smart_words/models/user_model.dart';
import 'package:smart_words/providers/user_provider.dart';

/// Provider for leaderboard functionality
class LeaderboardProvider extends ChangeNotifier {
  final UserProvider _userProvider;

  LeaderboardType _selectedType = LeaderboardType.global;
  LeaderboardCategory _selectedCategory = LeaderboardCategory.totalScore;
  Map<LeaderboardType, LeaderboardData> _leaderboards = {};
  List<SeasonalLeaderboard> _seasonalLeaderboards = [];
  List<AchievementLeaderboardEntry> _achievementLeaderboard = [];
  bool _isLoading = false;
  String? _errorMessage;

  LeaderboardProvider(this._userProvider) {
    _initializeLeaderboards();
  }

  // Getters
  LeaderboardType get selectedType => _selectedType;
  LeaderboardCategory get selectedCategory => _selectedCategory;
  LeaderboardData? get currentLeaderboard => _leaderboards[_selectedType];
  List<SeasonalLeaderboard> get seasonalLeaderboards => _seasonalLeaderboards;
  List<AchievementLeaderboardEntry> get achievementLeaderboard =>
      _achievementLeaderboard;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get current user's rank
  int? get currentUserRank {
    final leaderboard = _leaderboards[_selectedType];
    return leaderboard?.currentUserEntry?.rank;
  }

  /// Initialize leaderboards with mock data
  Future<void> _initializeLeaderboards() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      // Generate mock data for each leaderboard type
      _leaderboards = {
        LeaderboardType.global: _generateMockLeaderboard(
          LeaderboardType.global,
          LeaderboardCategory.totalScore,
        ),
        LeaderboardType.friends: _generateMockLeaderboard(
          LeaderboardType.friends,
          LeaderboardCategory.totalScore,
        ),
        LeaderboardType.weekly: _generateMockLeaderboard(
          LeaderboardType.weekly,
          LeaderboardCategory.totalScore,
        ),
        LeaderboardType.monthly: _generateMockLeaderboard(
          LeaderboardType.monthly,
          LeaderboardCategory.totalScore,
        ),
      };

      // Generate seasonal leaderboards
      _seasonalLeaderboards = _generateSeasonalLeaderboards();

      // Generate achievement leaderboard
      _achievementLeaderboard = _generateAchievementLeaderboard();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generate mock leaderboard data
  LeaderboardData _generateMockLeaderboard(
    LeaderboardType type,
    LeaderboardCategory category,
  ) {
    final entries = <LeaderboardEntry>[];
    final currentUser = _userProvider.user;

    // Generate top players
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
        rank: i + 1,
        score: 10000 - (i * 800),
        level: 50 - i * 3,
        stars: 150 - i * 10,
        changeInRank: i % 3 == 0 ? 1 : (i % 3 == 1 ? -1 : 0),
      ));
    }

    // Add current user
    final userEntry = LeaderboardEntry(
      userId: currentUser?.id ?? 'current_user',
      username: currentUser?.username ?? 'Player',
      usernameAr: currentUser?.username ?? 'لاعب',
      rank: 15,
      score: currentUser?.totalScore ?? 0,
      level: currentUser?.currentLevel ?? 1,
      stars: currentUser?.totalStars ?? 0,
      isCurrentUser: true,
      changeInRank: 2,
    );

    entries.add(userEntry);

    // Sort by score
    entries.sort((a, b) => b.score.compareTo(a.score));

    // Update ranks
    for (int i = 0; i < entries.length; i++) {
      entries[i] = entries[i].copyWith(rank: i + 1);
    }

    return LeaderboardData(
      type: type,
      category: category,
      entries: entries,
      currentUserEntry: userEntry,
      lastUpdated: DateTime.now(),
      totalPlayers: 15234,
    );
  }

  /// Generate seasonal leaderboards
  List<SeasonalLeaderboard> _generateSeasonalLeaderboards() {
    return [
      SeasonalLeaderboard(
        id: 'season_1',
        name: 'Spring Championship',
        nameAr: 'بطولة الربيع',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now().add(const Duration(days: 30)),
        theme: 'spring',
        entries: _generateSeasonEntries(1),
        seasonNumber: 1,
        isActive: true,
      ),
      SeasonalLeaderboard(
        id: 'season_0',
        name: 'Winter Championship',
        nameAr: 'بطولة الشتاء',
        startDate: DateTime.now().subtract(const Duration(days: 90)),
        endDate: DateTime.now().subtract(const Duration(days: 30)),
        theme: 'winter',
        entries: _generateSeasonEntries(0),
        seasonNumber: 0,
        isActive: false,
      ),
    ];
  }

  /// Generate season entries
  List<LeaderboardEntry> _generateSeasonEntries(int seasonNumber) {
    final entries = <LeaderboardEntry>[];
    final names = [
      {'en': 'Champion1', 'ar': 'البطل1'},
      {'en': 'Champion2', 'ar': 'البطل2'},
      {'en': 'Champion3', 'ar': 'البطل3'},
    ];

    for (int i = 0; i < names.length; i++) {
      final name = names[i];
      entries.add(LeaderboardEntry(
        userId: 'season_${seasonNumber}_user_$i',
        username: name['en']!,
        usernameAr: name['ar']!,
        rank: i + 1,
        score: 50000 - (i * 5000),
        level: 100 - i * 10,
        stars: 300 - i * 20,
      ));
    }

    return entries;
  }

  /// Generate achievement leaderboard
  List<AchievementLeaderboardEntry> _generateAchievementLeaderboard() {
    final entries = <AchievementLeaderboardEntry>[];
    final names = [
      {'en': 'Achiever1', 'ar': 'المحقق1'},
      {'en': 'Achiever2', 'ar': 'المحقق2'},
      {'en': 'Achiever3', 'ar': 'المحقق3'},
      {'en': 'Achiever4', 'ar': 'المحقق4'},
      {'en': 'Achiever5', 'ar': 'المحقق5'},
    ];

    for (int i = 0; i < names.length; i++) {
      final name = names[i];
      entries.add(AchievementLeaderboardEntry(
        userId: 'achiever_$i',
        username: name['en']!,
        usernameAr: name['ar']!,
        rank: i + 1,
        totalAchievements: 50 - i * 5,
        rareAchievements: 20 - i * 3,
        legendaryAchievements: 10 - i * 2,
        achievementPoints: 5000 - i * 400,
      ));
    }

    // Add current user
    final currentUser = _userProvider.user;
    entries.add(AchievementLeaderboardEntry(
      userId: currentUser?.id ?? 'current_user',
      username: currentUser?.username ?? 'Player',
      usernameAr: currentUser?.username ?? 'لاعب',
      rank: 8,
      totalAchievements: 25,
      rareAchievements: 8,
      legendaryAchievements: 3,
      achievementPoints: 2000,
      isCurrentUser: true,
    ));

    // Sort by achievement points
    entries.sort((a, b) => b.achievementPoints.compareTo(a.achievementPoints));

    // Update ranks
    for (int i = 0; i < entries.length; i++) {
      entries[i] = entries[i].copyWith(rank: i + 1);
    }

    return entries;
  }

  /// Select leaderboard type
  void selectType(LeaderboardType type) {
    _selectedType = type;
    notifyListeners();
  }

  /// Select leaderboard category
  void selectCategory(LeaderboardCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Refresh leaderboard data
  Future<void> refresh() async {
    await _initializeLeaderboards();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Get leaderboard by type
  LeaderboardData? getLeaderboard(LeaderboardType type) {
    return _leaderboards[type];
  }

  /// Get active seasonal leaderboard
  SeasonalLeaderboard? get activeSeasonalLeaderboard {
    try {
      return _seasonalLeaderboards.firstWhere((s) => s.isActive);
    } catch (e) {
      return null;
    }
  }
}
