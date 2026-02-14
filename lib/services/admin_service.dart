// lib/services/admin_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🔧 ADMIN SERVICE - خدمة الأدمن للتحكم بالبيانات
// ═══════════════════════════════════════════════════════════════

class AdminService {
  // Singleton instance
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;

  // Cache للأدمن
  List<String>? _cachedAdminEmails;
  DateTime? _lastCacheTime;
  static const _cacheTimeout = Duration(minutes: 5);

  // ═══════════════════════════════════════════════════════════════
  // 🔐 ADMIN AUTH
  // ═══════════════════════════════════════════════════════════════

  /// التحقق من أن المستخدم الحالي أدمن (Hybrid approach)
  /// 1. يتحقق من حقل role في document اللاعب
  /// 2. إذا لم يجد، يتحقق من قائمة config/admins
  Future<bool> isCurrentUserAdmin() async {
    final user = FirebaseService().getCurrentUser();
    if (user == null) return false;
    
    // 1. أولاً: تحقق من role في document اللاعب
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final role = userDoc.data()!['role'] as String?;
        if (role == 'admin') {
          return true;
        }
      }
    } catch (e) {
      print('⚠️ Error checking user role: $e');
    }
    
    // 2. ثانياً: تحقق من قائمة config/admins (fallback)
    if (user.email != null) {
      return await isAdminByEmail(user.email!);
    }
    
    return false;
  }

  /// التحقق من role المستخدم (user, moderator, admin)
  Future<String> getUserRole(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        return userDoc.data()!['role'] as String? ?? 'user';
      }
    } catch (e) {
      print('❌ Error getting user role: $e');
    }
    return 'user';
  }

  /// تحديث role المستخدم
  Future<bool> updateUserRole(String uid, String role) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'role': role,
      });
      print('✅ User role updated: $uid -> $role');
      return true;
    } catch (e) {
      print('❌ Error updating user role: $e');
      return false;
    }
  }

  /// ترقية مستخدم إلى أدمن
  Future<bool> promoteToAdmin(String uid) async {
    return await updateUserRole(uid, 'admin');
  }

  /// تخفيض أدمن إلى مستخدم عادي
  Future<bool> demoteToUser(String uid) async {
    return await updateUserRole(uid, 'user');
  }

  /// التحقق من أن إيميل معين هو أدمن (من قائمة config/admins)
  Future<bool> isAdminByEmail(String email) async {
    try {
      final admins = await getAdminEmails();
      return admins.contains(email.toLowerCase());
    } catch (e) {
      print('❌ Error checking admin: $e');
      return false;
    }
  }

  /// جلب قائمة إيميلات الأدمن من Firestore
  Future<List<String>> getAdminEmails() async {
    // تحقق من الـ cache
    if (_cachedAdminEmails != null && 
        _lastCacheTime != null && 
        DateTime.now().difference(_lastCacheTime!) < _cacheTimeout) {
      return _cachedAdminEmails!;
    }

    try {
      final doc = await _firestore.collection('config').doc('admins').get();
      
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        final emails = List<String>.from(data['emails'] ?? []);
        
        // تحديث الـ cache
        _cachedAdminEmails = emails.map((e) => e.toLowerCase()).toList();
        _lastCacheTime = DateTime.now();
        
        return _cachedAdminEmails!;
      }
      
      return [];
    } catch (e) {
      print('❌ Error getting admin emails: $e');
      return [];
    }
  }

  /// إضافة أدمن جديد
  Future<bool> addAdmin(String email) async {
    try {
      await _firestore.collection('config').doc('admins').set({
        'emails': FieldValue.arrayUnion([email.toLowerCase()]),
        'updated_at': Timestamp.now(),
      }, SetOptions(merge: true));
      
      // مسح الـ cache
      _cachedAdminEmails = null;
      
      print('✅ Admin added: $email');
      return true;
    } catch (e) {
      print('❌ Error adding admin: $e');
      return false;
    }
  }

  /// إزالة أدمن
  Future<bool> removeAdmin(String email) async {
    try {
      await _firestore.collection('config').doc('admins').update({
        'emails': FieldValue.arrayRemove([email.toLowerCase()]),
        'updated_at': Timestamp.now(),
      });
      
      // مسح الـ cache
      _cachedAdminEmails = null;
      
      print('✅ Admin removed: $email');
      return true;
    } catch (e) {
      print('❌ Error removing admin: $e');
      return false;
    }
  }

  /// إنشاء document الأدمن الأولي
  Future<bool> initializeAdminConfig(List<String> initialAdmins) async {
    try {
      final doc = await _firestore.collection('config').doc('admins').get();
      
      if (!doc.exists) {
        await _firestore.collection('config').doc('admins').set({
          'emails': initialAdmins.map((e) => e.toLowerCase()).toList(),
          'created_at': Timestamp.now(),
        });
        print('✅ Admin config initialized');
      }
      
      return true;
    } catch (e) {
      print('❌ Error initializing admin config: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 👥 USER MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Get all users with pagination
  Future<List<Map<String, dynamic>>> getAllUsers({
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _firestore.collection('users').limit(limit);
      
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error getting users: $e');
      return [];
    }
  }

  /// Search users by username or email
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      // Search by username
      final usernameResults = await _firestore
          .collection('users')
          .where('profile.username', isGreaterThanOrEqualTo: query)
          .where('profile.username', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(20)
          .get();

      return usernameResults.docs.map((doc) {
        final data = doc.data();
        data['uid'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('❌ Error searching users: $e');
      return [];
    }
  }

  /// Get user by ID
  Future<Map<String, dynamic>?> getUserById(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['uid'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      print('❌ Error getting user: $e');
      return null;
    }
  }

  /// Update user data
  Future<bool> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      print('✅ User updated: $uid');
      return true;
    } catch (e) {
      print('❌ Error updating user: $e');
      return false;
    }
  }

  /// Update user coins
  Future<bool> updateUserCoins(String uid, int coins) async {
    return updateUser(uid, {'currency.coins': coins});
  }

  /// Update user diamonds
  Future<bool> updateUserDiamonds(String uid, int diamonds) async {
    return updateUser(uid, {'currency.diamonds': diamonds});
  }

  /// Update user hearts
  Future<bool> updateUserHearts(String uid, int hearts) async {
    return updateUser(uid, {'energy.current_hearts': hearts});
  }

  /// Update user level
  Future<bool> updateUserLevel(String uid, int level) async {
    return updateUser(uid, {'progress.current_level': level});
  }

  // ═══════════════════════════════════════════════════════════════
  // ⚙️ GAME CONFIG MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Get game config
  Future<Map<String, dynamic>?> getGameConfig() async {
    try {
      final doc = await _firestore.collection('config').doc('game').get();
      return doc.data();
    } catch (e) {
      print('❌ Error getting game config: $e');
      return null;
    }
  }

  /// Update game config
  Future<bool> updateGameConfig(Map<String, dynamic> config) async {
    try {
      await _firestore.collection('config').doc('game').set(
        config,
        SetOptions(merge: true),
      );
      print('✅ Game config updated');
      return true;
    } catch (e) {
      print('❌ Error updating game config: $e');
      return false;
    }
  }

  /// Update energy system config
  Future<bool> updateEnergyConfig({
    int? maxHearts,
    int? refillTimeMinutes,
    int? heartsPerRefill,
  }) async {
    final Map<String, dynamic> updates = {};
    
    if (maxHearts != null) {
      updates['game_settings.energy_system.max_hearts'] = maxHearts;
    }
    if (refillTimeMinutes != null) {
      updates['game_settings.energy_system.refill_time_minutes'] = refillTimeMinutes;
    }
    if (heartsPerRefill != null) {
      updates['game_settings.energy_system.hearts_per_refill'] = heartsPerRefill;
    }

    return updateGameConfig(updates);
  }

  /// Update game rules
  Future<bool> updateGameRules({
    int? hintCostCoins,
    int? skipCostCoins,
    int? adRewardCoins,
    int? dailyBonusCoins,
    int? energyCostCoins,
    int? puzzlesPerLevel,
  }) async {
    final Map<String, dynamic> updates = {};
    
    if (hintCostCoins != null) {
      updates['game_settings.game_rules.hint_cost_coins'] = hintCostCoins;
    }
    if (skipCostCoins != null) {
      updates['game_settings.game_rules.skip_cost_coins'] = skipCostCoins;
    }
    if (adRewardCoins != null) {
      updates['game_settings.game_rules.ad_reward_coins'] = adRewardCoins;
    }
    if (dailyBonusCoins != null) {
      updates['game_settings.game_rules.daily_bonus_coins'] = dailyBonusCoins;
    }
    if (energyCostCoins != null) {
      updates['game_settings.game_rules.energy_cost_coins'] = energyCostCoins;
    }

    return updateGameConfig(updates);
  }

  // ═══════════════════════════════════════════════════════════════
  // 💰 SHOP CONFIG MANAGEMENT
  // ═══════════════════════════════════════════════════════════════

  /// Update IAP prices
  Future<bool> updateIAPPrices({
    double? removeAdsPrice,
    double? starterPackPrice,
  }) async {
    final Map<String, dynamic> updates = {};
    
    if (removeAdsPrice != null) {
      updates['monetization.iap_prices.remove_ads.price_usd'] = removeAdsPrice;
    }
    if (starterPackPrice != null) {
      updates['monetization.iap_prices.starter_pack.price_usd'] = starterPackPrice;
    }

    return updateGameConfig(updates);
  }

  /// Update diamond pack
  Future<bool> updateDiamondPack(int index, {
    int? amount,
    double? price,
    String? bonus,
  }) async {
    final Map<String, dynamic> updates = {};
    final prefix = 'monetization.iap_prices.diamond_packs.$index';
    
    if (amount != null) {
      updates['$prefix.amount'] = amount;
    }
    if (price != null) {
      updates['$prefix.price'] = price;
    }
    if (bonus != null) {
      updates['$prefix.bonus'] = bonus;
    }

    return updateGameConfig(updates);
  }

  /// Update ad settings
  Future<bool> updateAdSettings({
    int? rewardedAdFrequency,
    int? interstitialFrequency,
    bool? enabled,
  }) async {
    final Map<String, dynamic> updates = {};
    
    if (rewardedAdFrequency != null) {
      updates['monetization.ad_settings.rewarded_ad_frequency'] = rewardedAdFrequency;
    }
    if (interstitialFrequency != null) {
      updates['monetization.ad_settings.interstitial_frequency'] = interstitialFrequency;
    }
    if (enabled != null) {
      updates['monetization.ad_settings.enabled'] = enabled;
    }

    return updateGameConfig(updates);
  }

  // ═══════════════════════════════════════════════════════════════
  // 📊 STATISTICS
  // ═══════════════════════════════════════════════════════════════

  /// Get total users count
  Future<int> getTotalUsersCount() async {
    try {
      final snapshot = await _firestore.collection('users').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('❌ Error getting users count: $e');
      return 0;
    }
  }

  /// Get total puzzles count
  Future<int> getTotalPuzzlesCount() async {
    try {
      final snapshot = await _firestore.collection('puzzles').count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('❌ Error getting puzzles count: $e');
      return 0;
    }
  }
}
