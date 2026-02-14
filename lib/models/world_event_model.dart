import 'package:flutter/material.dart';

/// World Event Type enum
enum EventType {
  bossRaid,      // غارة على Boss
  wordHunt,      // صيد الكلمات
  timeAttack,    // هجوم الوقت
  puzzleRace,    // سباق الألغاز
  communityGoal, // هدف مجتمعي
}

/// Extension to get event type display names
extension EventTypeExtension on EventType {
  String get displayName {
    switch (this) {
      case EventType.bossRaid:
        return 'غارة على Boss';
      case EventType.wordHunt:
        return 'صيد الكلمات';
      case EventType.timeAttack:
        return 'هجوم الوقت';
      case EventType.puzzleRace:
        return 'سباق الألغاز';
      case EventType.communityGoal:
        return 'هدف مجتمعي';
    }
  }

  String get displayNameEn {
    switch (this) {
      case EventType.bossRaid:
        return 'Boss Raid';
      case EventType.wordHunt:
        return 'Word Hunt';
      case EventType.timeAttack:
        return 'Time Attack';
      case EventType.puzzleRace:
        return 'Puzzle Race';
      case EventType.communityGoal:
        return 'Community Goal';
    }
  }

  String get emoji {
    switch (this) {
      case EventType.bossRaid:
        return '👹';
      case EventType.wordHunt:
        return '🔍';
      case EventType.timeAttack:
        return '⏱️';
      case EventType.puzzleRace:
        return '🧩';
      case EventType.communityGoal:
        return '🎯';
    }
  }

  String get icon {
    switch (this) {
      case EventType.bossRaid:
        return 'assets/icons/boss_raid.png';
      case EventType.wordHunt:
        return 'assets/icons/word_hunt.png';
      case EventType.timeAttack:
        return 'assets/icons/time_attack.png';
      case EventType.puzzleRace:
        return 'assets/icons/puzzle_race.png';
      case EventType.communityGoal:
        return 'assets/icons/community_goal.png';
    }
  }

  Color get color {
    switch (this) {
      case EventType.bossRaid:
        return const Color(0xFFEF4444); // Red
      case EventType.wordHunt:
        return const Color(0xFF3B82F6); // Blue
      case EventType.timeAttack:
        return const Color(0xFFF59E0B); // Amber
      case EventType.puzzleRace:
        return const Color(0xFF8B5CF6); // Purple
      case EventType.communityGoal:
        return const Color(0xFF10B981); // Green
    }
  }
}

/// World Event Reward Type
enum RewardType {
  coins,
  gems,
  stars,
  powerUps,
  specialItems,
  experience,
}

/// Extension to get reward type display names
extension RewardTypeExtension on RewardType {
  String get displayName {
    switch (this) {
      case RewardType.coins:
        return 'عملات';
      case RewardType.gems:
        return 'جواهر';
      case RewardType.stars:
        return 'نجوم';
      case RewardType.powerUps:
        return 'قوى خاصة';
      case RewardType.specialItems:
        return 'عناصر خاصة';
      case RewardType.experience:
        return 'خبرة';
    }
  }

  String get displayNameEn {
    switch (this) {
      case RewardType.coins:
        return 'Coins';
      case RewardType.gems:
        return 'Gems';
      case RewardType.stars:
        return 'Stars';
      case RewardType.powerUps:
        return 'Power-ups';
      case RewardType.specialItems:
        return 'Special Items';
      case RewardType.experience:
        return 'Experience';
    }
  }

  String get emoji {
    switch (this) {
      case RewardType.coins:
        return '🪙';
      case RewardType.gems:
        return '💎';
      case RewardType.stars:
        return '⭐';
      case RewardType.powerUps:
        return '⚡';
      case RewardType.specialItems:
        return '🎁';
      case RewardType.experience:
        return '📈';
    }
  }
}

/// World Event Reward
class WorldEventReward {
  final RewardType type;
  final int amount;
  final String? specialItemId;

  WorldEventReward({
    required this.type,
    required this.amount,
    this.specialItemId,
  });

  factory WorldEventReward.fromJson(Map<String, dynamic> json) {
    return WorldEventReward(
      type: RewardType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => RewardType.coins,
      ),
      amount: json['amount'] as int,
      specialItemId: json['specialItemId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'amount': amount,
      if (specialItemId != null) 'specialItemId': specialItemId,
    };
  }
}

/// World Event Status
enum EventStatus {
  upcoming,
  active,
  completed,
  expired,
}

/// Extension to get event status display names
extension EventStatusExtension on EventStatus {
  String get displayName {
    switch (this) {
      case EventStatus.upcoming:
        return 'قريباً';
      case EventStatus.active:
        return 'نشط';
      case EventStatus.completed:
        return 'مكتمل';
      case EventStatus.expired:
        return 'منتهي';
    }
  }

  String get displayNameEn {
    switch (this) {
      case EventStatus.upcoming:
        return 'Upcoming';
      case EventStatus.active:
        return 'Active';
      case EventStatus.completed:
        return 'Completed';
      case EventStatus.expired:
        return 'Expired';
    }
  }

  Color get color {
    switch (this) {
      case EventStatus.upcoming:
        return const Color(0xFF6B7280); // Gray
      case EventStatus.active:
        return const Color(0xFF10B981); // Green
      case EventStatus.completed:
        return const Color(0xFF3B82F6); // Blue
      case EventStatus.expired:
        return const Color(0xFFEF4444); // Red
    }
  }
}

