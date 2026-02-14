import 'package:flutter/material.dart';
import '../models/guild_model.dart';

/// Provider for managing guilds
class GuildProvider extends ChangeNotifier {
  Guild? _currentGuild;
  List<Guild> _availableGuilds = [];
  List<GuildLeaderboardEntry> _leaderboard = [];
  bool _isLoading = false;
  String? _error;

  GuildProvider() {
    _initializeGuilds();
  }

  /// Get current guild
  Guild? get currentGuild => _currentGuild;

  /// Get available guilds
  List<Guild> get availableGuilds => _availableGuilds;

  /// Get leaderboard
  List<GuildLeaderboardEntry> get leaderboard => _leaderboard;

  /// Get loading state
  bool get isLoading => _isLoading;

  /// Get error message
  String? get error => _error;

  /// Check if user is in a guild
  bool get isInGuild => _currentGuild != null;

  /// Check if user is guild leader
  bool get isGuildLeader {
    if (_currentGuild == null) return false;
    // In a real app, check current user's role
    return false;
  }

  /// Initialize with sample guilds
  void _initializeGuilds() {
    final now = DateTime.now();

    // Sample current guild
    _currentGuild = Guild(
      id: 'guild_001',
      name: 'Word Warriors',
      nameAr: 'محاربو الكلمات',
      description: 'A guild of word masters!',
      descriptionAr: 'نقابة أساتذة الكلمات!',
      emblem: '⚔️',
      bannerUrl: 'assets/guilds/banner_001.png',
      level: 15,
      experience: 7500,
      experienceToNextLevel: 10000,
      members: 42,
      maxMembers: 50,
      totalScore: 1250000,
      weeklyScore: 45000,
      guildMembers: [
        GuildMember(
          userId: 'user_001',
          username: 'WordMaster',
          avatarUrl: 'assets/avatars/avatar1.png',
          role: GuildRole.leader,
          level: 45,
          weeklyScore: 12500,
          totalScore: 350000,
          joinedAt: now.subtract(const Duration(days: 180)),
          lastActive: now.subtract(const Duration(minutes: 2)),
        ),
        GuildMember(
          userId: 'user_002',
          username: 'PuzzleKing',
          avatarUrl: 'assets/avatars/avatar2.png',
          role: GuildRole.officer,
          level: 42,
          weeklyScore: 9800,
          totalScore: 280000,
          joinedAt: now.subtract(const Duration(days: 150)),
          lastActive: now.subtract(const Duration(minutes: 15)),
        ),
        GuildMember(
          userId: 'user_003',
          username: 'SpeedDemon',
          avatarUrl: 'assets/avatars/avatar3.png',
          role: GuildRole.officer,
          level: 38,
          weeklyScore: 8500,
          totalScore: 220000,
          joinedAt: now.subtract(const Duration(days: 120)),
          lastActive: now.subtract(const Duration(hours: 1)),
        ),
        GuildMember(
          userId: 'user_004',
          username: 'WordNinja',
          avatarUrl: 'assets/avatars/avatar4.png',
          role: GuildRole.member,
          level: 35,
          weeklyScore: 7200,
          totalScore: 180000,
          joinedAt: now.subtract(const Duration(days: 90)),
          lastActive: now.subtract(const Duration(minutes: 30)),
        ),
        GuildMember(
          userId: 'user_005',
          username: 'LetterLord',
          avatarUrl: 'assets/avatars/avatar5.png',
          role: GuildRole.member,
          level: 32,
          weeklyScore: 6500,
          totalScore: 150000,
          joinedAt: now.subtract(const Duration(days: 60)),
          lastActive: now.subtract(const Duration(hours: 3)),
        ),
      ],
      quests: [
        GuildQuest(
          id: 'quest_001',
          title: 'Weekly Score Challenge',
          titleAr: 'تحدي النقاط الأسبوعي',
          description: 'Reach 50,000 collective score this week',
          descriptionAr: 'وصل لـ 50,000 نقطة جماعية هذا الأسبوع',
          type: GuildQuestType.collectiveScore,
          status: GuildQuestStatus.inProgress,
          target: 50000,
          current: 45000,
          startTime: now.subtract(const Duration(days: 3)),
          endTime: now.add(const Duration(days: 4)),
          rewards: [
            GuildQuestReward(type: 'coins', amount: 10000),
            GuildQuestReward(type: 'gems', amount: 500),
          ],
        ),
        GuildQuest(
          id: 'quest_002',
          title: 'Level Up Together',
          titleAr: 'تطوروا معاً',
          description: 'Complete 100 levels as a guild',
          descriptionAr: 'أكمل 100 مستوى كنقابة',
          type: GuildQuestType.levelsCompleted,
          status: GuildQuestStatus.inProgress,
          target: 100,
          current: 78,
          startTime: now.subtract(const Duration(days: 5)),
          endTime: now.add(const Duration(days: 2)),
          rewards: [
            GuildQuestReward(type: 'coins', amount: 5000),
            GuildQuestReward(type: 'experience', amount: 2000),
          ],
        ),
        GuildQuest(
          id: 'quest_003',
          title: 'Boss Raid Victory',
          titleAr: 'انتصار غارة Boss',
          description: 'Defeat 5 Boss Raids together',
          descriptionAr: 'اهزم 5 غارات Boss معاً',
          type: GuildQuestType.bossRaids,
          status: GuildQuestStatus.available,
          target: 5,
          current: 0,
          startTime: now,
          endTime: now.add(const Duration(days: 7)),
          rewards: [
            GuildQuestReward(type: 'coins', amount: 15000),
            GuildQuestReward(type: 'gems', amount: 1000),
            GuildQuestReward(
              type: 'special_items',
              amount: 1,
              itemName: 'Boss Slayer Badge',
              itemNameAr: 'شارة قاتل Boss',
            ),
          ],
        ),
      ],
      achievements: [
        GuildAchievement(
          id: 'ach_001',
          title: 'First Victory',
          titleAr: 'أول انتصار',
          description: 'Won first guild war',
          descriptionAr: 'فاز بأول حرب نقابات',
          icon: '🏆',
          unlockedAt: now.subtract(const Duration(days: 120)),
          memberIds: ['user_001', 'user_002', 'user_003'],
        ),
        GuildAchievement(
          id: 'ach_002',
          title: 'Level 10 Guild',
          titleAr: 'نقابة المستوى 10',
          description: 'Reached guild level 10',
          descriptionAr: 'وصلت لمستوى النقابة 10',
          icon: '⭐',
          unlockedAt: now.subtract(const Duration(days: 60)),
          memberIds: ['user_001', 'user_002', 'user_003', 'user_004', 'user_005'],
        ),
      ],
      createdAt: now.subtract(const Duration(days: 180)),
      isPublic: true,
      requiredLevel: '10',
      requiredTrophies: '1000',
    );

    // Sample available guilds
    _availableGuilds = [
      Guild(
        id: 'guild_002',
        name: 'Puzzle Masters',
        nameAr: 'أساتذة الألغاز',
        description: 'We solve puzzles together!',
        descriptionAr: 'نحل الألغاز معاً!',
        emblem: '🧩',
        level: 20,
        experience: 5000,
        experienceToNextLevel: 8000,
        members: 48,
        maxMembers: 50,
        totalScore: 1800000,
        weeklyScore: 62000,
        guildMembers: [],
        quests: [],
        achievements: [],
        createdAt: now.subtract(const Duration(days: 200)),
        isPublic: true,
        requiredLevel: '15',
        requiredTrophies: '2000',
      ),
      Guild(
        id: 'guild_003',
        name: 'Word Explorers',
        nameAr: 'مستكشفو الكلمات',
        description: 'Discover new words daily!',
        descriptionAr: 'نكتشف كلمات جديدة يومياً!',
        emblem: '🗺️',
        level: 12,
        experience: 3000,
        experienceToNextLevel: 5000,
        members: 35,
        maxMembers: 50,
        totalScore: 950000,
        weeklyScore: 38000,
        guildMembers: [],
        quests: [],
        achievements: [],
        createdAt: now.subtract(const Duration(days: 150)),
        isPublic: true,
        requiredLevel: '8',
        requiredTrophies: '800',
      ),
      Guild(
        id: 'guild_004',
        name: 'Speed Racers',
        nameAr: 'المتسابقون السريعون',
        description: 'Fastest word solvers!',
        descriptionAr: 'أسرع محللي الكلمات!',
        emblem: '⚡',
        level: 18,
        experience: 6000,
        experienceToNextLevel: 9000,
        members: 45,
        maxMembers: 50,
        totalScore: 1500000,
        weeklyScore: 55000,
        guildMembers: [],
        quests: [],
        achievements: [],
        createdAt: now.subtract(const Duration(days: 170)),
        isPublic: true,
        requiredLevel: '12',
        requiredTrophies: '1500',
      ),
    ];

    // Sample leaderboard
    _leaderboard = [
      GuildLeaderboardEntry(
        rank: 1,
        guild: _availableGuilds[1],
        scoreChange: 5,
      ),
      GuildLeaderboardEntry(
        rank: 2,
        guild: _currentGuild!,
        scoreChange: -1,
      ),
      GuildLeaderboardEntry(
        rank: 3,
        guild: _availableGuilds[3],
        scoreChange: 2,
      ),
      GuildLeaderboardEntry(
        rank: 4,
        guild: _availableGuilds[0],
        scoreChange: 0,
      ),
      GuildLeaderboardEntry(
        rank: 5,
        guild: _availableGuilds[2],
        scoreChange: -2,
      ),
    ];

    notifyListeners();
  }

