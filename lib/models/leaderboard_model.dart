import 'package:flutter/material.dart';

/// Leaderboard types
enum LeaderboardType {
  global,
  friends,
  weekly,
  monthly,
}

/// Leaderboard entry model
class LeaderboardEntry {
  final String userId;
  final String username;
  final String usernameAr;
  final int rank;
  final int score;
  final int level;
  final int stars;
  final String? avatarUrl;
  final bool isCurrentUser;
  final int? changeInRank; // Positive = moved up, Negative = moved down

  LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.usernameAr,
    required this.rank,
    required this.score,
    required this.level,
    required this.stars,
    this.avatarUrl,
    this.isCurrentUser = false,
    this.changeInRank,
  });

  /// Get rank badge color
  Color get rankBadgeColor {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey.shade300;
      case 3:
        return Colors.brown.shade300;
      default:
        return Colors.blue.shade200;
    }
  }

  /// Get rank icon
  IconData get rankIcon {
    switch (rank) {
      case 1:
        return Icons.emoji_events;
      case 2:
        return Icons.military_tech;
      case 3:
        return Icons.workspace_premium;
      default:
        return Icons.person;
    }
  }

  LeaderboardEntry copyWith({
    String? userId,
    String? username,
    String? usernameAr,
    int? rank,
    int? score,
    int? level,
    int? stars,
    String? avatarUrl,
    bool? isCurrentUser,
    int? changeInRank,
  }) {
    return LeaderboardEntry(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      usernameAr: usernameAr ?? this.usernameAr,
      rank: rank ?? this.rank,
      score: score ?? this.score,
      level: level ?? this.level,
      stars: stars ?? this.stars,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      changeInRank: changeInRank ?? this.changeInRank,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'usernameAr': usernameAr,
      'rank': rank,
      'score': score,
      'level': level,
      'stars': stars,
      'avatarUrl': avatarUrl,
      'isCurrentUser': isCurrentUser,
      'changeInRank': changeInRank,
    };
  }

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      userId: json['userId'] as String,
      username: json['username'] as String,
      usernameAr: json['usernameAr'] as String,
      rank: json['rank'] as int,
      score: json['score'] as int,
      level: json['level'] as int,
      stars: json['stars'] as int,
      avatarUrl: json['avatarUrl'] as String?,
      isCurrentUser: json['isCurrentUser'] as bool? ?? false,
      changeInRank: json['changeInRank'] as int?,
    );
  }
}

/// Leaderboard category
enum LeaderboardCategory {
  totalScore,
  levelsCompleted,
  starsCollected,
  perfectGames,
  fastestTime,
}

/// Leaderboard data model
class LeaderboardData {
  final LeaderboardType type;
  final LeaderboardCategory category;
  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? currentUserEntry;
  final DateTime lastUpdated;
  final int totalPlayers;

  LeaderboardData({
    required this.type,
    required this.category,
    required this.entries,
    this.currentUserEntry,
    required this.lastUpdated,
    required this.totalPlayers,
  });

  /// Get top 3 entries
  List<LeaderboardEntry> get top3 => entries.take(3).toList();

  /// Get entries excluding top 3
  List<LeaderboardEntry> get remainingEntries =>
      entries.skip(3).toList();

  LeaderboardData copyWith({
    LeaderboardType? type,
    LeaderboardCategory? category,
    List<LeaderboardEntry>? entries,
    LeaderboardEntry? currentUserEntry,
    DateTime? lastUpdated,
    int? totalPlayers,
  }) {
    return LeaderboardData(
      type: type ?? this.type,
      category: category ?? this.category,
      entries: entries ?? this.entries,
      currentUserEntry: currentUserEntry ?? this.currentUserEntry,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      totalPlayers: totalPlayers ?? this.totalPlayers,
    );
  }
}

/// Seasonal leaderboard model
class SeasonalLeaderboard {
  final String id;
  final String name;
  final String nameAr;
  final DateTime startDate;
  final DateTime endDate;
  final String theme;
  final List<LeaderboardEntry> entries;
  final int seasonNumber;
  final bool isActive;

  SeasonalLeaderboard({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.startDate,
    required this.endDate,
    required this.theme,
    required this.entries,
    required this.seasonNumber,
    this.isActive = false,
  });

  /// Get days remaining
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  /// Get progress percentage
  double get progressPercentage {
    final totalDuration = endDate.difference(startDate).inDays;
    final elapsed = DateTime.now().difference(startDate).inDays;
    return (elapsed / totalDuration).clamp(0.0, 1.0);
  }
}

/// Achievement leaderboard entry
class AchievementLeaderboardEntry {
  final String userId;
  final String username;
  final String usernameAr;
  final int rank;
  final int totalAchievements;
  final int rareAchievements;
  final int legendaryAchievements;
  final int achievementPoints;
  final bool isCurrentUser;

  AchievementLeaderboardEntry({
    required this.userId,
    required this.username,
    required this.usernameAr,
    required this.rank,
    required this.totalAchievements,
    required this.rareAchievements,
    required this.legendaryAchievements,
    required this.achievementPoints,
    this.isCurrentUser = false,
  });

  /// Get rarity badge
  String get rarityBadge {
    if (legendaryAchievements >= 5) return 'أسطوري';
    if (rareAchievements >= 10) return 'نادر';
    if (totalAchievements >= 20) return 'متقدم';
    return 'مبتدئ';
  }

  /// Get rarity color
  Color get rarityColor {
    if (legendaryAchievements >= 5) return Colors.purple;
    if (rareAchievements >= 10) return Colors.orange;
    if (totalAchievements >= 20) return Colors.blue;
    return Colors.grey;
  }

  /// Create a copy with updated fields
  AchievementLeaderboardEntry copyWith({
    String? userId,
    String? username,
    String? usernameAr,
    int? rank,
    int? totalAchievements,
    int? rareAchievements,
    int? legendaryAchievements,
    int? achievementPoints,
    bool? isCurrentUser,
  }) {
    return AchievementLeaderboardEntry(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      usernameAr: usernameAr ?? this.usernameAr,
      rank: rank ?? this.rank,
      totalAchievements: totalAchievements ?? this.totalAchievements,
      rareAchievements: rareAchievements ?? this.rareAchievements,
      legendaryAchievements: legendaryAchievements ?? this.legendaryAchievements,
      achievementPoints: achievementPoints ?? this.achievementPoints,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}
