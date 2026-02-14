// lib/services/admin_service_enhanced.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart';
import 'firebase_service.dart';
export '../models/audit_log_model.dart';
import '../models/audit_log_model.dart';
import '../utils/constants.dart';
import 'dart:convert';

// FCM Configuration - يتم جلبه من Firestore للأمان
Map<String, dynamic>? _cachedFcmConfig;
String? _cachedAccessToken;
DateTime? _tokenExpiry;

// ═══════════════════════════════════════════════════════════════
// 🔧 ENHANCED ADMIN SERVICE - خدمة الأدمن المحسنة
// ═══════════════════════════════════════════════════════════════

class EnhancedAdminService {
  // Singleton instance
  static final EnhancedAdminService _instance = EnhancedAdminService._internal();
  factory EnhancedAdminService() => _instance;
  EnhancedAdminService._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;

  // ═══════════════════════════════════════════════════════════════
  // 📋 AUDIT LOG OPERATIONS
  // ═══════════════════════════════════════════════════════════════

  /// تسجيل نشاط في سجل التدقيق
  Future<bool> logAction({
    required AuditAction action,
    required String description,
    Map<String, dynamic>? oldData,
    Map<String, dynamic>? newData,
    String? targetId,
    String? targetType,
  }) async {
    try {
      final user = FirebaseService().getCurrentUser();
      if (user == null) return false;

      final log = AuditLog(
        id: '',
        adminUid: user.uid,
        adminEmail: user.email ?? 'unknown',
        action: action,
        description: description,
        oldData: oldData,
        newData: newData,
        targetId: targetId,
        targetType: targetType,
        timestamp: DateTime.now(),
      );

      await _firestore.collection('audit_logs').add(log.toMap());
      print('✅ Audit log recorded: ${action.name}');
      return true;
    } catch (e) {
      print('❌ Error logging action: $e');
      return false;
    }
  }

  /// جلب سجل التدقيق
  Future<List<AuditLog>> getAuditLogs({
    int limit = 50,
    AuditAction? filterAction,
    String? filterAdminUid,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query query = _firestore
          .collection('audit_logs')
          .orderBy('timestamp', descending: true);

      if (filterAction != null) {
        query = query.where('action', isEqualTo: filterAction.name);
      }

      if (filterAdminUid != null) {
        query = query.where('admin_uid', isEqualTo: filterAdminUid);
      }

      if (startDate != null) {
        query = query.where('timestamp',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('timestamp',
            isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      final snapshot = await query.limit(limit).get();

      return snapshot.docs.map((doc) => AuditLog.fromFirestore(doc)).toList();
    } catch (e) {
      print('❌ Error getting audit logs: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 ADVANCED STATISTICS
  // ═══════════════════════════════════════════════════════════════

  /// جلب إحصائيات متقدمة
  Future<AdminStats> getAdvancedStats() async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final weekStart = todayStart.subtract(const Duration(days: 7));

      // Total users
      final totalUsersSnapshot =
          await _firestore.collection('users').count().get();
      final totalUsers = totalUsersSnapshot.count ?? 0;

      // New users today
      final newUsersTodaySnapshot = await _firestore
          .collection('users')
          .where('profile.created_at',
              isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart))
          .count()
          .get();
      final newUsersToday = newUsersTodaySnapshot.count ?? 0;

      // New users this week
      final newUsersWeekSnapshot = await _firestore
          .collection('users')
          .where('profile.created_at',
              isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
          .count()
          .get();
      final newUsersThisWeek = newUsersWeekSnapshot.count ?? 0;

      // Active users (played in last 7 days)
      final activeUsersSnapshot = await _firestore
          .collection('users')
          .where('progress.last_played',
              isGreaterThanOrEqualTo: Timestamp.fromDate(weekStart))
          .count()
          .get();
      final activeUsers = activeUsersSnapshot.count ?? 0;

      // Total puzzles
      final totalPuzzlesSnapshot =
          await _firestore.collection('puzzles').count().get();
      final totalPuzzles = totalPuzzlesSnapshot.count ?? 0;

      // Active puzzles
      final activePuzzlesSnapshot = await _firestore
          .collection('puzzles')
          .where('is_active', isEqualTo: true)
          .count()
          .get();
      final activePuzzles = activePuzzlesSnapshot.count ?? 0;

      // Total puzzles solved & Total referrals (sum from all users)
      int totalPuzzlesSolved = 0;
      int totalReferrals = 0;
      final usersSnapshot = await _firestore.collection('users').get();
      for (final doc in usersSnapshot.docs) {
        final data = doc.data();
        final progress = data['progress'] as Map<String, dynamic>?;
        final profile = data['profile'] as Map<String, dynamic>?;
        
        if (progress != null) {
          totalPuzzlesSolved += (progress['total_puzzles_solved'] as int?) ?? 0;
        }
        if (profile != null) {
          totalReferrals += (profile['referrals_count'] as int?) ?? 0;
        }
      }

      // Puzzles by difficulty
      final easyCount = await _firestore
          .collection('puzzles')
          .where('difficulty', isEqualTo: 'easy')
          .where('is_active', isEqualTo: true)
          .count()
          .get();
      final mediumCount = await _firestore
          .collection('puzzles')
          .where('difficulty', isEqualTo: 'medium')
          .where('is_active', isEqualTo: true)
          .count()
          .get();
      final hardCount = await _firestore
          .collection('puzzles')
          .where('difficulty', isEqualTo: 'hard')
          .where('is_active', isEqualTo: true)
          .count()
          .get();

      // Puzzles by type
      final anagramCount = await _firestore
          .collection('puzzles')
          .where('type', isEqualTo: 'anagram')
          .where('is_active', isEqualTo: true)
          .count()
          .get();
      final wordBuilderCount = await _firestore
          .collection('puzzles')
          .where('type', isEqualTo: 'word_builder')
          .where('is_active', isEqualTo: true)
          .count()
          .get();

      // Get daily stats for last 7 days
      final last7Days = <DailyStats>[];
      for (int i = 6; i >= 0; i--) {
        final date = todayStart.subtract(Duration(days: i));
        final nextDate = date.add(const Duration(days: 1));

        final dailyUsersSnapshot = await _firestore
            .collection('users')
            .where('profile.created_at',
                isGreaterThanOrEqualTo: Timestamp.fromDate(date))
            .where('profile.created_at',
                isLessThan: Timestamp.fromDate(nextDate))
            .count()
            .get();

        last7Days.add(DailyStats(
          date: date,
          newUsers: dailyUsersSnapshot.count ?? 0,
          puzzlesSolved: 0, // Would need separate tracking
          revenue: 0, // Would need purchase tracking
          activeUsers: 0,
        ));
      }

      return AdminStats(
        totalUsers: totalUsers,
        activeUsers: activeUsers,
        newUsersToday: newUsersToday,
        newUsersThisWeek: newUsersThisWeek,
        totalPuzzles: totalPuzzles,
        activePuzzles: activePuzzles,
        totalPuzzlesSolved: totalPuzzlesSolved,
        puzzlesSolvedToday: 0, // Would need separate tracking
        totalReferrals: totalReferrals,
        totalRevenue: 0,
        revenueToday: 0,
        totalPurchases: 0,
        adsWatchedToday: 0,
        usersByLanguage: {'ar': 0, 'en': 0},
        puzzlesByDifficulty: {
          'easy': easyCount.count ?? 0,
          'medium': mediumCount.count ?? 0,
          'hard': hardCount.count ?? 0,
        },
        puzzlesByType: {
          'anagram': anagramCount.count ?? 0,
          'word_builder': wordBuilderCount.count ?? 0,
        },
        last7Days: last7Days,
      );
    } catch (e) {
      print('❌ Error getting advanced stats: $e');
      return AdminStats.empty();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 👥 ENHANCED USER MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// جلب المستخدمين مع فلترة متقدمة
  Future<List<Map<String, dynamic>>> getUsersWithFilters({
    int limit = 50,
    String? searchQuery,
    int? minLevel,
    int? maxLevel,
    bool? isBanned,
    String? sortBy = 'created_at',
    bool descending = true,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _firestore.collection('users');

      // Apply sorting
      if (sortBy != null) {
        query = query.orderBy(sortBy, descending: descending);
      }

      // Apply pagination
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();

      var users = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['uid'] = doc.id;
        data['_doc'] = doc; // Store doc for pagination
        return data;
      }).toList();

      // Client-side filtering for complex queries
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final lowerQuery = searchQuery.toLowerCase();
        users = users.where((user) {
          final username =
              (user['profile']?['username'] ?? '').toString().toLowerCase();
          final email =
              (user['profile']?['email'] ?? '').toString().toLowerCase();
          return username.contains(lowerQuery) || email.contains(lowerQuery);
        }).toList();
      }

      if (minLevel != null) {
        users = users.where((user) {
          final level = user['progress']?['current_level'] ?? 1;
          return level >= minLevel;
        }).toList();
      }

      if (maxLevel != null) {
        users = users.where((user) {
          final level = user['progress']?['current_level'] ?? 1;
          return level <= maxLevel;
        }).toList();
      }

      if (isBanned != null) {
        users = users.where((user) {
          final banned = user['is_banned'] ?? false;
          return banned == isBanned;
        }).toList();
      }

      return users;
    } catch (e) {
      print('❌ Error getting users with filters: $e');
      return [];
    }
  }

  /// حظر مستخدم
  Future<bool> banUser(String uid, String reason) async {
    try {
      final oldDoc = await _firestore.collection('users').doc(uid).get();
      final oldData = oldDoc.data();

      await _firestore.collection('users').doc(uid).update({
        'is_banned': true,
        'ban_reason': reason,
        'banned_at': Timestamp.now(),
      });

      // Log action
      await logAction(
        action: AuditAction.userBanned,
        description: 'تم حظر المستخدم: $uid\nالسبب: $reason',
        oldData: {'is_banned': oldData?['is_banned'] ?? false},
        newData: {'is_banned': true, 'ban_reason': reason},
        targetId: uid,
        targetType: 'user',
      );

      print('✅ User banned: $uid');
      return true;
    } catch (e) {
      print('❌ Error banning user: $e');
      return false;
    }
  }

  /// إلغاء حظر مستخدم
  Future<bool> unbanUser(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'is_banned': false,
        'ban_reason': FieldValue.delete(),
        'banned_at': FieldValue.delete(),
      });

      // Log action
      await logAction(
        action: AuditAction.userUnbanned,
        description: 'تم إلغاء حظر المستخدم: $uid',
        targetId: uid,
        targetType: 'user',
      );

      print('✅ User unbanned: $uid');
      return true;
    } catch (e) {
      print('❌ Error unbanning user: $e');
      return false;
    }
  }

