import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🔒 SECURITY SERVICE - Passive Audit Logging (Layer 3)
// ═══════════════════════════════════════════════════════════════

/// Security event types for audit logging
enum SecurityEventType {
  impossibleTime,
  impossibleScore,
  suspiciousActivity,
  cheatDetected,
  rapidLevelCompletion,
  abnormalHintUsage,
  currencyAnomaly,
}

/// Security log entry model
class SecurityLog {
  final String id;
  final String userId;
  final SecurityEventType eventType;
  final String levelId;
  final int levelNumber;
  final Map<String, dynamic> details;
  final DateTime timestamp;
  final String? deviceInfo;
  final String? appVersion;

  SecurityLog({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.levelId,
    required this.levelNumber,
    required this.details,
    required this.timestamp,
    this.deviceInfo,
    this.appVersion,
  });

  /// Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'event_type': _eventTypeToString(eventType),
      'level_id': levelId,
      'level_number': levelNumber,
      'details': details,
      'timestamp': Timestamp.fromDate(timestamp),
      'device_info': deviceInfo,
      'app_version': appVersion,
    };
  }

  /// Convert event type to string
  String _eventTypeToString(SecurityEventType type) {
    switch (type) {
      case SecurityEventType.impossibleTime:
        return 'impossible_time';
      case SecurityEventType.impossibleScore:
        return 'impossible_score';
      case SecurityEventType.suspiciousActivity:
        return 'suspicious_activity';
      case SecurityEventType.cheatDetected:
        return 'cheat_detected';
      case SecurityEventType.rapidLevelCompletion:
        return 'rapid_level_completion';
      case SecurityEventType.abnormalHintUsage:
        return 'abnormal_hint_usage';
      case SecurityEventType.currencyAnomaly:
        return 'currency_anomaly';
    }
  }
}

/// Security Service - Singleton for passive audit logging
class SecurityService {
  // Singleton instance
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  // Firebase service reference
  final FirebaseService _firebase = FirebaseService();

  // Security thresholds (configurable)
  static const int _minTimeThresholdSeconds = 2; // Minimum time to complete a level
  static const int _rapidCompletionThresholdSeconds = 5; // Suspiciously fast completion
  static const int _maxHintsPerLevel = 10; // Abnormal hint usage threshold
  static const int _maxScoreMultiplier = 2; // Score cannot exceed maxPossibleScore * 2

  // Track recent completions for pattern detection
  final Map<String, List<DateTime>> _recentCompletions = {};

  // ═══════════════════════════════════════════════════════════════
  // 🔍 LEVEL COMPLETION VERIFICATION
  // ═══════════════════════════════════════════════════════════════

