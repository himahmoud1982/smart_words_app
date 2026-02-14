import 'package:flutter/material.dart';
import '../models/world_event_model.dart';

/// Provider for managing world events
class WorldEventProvider extends ChangeNotifier {
  List<WorldEvent> _events = [];
  List<WorldEventParticipant> _participants = [];
  bool _isLoading = false;
  String? _error;

  WorldEventProvider() {
    _initializeEvents();
  }

  /// Get all events
  List<WorldEvent> get events => _events;

  /// Get active events only
  List<WorldEvent> get activeEvents =>
      _events.where((e) => e.isActive).toList();

  /// Get upcoming events only
  List<WorldEvent> get upcomingEvents =>
      _events.where((e) => e.isUpcoming).toList();

  /// Get completed events only
  List<WorldEvent> get completedEvents =>
      _events.where((e) => e.status == EventStatus.completed).toList();

  /// Get loading state
  bool get isLoading => _isLoading;

  /// Get error message
  String? get error => _error;

  /// Get participants
  List<WorldEventParticipant> get participants => _participants;

  /// Initialize with sample events
  void _initializeEvents() {
    final now = DateTime.now();
    _events = [
      // Active Boss Raid Event
      WorldEvent(
        id: 'boss_raid_001',
        title: 'Boss Raid: The Word Dragon',
        titleAr: 'غارة Boss: تنين الكلمات',
        description: 'Defeat the Word Dragon in this epic raid event!',
        descriptionAr: 'اهزم تنين الكلمات في هذه الغارة الملحمية!',
        type: EventType.bossRaid,
        status: EventStatus.active,
        startTime: now.subtract(const Duration(hours: 2)),
        endTime: now.add(const Duration(hours: 22)),
        rewards: [
          WorldEventReward(type: RewardType.coins, amount: 5000),
          WorldEventReward(type: RewardType.gems, amount: 100),
          WorldEventReward(type: RewardType.specialItems, amount: 1),
        ],
        requirements: ['Level 10+', 'Complete 5 levels'],
        maxParticipants: 10000,
        currentParticipants: 7543,
        minLevel: 10,
        eventData: {
          'bossName': 'Word Dragon',
          'bossHealth': 1000000,
          'currentDamage': 750000,
        },
      ),
      // Upcoming Word Hunt Event
      WorldEvent(
        id: 'word_hunt_001',
        title: 'Word Hunt Festival',
        titleAr: 'مهرجان صيد الكلمات',
        description: 'Find hidden words across all levels!',
        descriptionAr: 'ابحث عن الكلمات المخفية في جميع المستويات!',
        type: EventType.wordHunt,
        status: EventStatus.upcoming,
        startTime: now.add(const Duration(days: 2)),
        endTime: now.add(const Duration(days: 7)),
        rewards: [
          WorldEventReward(type: RewardType.coins, amount: 3000),
          WorldEventReward(type: RewardType.stars, amount: 50),
        ],
        requirements: ['Level 5+'],
        maxParticipants: 5000,
        currentParticipants: 0,
        minLevel: 5,
      ),
      // Active Time Attack Event
      WorldEvent(
        id: 'time_attack_001',
        title: 'Speed Challenge',
        titleAr: 'تحدي السرعة',
        description: 'Complete levels as fast as possible!',
        descriptionAr: 'أكمل المستويات بأسرع وقت ممكن!',
        type: EventType.timeAttack,
        status: EventStatus.active,
        startTime: now.subtract(const Duration(hours: 6)),
        endTime: now.add(const Duration(hours: 18)),
        rewards: [
          WorldEventReward(type: RewardType.coins, amount: 2000),
          WorldEventReward(type: RewardType.powerUps, amount: 10),
        ],
        requirements: ['Level 8+'],
        maxParticipants: 3000,
        currentParticipants: 2156,
        minLevel: 8,
        eventData: {
          'targetTime': 30, // seconds
          'bonusMultiplier': 2.0,
        },
      ),
      // Active Community Goal Event
      WorldEvent(
        id: 'community_goal_001',
        title: 'Community Word Challenge',
        titleAr: 'تحدي الكلمات المجتمعي',
        description: 'Together we can reach 1 million words!',
        descriptionAr: 'معاً يمكننا الوصول إلى مليون كلمة!',
        type: EventType.communityGoal,
        status: EventStatus.active,
        startTime: now.subtract(const Duration(days: 1)),
        endTime: now.add(const Duration(days: 6)),
        rewards: [
          WorldEventReward(type: RewardType.coins, amount: 10000),
          WorldEventReward(type: RewardType.gems, amount: 500),
          WorldEventReward(type: RewardType.specialItems, amount: 5),
        ],
        requirements: ['Any level'],
        maxParticipants: 50000,
        currentParticipants: 32456,
        eventData: {
          'targetWords': 1000000,
          'currentWords': 785432,
        },
      ),
      // Upcoming Puzzle Race Event
      WorldEvent(
        id: 'puzzle_race_001',
        title: 'Puzzle Race Championship',
        titleAr: 'بطولة سباق الألغاز',
        description: 'Race against other players in puzzle solving!',
        descriptionAr: 'تسابق مع اللاعبين الآخرين في حل الألغاز!',
        type: EventType.puzzleRace,
        status: EventStatus.upcoming,
        startTime: now.add(const Duration(days: 5)),
        endTime: now.add(const Duration(days: 10)),
        rewards: [
          WorldEventReward(type: RewardType.coins, amount: 8000),
          WorldEventReward(type: RewardType.gems, amount: 200),
          WorldEventReward(type: RewardType.experience, amount: 5000),
        ],
        requirements: ['Level 15+'],
        maxParticipants: 2000,
        currentParticipants: 0,
        minLevel: 15,
      ),
    ];

    // Initialize sample participants
    _participants = [
      WorldEventParticipant(
        userId: 'user_001',
        username: 'WordMaster',
        avatarUrl: 'assets/avatars/avatar1.png',
        score: 9850,
        joinedAt: now.subtract(const Duration(hours: 1)),
      ),
      WorldEventParticipant(
        userId: 'user_002',
        username: 'PuzzleKing',
        avatarUrl: 'assets/avatars/avatar2.png',
        score: 9720,
        joinedAt: now.subtract(const Duration(hours: 2)),
      ),
      WorldEventParticipant(
        userId: 'user_003',
        username: 'SpeedDemon',
        avatarUrl: 'assets/avatars/avatar3.png',
        score: 9650,
        joinedAt: now.subtract(const Duration(hours: 3)),
      ),
    ];

    notifyListeners();
  }

