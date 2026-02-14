import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_words/models/user_model.dart';

@GenerateMocks([DocumentSnapshot])
import 'user_model_test.mocks.dart';

void main() {
  group('UserRole', () {
    test('UserRoleExtension.value returns correct string', () {
      expect(UserRole.admin.value, 'admin');
      expect(UserRole.moderator.value, 'moderator');
      expect(UserRole.user.value, 'user');
    });

    test('UserRoleExtension.fromString returns correct enum', () {
      expect(UserRoleExtension.fromString('admin'), UserRole.admin);
      expect(UserRoleExtension.fromString('moderator'), UserRole.moderator);
      expect(UserRoleExtension.fromString('user'), UserRole.user);
      expect(UserRoleExtension.fromString('unknown'), UserRole.user);
      expect(UserRoleExtension.fromString(null), UserRole.user);
    });

    test('UserRoleExtension.isAdmin returns correct boolean', () {
      expect(UserRole.admin.isAdmin, true);
      expect(UserRole.moderator.isAdmin, false);
      expect(UserRole.user.isAdmin, false);
    });

    test('UserRoleExtension.isModerator returns correct boolean', () {
      expect(UserRole.admin.isModerator, true);
      expect(UserRole.moderator.isModerator, true);
      expect(UserRole.user.isModerator, false);
    });
  });

  group('UserProfile', () {
    test('createDefault creates valid profile', () {
      final profile = UserProfile.createDefault();
      
      expect(profile.username, isNotEmpty);
      expect(profile.level, 1);
      expect(profile.currentXP, 0);
      expect(profile.maxXP, 600); // 1 * 100 + 500
      expect(profile.totalScore, 0);
      expect(profile.preferredLanguage, 'ar');
      expect(profile.preferredPuzzleLang, 'ar');
      expect(profile.referralsCount, 0);
    });

    test('fromMap creates profile from valid map', () {
      final now = DateTime.now();
      final map = {
        'username': 'TestPlayer',
        'avatar': '😀',
        'photo_url': 'https://example.com/photo.jpg',
        'level': 5,
        'current_xp': 250,
        'max_xp': 1000,
        'total_score': 5000,
        'created_at': Timestamp.fromDate(now),
        'last_login': Timestamp.fromDate(now),
        'preferred_language': 'en',
        'preferred_puzzle_lang': 'both',
        'referral_code': 'REF123',
        'referrals_count': 10,
        'referred_by': 'REF456',
      };

      final profile = UserProfile.fromMap(map);

      expect(profile.username, 'TestPlayer');
      expect(profile.avatar, '😀');
      expect(profile.photoURL, 'https://example.com/photo.jpg');
      expect(profile.level, 5);
      expect(profile.currentXP, 250);
      expect(profile.maxXP, 1000);
      expect(profile.totalScore, 5000);
      expect(profile.preferredLanguage, 'en');
      expect(profile.preferredPuzzleLang, 'both');
      expect(profile.referralCode, 'REF123');
      expect(profile.referralsCount, 10);
      expect(profile.referredBy, 'REF456');
    });

    test('fromMap handles missing fields with defaults', () {
      final map = {
        'username': 'TestPlayer',
        'level': 3,
        'created_at': Timestamp.now(),
        'last_login': Timestamp.now(),
      };

      final profile = UserProfile.fromMap(map);

      expect(profile.username, 'TestPlayer');
      expect(profile.level, 3);
      expect(profile.currentXP, 0);
      expect(profile.maxXP, 800); // 3 * 100 + 500
      expect(profile.totalScore, 0);
      expect(profile.preferredLanguage, 'ar');
      expect(profile.preferredPuzzleLang, 'ar');
      expect(profile.referralsCount, 0);
      expect(profile.avatar, isNull);
      expect(profile.photoURL, isNull);
      expect(profile.referralCode, isNull);
      expect(profile.referredBy, isNull);
    });

    test('toMap serializes profile correctly', () {
      final now = DateTime.now();
      final profile = UserProfile(
        username: 'TestPlayer',
        avatar: '😀',
        photoURL: 'https://example.com/photo.jpg',
        level: 5,
        currentXP: 250,
        maxXP: 1000,
        totalScore: 5000,
        createdAt: now,
        lastLogin: now,
        preferredLanguage: 'en',
        preferredPuzzleLang: 'both',
        referralCode: 'REF123',
        referralsCount: 10,
        referredBy: 'REF456',
      );

      final map = profile.toMap();

      expect(map['username'], 'TestPlayer');
      expect(map['avatar'], '😀');
      expect(map['photo_url'], 'https://example.com/photo.jpg');
      expect(map['level'], 5);
      expect(map['current_xp'], 250);
      expect(map['max_xp'], 1000);
      expect(map['total_score'], 5000);
      expect(map['preferred_language'], 'en');
      expect(map['preferred_puzzle_lang'], 'both');
      expect(map['referral_code'], 'REF123');
      expect(map['referrals_count'], 10);
      expect(map['referred_by'], 'REF456');
      expect(map['created_at'], isA<Timestamp>());
      expect(map['last_login'], isA<Timestamp>());
    });

    test('toMap excludes null fields', () {
      final now = DateTime.now();
      final profile = UserProfile(
        username: 'TestPlayer',
        level: 1,
        maxXP: 600,
        totalScore: 0,
        createdAt: now,
        lastLogin: now,
      );

      final map = profile.toMap();

      expect(map.containsKey('avatar'), false);
      expect(map.containsKey('photo_url'), false);
      expect(map.containsKey('referral_code'), false);
      expect(map.containsKey('referred_by'), false);
    });

    test('copyWith creates new profile with updated fields', () {
      final now = DateTime.now();
      final profile = UserProfile(
        username: 'TestPlayer',
        level: 5,
        maxXP: 1000,
        totalScore: 5000,
        createdAt: now,
        lastLogin: now,
      );

      final updated = profile.copyWith(
        username: 'UpdatedPlayer',
        level: 6,
        currentXP: 500,
      );

      expect(updated.username, 'UpdatedPlayer');
      expect(updated.level, 6);
      expect(updated.currentXP, 500);
      expect(updated.maxXP, 1000); // Unchanged
      expect(updated.totalScore, 5000); // Unchanged
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = UserProfile(
        username: 'TestPlayer',
        avatar: '😀',
        photoURL: 'https://example.com/photo.jpg',
        level: 5,
        currentXP: 250,
        maxXP: 1000,
        totalScore: 5000,
        createdAt: now,
        lastLogin: now,
        preferredLanguage: 'en',
        preferredPuzzleLang: 'both',
        referralCode: 'REF123',
        referralsCount: 10,
        referredBy: 'REF456',
      );

      final map = original.toMap();
      final restored = UserProfile.fromMap(map);

      expect(restored.username, original.username);
      expect(restored.avatar, original.avatar);
      expect(restored.photoURL, original.photoURL);
      expect(restored.level, original.level);
      expect(restored.currentXP, original.currentXP);
      expect(restored.maxXP, original.maxXP);
      expect(restored.totalScore, original.totalScore);
      expect(restored.preferredLanguage, original.preferredLanguage);
      expect(restored.preferredPuzzleLang, original.preferredPuzzleLang);
      expect(restored.referralCode, original.referralCode);
      expect(restored.referralsCount, original.referralsCount);
      expect(restored.referredBy, original.referredBy);
    });
  });

  group('UserCurrency', () {
    test('createDefault creates valid currency', () {
      final currency = UserCurrency.createDefault();
      
      expect(currency.coins, 100);
      expect(currency.diamonds, 0);
      expect(currency.arenaTickets, 2);
      expect(currency.lastUpdated, isNotNull);
    });

    test('fromMap creates currency from valid map', () {
      final now = DateTime.now();
      final map = {
        'coins': 500,
        'diamonds': 25,
        'arena_tickets': 5,
        'last_updated': Timestamp.fromDate(now),
      };

      final currency = UserCurrency.fromMap(map);

      expect(currency.coins, 500);
      expect(currency.diamonds, 25);
      expect(currency.arenaTickets, 5);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final currency = UserCurrency.fromMap(map);

      expect(currency.coins, 100);
      expect(currency.diamonds, 0);
      expect(currency.arenaTickets, 0);
      expect(currency.lastUpdated, isNotNull);
    });

    test('toMap serializes currency correctly', () {
      final now = DateTime.now();
      final currency = UserCurrency(
        coins: 500,
        diamonds: 25,
        arenaTickets: 5,
        lastUpdated: now,
      );

      final map = currency.toMap();

      expect(map['coins'], 500);
      expect(map['diamonds'], 25);
      expect(map['arena_tickets'], 5);
      expect(map['last_updated'], isA<Timestamp>());
    });

    test('copyWith creates new currency with updated fields', () {
      final now = DateTime.now();
      final currency = UserCurrency(
        coins: 100,
        diamonds: 0,
        arenaTickets: 2,
        lastUpdated: now,
      );

      final updated = currency.copyWith(
        coins: 500,
        diamonds: 25,
      );

      expect(updated.coins, 500);
      expect(updated.diamonds, 25);
      expect(updated.arenaTickets, 2); // Unchanged
    });

    test('canAfford returns correct boolean for coins', () {
      final currency = UserCurrency(
        coins: 100,
        diamonds: 10,
        arenaTickets: 2,
        lastUpdated: DateTime.now(),
      );

      expect(currency.canAfford(coinCost: 50), true);
      expect(currency.canAfford(coinCost: 100), true);
      expect(currency.canAfford(coinCost: 150), false);
    });

    test('canAfford returns correct boolean for diamonds', () {
      final currency = UserCurrency(
        coins: 100,
        diamonds: 10,
        arenaTickets: 2,
        lastUpdated: DateTime.now(),
      );

      expect(currency.canAfford(diamondCost: 5), true);
      expect(currency.canAfford(diamondCost: 10), true);
      expect(currency.canAfford(diamondCost: 15), false);
    });

    test('canAfford returns correct boolean for both', () {
      final currency = UserCurrency(
        coins: 100,
        diamonds: 10,
        arenaTickets: 2,
        lastUpdated: DateTime.now(),
      );

      expect(currency.canAfford(coinCost: 50, diamondCost: 5), true);
      expect(currency.canAfford(coinCost: 150, diamondCost: 5), false);
      expect(currency.canAfford(coinCost: 50, diamondCost: 15), false);
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = UserCurrency(
        coins: 500,
        diamonds: 25,
        arenaTickets: 5,
        lastUpdated: now,
      );

      final map = original.toMap();
      final restored = UserCurrency.fromMap(map);

      expect(restored.coins, original.coins);
      expect(restored.diamonds, original.diamonds);
      expect(restored.arenaTickets, original.arenaTickets);
    });
  });

  group('UserEnergy', () {
    test('createDefault creates valid energy', () {
      final energy = UserEnergy.createDefault();
      
      expect(energy.currentHearts, 5);
      expect(energy.maxHearts, 5);
      expect(energy.lastRefill, isNotNull);
      expect(energy.nextRefill, isNotNull);
    });

    test('fromMap creates energy from valid map', () {
      final now = DateTime.now();
      final nextRefill = now.add(const Duration(minutes: 15));
      final map = {
        'current_hearts': 3,
        'max_hearts': 5,
        'last_refill': Timestamp.fromDate(now),
        'next_refill': Timestamp.fromDate(nextRefill),
      };

      final energy = UserEnergy.fromMap(map);

      expect(energy.currentHearts, 3);
      expect(energy.maxHearts, 5);
      expect(energy.nextRefill, isNotNull);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final energy = UserEnergy.fromMap(map);

      expect(energy.currentHearts, 5);
      expect(energy.maxHearts, 5);
      expect(energy.lastRefill, isNotNull);
      expect(energy.nextRefill, isNull);
    });

    test('toMap serializes energy correctly', () {
      final now = DateTime.now();
      final nextRefill = now.add(const Duration(minutes: 15));
      final energy = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: now,
        nextRefill: nextRefill,
      );

      final map = energy.toMap();

      expect(map['current_hearts'], 3);
      expect(map['max_hearts'], 5);
      expect(map['last_refill'], isA<Timestamp>());
      expect(map['next_refill'], isA<Timestamp>());
    });

    test('toMap excludes null nextRefill', () {
      final now = DateTime.now();
      final energy = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: now,
      );

      final map = energy.toMap();

      expect(map.containsKey('next_refill'), false);
    });

    test('copyWith creates new energy with updated fields', () {
      final now = DateTime.now();
      final energy = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: now,
      );

      final updated = energy.copyWith(
        currentHearts: 4,
        maxHearts: 6,
      );

      expect(updated.currentHearts, 4);
      expect(updated.maxHearts, 6);
      expect(updated.lastRefill, now); // Unchanged
    });

    test('hasEnergy returns correct boolean', () {
      final energy1 = UserEnergy(
        currentHearts: 5,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );
      final energy2 = UserEnergy(
        currentHearts: 0,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );

      expect(energy1.hasEnergy(), true);
      expect(energy2.hasEnergy(), false);
    });

    test('isFull returns correct boolean', () {
      final energy1 = UserEnergy(
        currentHearts: 5,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );
      final energy2 = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );

      expect(energy1.isFull(), true);
      expect(energy2.isFull(), false);
    });

    test('missingHearts returns correct count', () {
      final energy1 = UserEnergy(
        currentHearts: 5,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );
      final energy2 = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: DateTime.now(),
      );

      expect(energy1.missingHearts, 0);
      expect(energy2.missingHearts, 2);
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final nextRefill = now.add(const Duration(minutes: 15));
      final original = UserEnergy(
        currentHearts: 3,
        maxHearts: 5,
        lastRefill: now,
        nextRefill: nextRefill,
      );

      final map = original.toMap();
      final restored = UserEnergy.fromMap(map);

      expect(restored.currentHearts, original.currentHearts);
      expect(restored.maxHearts, original.maxHearts);
      expect(restored.nextRefill, isNotNull);
    });
  });

  group('UserProgress', () {
    test('createDefault creates valid progress', () {
      final progress = UserProgress.createDefault();
      
      expect(progress.currentLevel, 1);
      expect(progress.xpLevel, 1);
      expect(progress.totalPuzzlesSolved, 0);
      expect(progress.totalPuzzlesAttempted, 0);
      expect(progress.winRate, 0.0);
      expect(progress.averageTime, 0.0);
      expect(progress.totalHintsUsed, 0);
      expect(progress.totalSkips, 0);
      expect(progress.bestStreak, 0);
      expect(progress.currentStreak, 0);
      expect(progress.eloRating, 1000);
      expect(progress.victoryVaultProgress, 0.0);
      expect(progress.winStreak, 0);
      expect(progress.levelStars, isEmpty);
      expect(progress.levelHighScores, isEmpty);
      expect(progress.levelBestTimes, isEmpty);
      expect(progress.claimedMilestones, isEmpty);
      expect(progress.activeLevelSessions, isEmpty);
      expect(progress.rareItems, isEmpty);
      expect(progress.worldEventsSeen, isEmpty);
      expect(progress.dailyQuests, isEmpty);
    });

    test('fromMap creates progress from valid map', () {
      final now = DateTime.now();
      final map = {
        'current_level': 5,
        'xp_level': 10,
        'total_puzzles_solved': 50,
        'total_puzzles_attempted': 55,
        'win_rate': 0.91,
        'average_time': 45.5,
        'total_hints_used': 10,
        'total_skips': 2,
        'best_streak': 10,
        'current_streak': 3,
        'last_played': Timestamp.fromDate(now),
        'level_stars': {'1': 3, '2': 2, '3': 1},
        'level_high_scores': {'1': 100, '2': 90, '3': 80},
        'level_best_times': {'1': 30, '2': 35, '3': 40},
        'claimed_milestones': [1, 2, 3],
        'active_level_sessions': {},
        'elo_rating': 1200,
        'chosen_paths': {'1': 'safe', '2': 'danger'},
        'victory_vault_progress': 0.5,
        'win_streak': 5,
        'rare_items': ['item1', 'item2'],
        'world_events_seen': ['event1'],
        'daily_quests': <String, dynamic>{},
      };

      final progress = UserProgress.fromMap(map);

      expect(progress.currentLevel, 5);
      expect(progress.xpLevel, 10);
      expect(progress.totalPuzzlesSolved, 50);
      expect(progress.totalPuzzlesAttempted, 55);
      expect(progress.winRate, 0.91);
      expect(progress.averageTime, 45.5);
      expect(progress.totalHintsUsed, 10);
      expect(progress.totalSkips, 2);
      expect(progress.bestStreak, 10);
      expect(progress.currentStreak, 3);
      expect(progress.eloRating, 1200);
      expect(progress.victoryVaultProgress, 0.5);
      expect(progress.winStreak, 5);
      expect(progress.levelStars, {1: 3, 2: 2, 3: 1});
      expect(progress.levelHighScores, {1: 100, 2: 90, 3: 80});
      expect(progress.levelBestTimes, {1: 30, 2: 35, 3: 40});
      expect(progress.claimedMilestones, [1, 2, 3]);
      expect(progress.chosenPaths, {1: 'safe', 2: 'danger'});
      expect(progress.rareItems, ['item1', 'item2']);
      expect(progress.worldEventsSeen, ['event1']);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final progress = UserProgress.fromMap(map);

      expect(progress.currentLevel, 1);
      expect(progress.xpLevel, 1);
      expect(progress.totalPuzzlesSolved, 0);
      expect(progress.totalPuzzlesAttempted, 0);
      expect(progress.winRate, 0.0);
      expect(progress.averageTime, 0.0);
      expect(progress.totalHintsUsed, 0);
      expect(progress.totalSkips, 0);
      expect(progress.bestStreak, 0);
      expect(progress.currentStreak, 0);
      expect(progress.eloRating, 1000);
      expect(progress.victoryVaultProgress, 0.0);
      expect(progress.winStreak, 0);
    });

    test('fromMap handles migration from old data format', () {
      // Old format: only current_level exists, no xp_level
      final map = {
        'current_level': 10,
        'total_puzzles_solved': 100,
      };

      final progress = UserProgress.fromMap(map);

      // Migration: old current_level becomes xpLevel, currentLevel resets to 1
      expect(progress.xpLevel, 10);
      expect(progress.currentLevel, 1);
    });

    test('toMap serializes progress correctly', () {
      final now = DateTime.now();
      final progress = UserProgress(
        currentLevel: 5,
        xpLevel: 10,
        totalPuzzlesSolved: 50,
        totalPuzzlesAttempted: 55,
        winRate: 0.91,
        averageTime: 45.5,
        totalHintsUsed: 10,
        totalSkips: 2,
        bestStreak: 10,
        currentStreak: 3,
        lastPlayed: now,
        levelStars: {1: 3, 2: 2, 3: 1},
        levelHighScores: {1: 100, 2: 90, 3: 80},
        levelBestTimes: {1: 30, 2: 35, 3: 40},
        claimedMilestones: [1, 2, 3],
        activeLevelSessions: {},
        eloRating: 1200,
        chosenPaths: {1: 'safe', 2: 'danger'},
        victoryVaultProgress: 0.5,
        winStreak: 5,
        rareItems: ['item1', 'item2'],
        worldEventsSeen: ['event1'],
        dailyQuests: {},
      );

      final map = progress.toMap();

      expect(map['current_level'], 5);
      expect(map['xp_level'], 10);
      expect(map['total_puzzles_solved'], 50);
      expect(map['total_puzzles_attempted'], 55);
      expect(map['win_rate'], 0.91);
      expect(map['average_time'], 45.5);
      expect(map['total_hints_used'], 10);
      expect(map['total_skips'], 2);
      expect(map['best_streak'], 10);
      expect(map['current_streak'], 3);
      expect(map['elo_rating'], 1200);
      expect(map['victory_vault_progress'], 0.5);
      expect(map['win_streak'], 5);
      expect(map['level_stars'], {'1': 3, '2': 2, '3': 1});
      expect(map['level_high_scores'], {'1': 100, '2': 90, '3': 80});
      expect(map['level_best_times'], {'1': 30, '2': 35, '3': 40});
      expect(map['claimed_milestones'], [1, 2, 3]);
      expect(map['chosen_paths'], {'1': 'safe', '2': 'danger'});
      expect(map['rare_items'], ['item1', 'item2']);
      expect(map['world_events_seen'], ['event1']);
      expect(map['last_played'], isA<Timestamp>());
    });

    test('toMap excludes null lastPlayed', () {
      final progress = UserProgress(
        currentLevel: 1,
        xpLevel: 1,
        totalPuzzlesSolved: 0,
        totalPuzzlesAttempted: 0,
        winRate: 0.0,
        averageTime: 0.0,
        totalHintsUsed: 0,
        totalSkips: 0,
        bestStreak: 0,
        currentStreak: 0,
      );

      final map = progress.toMap();

      expect(map.containsKey('last_played'), false);
    });

    test('copyWith creates new progress with updated fields', () {
      final progress = UserProgress.createDefault();

      final updated = progress.copyWith(
        currentLevel: 5,
        xpLevel: 10,
        totalPuzzlesSolved: 50,
        winRate: 0.91,
      );

      expect(updated.currentLevel, 5);
      expect(updated.xpLevel, 10);
      expect(updated.totalPuzzlesSolved, 50);
      expect(updated.winRate, 0.91);
      expect(updated.totalPuzzlesAttempted, 0); // Unchanged
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = UserProgress(
        currentLevel: 5,
        xpLevel: 10,
        totalPuzzlesSolved: 50,
        totalPuzzlesAttempted: 55,
        winRate: 0.91,
        averageTime: 45.5,
        totalHintsUsed: 10,
        totalSkips: 2,
        bestStreak: 10,
        currentStreak: 3,
        lastPlayed: now,
        levelStars: {1: 3, 2: 2, 3: 1},
        levelHighScores: {1: 100, 2: 90, 3: 80},
        levelBestTimes: {1: 30, 2: 35, 3: 40},
        claimedMilestones: [1, 2, 3],
        activeLevelSessions: {},
        eloRating: 1200,
        chosenPaths: {1: 'safe', 2: 'danger'},
        victoryVaultProgress: 0.5,
        winStreak: 5,
        rareItems: ['item1', 'item2'],
        worldEventsSeen: ['event1'],
        dailyQuests: {},
      );

      final map = original.toMap();
      final restored = UserProgress.fromMap(map);

      expect(restored.currentLevel, original.currentLevel);
      expect(restored.xpLevel, original.xpLevel);
      expect(restored.totalPuzzlesSolved, original.totalPuzzlesSolved);
      expect(restored.totalPuzzlesAttempted, original.totalPuzzlesAttempted);
      expect(restored.winRate, original.winRate);
      expect(restored.averageTime, original.averageTime);
      expect(restored.totalHintsUsed, original.totalHintsUsed);
      expect(restored.totalSkips, original.totalSkips);
      expect(restored.bestStreak, original.bestStreak);
      expect(restored.currentStreak, original.currentStreak);
      expect(restored.eloRating, original.eloRating);
      expect(restored.victoryVaultProgress, original.victoryVaultProgress);
      expect(restored.winStreak, original.winStreak);
      expect(restored.levelStars, original.levelStars);
      expect(restored.levelHighScores, original.levelHighScores);
      expect(restored.levelBestTimes, original.levelBestTimes);
      expect(restored.claimedMilestones, original.claimedMilestones);
      expect(restored.chosenPaths, original.chosenPaths);
      expect(restored.rareItems, original.rareItems);
      expect(restored.worldEventsSeen, original.worldEventsSeen);
    });
  });

  group('ArenaState', () {
    test('fromMap creates arena state from valid map', () {
      final now = DateTime.now();
      final map = {
        'current_wins': 5,
        'current_losses': 2,
        'is_active': true,
        'started_at': Timestamp.fromDate(now),
      };

      final arena = ArenaState.fromMap(map);

      expect(arena.currentWins, 5);
      expect(arena.currentLosses, 2);
      expect(arena.isActive, true);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final arena = ArenaState.fromMap(map);

      expect(arena.currentWins, 0);
      expect(arena.currentLosses, 0);
      expect(arena.isActive, true);
      expect(arena.startedAt, isNotNull);
    });

    test('toMap serializes arena state correctly', () {
      final now = DateTime.now();
      final arena = ArenaState(
        currentWins: 5,
        currentLosses: 2,
        isActive: true,
        startedAt: now,
      );

      final map = arena.toMap();

      expect(map['current_wins'], 5);
      expect(map['current_losses'], 2);
      expect(map['is_active'], true);
      expect(map['started_at'], isA<Timestamp>());
    });

    test('copyWith creates new arena state with updated fields', () {
      final now = DateTime.now();
      final arena = ArenaState(
        currentWins: 5,
        currentLosses: 2,
        isActive: true,
        startedAt: now,
      );

      final updated = arena.copyWith(
        currentWins: 6,
        currentLosses: 3,
      );

      expect(updated.currentWins, 6);
      expect(updated.currentLosses, 3);
      expect(updated.isActive, true); // Unchanged
      expect(updated.startedAt, now); // Unchanged
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = ArenaState(
        currentWins: 5,
        currentLosses: 2,
        isActive: true,
        startedAt: now,
      );

      final map = original.toMap();
      final restored = ArenaState.fromMap(map);

      expect(restored.currentWins, original.currentWins);
      expect(restored.currentLosses, original.currentLosses);
      expect(restored.isActive, original.isActive);
    });
  });

  group('UserPurchases', () {
    test('fromMap creates purchases from valid map', () {
      final now = DateTime.now();
      final map = {
        'remove_ads': true,
        'remove_ads_purchased_at': Timestamp.fromDate(now),
        'total_spent_usd': 9.99,
        'purchased_items': ['item1', 'item2'],
      };

      final purchases = UserPurchases.fromMap(map);

      expect(purchases.removeAds, true);
      expect(purchases.removeAdsPurchasedAt, isNotNull);
      expect(purchases.totalSpentUsd, 9.99);
      expect(purchases.purchasedItems, ['item1', 'item2']);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final purchases = UserPurchases.fromMap(map);

      expect(purchases.removeAds, false);
      expect(purchases.removeAdsPurchasedAt, isNull);
      expect(purchases.totalSpentUsd, 0.0);
      expect(purchases.purchasedItems, isEmpty);
    });

    test('toMap serializes purchases correctly', () {
      final now = DateTime.now();
      final purchases = UserPurchases(
        removeAds: true,
        removeAdsPurchasedAt: now,
        totalSpentUsd: 9.99,
        purchasedItems: ['item1', 'item2'],
      );

      final map = purchases.toMap();

      expect(map['remove_ads'], true);
      expect(map['remove_ads_purchased_at'], isA<Timestamp>());
      expect(map['total_spent_usd'], 9.99);
      expect(map['purchased_items'], ['item1', 'item2']);
    });

    test('toMap excludes null removeAdsPurchasedAt', () {
      final purchases = UserPurchases(
        removeAds: false,
        totalSpentUsd: 0.0,
        purchasedItems: [],
      );

      final map = purchases.toMap();

      expect(map.containsKey('remove_ads_purchased_at'), false);
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = UserPurchases(
        removeAds: true,
        removeAdsPurchasedAt: now,
        totalSpentUsd: 9.99,
        purchasedItems: ['item1', 'item2'],
      );

      final map = original.toMap();
      final restored = UserPurchases.fromMap(map);

      expect(restored.removeAds, original.removeAds);
      expect(restored.removeAdsPurchasedAt, isNotNull);
      expect(restored.totalSpentUsd, original.totalSpentUsd);
      expect(restored.purchasedItems, original.purchasedItems);
    });
  });

  group('DailyQuestState', () {
    test('fromMap creates quest state from valid map', () {
      final now = DateTime.now();
      final map = {
        'id': 'quest_123',
        'current_progress': 5,
        'target': 10,
        'is_claimed': false,
        'last_updated': Timestamp.fromDate(now),
      };

      final quest = DailyQuestState.fromMap(map);

      expect(quest.id, 'quest_123');
      expect(quest.currentProgress, 5);
      expect(quest.target, 10);
      expect(quest.isClaimed, false);
    });

    test('fromMap handles missing fields with defaults', () {
      final map = <String, dynamic>{};

      final quest = DailyQuestState.fromMap(map);

      expect(quest.id, '');
      expect(quest.currentProgress, 0);
      expect(quest.target, 0);
      expect(quest.isClaimed, false);
      expect(quest.lastUpdated, isNotNull);
    });

    test('toMap serializes quest state correctly', () {
      final now = DateTime.now();
      final quest = DailyQuestState(
        id: 'quest_123',
        currentProgress: 5,
        target: 10,
        isClaimed: false,
        lastUpdated: now,
      );

      final map = quest.toMap();

      expect(map['id'], 'quest_123');
      expect(map['current_progress'], 5);
      expect(map['target'], 10);
      expect(map['is_claimed'], false);
      expect(map['last_updated'], isA<Timestamp>());
    });

    test('copyWith creates new quest state with updated fields', () {
      final now = DateTime.now();
      final quest = DailyQuestState(
        id: 'quest_123',
        currentProgress: 5,
        target: 10,
        isClaimed: false,
        lastUpdated: now,
      );

      final updated = quest.copyWith(
        currentProgress: 8,
        isClaimed: true,
      );

      expect(updated.currentProgress, 8);
      expect(updated.isClaimed, true);
      expect(updated.target, 10); // Unchanged
      expect(updated.id, 'quest_123'); // Unchanged
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = DailyQuestState(
        id: 'quest_123',
        currentProgress: 5,
        target: 10,
        isClaimed: false,
        lastUpdated: now,
      );

      final map = original.toMap();
      final restored = DailyQuestState.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.currentProgress, original.currentProgress);
      expect(restored.target, original.target);
      expect(restored.isClaimed, original.isClaimed);
    });
  });

  group('UserModel', () {
    test('createDefault creates valid user', () {
      final user = UserModel.createDefault('test_uid');
      
      expect(user.uid, 'test_uid');
      expect(user.role, UserRole.user);
      expect(user.profile, isNotNull);
      expect(user.currency, isNotNull);
      expect(user.energy, isNotNull);
      expect(user.progress, isNotNull);
      expect(user.purchases, isNull);
    });

    test('fromFirestore creates user from valid document', () {
      final now = DateTime.now();
      final mockDoc = MockDocumentSnapshot();
      when(mockDoc.id).thenReturn('test_uid');
      when(mockDoc.data()).thenReturn({
        'role': 'user',
        'profile': {
          'username': 'TestPlayer',
          'level': 5,
          'max_xp': 1000,
          'total_score': 5000,
          'created_at': Timestamp.fromDate(now),
          'last_login': Timestamp.fromDate(now),
        },
        'currency': {
          'coins': 100,
          'diamonds': 0,
          'arena_tickets': 2,
          'last_updated': Timestamp.fromDate(now),
        },
        'energy': {
          'current_hearts': 5,
          'max_hearts': 5,
          'last_refill': Timestamp.fromDate(now),
        },
        'progress': {
          'current_level': 5,
          'xp_level': 10,
          'total_puzzles_solved': 50,
          'total_puzzles_attempted': 55,
          'win_rate': 0.91,
          'average_time': 45.5,
          'total_hints_used': 10,
          'total_skips': 2,
          'best_streak': 10,
          'current_streak': 3,
        },
      });

      final user = UserModel.fromFirestore(mockDoc);

      expect(user.uid, 'test_uid');
      expect(user.role, UserRole.user);
      expect(user.profile.username, 'TestPlayer');
      expect(user.currency.coins, 100);
      expect(user.energy.currentHearts, 5);
      expect(user.progress.totalPuzzlesSolved, 50);
    });

    test('fromFirestore handles null data with defaults', () {
      final mockDoc = MockDocumentSnapshot();
      when(mockDoc.id).thenReturn('test_uid');
      when(mockDoc.data()).thenReturn(null);

      final user = UserModel.fromFirestore(mockDoc);

      expect(user.uid, 'test_uid');
      expect(user.role, UserRole.user);
      expect(user.profile, isNotNull);
      expect(user.currency, isNotNull);
      expect(user.energy, isNotNull);
      expect(user.progress, isNotNull);
    });

    test('toMap serializes user correctly', () {
      final now = DateTime.now();
      final user = UserModel(
        uid: 'test_uid',
        role: UserRole.user,
        profile: UserProfile(
          username: 'TestPlayer',
          level: 5,
          maxXP: 1000,
          totalScore: 5000,
          createdAt: now,
          lastLogin: now,
        ),
        currency: UserCurrency(
          coins: 100,
          diamonds: 0,
          arenaTickets: 2,
          lastUpdated: now,
        ),
        energy: UserEnergy(
          currentHearts: 5,
          maxHearts: 5,
          lastRefill: now,
        ),
        progress: UserProgress(
          currentLevel: 5,
          xpLevel: 10,
          totalPuzzlesSolved: 50,
          totalPuzzlesAttempted: 55,
          winRate: 0.91,
          averageTime: 45.5,
          totalHintsUsed: 10,
          totalSkips: 2,
          bestStreak: 10,
          currentStreak: 3,
        ),
      );

      final map = user.toMap();

      expect(map['role'], 'user');
      expect(map['profile'], isNotNull);
      expect(map['currency'], isNotNull);
      expect(map['energy'], isNotNull);
      expect(map['progress'], isNotNull);
      expect(map.containsKey('purchases'), false);
    });

    test('toMap includes purchases when not null', () {
      final now = DateTime.now();
      final user = UserModel(
        uid: 'test_uid',
        role: UserRole.user,
        profile: UserProfile(
          username: 'TestPlayer',
          level: 1,
          maxXP: 600,
          totalScore: 0,
          createdAt: now,
          lastLogin: now,
        ),
        currency: UserCurrency(
          coins: 100,
          diamonds: 0,
          arenaTickets: 2,
          lastUpdated: now,
        ),
        energy: UserEnergy(
          currentHearts: 5,
          maxHearts: 5,
          lastRefill: now,
        ),
        progress: UserProgress.createDefault(),
        purchases: UserPurchases(
          removeAds: true,
          totalSpentUsd: 9.99,
          purchasedItems: [],
        ),
      );

      final map = user.toMap();

      expect(map.containsKey('purchases'), true);
      expect(map['purchases'], isNotNull);
    });

    test('copyWith creates new user with updated fields', () {
      final now = DateTime.now();
      final user = UserModel.createDefault('test_uid');

      final updated = user.copyWith(
        role: UserRole.moderator,
      );

      expect(updated.uid, 'test_uid'); // Unchanged
      expect(updated.role, UserRole.moderator);
      expect(updated.profile, user.profile); // Unchanged
    });

    test('isAdmin returns correct boolean', () {
      final adminUser = UserModel(
        uid: 'admin_uid',
        role: UserRole.admin,
        profile: UserProfile.createDefault(),
        currency: UserCurrency.createDefault(),
        energy: UserEnergy.createDefault(),
        progress: UserProgress.createDefault(),
      );

      final regularUser = UserModel(
        uid: 'user_uid',
        role: UserRole.user,
        profile: UserProfile.createDefault(),
        currency: UserCurrency.createDefault(),
        energy: UserEnergy.createDefault(),
        progress: UserProgress.createDefault(),
      );

      expect(adminUser.isAdmin, true);
      expect(regularUser.isAdmin, false);
    });

    test('isModerator returns correct boolean', () {
      final adminUser = UserModel(
        uid: 'admin_uid',
        role: UserRole.admin,
        profile: UserProfile.createDefault(),
        currency: UserCurrency.createDefault(),
        energy: UserEnergy.createDefault(),
        progress: UserProgress.createDefault(),
      );

      final moderatorUser = UserModel(
        uid: 'mod_uid',
        role: UserRole.moderator,
        profile: UserProfile.createDefault(),
        currency: UserCurrency.createDefault(),
        energy: UserEnergy.createDefault(),
        progress: UserProgress.createDefault(),
      );

      final regularUser = UserModel(
        uid: 'user_uid',
        role: UserRole.user,
        profile: UserProfile.createDefault(),
        currency: UserCurrency.createDefault(),
        energy: UserEnergy.createDefault(),
        progress: UserProgress.createDefault(),
      );

      expect(adminUser.isModerator, true);
      expect(moderatorUser.isModerator, true);
      expect(regularUser.isModerator, false);
    });

    test('fromMap/toMap roundtrip preserves data integrity', () {
      final now = DateTime.now();
      final original = UserModel(
        uid: 'test_uid',
        role: UserRole.user,
        profile: UserProfile(
          username: 'TestPlayer',
          level: 5,
          maxXP: 1000,
          totalScore: 5000,
          createdAt: now,
          lastLogin: now,
        ),
        currency: UserCurrency(
          coins: 100,
          diamonds: 0,
          arenaTickets: 2,
          lastUpdated: now,
        ),
        energy: UserEnergy(
          currentHearts: 5,
          maxHearts: 5,
          lastRefill: now,
        ),
        progress: UserProgress(
          currentLevel: 5,
          xpLevel: 10,
          totalPuzzlesSolved: 50,
          totalPuzzlesAttempted: 55,
          winRate: 0.91,
          averageTime: 45.5,
          totalHintsUsed: 10,
          totalSkips: 2,
          bestStreak: 10,
          currentStreak: 3,
        ),
      );

      final map = original.toMap();
      final mockDoc = MockDocumentSnapshot();
      when(mockDoc.id).thenReturn('test_uid');
      when(mockDoc.data()).thenReturn(map);
      final restored = UserModel.fromFirestore(mockDoc);

      expect(restored.uid, original.uid);
      expect(restored.role, original.role);
      expect(restored.profile.username, original.profile.username);
      expect(restored.currency.coins, original.currency.coins);
      expect(restored.energy.currentHearts, original.energy.currentHearts);
      expect(restored.progress.totalPuzzlesSolved, original.progress.totalPuzzlesSolved);
    });
  });
}