  /// تصدير بيانات المستخدمين
  Future<String> exportUsersToJson({int limit = 1000}) async {
    try {
      final users = await getUsersWithFilters(limit: limit);

      // Remove internal fields
      final exportData = users.map((user) {
        final copy = Map<String, dynamic>.from(user);
        copy.remove('_doc');
        return copy;
      }).toList();

      return jsonEncode({
        'exported_at': DateTime.now().toIso8601String(),
        'count': exportData.length,
        'users': exportData,
      });
    } catch (e) {
      print('❌ Error exporting users: $e');
      return '{"error": "$e"}';
    }
  }

  /// تحديث بيانات مستخدم مع تسجيل
  Future<bool> updateUserWithLog(
    String uid,
    Map<String, dynamic> updates,
    AuditAction action,
    String description,
  ) async {
    try {
      // Get old data
      final oldDoc = await _firestore.collection('users').doc(uid).get();
      final oldData = oldDoc.data();

      // Update
      await _firestore.collection('users').doc(uid).update(updates);

      // Log
      await logAction(
        action: action,
        description: description,
        oldData: oldData,
        newData: updates,
        targetId: uid,
        targetType: 'user',
      );

      return true;
    } catch (e) {
      print('❌ Error updating user: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🧩 ENHANCED PUZZLE MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// جلب الألغاز مع فلترة متقدمة
  Future<List<Map<String, dynamic>>> getPuzzlesWithFilters({
    int limit = 50,
    int offset = 0,
    String? searchQuery,
    String? language,
    String? type,
    String? difficulty,
    bool? isActive, // ⚠️ This parameter is fine, but we map it to 'is_active' in query
    bool? isDuplicate,
    String? sortBy = 'created_at',
    bool descending = true,
  }) async {
    try {
      // 🏰 Switch Collection & Filter Logic
      // If difficulty is 'expert', we ONLY fetch from expert_puzzles.
      // Otherwise, we fetch from 'puzzles' AND 'expert_puzzles' (Merge View)
      
      List<String> targetCollections = ['puzzles', 'expert_puzzles'];
      String? searchDiff = difficulty;

      if (difficulty == 'expert') {
        targetCollections = ['expert_puzzles'];
        searchDiff = null; 
      }
      
      List<DocumentSnapshot> allDocs = [];
      
      // Increase limit to cover offset for simple client-side pagination
      // This is not efficient for huge offsets but acceptable for Admin Panel
      final int fetchLimit = (limit + offset + 20); 

      for (final collection in targetCollections) {
          try {
            Query query = _firestore.collection(collection);

            if (language != null) query = query.where('language', isEqualTo: language);
            if (type != null) query = query.where('type', isEqualTo: type);
            if (searchDiff != null) query = query.where('difficulty', isEqualTo: searchDiff);
            if (isActive != null) query = query.where('is_active', isEqualTo: isActive);
            if (isDuplicate != null) query = query.where('is_duplicate', isEqualTo: isDuplicate);

            if (sortBy == 'created_at') {
               query = query.orderBy('created_at', descending: descending);
            } else if (sortBy == 'usage_count') {
               query = query.orderBy('usage_count', descending: descending);
            }
            
            final snapshot = await query.limit(fetchLimit).get();
            allDocs.addAll(snapshot.docs);
          } catch (e) {
            print('⚠️ Error fetching from $collection: $e');
          }
      }
      
      // 🧬 Client-side Merge & Sort
      allDocs.sort((a, b) {
        final aData = a.data() as Map<String, dynamic>;
        final bData = b.data() as Map<String, dynamic>;
        
        final aVal = aData[sortBy];
        final bVal = bData[sortBy];
        
        if (aVal == null && bVal == null) return 0;
        if (aVal == null) return descending ? 1 : -1;
        if (bVal == null) return descending ? -1 : 1;
        
        int cmp = 0;
        if (aVal is Timestamp && bVal is Timestamp) {
            cmp = aVal.compareTo(bVal);
        } else if (aVal is num && bVal is num) {
            cmp = aVal.compareTo(bVal);
        } else {
             cmp = aVal.toString().compareTo(bVal.toString());
        }
        
        return descending ? -cmp : cmp;
      });

      var puzzles = allDocs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        // 🏰 Inject collection name for bulk operations to know source
        data['collection'] = doc.reference.parent.path; 
        return data;
      }).toList();

      // 🔍 Enhanced Hybrid Search
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final lowerQuery = searchQuery.toLowerCase();
        puzzles = puzzles.where((puzzle) {
          final word = (puzzle['word'] ?? '').toString().toLowerCase();
          final hint = (puzzle['hint'] ?? '').toString().toLowerCase();
          final id = puzzle['id'].toString().toLowerCase();
          
          // Check target_words for Word Builder
          bool targetWordsMatch = false;
          if (puzzle['target_words'] is List) {
            targetWordsMatch = (puzzle['target_words'] as List).any(
              (w) => w.toString().toLowerCase().contains(lowerQuery)
            );
          }
          
          return word.contains(lowerQuery) || 
                 hint.contains(lowerQuery) || 
                 id.contains(lowerQuery) ||
                 targetWordsMatch;
        }).toList();
      }

      // Apply Offset & Limit
      if (offset > 0) {
        if (offset < puzzles.length) {
          puzzles = puzzles.skip(offset).toList();
        } else {
          return [];
        }
      }
      
      if (puzzles.length > limit) {
        puzzles = puzzles.take(limit).toList();
      }

      return puzzles;
    } catch (e) {
      print('❌ Critical error in getPuzzlesWithFilters: $e');
      return [];
    }
  }