/// World Event Model
class WorldEvent {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final EventType type;
  final EventStatus status;
  final DateTime startTime;
  final DateTime endTime;
  final List<WorldEventReward> rewards;
  final List<String> requirements;
  final int maxParticipants;
  final int currentParticipants;
  final String? imageUrl;
  final String? bannerUrl;
  final int? minLevel;
  final int? maxLevel;
  final Map<String, dynamic>? eventData;

  WorldEvent({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.type,
    required this.status,
    required this.startTime,
    required this.endTime,
    required this.rewards,
    required this.requirements,
    required this.maxParticipants,
    required this.currentParticipants,
    this.imageUrl,
    this.bannerUrl,
    this.minLevel,
    this.maxLevel,
    this.eventData,
  });

  factory WorldEvent.fromJson(Map<String, dynamic> json) {
    return WorldEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      titleAr: json['titleAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      type: EventType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => EventType.communityGoal,
      ),
      status: EventStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => EventStatus.upcoming,
      ),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      rewards: (json['rewards'] as List)
          .map((r) => WorldEventReward.fromJson(r as Map<String, dynamic>))
          .toList(),
      requirements: List<String>.from(json['requirements'] as List),
      maxParticipants: json['maxParticipants'] as int,
      currentParticipants: json['currentParticipants'] as int,
      imageUrl: json['imageUrl'] as String?,
      bannerUrl: json['bannerUrl'] as String?,
      minLevel: json['minLevel'] as int?,
      maxLevel: json['maxLevel'] as int?,
      eventData: json['eventData'] as Map<String, dynamic>?,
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
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'rewards': rewards.map((r) => r.toJson()).toList(),
      'requirements': requirements,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (bannerUrl != null) 'bannerUrl': bannerUrl,
      if (minLevel != null) 'minLevel': minLevel,
      if (maxLevel != null) 'maxLevel': maxLevel,
      if (eventData != null) 'eventData': eventData,
    };
  }

  /// Check if event is currently active
  bool get isActive {
    final now = DateTime.now();
    return status == EventStatus.active &&
        now.isAfter(startTime) &&
        now.isBefore(endTime);
  }

  /// Check if event is upcoming
  bool get isUpcoming {
    final now = DateTime.now();
    return status == EventStatus.upcoming && now.isBefore(startTime);
  }

  /// Check if event has ended
  bool get hasEnded {
    final now = DateTime.now();
    return now.isAfter(endTime);
  }

  /// Get remaining time until event ends
  Duration get remainingTime {
    final now = DateTime.now();
    if (now.isAfter(endTime)) {
      return Duration.zero;
    }
    return endTime.difference(now);
  }

  /// Get time until event starts
  Duration get timeUntilStart {
    final now = DateTime.now();
    if (now.isAfter(startTime)) {
      return Duration.zero;
    }
    return startTime.difference(now);
  }

  /// Get participant progress (0.0 to 1.0)
  double get participantProgress {
    if (maxParticipants == 0) return 0.0;
    return currentParticipants / maxParticipants;
  }

  /// Check if event is full
  bool get isFull {
    return currentParticipants >= maxParticipants;
  }

  /// Get remaining participant slots
  int get remainingSlots {
    return maxParticipants - currentParticipants;
  }

  /// Check if user meets level requirements
  bool meetsLevelRequirements(int userLevel) {
    if (minLevel != null && userLevel < minLevel!) return false;
    if (maxLevel != null && userLevel > maxLevel!) return false;
    return true;
  }

  /// Get formatted remaining time
  String get formattedRemainingTime {
    final duration = remainingTime;
    if (duration.inDays > 0) {
      return '${duration.inDays} يوم';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} ساعة';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} دقيقة';
    } else {
      return 'أقل من دقيقة';
    }
  }

  /// Get formatted remaining time in English
  String get formattedRemainingTimeEn {
    final duration = remainingTime;
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? 's' : ''}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? 's' : ''}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'Less than a minute';
    }
  }

  /// Create a copy with modified fields
  WorldEvent copyWith({
    String? id,
    String? title,
    String? titleAr,
    String? description,
    String? descriptionAr,
    EventType? type,
    EventStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    List<WorldEventReward>? rewards,
    List<String>? requirements,
    int? maxParticipants,
    int? currentParticipants,
    String? imageUrl,
    String? bannerUrl,
    int? minLevel,
    int? maxLevel,
    Map<String, dynamic>? eventData,
  }) {
    return WorldEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      type: type ?? this.type,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      rewards: rewards ?? this.rewards,
      requirements: requirements ?? this.requirements,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      imageUrl: imageUrl ?? this.imageUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      minLevel: minLevel ?? this.minLevel,
      maxLevel: maxLevel ?? this.maxLevel,
      eventData: eventData ?? this.eventData,
    );
  }
}

/// World Event Participant
class WorldEventParticipant {
  final String userId;
  final String username;
  final String? avatarUrl;
  final int score;
  final DateTime joinedAt;
  final Map<String, dynamic>? participantData;

  WorldEventParticipant({
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.score,
    required this.joinedAt,
    this.participantData,
  });

  factory WorldEventParticipant.fromJson(Map<String, dynamic> json) {
    return WorldEventParticipant(
      userId: json['userId'] as String,
      username: json['username'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      score: json['score'] as int,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
      participantData: json['participantData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'score': score,
      'joinedAt': joinedAt.toIso8601String(),
      if (participantData != null) 'participantData': participantData,
    };
  }
}
