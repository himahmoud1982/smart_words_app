import 'package:flutter/material.dart';

/// Guild Role
enum GuildRole {
  leader,     // قائد
  officer,    // ضابط
  member,     // عضو
  recruit,    // مجند
}

/// Extension to get guild role display names
extension GuildRoleExtension on GuildRole {
  String get displayName {
    switch (this) {
      case GuildRole.leader:
        return 'قائد';
      case GuildRole.officer:
        return 'ضابط';
      case GuildRole.member:
        return 'عضو';
      case GuildRole.recruit:
        return 'مجند';
    }
  }

  String get displayNameEn {
    switch (this) {
      case GuildRole.leader:
        return 'Leader';
      case GuildRole.officer:
        return 'Officer';
      case GuildRole.member:
        return 'Member';
      case GuildRole.recruit:
        return 'Recruit';
    }
  }

  String get emoji {
    switch (this) {
      case GuildRole.leader:
        return '👑';
      case GuildRole.officer:
        return '⭐';
      case GuildRole.member:
        return '👤';
      case GuildRole.recruit:
        return '🌱';
    }
  }

  Color get color {
    switch (this) {
      case GuildRole.leader:
        return const Color(0xFFFFD700); // Gold
      case GuildRole.officer:
        return const Color(0xFFC0C0C0); // Silver
      case GuildRole.member:
        return const Color(0xFFCD7F32); // Bronze
      case GuildRole.recruit:
        return const Color(0xFF9CA3AF); // Gray
    }
  }
}

/// Guild Quest Type
enum GuildQuestType {
  collectiveScore,    // مجموع النقاط
  levelsCompleted,    // مستويات مكتملة
  wordsFound,         // كلمات مكتشفة
  eventsParticipated, // أحداث شارك فيها
  bossRaids,          // غارات Boss
}

/// Extension to get guild quest type display names
extension GuildQuestTypeExtension on GuildQuestType {
  String get displayName {
    switch (this) {
      case GuildQuestType.collectiveScore:
        return 'مجموع النقاط';
      case GuildQuestType.levelsCompleted:
        return 'مستويات مكتملة';
      case GuildQuestType.wordsFound:
        return 'كلمات مكتشفة';
      case GuildQuestType.eventsParticipated:
        return 'أحداث شارك فيها';
      case GuildQuestType.bossRaids:
        return 'غارات Boss';
    }
  }

  String get displayNameEn {
    switch (this) {
      case GuildQuestType.collectiveScore:
        return 'Collective Score';
      case GuildQuestType.levelsCompleted:
        return 'Levels Completed';
      case GuildQuestType.wordsFound:
        return 'Words Found';
      case GuildQuestType.eventsParticipated:
        return 'Events Participated';
      case GuildQuestType.bossRaids:
        return 'Boss Raids';
    }
  }

  String get emoji {
    switch (this) {
      case GuildQuestType.collectiveScore:
        return '📊';
      case GuildQuestType.levelsCompleted:
        return '🎯';
      case GuildQuestType.wordsFound:
        return '📚';
      case GuildQuestType.eventsParticipated:
        return '🎉';
      case GuildQuestType.bossRaids:
        return '👹';
    }
  }

  Color get color {
    switch (this) {
      case GuildQuestType.collectiveScore:
        return const Color(0xFF3B82F6); // Blue
      case GuildQuestType.levelsCompleted:
        return const Color(0xFF10B981); // Green
      case GuildQuestType.wordsFound:
        return const Color(0xFFF59E0B); // Amber
      case GuildQuestType.eventsParticipated:
        return const Color(0xFF8B5CF6); // Purple
      case GuildQuestType.bossRaids:
        return const Color(0xFFEF4444); // Red
    }
  }
}

/// Guild Quest Status
enum GuildQuestStatus {
  available,
  inProgress,
  completed,
  expired,
}

/// Extension to get guild quest status display names
extension GuildQuestStatusExtension on GuildQuestStatus {
  String get displayName {
    switch (this) {
      case GuildQuestStatus.available:
        return 'متاح';
      case GuildQuestStatus.inProgress:
        return 'قيد التنفيذ';
      case GuildQuestStatus.completed:
        return 'مكتمل';
      case GuildQuestStatus.expired:
        return 'منتهي';
    }
  }