  /// جلب إحصائيات مفصلة للألغاز للوحة التحكم
  Future<Map<String, dynamic>> getDetailedPuzzleStats() async {
    try {
      final snapshot = await _firestore.collection('puzzles').get();
      final docs = snapshot.docs;
      
      int active = 0;
      int inactive = 0;
      Map<String, int> byType = {};
      Map<String, int> byDifficulty = {};
      Map<String, int> byLanguage = {};
      int totalUsage = 0;

      for (var doc in docs) {
        final data = doc.data();
        final isActive = data['is_active'] ?? true;
        if (isActive) active++; else inactive++;
        
        final type = data['type'] ?? 'unknown';
        byType[type] = (byType[type] ?? 0) + 1;
        
        final diff = data['difficulty'] ?? 'unknown';
        byDifficulty[diff] = (byDifficulty[diff] ?? 0) + 1;
        
        final lang = data['language'] ?? 'unknown';
        byLanguage[lang] = (byLanguage[lang] ?? 0) + 1;
        
        totalUsage += (data['usage_count'] as int?) ?? 0;
      }

      return {
        'total': docs.length,
        'active': active,
        'inactive': inactive,
        'by_type': byType,
        'by_difficulty': byDifficulty,
        'by_language': byLanguage,
        'total_usage': totalUsage,
        'average_usage': docs.isNotEmpty ? totalUsage / docs.length : 0.0,
      };
    } catch (e) {
      print('❌ Error getting detailed puzzle stats: $e');
      return {};
    }
  }

