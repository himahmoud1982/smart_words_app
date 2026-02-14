// lib/services/analytics_service.dart
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

// ═══════════════════════════════════════════════════════════════
// 📊 ANALYTICS SERVICE - خدمة التحليلات
// ═══════════════════════════════════════════════════════════════

class AnalyticsService {
  // Singleton
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // ═══════════════════════════════════════════════════════════
  // 🎮 LEVEL FUNNEL ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log when a player starts a level
  ///
  /// Parameters:
  /// - level: The level number being played
  /// - mode: The game mode ('anagram', 'word_builder', 'arena', 'daily_challenge')
  Future<void> logLevelStart(int level, String mode) async {
    await setLevelStart(level, mode);
  }

  /// Set level start analytics (alias for logLevelStart)
  ///
  /// Parameters:
  /// - levelNumber: The level number being played
  /// - type: The game mode ('anagram', 'word_builder', 'arena', 'daily_challenge')
  Future<void> setLevelStart(int levelNumber, String type) async {
    try {
      await _analytics.logEvent(
        name: 'level_start',
        parameters: {
          'level': levelNumber,
          'mode': type,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Level $levelNumber started in $type mode');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (setLevelStart): $e');
      }
    }
  }

  /// Log when a player fails a level
  /// 
  /// Parameters:
  /// - level: The level number that was failed
  /// - reason: The reason for failure ('time_up', 'quit', 'wrong_words')
  Future<void> logLevelFail(int level, String reason) async {
    try {
      await _analytics.logEvent(
        name: 'level_fail',
        parameters: {
          'level': level,
          'reason': reason,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Level $level failed - Reason: $reason');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logLevelFail): $e');
      }
    }
  }