  String get displayNameEn {
    switch (this) {
      case GuildQuestStatus.available:
        return 'Available';
      case GuildQuestStatus.inProgress:
        return 'In Progress';
      case GuildQuestStatus.completed:
        return 'Completed';
      case GuildQuestStatus.expired:
        return 'Expired';
    }
  }

  Color get color {
    switch (this) {
      case GuildQuestStatus.available:
        return const Color(0xFF3B82F6); // Blue
      case GuildQuestStatus.inProgress:
        return const Color(0xFFF59E0B); // Amber
      case GuildQuestStatus.completed:
        return const Color(0xFF10B981); // Green
      case GuildQuestStatus.expired:
        return const Color(0xFFEF4444); // Red
    }
  }
}

/// Guild Quest Reward
class GuildQuestReward {
  final String type; // 'coins', 'gems', 'experience', 'special_items'
  final int amount;
  final String? itemId;
  final String? itemName;
  final String? itemNameAr;

  GuildQuestReward({
    required this.type,
    required this.amount,
    this.itemId,
    this.itemName,
    this.itemNameAr,
  });

  factory GuildQuestReward.fromJson(Map<String, dynamic> json) {
    return GuildQuestReward(
      type: json['type'] as String,
      amount: json['amount'] as int,
      itemId: json['itemId'] as String?,
      itemName: json['itemName'] as String?,
      itemNameAr: json['itemNameAr'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      if (itemId != null) 'itemId': itemId,
      if (itemName != null) 'itemName': itemName,
      if (itemNameAr != null) 'itemNameAr': itemNameAr,
    };
  }
}

/// Guild Quest
class GuildQuest {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final GuildQuestType type;
  final GuildQuestStatus status;
  final int target;
  final int current;
  final DateTime startTime;
  final DateTime endTime;
  final List<GuildQuestReward> rewards;
  final int? requiredLevel;
  final int? requiredMembers;

  GuildQuest({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.type,
    required this.status,
    required this.target,
    required this.current,
    required this.startTime,
    required this.endTime,
    required this.rewards,
    this.requiredLevel,
    this.requiredMembers,
  });

  factory GuildQuest.fromJson(Map<String, dynamic> json) {
    return GuildQuest(
      id: json['id'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      type: GuildQuestType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => GuildQuestType.collectiveScore,
      ),
      status: GuildQuestStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => GuildQuestStatus.available,
      ),
      target: json['target'] as int,
      current: json['current'] as int,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      rewards: (json['rewards'] as List)
          .map((r) => GuildQuestReward.fromJson(r as Map<String, dynamic>))
          .toList(),
      requiredLevel: json['requiredLevel'] as int?,
      requiredMembers: json['requiredMembers'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleAr': titleAr,
      'description': description,
      'descriptionAr': descriptionAr,
      'type': type.name,
      'status': status.name,
      'target': target,
      'current': current,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'rewards': rewards.map((r) => r.toJson()).toList(),
      if (requiredLevel != null) 'requiredLevel': requiredLevel,
      if (requiredMembers != null) 'requiredMembers': requiredMembers,
    };
  }

  /// Get progress percentage (0.0 to 1.0)
  double get progress {
    if (target == 0) return 0.0;
    return (current / target).clamp(0.0, 1.0);
  }

  /// Check if quest is completed
  bool get isCompleted => current >= target;

  /// Get remaining amount
  int get remaining => (target - current).clamp(0, target);

  /// Get formatted progress
  String get formattedProgress => '$current/$target';

  /// Get formatted progress percentage
  String get formattedProgressPercentage => '${(progress * 100).toInt()}%';