  /// Verify level completion for suspicious activity
  /// This is a PASSIVE method - it does NOT block the user
  /// It only logs suspicious events for admin review
  ///
  /// Parameters:
  /// - timeSpent: Time taken to complete the level (in seconds)
  /// - score: Score achieved
  /// - maxPossibleScore: Maximum possible score for this level
  /// - levelId: Unique identifier for the level
  /// - levelNumber: Level number (for display purposes)
  /// - hintsUsed: Number of hints used (optional)
  Future<void> verifyLevelCompletion({
    required int timeSpent,
    required int score,
    required int maxPossibleScore,
    required String levelId,
    required int levelNumber,
    int hintsUsed = 0,
  }) async {
    try {
      // Get current user ID
      final userId = _firebase.getCurrentUserId();
      if (userId == null) {
        debugPrint('⚠️ Security: No user logged in, skipping verification');
        return;
      }

      // Flag for suspicious activity
      bool isSuspicious = false;
      SecurityEventType? eventType;
      Map<String, dynamic> details = {};

      // Check 1: Impossible time (less than 2 seconds)
      if (timeSpent < _minTimeThresholdSeconds) {
        isSuspicious = true;
        eventType = SecurityEventType.impossibleTime;
        details = {
          'time_spent': timeSpent,
          'min_threshold': _minTimeThresholdSeconds,
          'reason': 'Completed level in less than minimum time',
        };
        debugPrint('🚨 Security: Impossible time detected - $timeSpent seconds');
      }

      // Check 2: Impossible score (exceeds max possible score)
      else if (score > maxPossibleScore) {
        isSuspicious = true;
        eventType = SecurityEventType.impossibleScore;
        details = {
          'score': score,
          'max_possible_score': maxPossibleScore,
          'excess': score - maxPossibleScore,
          'reason': 'Score exceeds maximum possible score',
        };
        debugPrint('🚨 Security: Impossible score detected - $score > $maxPossibleScore');
      }

      // Check 3: Rapid completion (suspiciously fast but not impossible)
      else if (timeSpent < _rapidCompletionThresholdSeconds) {
        // Check if this user has multiple rapid completions
        final userCompletions = _recentCompletions[userId] ?? [];
        final recentRapidCompletions = userCompletions
            .where((time) => DateTime.now().difference(time).inMinutes < 5)
            .length;

        if (recentRapidCompletions >= 3) {
          isSuspicious = true;
          eventType = SecurityEventType.rapidLevelCompletion;
          details = {
            'time_spent': timeSpent,
            'rapid_threshold': _rapidCompletionThresholdSeconds,
            'recent_rapid_completions': recentRapidCompletions,
            'reason': 'Multiple rapid completions in short time',
          };
          debugPrint('🚨 Security: Rapid completion pattern detected');
        }
      }

      // Check 4: Abnormal hint usage
      if (hintsUsed > _maxHintsPerLevel) {
        isSuspicious = true;
        eventType = SecurityEventType.abnormalHintUsage;
        details = {
          'hints_used': hintsUsed,
          'max_hints_threshold': _maxHintsPerLevel,
          'reason': 'Excessive hint usage',
        };
        debugPrint('🚨 Security: Abnormal hint usage detected - $hintsUsed hints');
      }

      // Log suspicious event if detected
      if (isSuspicious && eventType != null) {
        await _logSecurityEvent(
          userId: userId,
          eventType: eventType,
          levelId: levelId,
          levelNumber: levelNumber,
          details: details,
        );
      }

      // Track completion for pattern detection
      _trackCompletion(userId);

    } catch (e) {
      // Never throw errors - this is passive logging
      debugPrint('❌ Security verification error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 💰 CURRENCY ANOMALY DETECTION
  // ═══════════════════════════════════════════════════════════════

  /// Verify currency transaction for anomalies
  /// This is a PASSIVE method - it does NOT block the transaction
  Future<void> verifyCurrencyTransaction({
    required String currencyType, // 'coins', 'diamonds', 'arena_tickets'
    required int amount,
    required int balanceBefore,
    required int balanceAfter,
    required String transactionType, // 'earn', 'spend', 'purchase'
  }) async {
    try {
      final userId = _firebase.getCurrentUserId();
      if (userId == null) return;

      // Check for currency anomalies
      bool isSuspicious = false;
      Map<String, dynamic> details = {};

      // Check 1: Negative balance
      if (balanceAfter < 0) {
        isSuspicious = true;
        details = {
          'currency_type': currencyType,
          'amount': amount,
          'balance_before': balanceBefore,
          'balance_after': balanceAfter,
          'transaction_type': transactionType,
          'reason': 'Negative balance after transaction',
        };
      }

      // Check 2: Suspiciously large earnings
      if (transactionType == 'earn' && amount > 10000) {
        isSuspicious = true;
        details = {
          'currency_type': currencyType,
          'amount': amount,
          'balance_before': balanceBefore,
          'balance_after': balanceAfter,
          'transaction_type': transactionType,
          'reason': 'Suspiciously large earning amount',
        };
      }

      // Check 3: Balance mismatch
      final expectedBalance = balanceBefore + (transactionType == 'spend' ? -amount : amount);
      if (balanceAfter != expectedBalance) {
        isSuspicious = true;
        details = {
          'currency_type': currencyType,
          'amount': amount,
          'balance_before': balanceBefore,
          'balance_after': balanceAfter,
          'expected_balance': expectedBalance,
          'transaction_type': transactionType,
          'reason': 'Balance calculation mismatch',
        };
      }

      // Log if suspicious
      if (isSuspicious) {
        await _logSecurityEvent(
          userId: userId,
          eventType: SecurityEventType.currencyAnomaly,
          levelId: 'currency_transaction',
          levelNumber: 0,
          details: details,
        );
      }

    } catch (e) {
      debugPrint('❌ Currency verification error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎯 GENERAL SUSPICIOUS ACTIVITY LOGGING
  // ═══════════════════════════════════════════════════════════════

  /// Log general suspicious activity
  Future<void> logSuspiciousActivity({
    required String reason,
    required Map<String, dynamic> details,
    String? levelId,
    int levelNumber = 0,
  }) async {
    try {
      final userId = _firebase.getCurrentUserId();
      if (userId == null) return;

      await _logSecurityEvent(
        userId: userId,
        eventType: SecurityEventType.suspiciousActivity,
        levelId: levelId ?? 'general',
        levelNumber: levelNumber,
        details: {
          'reason': reason,
          ...details,
        },
      );
    } catch (e) {
      debugPrint('❌ Suspicious activity logging error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 SECURITY ANALYTICS
  // ═══════════════════════════════════════════════════════════════

  /// Get security statistics for a user (admin only)
  Future<Map<String, dynamic>> getUserSecurityStats(String userId) async {
    try {
      final querySnapshot = await _firebase.firestore
          .collection('security_logs')
          .where('user_id', isEqualTo: userId)
          .get();

      final logs = querySnapshot.docs;
      final eventCounts = <String, int>{};

      for (var doc in logs) {
        final eventType = doc.data()['event_type'] as String?;
        eventCounts[eventType ?? 'unknown'] = (eventCounts[eventType ?? 'unknown'] ?? 0) + 1;
      }

      return {
        'total_logs': logs.length,
        'event_counts': eventCounts,
        'last_activity': logs.isNotEmpty ? logs.first.data()['timestamp'] : null,
      };
    } catch (e) {
      debugPrint('❌ Get user security stats error: $e');
      return {};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🔧 PRIVATE HELPER METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Log a security event to Firestore
  Future<void> _logSecurityEvent({
    required String userId,
    required SecurityEventType eventType,
    required String levelId,
    required int levelNumber,
    required Map<String, dynamic> details,
  }) async {
    try {
      final logId = _firebase.firestore.collection('security_logs').doc().id;
      final timestamp = DateTime.now();

      final securityLog = SecurityLog(
        id: logId,
        userId: userId,
        eventType: eventType,
        levelId: levelId,
        levelNumber: levelNumber,
        details: details,
        timestamp: timestamp,
        deviceInfo: _getDeviceInfo(),
        appVersion: _getAppVersion(),
      );

      // Write to Firestore (non-blocking)
      await _firebase.firestore
          .collection('security_logs')
          .doc(logId)
          .set(securityLog.toMap());

      debugPrint('🔒 Security event logged: ${eventType.name} for user $userId');
    } catch (e) {
      // Never throw - this is passive logging
      debugPrint('❌ Security event logging error: $e');
    }
  }

  /// Track level completion for pattern detection
  void _trackCompletion(String userId) {
    final now = DateTime.now();
    _recentCompletions[userId] = (_recentCompletions[userId] ?? [])..add(now);

    // Clean up old completions (older than 1 hour)
    _recentCompletions[userId] = _recentCompletions[userId]!
        .where((time) => now.difference(time).inHours < 1)
        .toList();
  }

  /// Get device information (simplified)
  String _getDeviceInfo() {
    // In a real implementation, you would use device_info_plus package
    return 'Flutter App';
  }

  /// Get app version
  String _getAppVersion() {
    // In a real implementation, you would use package_info_plus package
    return '1.0.0';
  }

  // ═══════════════════════════════════════════════════════════════
  // 💳 TRANSACTION LOGGING (IAP & MONETIZATION)
  // ═══════════════════════════════════════════════════════════════

  /// Log IAP transaction for audit purposes
  /// This is a PASSIVE method - it does NOT block the transaction
  Future<void> logTransaction({
    required String transactionType, // 'iap_purchase', 'vault_unlock', 'starter_pack'
    required String productId,
    required double amountUsd,
    required Map<String, dynamic> rewards,
    String? levelId,
    int levelNumber = 0,
  }) async {
    try {
      final userId = _firebase.getCurrentUserId();
      if (userId == null) return;

      final logId = _firebase.firestore.collection('security_logs').doc().id;
      final timestamp = DateTime.now();

      final transactionLog = {
        'user_id': userId,
        'event_type': 'transaction',
        'transaction_type': transactionType,
        'product_id': productId,
        'amount_usd': amountUsd,
        'rewards': rewards,
        'level_id': levelId ?? 'general',
        'level_number': levelNumber,
        'timestamp': Timestamp.fromDate(timestamp),
        'device_info': _getDeviceInfo(),
        'app_version': _getAppVersion(),
      };

      // Write to Firestore (non-blocking)
      await _firebase.firestore
          .collection('security_logs')
          .doc(logId)
          .set(transactionLog);

      debugPrint('💰 Transaction logged: $transactionType - $productId ($amountUsd USD)');
    } catch (e) {
      // Never throw - this is passive logging
      debugPrint('❌ Transaction logging error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🧹 CLEANUP
  // ═══════════════════════════════════════════════════════════════

  /// Clear recent completions cache
  void clearCache() {
    _recentCompletions.clear();
  }
}