  /// Get event by ID
  WorldEvent? getEventById(String eventId) {
    try {
      return _events.firstWhere((e) => e.id == eventId);
    } catch (e) {
      return null;
    }
  }

  /// Get events by type
  List<WorldEvent> getEventsByType(EventType type) {
    return _events.where((e) => e.type == type).toList();
  }

  /// Get events that user can join
  List<WorldEvent> getJoinableEvents(int userLevel) {
    return _events.where((e) {
      return e.isActive &&
          !e.isFull &&
          e.meetsLevelRequirements(userLevel);
    }).toList();
  }

  /// Join an event
  Future<bool> joinEvent(String eventId, String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final event = getEventById(eventId);
      if (event == null) {
        _error = 'Event not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (!event.isActive) {
        _error = 'Event is not active';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (event.isFull) {
        _error = 'Event is full';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Update event participant count
      final updatedEvent = event.copyWith(
        currentParticipants: event.currentParticipants + 1,
      );

      final index = _events.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        _events[index] = updatedEvent;
      }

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

  /// Leave an event
  Future<bool> leaveEvent(String eventId, String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final event = getEventById(eventId);
      if (event == null) {
        _error = 'Event not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Update event participant count
      final updatedEvent = event.copyWith(
        currentParticipants: event.currentParticipants - 1,
      );

      final index = _events.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        _events[index] = updatedEvent;
      }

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

  /// Update event status
  void updateEventStatus(String eventId, EventStatus newStatus) {
    final event = getEventById(eventId);
    if (event != null) {
      final updatedEvent = event.copyWith(status: newStatus);
      final index = _events.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        _events[index] = updatedEvent;
      }
      notifyListeners();
    }
  }

  /// Add new event
  void addEvent(WorldEvent event) {
    _events.add(event);
    notifyListeners();
  }

  /// Remove event
  void removeEvent(String eventId) {
    _events.removeWhere((e) => e.id == eventId);
    notifyListeners();
  }

  /// Update event data
  void updateEventData(String eventId, Map<String, dynamic> newData) {
    final event = getEventById(eventId);
    if (event != null) {
      final updatedEventData = {
        ...?event.eventData,
        ...newData,
      };
      final updatedEvent = event.copyWith(eventData: updatedEventData);
      final index = _events.indexWhere((e) => e.id == eventId);
      if (index != -1) {
        _events[index] = updatedEvent;
      }
      notifyListeners();
    }
  }

  /// Get leaderboard for an event
  List<WorldEventParticipant> getEventLeaderboard(String eventId) {
    // In a real app, this would fetch from a backend
    return _participants..sort((a, b) => b.score.compareTo(a.score));
  }

  /// Submit score for an event
  Future<bool> submitScore(
    String eventId,
    String userId,
    String username,
    int score,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if participant already exists
      final existingIndex = _participants.indexWhere((p) => p.userId == userId);
      
      final participant = WorldEventParticipant(
        userId: userId,
        username: username,
        score: score,
        joinedAt: DateTime.now(),
      );

      if (existingIndex != -1) {
        // Update existing participant
        _participants[existingIndex] = participant;
      } else {
        // Add new participant
        _participants.add(participant);
      }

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

  /// Refresh events
  Future<void> refreshEvents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Update event statuses based on current time
    final now = DateTime.now();
    for (int i = 0; i < _events.length; i++) {
      final event = _events[i];
      EventStatus newStatus = event.status;

      if (now.isBefore(event.startTime)) {
        newStatus = EventStatus.upcoming;
      } else if (now.isAfter(event.endTime)) {
        newStatus = EventStatus.expired;
      } else if (event.status == EventStatus.upcoming) {
        newStatus = EventStatus.active;
      }

      if (newStatus != event.status) {
        _events[i] = event.copyWith(status: newStatus);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