  /// Log when a player completes a level successfully
  /// 
  /// Parameters:
  /// - level: The level number completed
  /// - timeSpent: Time taken to complete in seconds
  /// - hintsUsed: Number of hints used during the level
  Future<void> logLevelComplete(int level, int timeSpent, int hintsUsed) async {
    try {
      await _analytics.logEvent(
        name: 'level_complete',
        parameters: {
          'level': level,
          'time_spent_seconds': timeSpent,
          'hints_used': hintsUsed,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Level $level completed in ${timeSpent}s with $hintsUsed hints');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logLevelComplete): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🛒 SHOP FUNNEL ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log shop funnel events to track conversion
  /// 
  /// Parameters:
  /// - step: The funnel step ('shop_open', 'item_view', 'purchase_attempt', 'purchase_success')
  /// - itemId: Optional item ID being viewed or purchased
  /// - itemType: Optional item type ('coins', 'diamonds', 'starter_pack', 'vip', 'remove_ads')
  /// - price: Optional price in local currency
  Future<void> logShopFunnel(
    String step, {
    String? itemId,
    String? itemType,
    double? price,
  }) async {
    try {
      final parameters = <String, dynamic>{
        'step': step,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      if (itemId != null) parameters['item_id'] = itemId;
      if (itemType != null) parameters['item_type'] = itemType;
      if (price != null) parameters['price'] = price;

      await _analytics.logEvent(
        name: 'shop_funnel',
        parameters: parameters.cast<String, Object>(),
      );
      if (kDebugMode) {
        print('📊 Analytics: Shop funnel - $step${itemType != null ? ' ($itemType)' : ''}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logShopFunnel): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📺 AD WATCH ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log ad watch events to track ad engagement
  /// 
  /// Parameters:
  /// - placement: Where the ad was shown ('energy_refill', 'extra_time', 'hint', 'interstitial', 'rewarded')
  /// - result: The outcome ('completed', 'skipped')
  /// - adUnitId: Optional ad unit ID for tracking
  Future<void> logAdWatch(String placement, String result, {String? adUnitId}) async {
    try {
      final parameters = <String, dynamic>{
        'placement': placement,
        'result': result,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      if (adUnitId != null) parameters['ad_unit_id'] = adUnitId;

      await _analytics.logEvent(
        name: 'ad_watch',
        parameters: parameters.cast<String, Object>(),
      );
      if (kDebugMode) {
        print('📊 Analytics: Ad watched at $placement - Result: $result');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logAdWatch): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 RETENTION ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log daily session start for retention tracking
  Future<void> logSessionStart() async {
    try {
      await _analytics.logEvent(
        name: 'session_start',
        parameters: {
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Session started');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logSessionStart): $e');
      }
    }
  }

  /// Log daily session end
  Future<void> logSessionEnd({required int durationSeconds}) async {
    try {
      await _analytics.logEvent(
        name: 'session_end',
        parameters: {
          'duration_seconds': durationSeconds,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Session ended after ${durationSeconds}s');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logSessionEnd): $e');
      }
    }
  }

  /// Log daily bonus claim
  Future<void> logDailyBonusClaim({required int dayStreak}) async {
    try {
      await _analytics.logEvent(
        name: 'daily_bonus_claim',
        parameters: {
          'day_streak': dayStreak,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Daily bonus claimed - Day $dayStreak');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logDailyBonusClaim): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🏆 ACHIEVEMENT ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log achievement unlock
  Future<void> logAchievementUnlock(String achievementId, String achievementName) async {
    try {
      await _analytics.logEvent(
        name: 'achievement_unlock',
        parameters: {
          'achievement_id': achievementId,
          'achievement_name': achievementName,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Achievement unlocked - $achievementName');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logAchievementUnlock): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ⚔️ ARENA & PVP ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log arena match start
  Future<void> logArenaMatchStart({required String opponentType}) async {
    try {
      await _analytics.logEvent(
        name: 'arena_match_start',
        parameters: {
          'opponent_type': opponentType, // 'real_player' or 'bot'
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Arena match started vs $opponentType');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logArenaMatchStart): $e');
      }
    }
  }

  /// Log arena match result
  Future<void> logArenaMatchResult({
    required String result, // 'win' or 'lose'
    required int score,
    required int opponentScore,
  }) async {
    try {
      await _analytics.logEvent(
        name: 'arena_match_result',
        parameters: {
          'result': result,
          'score': score,
          'opponent_score': opponentScore,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Arena match $result - Score: $score vs $opponentScore');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logArenaMatchResult): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💰 ECONOMY ANALYTICS
  // ═══════════════════════════════════════════════════════════

  /// Log currency transaction
  Future<void> logCurrencyTransaction({
    required String currencyType, // 'coins', 'diamonds', 'arena_tickets'
    required String transactionType, // 'earned', 'spent'
    required int amount,
    required String source, // 'level_complete', 'purchase', 'daily_bonus', etc.
  }) async {
    try {
      await _analytics.logEvent(
        name: 'currency_transaction',
        parameters: {
          'currency_type': currencyType,
          'transaction_type': transactionType,
          'amount': amount,
          'source': source,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Currency $transactionType - $amount $currencyType from $source');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logCurrencyTransaction): $e');
      }
    }
  }

  /// Log victory vault unlock
  Future<void> logVictoryVaultUnlock({required int diamondsSpent}) async {
    try {
      await _analytics.logEvent(
        name: 'victory_vault_unlock',
        parameters: {
          'diamonds_spent': diamondsSpent,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
      if (kDebugMode) {
        print('📊 Analytics: Victory Vault unlocked for $diamondsSpent diamonds');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logVictoryVaultUnlock): $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔧 UTILITY METHODS
  // ═══════════════════════════════════════════════════════════

  /// Set user ID for analytics
  Future<void> setUserId(String userId) async {
    try {
      await _analytics.setUserId(id: userId);
      if (kDebugMode) {
        print('📊 Analytics: User ID set to $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (setUserId): $e');
      }
    }
  }

  /// Set user property for segmentation
  Future<void> setUserProperty(String name, String value) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
      if (kDebugMode) {
        print('📊 Analytics: User property $name set to $value');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (setUserProperty): $e');
      }
    }
  }

  /// Log custom event
  Future<void> logCustomEvent(String name, Map<String, dynamic>? parameters) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters?.cast<String, Object>(),
      );
      if (kDebugMode) {
        print('📊 Analytics: Custom event $name logged');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Analytics error (logCustomEvent): $e');
      }
    }
  }
}