  /// الحصول على عدد الألغاز لفلتر معين (مفيد للأوفست الدائري)
  Future<int> countPuzzles({String? language, String? type, String? difficulty}) async {
    try {
      // 🏰 Switch Collection & Filter Logic (Merge Counts)
      List<String> targetCollections = ['puzzles', 'expert_puzzles'];
      String? searchDiff = difficulty;

      if (difficulty == 'expert') {
        targetCollections = ['expert_puzzles'];
        searchDiff = null; 
      }
      
      int totalCount = 0;
      
      for (final collection in targetCollections) {
          Query query = _firestore.collection(collection).where('is_active', isEqualTo: true);
          if (language != null) query = query.where('language', isEqualTo: language);
          if (type != null) query = query.where('type', isEqualTo: type);
          if (searchDiff != null) query = query.where('difficulty', isEqualTo: searchDiff);
          
          final snapshot = await query.count().get();
          totalCount += (snapshot.count ?? 0);
      }
      
      return totalCount;
    } catch (e) {
      print('❌ Error counting puzzles: $e');
      return 0;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ⚙️ CONFIG SEEDING & VERIFICATION
  // ═══════════════════════════════════════════════════════════════

  /// التحقق من إعدادات نمط "Word Builder" وبذر القيم الناقصة
  Future<bool> verifyAndSeedWordBuilderConfig() async {
    try {
      final docRef = _firestore
          .collection('config')
          .doc('game')
          .collection('game_modes')
          .doc('word_builder');

      final doc = await docRef.get();
      
      final Map<String, dynamic> defaultSettings = {
        'hint_penalty_points': 5,
        'no_hint_bonus_points': 20,
        'bonus_word_reward': 2,
        'diagonal_bonus_points': 10,
        'points_per_word': 10,
      };

      if (!doc.exists) {
        print('🌱 Seeding Word Builder config for the first time...');
        await docRef.set({
          'type': 'word_builder',
          'name': 'Word Builder',
          'description': 'Connect letters to form words',
          'settings': defaultSettings,
          'updated_at': Timestamp.now(),
        });
        return true;
      }

      final data = doc.data() as Map<String, dynamic>;
      final currentSettings = data['settings'] as Map<String, dynamic>? ?? {};
      
      bool needsUpdate = false;
      final Map<String, dynamic> updatedSettings = Map<String, dynamic>.from(currentSettings);

      for (var key in defaultSettings.keys) {
        if (!currentSettings.containsKey(key)) {
          updatedSettings[key] = defaultSettings[key];
          needsUpdate = true;
        }
      }

      if (needsUpdate) {
        print('🌱 Updating Word Builder config with missing keys...');
        await docRef.set({
          'settings': updatedSettings,
          'updated_at': Timestamp.now(),
        }, SetOptions(merge: true));
        
        await logAction(
          action: AuditAction.configUpdated,
          description: 'تم تحديث إعدادات Word Builder ببذر القيم المفقودة',
          newData: updatedSettings,
          targetId: 'word_builder',
          targetType: 'config',
        );
      }

      return needsUpdate;
    } catch (e) {
      print('❌ Error verifying/seeding Word Builder config: $e');
      return false;
    }
  }

  /// تحديث جماعي لحالة الألغاز
  /// تحديث جماعي لحالة الألغاز
  Future<int> bulkUpdatePuzzles(List<Map<String, dynamic>> puzzles, Map<String, dynamic> updates) async {
    try {
      final batch = _firestore.batch();
      for (var puzzle in puzzles) {
        final id = puzzle['id'];
        final difficulty = puzzle['difficulty'];
        
        // 🏰 Determine collection: Priority to injected 'collection' field, fallback to difficulty check
        String collection;
        if (puzzle.containsKey('collection') && puzzle['collection'] != null) {
             collection = puzzle['collection'];
        } else {
             // Fallback logic
             collection = (difficulty == 'expert') ? 'expert_puzzles' : 'puzzles';
        }
            
        final ref = _firestore.collection(collection).doc(id);
        batch.update(ref, {...updates, 'updated_at': Timestamp.now()});
      }
      await batch.commit();
      
      await logAction(
        action: AuditAction.puzzleUpdated,
        description: 'تحديث جماعي لـ ${puzzles.length} لغز',
        newData: updates,
        targetType: 'puzzles_bulk',
      );
      
      return puzzles.length;
    } catch (e) {
      print('❌ Error bulk updating puzzles: $e');
      return 0;
    }
  }

  /// حذف جماعي للألغاز
  Future<int> bulkDeletePuzzles(List<Map<String, dynamic>> puzzles) async {
    try {
      final batch = _firestore.batch();
      for (var puzzle in puzzles) {
        final id = puzzle['id'];
        final difficulty = puzzle['difficulty'];
        
        // 🏰 Determine collection: Priority to injected 'collection' field
        String collection;
        if (puzzle.containsKey('collection') && puzzle['collection'] != null) {
             collection = puzzle['collection'];
        } else {
             collection = (difficulty == 'expert') ? 'expert_puzzles' : 'puzzles';
        }
        
        final ref = _firestore.collection(collection).doc(id);
        batch.delete(ref);
      }
      await batch.commit();
      
      await logAction(
        action: AuditAction.puzzleDeleted,
        description: 'حذف جماعي لـ ${puzzles.length} لغز',
        targetType: 'puzzles_bulk',
      );
      
      return puzzles.length;
    } catch (e) {
      print('❌ Error bulk deleting puzzles: $e');
      return 0;
    }
  }

  /// استيراد ألغاز من JSON
  Future<Map<String, int>> importPuzzlesFromJson(String jsonData, {String collection = 'puzzles'}) async {
    int success = 0;
    int duplicates = 0;
    int errors = 0;

    try {
      final data = jsonDecode(jsonData);
      final puzzles = data['puzzles'] as List<dynamic>? ?? data as List<dynamic>;

      for (var puzzle in puzzles) {
        try {
          final puzzleMap = puzzle as Map<String, dynamic>;

          // Handle Word Builder Grid (Flatten nested arrays if present)
          if (puzzleMap['grid'] is List) {
            final gridList = puzzleMap['grid'] as List;
            if (gridList.isNotEmpty && gridList.first is List) {
              // Convert nested ["a","b"] to ["ab"]
              puzzleMap['grid'] = gridList.map((row) {
                if (row is List) return row.join('');
                return row.toString();
              }).toList();
            }
          }

          // Auto-detect type if missing or ensure it matches content
          if (puzzleMap['grid'] != null && puzzleMap['type'] != 'word_builder') {
             puzzleMap['type'] = 'word_builder';
          }

          // Ensure hash exists - generate from content if missing
          // This prevents comparing NULL hashes which causes "Always Duplicate" bug
          if (puzzleMap['hash'] == null || puzzleMap['hash'].toString().isEmpty) {
            final word = puzzleMap['word']?.toString().toLowerCase() ?? '';
            final lang = puzzleMap['language']?.toString().toLowerCase() ?? 'ar';
            final type = puzzleMap['type']?.toString().toLowerCase() ?? 'anagram';
            puzzleMap['hash'] = '${word}_${lang}_${type}';
          }

          // 🌐 LANGUAGE FIX: Ensure every puzzle has a language
          if (puzzleMap['language'] == null || puzzleMap['language'].toString().isEmpty) {
            // Default to 'ar' (Arabic) as the game is primarily Arabic
            puzzleMap['language'] = 'ar';
            print('🌐 Auto-assigned Arabic language to puzzle: ${puzzleMap['word']}');
          }

          // Check for duplicate using the verified hash
          final existingQuery = await _firestore
              .collection(collection)
              .where('hash', isEqualTo: puzzleMap['hash'])
              .limit(1)
              .get();

          bool isDuplicate = existingQuery.docs.isNotEmpty;
          if (isDuplicate) {
             duplicates++;
          }

          // Add puzzle
          puzzleMap['created_at'] = Timestamp.now();
          puzzleMap['is_active'] = false; // Always inactive on import
          puzzleMap['is_duplicate'] = isDuplicate; // Mark if duplicate
          puzzleMap['usage_count'] = 0;

          await _firestore.collection(collection).add(puzzleMap);
          success++;
        } catch (e) {
          errors++;
          print('❌ Error importing puzzle: $e');
        }
      }

      // Log action
      await logAction(
        action: AuditAction.puzzlesBulkImported,
        description:
            'تم استيراد ألغاز: نجح $success، مكرر $duplicates، أخطاء $errors',
        newData: {
          'success': success,
          'duplicates': duplicates,
          'errors': errors,
        },
      );
    } catch (e) {
      print('❌ Error parsing JSON: $e');
      errors++;
    }

    return {
      'success': success,
      'duplicates': duplicates,
      'errors': errors,
    };
  }

  Future<String> exportPuzzlesToJson({
    String? language,
    String? type,
    String? difficulty,
    List<String>? puzzleIds,
    int limit = 1000,
  }) async {
    try {
      List<Map<String, dynamic>> puzzles;

      if (puzzleIds != null && puzzleIds.isNotEmpty) {
        // Fetch specific IDs by batches (Firestore handles IN queries up to 30 items, for simplicity we fetch all)
        final snapshots = await Future.wait(
          puzzleIds.map((id) => _firestore.collection('puzzles').doc(id).get())
        );
        puzzles = snapshots
            .where((doc) => doc.exists)
            .map((doc) => {...doc.data()!, 'id': doc.id})
            .toList();
      } else {
        puzzles = await getPuzzlesWithFilters(
          language: language,
          type: type,
          difficulty: difficulty,
          limit: limit,
        );
      }

      return jsonEncode({
        'exported_at': DateTime.now().toIso8601String(),
        'count': puzzles.length,
        'puzzles': puzzles,
      });
    } catch (e) {
      print('❌ Error exporting puzzles: $e');
      return '{"error": "$e"}';
    }
  }

  /// جلب نموذج استيراد الألغاز (Anagram)
  Future<Map<String, dynamic>> getImportTemplate() async {
    try {
      final doc = await _firestore.collection('config').doc('import_templates').get();
      if (doc.exists && doc.data() != null && doc.data()!.containsKey('anagram')) {
        return doc.data()!['anagram'];
      }
    } catch (e) {
      print('❌ Error getting import template: $e');
    }

    // Default Anagram template
    return {
      "puzzles": [
        {
          "word": "APPLE",
          "hint": "A fruit",
          "language": "en",
          "difficulty": "easy",
          "type": "anagram",
          "hash": "apple_en_anagram"
        }
      ]
    };
  }

  /// جلب نموذج استيراد ألغاز بناء الكلمات (Word Builder)
  Future<Map<String, dynamic>> getWordBuilderImportTemplate() async {
    try {
      final doc = await _firestore.collection('config').doc('import_templates').get();
      if (doc.exists && doc.data() != null && doc.data()!.containsKey('word_builder')) {
        return doc.data()!['word_builder'];
      }
    } catch (e) {
      print('❌ Error getting word builder template: $e');
    }

    // Default Word Builder template
    return {
      "puzzles": [
        {
          "word": "مدرسة",
          "hint": "مكان لطلب العلم والتعليم",
          "language": "ar",
          "difficulty": "medium",
          "type": "word_builder",
          "target_words": ["مدرسة", "درس", "رسم", "دم", "سرة", "مدرس"],
          "letters": ["م", "د", "ر", "س", "ة"],
          "hash": "madrasa_ar_word_builder"
        }
      ]
    };
  }

  /// حفظ نموذج استيراد الألغاز بنوع محدد
  Future<bool> savePuzzleImportTemplate(Map<String, dynamic> template, String type) async {
    try {
      // Validate type
      if (type != 'anagram' && type != 'word_builder') {
        print('❌ Invalid template type: $type');
        return false;
      }

      await _firestore.collection('config').doc('import_templates').set({
        type: template,
        'updated_at': Timestamp.now(),
      }, SetOptions(merge: true));
      
      await logAction(
        action: AuditAction.settingsUpdated,
        description: 'تم تحديث نموذج استيراد الألغاز ($type)',
      );
      return true;
    } catch (e) {
      print('❌ Error saving import template: $e');
      return false;
    }
  }

  /// تحديث بيانات لغز مع تسجيل العملية في سجل التدقيق
  Future<bool> updatePuzzleWithLog(
    String puzzleId,
    Map<String, dynamic> updates,
    AuditAction action,
    String description, {
    String collection = 'puzzles',
  }) async {
    try {
      final docRef = _firestore.collection(collection).doc(puzzleId);
      final doc = await docRef.get();
      
      if (!doc.exists) return false;
      
      final oldData = doc.data() as Map<String, dynamic>;
      
      await docRef.update(updates);
      
      await logAction(
        action: action,
        description: description,
        oldData: oldData,
        newData: updates,
        targetId: puzzleId,
        targetType: 'puzzle',
      );
      
      return true;
    } catch (e) {
      print('❌ Error updating puzzle: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🏷️ SHOP OFFERS MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// جلب العروض
  Future<List<ShopOffer>> getOffers({bool activeOnly = false}) async {
    try {
      Query query = _firestore
          .collection('shop_offers')
          .orderBy('created_at', descending: true);

      if (activeOnly) {
        query = query.where('is_active', isEqualTo: true);
      }

      final snapshot = await query.get();

      return snapshot.docs.map((doc) => ShopOffer.fromFirestore(doc)).toList();
    } catch (e) {
      print('❌ Error getting offers: $e');
      return [];
    }
  }

  /// إنشاء عرض جديد
  Future<bool> createOffer(ShopOffer offer) async {
    try {
      await _firestore.collection('shop_offers').add(offer.toMap());

      await logAction(
        action: AuditAction.offerCreated,
        description: 'تم إنشاء عرض جديد: ${offer.title}',
        newData: offer.toMap(),
      );

      return true;
    } catch (e) {
      print('❌ Error creating offer: $e');
      return false;
    }
  }

  /// تحديث عرض
  Future<bool> updateOffer(String offerId, Map<String, dynamic> updates) async {
    try {
      final oldDoc =
          await _firestore.collection('shop_offers').doc(offerId).get();

      await _firestore.collection('shop_offers').doc(offerId).update(updates);

      await logAction(
        action: AuditAction.offerUpdated,
        description: 'تم تحديث العرض: $offerId',
        oldData: oldDoc.data(),
        newData: updates,
        targetId: offerId,
        targetType: 'offer',
      );

      return true;
    } catch (e) {
      print('❌ Error updating offer: $e');
      return false;
    }
  }

  /// حذف عرض
  Future<bool> deleteOffer(String offerId) async {
    try {
      final oldDoc =
          await _firestore.collection('shop_offers').doc(offerId).get();

      await _firestore.collection('shop_offers').doc(offerId).delete();

      await logAction(
        action: AuditAction.offerDeleted,
        description: 'تم حذف العرض: $offerId',
        oldData: oldDoc.data(),
        targetId: offerId,
        targetType: 'offer',
      );

      return true;
    } catch (e) {
      print('❌ Error deleting offer: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🔔 NOTIFICATION MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// إنشاء إشعار
  Future<bool> createNotification(AdminNotification notification) async {
    try {
      // Save notification to Firestore
      final docRef = await _firestore.collection('admin_notifications').add(notification.toMap());
      
      int sentCount = 0;
      bool sendSuccess = false;

      // Send actual push notification
      if (notification.targetUserIds != null && notification.targetUserIds!.isNotEmpty) {
        // Send to specific users
        sentCount = await _sendToSpecificUsers(notification);
        sendSuccess = sentCount > 0;
      } else {
        // Send to all users via topic
        sendSuccess = await _sendToTopic(notification, 'all_users');
        if (sendSuccess) {
          // Get approximate user count
          final usersCount = await _firestore.collection('users').count().get();
          sentCount = usersCount.count ?? 0;
        }
      }

      // Update notification status
      await docRef.update({
        'is_sent': sendSuccess,
        'sent_at': FieldValue.serverTimestamp(),
        'sent_count': sentCount,
      });

      await logAction(
        action: AuditAction.notificationSent,
        description: 'تم إرسال إشعار: ${notification.title} (${sendSuccess ? "نجح" : "فشل"})',
        newData: {...notification.toMap(), 'sent_count': sentCount},
      );

      return sendSuccess;
    } catch (e) {
      print('❌ Error creating notification: $e');
      return false;
    }
  }

  /// جلب FCM Config من Firestore
  Future<Map<String, dynamic>?> _getFcmConfig() async {
    if (_cachedFcmConfig != null) return _cachedFcmConfig;
    
    try {
      final configDoc = await _firestore.collection('config').doc('fcm').get();
      if (configDoc.exists) {
        _cachedFcmConfig = configDoc.data();
        return _cachedFcmConfig;
      }
    } catch (e) {
      print('❌ Error getting FCM config: $e');
    }
    return null;
  }

  /// حفظ FCM Service Account JSON
  Future<bool> saveFcmServiceAccount(Map<String, dynamic> serviceAccount) async {
    try {
      await _firestore.collection('config').doc('fcm').set({
        'service_account': serviceAccount,
        'project_id': serviceAccount['project_id'],
        'updated_at': FieldValue.serverTimestamp(),
        'api_version': 'v1',
      });
      _cachedFcmConfig = {
        'service_account': serviceAccount,
        'project_id': serviceAccount['project_id'],
        'api_version': 'v1',
      };
      _cachedAccessToken = null; // Reset token
      return true;
    } catch (e) {
      print('❌ Error saving FCM config: $e');
      return false;
    }
  }

  /// حفظ FCM Server Key (Legacy API)
  Future<bool> saveFcmServerKey(String key) async {
    try {
      await _firestore.collection('config').doc('fcm').set({
        'server_key': key,
        'updated_at': FieldValue.serverTimestamp(),
        'api_version': 'legacy',
      });
      _cachedFcmConfig = {'server_key': key, 'api_version': 'legacy'};
      return true;
    } catch (e) {
      print('❌ Error saving FCM key: $e');
      return false;
    }
  }

  /// الحصول على Access Token لـ FCM V1 API
  Future<String?> _getAccessToken() async {
    // Check if we have a valid cached token
    if (_cachedAccessToken != null && _tokenExpiry != null) {
      if (DateTime.now().isBefore(_tokenExpiry!.subtract(const Duration(minutes: 5)))) {
        return _cachedAccessToken;
      }
    }

    final config = await _getFcmConfig();
    if (config == null) return null;

    final serviceAccount = config['service_account'] as Map<String, dynamic>?;
    if (serviceAccount == null) return null;

    try {
      // Create ServiceAccountCredentials from the stored JSON
      final credentials = ServiceAccountCredentials.fromJson(serviceAccount);
      
      // Get authenticated HTTP client
      final httpClient = http.Client();
      final accessCredentials = await obtainAccessCredentialsViaServiceAccount(
        credentials,
        ['https://www.googleapis.com/auth/firebase.messaging'],
        httpClient,
      );
      
      httpClient.close();
      
      // Cache the token
      _cachedAccessToken = accessCredentials.accessToken.data;
      _tokenExpiry = accessCredentials.accessToken.expiry;
      
      print('✅ FCM V1 Access Token obtained successfully');
      return _cachedAccessToken;
    } catch (e) {
      print('❌ Error getting access token: $e');
      return null;
    }
  }
  
  /// الحصول على Project ID
  Future<String?> _getProjectId() async {
    final config = await _getFcmConfig();
    return config?['project_id'] as String?;
  }

  /// إرسال إشعار لمستخدمين محددين
  Future<int> _sendToSpecificUsers(AdminNotification notification) async {
    final config = await _getFcmConfig();
    if (config == null) {
      print('⚠️ FCM not configured');
      return 0;
    }

    // Try FCM V1 API first
    final accessToken = await _getAccessToken();
    final projectId = await _getProjectId();
    
    // Fallback to legacy API
    final serverKey = config['server_key'] as String?;
    
    if (accessToken == null && (serverKey == null || serverKey.isEmpty)) {
      print('⚠️ FCM not configured - notifications saved but not sent');
      print('💡 To send push notifications, add Service Account JSON or Server Key in Settings');
      return 0;
    }

    int sentCount = 0;
    
    for (final userId in notification.targetUserIds!) {
      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final fcmToken = userDoc.data()?['fcm_token'];
          if (fcmToken != null && fcmToken.isNotEmpty) {
            bool success = false;
            
            // Try V1 API first
            if (accessToken != null && projectId != null) {
              success = await _sendFcmV1Message(
                accessToken: accessToken,
                projectId: projectId,
                token: fcmToken,
                title: notification.titleAr.isNotEmpty ? notification.titleAr : notification.title,
                body: notification.bodyAr.isNotEmpty ? notification.bodyAr : notification.body,
                data: notification.data,
              );
            }
            
            // Fallback to legacy API
            if (!success && serverKey != null && serverKey.isNotEmpty) {
              success = await _sendFcmLegacyMessage(
                serverKey: serverKey,
                token: fcmToken,
                title: notification.titleAr.isNotEmpty ? notification.titleAr : notification.title,
                body: notification.bodyAr.isNotEmpty ? notification.bodyAr : notification.body,
                data: notification.data,
              );
            }
            
            if (success) sentCount++;
          }
        }
      } catch (e) {
        print('❌ Error sending to user $userId: $e');
      }
    }
    
    return sentCount;
  }

  /// إرسال إشعار عبر topic
  Future<bool> _sendToTopic(AdminNotification notification, String topic) async {
    final config = await _getFcmConfig();
    if (config == null) {
      print('⚠️ FCM not configured');
      return false;
    }

    // Try FCM V1 API first
    final accessToken = await _getAccessToken();
    final projectId = await _getProjectId();
    
    // Fallback to legacy API
    final serverKey = config['server_key'] as String?;
    
    if (accessToken == null && (serverKey == null || serverKey.isEmpty)) {
      print('⚠️ FCM not configured');
      print('💡 Notification saved. To send push notifications:');
      print('   Add Service Account JSON or Server Key in Admin Panel > Settings');
      return false;
    }

    try {
      // Try V1 API first
      if (accessToken != null && projectId != null) {
        final success = await _sendFcmV1ToTopic(
          accessToken: accessToken,
          projectId: projectId,
          topic: topic,
          title: notification.titleAr.isNotEmpty ? notification.titleAr : notification.title,
          body: notification.bodyAr.isNotEmpty ? notification.bodyAr : notification.body,
          data: notification.data,
        );
        if (success) return true;
      }
      
      // Fallback to legacy API
      if (serverKey != null && serverKey.isNotEmpty) {
        final response = await http.post(
          Uri.parse('https://fcm.googleapis.com/fcm/send'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'key=$serverKey',
          },
          body: jsonEncode({
            'to': '/topics/$topic',
            'notification': {
              'title': notification.titleAr.isNotEmpty ? notification.titleAr : notification.title,
              'body': notification.bodyAr.isNotEmpty ? notification.bodyAr : notification.body,
              'sound': 'default',
            },
            'data': notification.data ?? {},
            'priority': 'high',
          }),
        );

        print('📨 FCM Legacy Topic Response: ${response.statusCode}');
        if (response.statusCode != 200) {
          print('📨 FCM Response Body: ${response.body}');
        }
        return response.statusCode == 200;
      }
      
      return false;
    } catch (e) {
      print('❌ Error sending to topic: $e');
      return false;
    }
  }

  /// إرسال رسالة FCM V1 API لمستخدم محدد
  Future<bool> _sendFcmV1Message({
    required String accessToken,
    required String projectId,
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/$projectId/messages:send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'message': {
            'token': token,
            'notification': {
              'title': title,
              'body': body,
            },
            'data': data?.map((k, v) => MapEntry(k, v.toString())) ?? {},
            'android': {
              'priority': 'high',
              'notification': {
                'sound': 'default',
                'channel_id': 'smart_words_general',
              },
            },
          },
        }),
      );

      print('📨 FCM V1 Response: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('📨 FCM V1 Response Body: ${response.body}');
      }
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error sending FCM V1 message: $e');
      return false;
    }
  }

  /// إرسال رسالة FCM V1 API لـ topic
  Future<bool> _sendFcmV1ToTopic({
    required String accessToken,
    required String projectId,
    required String topic,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://fcm.googleapis.com/v1/projects/$projectId/messages:send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          'message': {
            'topic': topic,
            'notification': {
              'title': title,
              'body': body,
            },
            'data': data?.map((k, v) => MapEntry(k, v.toString())) ?? {},
            'android': {
              'priority': 'high',
              'notification': {
                'sound': 'default',
                'channel_id': 'smart_words_general',
              },
            },
          },
        }),
      );

      print('📨 FCM V1 Topic Response: ${response.statusCode}');
      if (response.statusCode != 200) {
        print('📨 FCM V1 Response Body: ${response.body}');
      }
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error sending FCM V1 to topic: $e');
      return false;
    }
  }

  /// إرسال رسالة FCM Legacy API
  Future<bool> _sendFcmLegacyMessage({
    required String serverKey,
    required String token,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('https://fcm.googleapis.com/fcm/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'key=$serverKey',
        },
        body: jsonEncode({
          'to': token,
          'notification': {
            'title': title,
            'body': body,
            'sound': 'default',
          },
          'data': data ?? {},
          'priority': 'high',
        }),
      );

      print('📨 FCM Legacy Response: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error sending FCM legacy message: $e');
      return false;
    }
  }

  /// التحقق من حالة إعداد FCM
  Future<Map<String, dynamic>> getFcmStatus() async {
    final config = await _getFcmConfig();
    if (config == null) {
      return {
        'configured': false,
        'message': 'FCM غير مُعد. أضف Service Account JSON من الإعدادات.',
      };
    }

    final hasServerKey = config['server_key'] != null && (config['server_key'] as String).isNotEmpty;
    final hasServiceAccount = config['service_account'] != null;
    
    // Test if we can get an access token (V1 API)
    bool v1Working = false;
    if (hasServiceAccount) {
      final token = await _getAccessToken();
      v1Working = token != null;
    }

    return {
      'configured': hasServerKey || hasServiceAccount,
      'has_server_key': hasServerKey,
      'has_service_account': hasServiceAccount,
      'v1_working': v1Working,
      'api_version': config['api_version'] ?? 'unknown',
      'project_id': config['project_id'],
      'message': v1Working 
          ? '✅ FCM V1 API جاهز للإرسال'
          : hasServiceAccount 
              ? '⚠️ Service Account موجود - جاري التحقق...'
              : hasServerKey 
                  ? '✅ FCM Legacy API جاهز'
                  : '❌ FCM غير مُعد',
    };
  }

  /// جلب الإشعارات
  Future<List<AdminNotification>> getNotifications({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('admin_notifications')
          .orderBy('created_at', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => AdminNotification.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting notifications: $e');
      return [];
    }
  }

  /// حذف إشعار
  Future<bool> deleteNotification(String notificationId) async {
    try {
      final docRef = _firestore.collection('admin_notifications').doc(notificationId);
      final doc = await docRef.get();
      
      if (!doc.exists) return false;
      
      final oldData = doc.data();
      await docRef.delete();
      
      await logAction(
        action: AuditAction.notificationSent, // Using existing action type
        description: 'تم حذف إشعار: ${oldData?['title'] ?? notificationId}',
        oldData: oldData,
        targetId: notificationId,
        targetType: 'notification',
      );
      
      print('✅ Notification deleted: $notificationId');
      return true;
    } catch (e) {
      print('❌ Error deleting notification: $e');
      return false;
    }
  }

  /// إعادة إرسال إشعار
  Future<bool> resendNotification(String notificationId) async {
    try {
      final docRef = _firestore.collection('admin_notifications').doc(notificationId);
      final doc = await docRef.get();
      
      if (!doc.exists) return false;
      
      final notification = AdminNotification.fromFirestore(doc);
      
      int sentCount = 0;
      bool sendSuccess = false;

      if (notification.targetUserIds != null && notification.targetUserIds!.isNotEmpty) {
        sentCount = await _sendToSpecificUsers(notification);
        sendSuccess = sentCount > 0;
      } else {
        // Send to all users via topic
        sendSuccess = await _sendToTopic(notification, 'all_users');
        if (sendSuccess) {
          // Get approximate user count
          final usersCount = await _firestore.collection('users').count().get();
          sentCount = usersCount.count ?? 0;
        }
      }

      // Update notification status
      await docRef.update({
        'is_sent': sendSuccess,
        'sent_at': FieldValue.serverTimestamp(),
        'sent_count': sentCount,
      });

      await logAction(
        action: AuditAction.notificationSent,
        description: 'تم إعادة إرسال إشعار: ${notification.title} (${sendSuccess ? "نجح" : "فشل"})',
        newData: {...notification.toMap(), 'sent_count': sentCount, 'resent': true},
        targetId: notificationId,
        targetType: 'notification',
      );

      print('✅ Notification resent: $notificationId (success: $sendSuccess)');
      return sendSuccess;
    } catch (e) {
      print('❌ Error resending notification: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🧹 MAINTENANCE UTILITIES
  // ═══════════════════════════════════════════════════════════════

  /// إصلاح حقول اللغة المفقودة في الألغاز (إضافة 'ar' لكل لغز بدون لغة)
  Future<int> fixMissingLanguageFields() async {
    try {
      print('🧹 Starting language repair process...');
      
      // 1. Get all puzzles (no WHERE language filter here to find missing ones)
      final snapshot = await _firestore.collection('puzzles').get();
      final docs = snapshot.docs;
      
      int fixedCount = 0;
      final batch = _firestore.batch();
      
      for (var doc in docs) {
        final data = doc.data();
        final lang = data['language'];
        
        // If language is missing, null, or not 'ar'/'en' (just in case)
        if (lang == null || lang.toString().isEmpty) {
          batch.update(doc.reference, {
            'language': 'ar',
            'updated_at': FieldValue.serverTimestamp(),
          });
          fixedCount++;
          
          // Commit batch every 400 docs to avoid Firestore limits
          if (fixedCount % 400 == 0) {
            await batch.commit();
            print('💾 Batch committed ($fixedCount/500)');
          }
        }
      }
      
      if (fixedCount % 400 != 0) {
        await batch.commit();
      }
      
      await logAction(
        action: AuditAction.settingsUpdated,
        description: 'تم إصلاح حقول اللغة لـ $fixedCount لغز (تحويلها للغة العربية)',
        newData: {'fixed_count': fixedCount},
        targetType: 'maintenance',
      );
      
      print('✅ Language repair completed. Fixed $fixedCount puzzles.');
      return fixedCount;
    } catch (e) {
      print('❌ Error fixing language fields: $e');
      return -1;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🔐 ADMIN AUTH
  // ═══════════════════════════════════════════════════════════════

  /// تسجيل دخول أدمن
  Future<bool> recordAdminLogin() async {
    return await logAction(
      action: AuditAction.adminLogin,
      description: 'تسجيل دخول إلى لوحة الأدمن',
    );
  }

  /// تسجيل خروج أدمن
  Future<bool> recordAdminLogout() async {
    return await logAction(
      action: AuditAction.adminLogout,
      description: 'تسجيل خروج من لوحة الأدمن',
    );
  }

  /// التحقق من صلاحيات الأدمن
  Future<bool> isCurrentUserAdmin() async {
    final user = FirebaseService().getCurrentUser();
    if (user == null) return false;

    try {
      // Check user document for admin role
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final role = userDoc.data()!['role'] as String?;
        if (role == 'admin') return true;
      }

      // Check admin emails list
      if (user.email != null) {
        final adminsDoc =
            await _firestore.collection('config').doc('admins').get();
        if (adminsDoc.exists && adminsDoc.data() != null) {
          final emails = List<String>.from(adminsDoc.data()!['emails'] ?? []);
          return emails.contains(user.email!.toLowerCase());
        }
      }

      return false;
    } catch (e) {
      print('❌ Error checking admin: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 QUICK STATS
  // ═══════════════════════════════════════════════════════════════

  Future<int> getTotalUsersCount() async {
    try {
      final snapshot = await _firestore.collection('users').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getTotalPuzzlesCount() async {
    try {
      final snapshot = await _firestore.collection('puzzles').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<Map<String, dynamic>?> getGameConfig() async {
    try {
      final doc = await _firestore
          .collection(FirebaseConstants.collectionConfig)
          .doc(FirebaseConstants.docGameSettings)
          .get();
      
      final data = doc.data();
      if (data != null && data['game_settings'] != null) {
        final gs = data['game_settings'] as Map<String, dynamic>;
        
        // 1. Migration: Treat 'difficulty' as 'difficulty_settings'
        if (gs['difficulty_settings'] == null && gs['difficulty'] != null) {
          gs['difficulty_settings'] = gs['difficulty'];
        }

        // 2. Migration: Fetch game_modes from legacy if missing in unified location
        if (gs['game_modes'] == null) {
          final legacyModesSnapshot = await _firestore
              .collection('config')
              .doc('game')
              .collection('game_modes')
              .get();
          
          if (legacyModesSnapshot.docs.isNotEmpty) {
            final Map<String, dynamic> legacyModes = {};
            for (var doc in legacyModesSnapshot.docs) {
              legacyModes[doc.id] = doc.data();
            }
            gs['game_modes'] = legacyModes;
          }
        }
      }
      return data;
    } catch (e) {
      print('❌ Error getting game config: $e');
      return null;
    }
  }

  Future<bool> updateGameConfigWithLog(
    Map<String, dynamic> updates,
    String description,
  ) async {
    try {
      final docRef = _firestore
          .collection(FirebaseConstants.collectionConfig)
          .doc(FirebaseConstants.docGameSettings);
          
      final oldDoc = await docRef.get();
      final oldData = oldDoc.data();

      // 1. Expanded nested map logic
      final nestedUpdates = _expandMap(updates);

      // 2. Migration: If updating difficulty_settings, also cleanup 'difficulty' field if it exists
      if (nestedUpdates['game_settings']?['difficulty_settings'] != null) {
        nestedUpdates['game_settings.difficulty'] = FieldValue.delete();
      }

      // 3. Optional: Only delete old fields if specifically requested or if migrating
      // (Removed the automatic FieldValue.delete for keys with dots as it interferes with nested updates)


      if (oldDoc.exists) {
        // Use set with merge:true for nested object merging
        await docRef.set(nestedUpdates, SetOptions(merge: true));
      } else {
        await docRef.set(nestedUpdates);
      }

      await logAction(
        action: AuditAction.configUpdated,
        description: description,
        oldData: oldData,
        newData: updates,
        targetId: 'game',
        targetType: 'config',
      );

      return true;
    } catch (e) {
      print('❌ Error updating game config: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎮 GAME MODE SETTINGS MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Get game mode settings
  Future<Map<String, dynamic>?> getGameModeSettings(String gameMode) async {
    try {
      // 1. Try unified location first
      final config = await getGameConfig();
      if (config != null && config['game_settings']?['game_modes']?[gameMode] != null) {
        return config['game_settings']['game_modes'][gameMode];
      }

      // 2. Fallback to legacy
      final doc = await _firestore
          .collection('config')
          .doc('game')
          .collection('game_modes')
          .doc(gameMode)
          .get();
      return doc.data();
    } catch (e) {
      print('❌ Error getting game mode settings: $e');
      return null;
    }
  }

  /// Update game mode settings
  Future<bool> updateGameModeSettings(
    String gameMode,
    Map<String, dynamic> settings,
    String description,
  ) async {
    try {
      // Save directly to the unified game_settings document
      return await updateGameConfigWithLog(
        {'game_settings.game_modes.$gameMode': settings},
        description,
      );
    } catch (e) {
      print('❌ Error updating game mode settings: $e');
      return false;
    }
  }

  /// Get all game mode settings
  Future<Map<String, Map<String, dynamic>>> getAllGameModeSettings() async {
    try {
      // 1. Try unified first
      final config = await getGameConfig();
      if (config != null && config['game_settings']?['game_modes'] != null) {
        final modes = config['game_settings']['game_modes'] as Map<String, dynamic>;
        return modes.map((key, value) => MapEntry(key, Map<String, dynamic>.from(value)));
      }

      // 2. Fallback to legacy
      final snapshot = await _firestore
          .collection('config')
          .doc('game')
          .collection('game_modes')
          .get();

      final Map<String, Map<String, dynamic>> settings = {};
      for (var doc in snapshot.docs) {
        settings[doc.id] = doc.data();
      }
      return settings;
    } catch (e) {
      print('❌ Error getting all game mode settings: $e');
      return {};
    }
  }

  /// Save settings template
  Future<bool> saveSettingsTemplate(
    String templateId,
    Map<String, dynamic> template,
  ) async {
    try {
      await _firestore
          .collection('config')
          .doc('game')
          .collection('templates')
          .doc(templateId)
          .set(template);

      await logAction(
        action: AuditAction.configUpdated,
        description: 'تم حفظ قالب الإعدادات: $templateId',
        newData: template,
        targetId: templateId,
        targetType: 'settings_template',
      );

      return true;
    } catch (e) {
      print('❌ Error saving template: $e');
      return false;
    }
  }

  /// Get settings template
  Future<Map<String, dynamic>?> getSettingsTemplate(String templateId) async {
    try {
      final doc = await _firestore
          .collection('config')
          .doc('game')
          .collection('templates')
          .doc(templateId)
          .get();
      return doc.data();
    } catch (e) {
      print('❌ Error getting template: $e');
      return null;
    }
  }

  /// Get all settings templates
  Future<List<Map<String, dynamic>>> getAllSettingsTemplates() async {
    try {
      final snapshot = await _firestore
          .collection('config')
          .doc('game')
          .collection('templates')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting templates: $e');
      return [];
    }
  }

  /// Apply settings template
  Future<bool> applySettingsTemplate(
    String templateId,
    String description,
  ) async {
    try {
      final template = await getSettingsTemplate(templateId);
      if (template == null) return false;

      // Apply anagram settings
      if (template['anagram_settings'] != null) {
        await updateGameModeSettings(
          'anagram',
          template['anagram_settings'],
          'تطبيق قالب: $templateId - Anagram',
        );
      }

      // Apply word builder settings
      if (template['word_builder_settings'] != null) {
        await updateGameModeSettings(
          'word_builder',
          template['word_builder_settings'],
          'تطبيق قالب: $templateId - Word Builder',
        );
      }

      // Apply difficulty settings
      if (template['difficulty_settings'] != null) {
        await updateGameConfigWithLog(
          {'game_settings.difficulty': template['difficulty_settings']},
          'تطبيق قالب: $templateId - Difficulty',
        );
      }

      // Apply points settings
      if (template['points_settings'] != null) {
        await updateGameConfigWithLog(
          {'game_settings.points': template['points_settings']},
          'تطبيق قالب: $templateId - Points',
        );
      }

      await logAction(
        action: AuditAction.configUpdated,
        description: description,
        newData: template,
        targetId: templateId,
        targetType: 'template_applied',
      );

      return true;
    } catch (e) {
      print('❌ Error applying template: $e');
      return false;
    }
  }

  /// Get game mode statistics
  Future<Map<String, dynamic>> getGameModeStatistics(String gameMode) async {
    try {
      // Get puzzle count for this game mode
      final puzzleCount = await _firestore
          .collection('puzzles')
          .where('type', isEqualTo: gameMode)
          .where('is_active', isEqualTo: true)
          .count()
          .get();

      // Get usage count
      final puzzles = await _firestore
          .collection('puzzles')
          .where('type', isEqualTo: gameMode)
          .where('is_active', isEqualTo: true)
          .get();

      int totalUsage = 0;
      for (var doc in puzzles.docs) {
        totalUsage += (doc.data()['usage_count'] as int?) ?? 0;
      }

      final avgUsage = puzzles.docs.isNotEmpty 
          ? totalUsage / puzzles.docs.length 
          : 0.0;

      return {
        'puzzle_count': puzzleCount.count ?? 0,
        'total_usage': totalUsage,
        'average_usage': avgUsage,
        'last_updated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ Error getting game mode statistics: $e');
      return {
        'puzzle_count': 0,
        'total_usage': 0,
        'average_usage': 0.0,
        'last_updated': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Get puzzle import template
  Future<Map<String, dynamic>?> getPuzzleImportTemplate() async {
    try {
      final doc = await _firestore.collection('settings').doc('templates').get();
      if (doc.exists && doc.data()!.containsKey('puzzle_import')) {
        return doc.data()!['puzzle_import'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('❌ Error fetching puzzle import template: $e');
      return null;
    }
  }



  // ═══════════════════════════════════════════════════════════════
  // 🗺️ MAP & CHAPTER MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// جلب كافة الفصول
  Future<List<Map<String, dynamic>>> getChapters() async {
    try {
      final snapshot = await _firestore
          .collection('chapters')
          .orderBy('chapter_number')
          .get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting chapters: $e');
      return [];
    }
  }

  /// تحديث بيانات فصل معين
  Future<bool> updateChapter(String chapterId, Map<String, dynamic> updates) async {
    try {
      final oldDoc = await _firestore.collection('chapters').doc(chapterId).get();
      final oldData = oldDoc.data();

      await _firestore.collection('chapters').doc(chapterId).update({
        ...updates,
        'updated_at': Timestamp.now(),
      });

      await logAction(
        action: AuditAction.contentStructureUpdated,
        description: 'تحديث الفصل الرقم: ${oldData?['chapter_number']}',
        oldData: oldData,
        newData: updates,
        targetId: chapterId,
        targetType: 'chapter',
      );

      return true;
    } catch (e) {
      print('❌ Error updating chapter: $e');
      return false;
    }
  }

  /// حذف فصل معين بالمعرف
  Future<bool> deleteChapter(String chapterId) async {
    try {
      final doc = await _firestore.collection('chapters').doc(chapterId).get();
      if (!doc.exists) return false;
      
      final data = doc.data()!;

      await _firestore.collection('chapters').doc(chapterId).delete();

      await logAction(
        action: AuditAction.contentStructureUpdated,
        description: 'حذف الفصل رقم ${data['chapter_number']}',
        oldData: data,
        targetId: chapterId,
        targetType: 'chapter',
      );

      return true;
    } catch (e) {
      print('❌ Error deleting chapter: $e');
      return false;
    }
  }

  /// تحديث بيانات مستوى معين داخل فصل
  Future<bool> updateLevelData(String chapterId, int levelNumber, Map<String, dynamic> levelUpdates) async {
    try {
      final docRef = _firestore.collection('chapters').doc(chapterId);
      final doc = await docRef.get();
      if (!doc.exists) return false;

      final data = doc.data()!;
      final List<dynamic> levels = List<dynamic>.from(data['levels'] ?? []);
      
      final index = levels.indexWhere((l) => l['level_number'] == levelNumber);
      if (index == -1) return false;

      final oldLevelData = Map<String, dynamic>.from(levels[index]);
      levels[index] = {...oldLevelData, ...levelUpdates};

      await docRef.update({
        'levels': levels,
        'updated_at': Timestamp.now(),
      });

      await logAction(
        action: AuditAction.contentStructureUpdated,
        description: 'تحديث المستوى $levelNumber في الفصل ${data['chapter_number']}',
        oldData: oldLevelData,
        newData: levelUpdates,
        targetId: chapterId,
        targetType: 'level',
      );

      return true;
    } catch (e) {
      print('❌ Error updating level data: $e');
      return false;
    }
  }

  /// التوليد التلقائي للفصول بناءً على الألغاز المتاحة
  Future<Map<String, dynamic>> autoGenerateChapters({int puzzlesPerLevel = 3, int levelsPerChapter = 20}) async {
    try {
      // 1. جلب البيانات الأساسية
      final chapters = await getChapters();
      final lastChapterNum = chapters.isEmpty ? 0 : chapters.last['chapter_number'] as int;
      
      final puzzlesSnapshot = await _firestore
          .collection('puzzles')
          .where('is_active', isEqualTo: true)
          .count()
          .get();
      final totalPuzzles = puzzlesSnapshot.count ?? 0;

      // 2. حساب الاحتياج
      final totalLevelsUsed = lastChapterNum * levelsPerChapter;
      final remainingPuzzles = totalPuzzles - (totalLevelsUsed * puzzlesPerLevel);
      
      final levelsCanGenerate = remainingPuzzles ~/ puzzlesPerLevel;
      final chaptersCanGenerate = levelsCanGenerate ~/ levelsPerChapter;

      if (chaptersCanGenerate <= 0) {
        return {
          'success': false,
          'message': 'لا توجد ألغاز كافية لتوليد فصل جديد كامل. تحتاج ${puzzlesPerLevel * levelsPerChapter} لغز على الأقل.',
          'remaining_puzzles': remainingPuzzles,
        };
      }

      final batch = _firestore.batch();
      int generatedChaptersCount = 0;

      final themes = [
        {'name': 'forest', 'color': '0xFF4CAF50'},   // Green
        {'name': 'desert', 'color': '0xFFFF9800'},   // Orange
        {'name': 'ocean', 'color': '0xFF2196F3'},    // Blue
        {'name': 'magical', 'color': '0xFF9C27B0'},  // Purple
        {'name': 'volcano', 'color': '0xFFF44336'},  // Red
      ];

      for (int i = 1; i <= chaptersCanGenerate; i++) {
        final newChapterNum = lastChapterNum + i;
        final theme = themes[(newChapterNum - 1) % themes.length];
        
        final List<Map<String, dynamic>> levels = [];
        for (int l = 1; l <= levelsPerChapter; l++) {
          final levelNum = ((newChapterNum - 1) * levelsPerChapter) + l;
          final isBoss = levelNum % 10 == 0;
          
          levels.add({
            'level_number': levelNum,
            'type': isBoss ? 'word_builder' : 'anagram',
            'difficulty': levelNum <= 20 ? 'easy' : (levelNum <= 60 ? 'medium' : 'hard'),
            'star_requirement': 0,
            'rewards': {'coins': isBoss ? 50 : 20, 'xp': isBoss ? 100 : 40},
          });
        }

        final chapterRef = _firestore.collection('chapters').doc();
        batch.set(chapterRef, {
          'chapter_number': newChapterNum,
          'title': 'الفصل $newChapterNum',
          'theme_name': theme['name'],
          'theme_color': theme['color'],
          'levels': levels,
          'created_at': Timestamp.now(),
        });
        generatedChaptersCount++;
      }

      await batch.commit();

      await logAction(
        action: AuditAction.contentStructureUpdated,
        description: 'توليد تلقائي لـ $generatedChaptersCount فصل جديد.',
        newData: {'chapters_count': generatedChaptersCount},
      );

      return {
        'success': true,
        'generated': generatedChaptersCount,
        'remaining_puzzles': remainingPuzzles - (generatedChaptersCount * levelsPerChapter * puzzlesPerLevel),
      };
    } catch (e) {
      print('❌ Error auto-generating chapters: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// حذف الفصل الأخير
  Future<bool> deleteLastChapter() async {
    try {
      final chapters = await getChapters();
      if (chapters.isEmpty) return false;

      final lastChapter = chapters.last;
      final chapterId = lastChapter['id'] as String;
      final chapterNum = lastChapter['chapter_number'] as int;

      await _firestore.collection('chapters').doc(chapterId).delete();

      await logAction(
        action: AuditAction.contentStructureUpdated,
        description: 'حذف الفصل رقم $chapterNum',
        oldData: lastChapter,
      );

      return true;
    } catch (e) {
      print('❌ Error deleting last chapter: $e');
      return false;
    }
  }

  Map<String, dynamic> _expandMap(Map<String, dynamic> flat) {
    Map<String, dynamic> result = {};
    flat.forEach((key, value) {
      if (!key.contains('.')) {
        result[key] = value;
      } else {
        List<String> parts = key.split('.');
        Map<String, dynamic> current = result;
        for (int i = 0; i < parts.length - 1; i++) {
          if (!current.containsKey(parts[i]) || current[parts[i]] is! Map) {
            current[parts[i]] = <String, dynamic>{};
          }
          current = current[parts[i]] as Map<String, dynamic>;
        }
        current[parts.last] = value;
      }
    });
    return result;
  }
}