  /// Create a copy with updated fields
  GuildQuest copyWith({
    String? id,
    String? title,
    String? titleAr,
    String? description,
    String? descriptionAr,
    GuildQuestType? type,
    GuildQuestStatus? status,
    int? target,
    int? current,
    DateTime? startTime,
    DateTime? endTime,
    List<GuildQuestReward>? rewards,
    int? requiredLevel,
    int? requiredMembers,
  }) {
    return GuildQuest(
      id: id ?? this.id,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      type: type ?? this.type,
      status: status ?? this.status,
      target: target ?? this.target,
      current: current ?? this.current,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      rewards: rewards ?? this.rewards,
      requiredLevel: requiredLevel ?? this.requiredLevel,
      requiredMembers: requiredMembers ?? this.requiredMembers,
    );
  }
}

/// Guild Member
class GuildMember {
  final String userId;
  final String username;
  final String? avatarUrl;
  final GuildRole role;
  final int level;
  final int weeklyScore;
  final int totalScore;
  final DateTime joinedAt;
  final DateTime? lastActive;

  GuildMember({
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.role,
    required this.level,
    required this.weeklyScore,
    required this.totalScore,
    required this.joinedAt,
    this.lastActive,
  });

  factory GuildMember.fromJson(Map<String, dynamic> json) {
    return GuildMember(
      userId: json['userId'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      role: GuildRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => GuildRole.member,
      ),
      level: json['level'] as int,
      weeklyScore: json['weeklyScore'] as int,
      totalScore: json['totalScore'] as int,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'role': role.name,
      'level': level,
      'weeklyScore': weeklyScore,
      'totalScore': totalScore,
      'joinedAt': joinedAt.toIso8601String(),
      if (lastActive != null) 'lastActive': lastActive!.toIso8601String(),
    };
  }

  /// Check if member is online
  bool get isOnline {
    if (lastActive == null) return false;
    final now = DateTime.now();
    return now.difference(lastActive!).inMinutes < 5;
  }
}

/// Guild Achievement
class GuildAchievement {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String icon;
  final DateTime unlockedAt;
  final List<String> memberIds;

  GuildAchievement({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.icon,
    required this.unlockedAt,
    required this.memberIds,
  });