  /// Get guild by ID
  Guild? getGuildById(String guildId) {
    if (_currentGuild?.id == guildId) return _currentGuild;
    try {
      return _availableGuilds.firstWhere((g) => g.id == guildId);
    } catch (e) {
      return null;
    }
  }

  /// Create a new guild
  Future<bool> createGuild({
    required String name,
    required String nameAr,
    required String description,
    required String descriptionAr,
    required String emblem,
    bool isPublic = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      final newGuild = Guild(
        id: 'guild_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        nameAr: nameAr,
        description: description,
        descriptionAr: descriptionAr,
        emblem: emblem,
        level: 1,
        experience: 0,
        experienceToNextLevel: 1000,
        members: 1,
        maxMembers: 20,
        totalScore: 0,
        weeklyScore: 0,
        guildMembers: [],
        quests: [],
        achievements: [],
        createdAt: DateTime.now(),
        isPublic: isPublic,
      );

      _currentGuild = newGuild;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Join a guild
  Future<bool> joinGuild(String guildId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final guild = getGuildById(guildId);
      if (guild == null) {
        _error = 'Guild not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (guild.isFull) {
        _error = 'Guild is full';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      _currentGuild = guild;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Leave current guild
  Future<bool> leaveGuild() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      _currentGuild = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update guild quest progress
  void updateQuestProgress(String questId, int progress) {
    if (_currentGuild == null) return;

    final questIndex = _currentGuild!.quests.indexWhere((q) => q.id == questId);
    if (questIndex == -1) return;

    final quest = _currentGuild!.quests[questIndex];
    final updatedQuest = GuildQuest(
      id: quest.id,
      title: quest.title,
      titleAr: quest.titleAr,
      description: quest.description,
      descriptionAr: quest.descriptionAr,
      type: quest.type,
      status: progress >= quest.target
          ? GuildQuestStatus.completed
          : GuildQuestStatus.inProgress,
      target: quest.target,
      current: progress,
      startTime: quest.startTime,
      endTime: quest.endTime,
      rewards: quest.rewards,
      requiredLevel: quest.requiredLevel,
      requiredMembers: quest.requiredMembers,
    );

    final updatedQuests = List<GuildQuest>.from(_currentGuild!.quests);
    updatedQuests[questIndex] = updatedQuest;

    _currentGuild = _currentGuild!.copyWith(quests: updatedQuests);
    notifyListeners();
  }

  /// Start a guild quest
  void startQuest(String questId) {
    if (_currentGuild == null) return;

    final questIndex = _currentGuild!.quests.indexWhere((q) => q.id == questId);
    if (questIndex == -1) return;

    final quest = _currentGuild!.quests[questIndex];
    final updatedQuest = quest.copyWith(status: GuildQuestStatus.inProgress);

    final updatedQuests = List<GuildQuest>.from(_currentGuild!.quests);
    updatedQuests[questIndex] = updatedQuest;

    _currentGuild = _currentGuild!.copyWith(quests: updatedQuests);
    notifyListeners();
  }

  /// Add guild experience
  void addExperience(int amount) {
    if (_currentGuild == null) return;

    final newExperience = _currentGuild!.experience + amount;
    int newLevel = _currentGuild!.level;
    int newExpToNext = _currentGuild!.experienceToNextLevel;

    // Check for level up
    if (newExperience >= newExpToNext) {
      newLevel++;
      newExpToNext = _calculateExpForLevel(newLevel);
    }

    _currentGuild = _currentGuild!.copyWith(
      experience: newExperience,
      level: newLevel,
      experienceToNextLevel: newExpToNext,
    );
    notifyListeners();
  }

  /// Calculate experience needed for a level
  int _calculateExpForLevel(int level) {
    return 1000 * level;
  }

  /// Add guild score
  void addScore(int amount) {
    if (_currentGuild == null) return;

    _currentGuild = _currentGuild!.copyWith(
      totalScore: _currentGuild!.totalScore + amount,
      weeklyScore: _currentGuild!.weeklyScore + amount,
    );
    notifyListeners();
  }

  /// Refresh guild data
  Future<void> refreshGuild() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  /// Refresh leaderboard
  Future<void> refreshLeaderboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    _isLoading = false;
    notifyListeners();
  }

  /// Search guilds
  List<Guild> searchGuilds(String query) {
    final lowerQuery = query.toLowerCase();
    return _availableGuilds.where((g) {
      return g.name.toLowerCase().contains(lowerQuery) ||
          g.nameAr.contains(query) ||
          g.description.toLowerCase().contains(lowerQuery) ||
          g.descriptionAr.contains(query);
    }).toList();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