  factory GuildAchievement.fromJson(Map<String, dynamic> json) {
    return GuildAchievement(
      id: json['id'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      icon: json['icon'] as String,
      unlockedAt: DateTime.parse(json['unlockedAt'] as String),
      memberIds: List<String>.from(json['memberIds'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleAr': titleAr,
      'description': description,
      'descriptionAr': descriptionAr,
      'icon': icon,
      'unlockedAt': unlockedAt.toIso8601String(),
      'memberIds': memberIds,
    };
  }
}

/// Guild Model
class Guild {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String emblem;
  final String? bannerUrl;
  final int level;
  final int experience;
  final int experienceToNextLevel;
  final int members;
  final int maxMembers;
  final int totalScore;
  final int weeklyScore;
  final List<GuildMember> guildMembers;
  final List<GuildQuest> quests;
  final List<GuildAchievement> achievements;
  final DateTime createdAt;
  final bool isPublic;
  final String? requiredLevel;
  final String? requiredTrophies;

  Guild({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.emblem,
    this.bannerUrl,
    required this.level,
    required this.experience,
    required this.experienceToNextLevel,
    required this.members,
    required this.maxMembers,
    required this.totalScore,
    required this.weeklyScore,
    required this.guildMembers,
    required this.quests,
    required this.achievements,
    required this.createdAt,
    required this.isPublic,
    this.requiredLevel,
    this.requiredTrophies,
  });

  factory Guild.fromJson(Map<String, dynamic> json) {
    return Guild(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      emblem: json['emblem'] as String,
      bannerUrl: json['bannerUrl'] as String?,
      level: json['level'] as int,
      experience: json['experience'] as int,
      experienceToNextLevel: json['experienceToNextLevel'] as int,
      members: json['members'] as int,
      maxMembers: json['maxMembers'] as int,
      totalScore: json['totalScore'] as int,
      weeklyScore: json['weeklyScore'] as int,
      guildMembers: (json['guildMembers'] as List)
          .map((m) => GuildMember.fromJson(m as Map<String, dynamic>))
          .toList(),
      quests: (json['quests'] as List)
          .map((q) => GuildQuest.fromJson(q as Map<String, dynamic>))
          .toList(),
      achievements: (json['achievements'] as List)
          .map((a) => GuildAchievement.fromJson(a as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isPublic: json['isPublic'] as bool,
      requiredLevel: json['requiredLevel'] as String?,
      requiredTrophies: json['requiredTrophies'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'description': description,
      'descriptionAr': descriptionAr,
      'emblem': emblem,
      if (bannerUrl != null) 'bannerUrl': bannerUrl,
      'level': level,
      'experience': experience,
      'experienceToNextLevel': experienceToNextLevel,
      'members': members,
      'maxMembers': maxMembers,
      'totalScore': totalScore,
      'weeklyScore': weeklyScore,
      'guildMembers': guildMembers.map((m) => m.toJson()).toList(),
      'quests': quests.map((q) => q.toJson()).toList(),
      'achievements': achievements.map((a) => a.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isPublic': isPublic,
      if (requiredLevel != null) 'requiredLevel': requiredLevel,
      if (requiredTrophies != null) 'requiredTrophies': requiredTrophies,
    };
  }

  /// Get experience progress (0.0 to 1.0)
  double get experienceProgress {
    if (experienceToNextLevel == 0) return 0.0;
    return experience / experienceToNextLevel;
  }

  /// Get member slots remaining
  int get remainingSlots => maxMembers - members;

  /// Check if guild is full
  bool get isFull => members >= maxMembers;

  /// Get formatted experience progress
  String get formattedExperienceProgress => '$experience/$experienceToNextLevel';

  /// Get formatted experience percentage
  String get formattedExperiencePercentage => '${(experienceProgress * 100).toInt()}%';

  /// Get active quests
  List<GuildQuest> get activeQuests =>
      quests.where((q) => q.status == GuildQuestStatus.inProgress).toList();

  /// Get available quests
  List<GuildQuest> get availableQuests =>
      quests.where((q) => q.status == GuildQuestStatus.available).toList();

  /// Get completed quests
  List<GuildQuest> get completedQuests =>
      quests.where((q) => q.status == GuildQuestStatus.completed).toList();

  /// Create a copy with modified fields
  Guild copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? description,
    String? descriptionAr,
    String? emblem,
    String? bannerUrl,
    int? level,
    int? experience,
    int? experienceToNextLevel,
    int? members,
    int? maxMembers,
    int? totalScore,
    int? weeklyScore,
    List<GuildMember>? guildMembers,
    List<GuildQuest>? quests,
    List<GuildAchievement>? achievements,
    DateTime? createdAt,
    bool? isPublic,
    String? requiredLevel,
    String? requiredTrophies,
  }) {
    return Guild(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      emblem: emblem ?? this.emblem,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      experienceToNextLevel: experienceToNextLevel ?? this.experienceToNextLevel,
      members: members ?? this.members,
      maxMembers: maxMembers ?? this.maxMembers,
      totalScore: totalScore ?? this.totalScore,
      weeklyScore: weeklyScore ?? this.weeklyScore,
      guildMembers: guildMembers ?? this.guildMembers,
      quests: quests ?? this.quests,
      achievements: achievements ?? this.achievements,
      createdAt: createdAt ?? this.createdAt,
      isPublic: isPublic ?? this.isPublic,
      requiredLevel: requiredLevel ?? this.requiredLevel,
      requiredTrophies: requiredTrophies ?? this.requiredTrophies,
    );
  }
}

/// Guild Leaderboard Entry
class GuildLeaderboardEntry {
  final int rank;
  final Guild guild;
  final int scoreChange;

  GuildLeaderboardEntry({
    required this.rank,
    required this.guild,
    this.scoreChange = 0,
  });

  factory GuildLeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return GuildLeaderboardEntry(
      rank: json['rank'] as int,
      guild: Guild.fromJson(json['guild'] as Map<String, dynamic>),
      scoreChange: json['scoreChange'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'guild': guild.toJson(),
      if (scoreChange != 0) 'scoreChange': scoreChange,
    };
  }

  /// Get rank color
  Color get rankColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return Colors.white;
    }
  }

  /// Get rank emoji
  String get rankEmoji {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }
}
