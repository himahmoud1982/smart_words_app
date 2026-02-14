import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';
import '../services/social_service.dart';
import '../services/haptic_service.dart';
import '../services/notification_service.dart';
import '../services/security_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ═══════════════════════════════════════════════════════════════
// 👤 USER PROVIDER - إدارة المستخدم
// ═══════════════════════════════════════════════════════════════

class UserProvider extends ChangeNotifier {
  final FirebaseService _firebase = FirebaseService();
  final SocialService _social = SocialService();
  final SecurityService _security = SecurityService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  // Convenience getters
  UserProfile? get profile => _user?.profile;
  UserCurrency? get currency => _user?.currency;
  UserEnergy? get energy => _user?.energy;
  UserProgress? get progress => _user?.progress;
  UserPurchases? get purchases => _user?.purchases;

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تحميل بيانات المستخدم
  Future<void> loadUser() async {
    _setLoading(true);
    _error = null;

    try {
      final userId = _firebase.getCurrentUserId();
      if (userId == null) {
        print('⚠️ No user logged in - skipping load');
        _setLoading(false);
        return;
      }

      print('📥 Loading user data: $userId');

      final doc = await _firebase.firestore
          .collection(FirebaseConstants.collectionUsers)
          .doc(userId)
          .get();

      if (doc.exists) {
        print('📄 User data from Firestore: ${doc.data()}');
        _user = UserModel.fromFirestore(doc);
        print('✅ User data loaded - username: ${_user?.profile.username}');
        
        // Ensure quests are initialized/reset
        await _checkAndResetQuests();
      } else {
        // لا تنشئ مستخدم جديد تلقائياً - سيتم من صفحة التسجيل
        print('⚠️ User document not found - will create on first action');
      }

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      print('❌ Error loading user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// إنشاء مستخدم جديد
  Future<void> _createNewUser(String userId) async {
    print('🆕 Creating new user...');

    _user = UserModel.createDefault(userId);
    
    // Generate referral code for new user
    final referralCode = _social.generateReferralCode();
    final updatedProfile = _user!.profile.copyWith(referralCode: referralCode);
    _user = _user!.copyWith(profile: updatedProfile);

    await _firebase.firestore
        .collection(FirebaseConstants.collectionUsers)
        .doc(userId)
        .set(_user!.toMap());

    print('✅ New user created');
  }

  /// تحديث آخر تسجيل دخول
  Future<void> updateLastLogin() async {
    if (_user == null) return;

    try {
      final updatedProfile = _user!.profile.copyWith(
        lastLogin: DateTime.now(),
      );

      await _updateUserData({
        'profile': updatedProfile.toMap(),
      });

      _user = _user!.copyWith(profile: updatedProfile);
      notifyListeners();
    } catch (e) {
      print('❌ Error updating last login: $e');
    }
  }

  /// تحديث اسم المستخدم
  Future<bool> updateUsername(String newUsername) async {
    if (_user == null || newUsername.trim().isEmpty) return false;

    try {
      final updatedProfile = _user!.profile.copyWith(
        username: newUsername.trim(),
      );

      await _updateUserData({
        'profile': updatedProfile.toMap(),
      });

      _user = _user!.copyWith(profile: updatedProfile);
      notifyListeners();
      print('✅ Username updated to: $newUsername');
      return true;
    } catch (e) {
      print('❌ Error updating username: $e');
      return false;
    }
  }

  /// تحديث صورة الملف الشخصي (avatar)
  Future<bool> updateAvatar(String avatarId) async {
    if (_user == null) return false;

    try {
      final updatedProfile = _user!.profile.copyWith(
        avatar: avatarId,
      );

      await _updateUserData({
        'profile': updatedProfile.toMap(),
      });

      _user = _user!.copyWith(profile: updatedProfile);
      notifyListeners();
      print('✅ Avatar updated to: $avatarId');
      return true;
    } catch (e) {
      print('❌ Error updating avatar: $e');
      return false;
    }
  }

  /// تحديث رابط الصورة الحقيقية (photoURL)
  Future<bool> updatePhotoURL(String photoURL) async {
    if (_user == null) return false;

    try {
      final updatedProfile = _user!.profile.copyWith(
        photoURL: photoURL,
      );

      await _updateUserData({
        'profile': updatedProfile.toMap(),
      });

      _user = _user!.copyWith(profile: updatedProfile);
      notifyListeners();
      print('✅ Photo URL updated to: $photoURL');
      return true;
    } catch (e) {
      print('❌ Error updating photo URL: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🤝 SOCIAL & REFERRALS
  // ═══════════════════════════════════════════════════════════

  /// المطالبة بكود إحالة
  Future<bool> claimReferral(String code) async {
    if (_user == null || code.trim().isEmpty) return false;
    if (_user!.profile.referredBy != null) return false; // Already referred

    try {
      final success = await _social.claimReferral(code.trim(), _user!.uid);
      if (success) {
        // Reload user to get updated coins and referredBy
        await loadUser();
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error claiming referral: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💰 CURRENCY OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// إضافة ذهب
  Future<void> addCoins(int amount) async {
    if (_user == null || amount <= 0) return;

    try {
      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins + amount,
        lastUpdated: DateTime.now(),
      );

      await _updateUserData({'currency': newCurrency.toMap()});

      _user = _user!.copyWith(currency: newCurrency);
      notifyListeners();

      print('✅ Added $amount coins');
    } catch (e) {
      print('❌ Error adding coins: $e');
    }
  }

  /// إنفاق ذهب
  Future<bool> spendCoins(int amount) async {
    if (_user == null || amount <= 0) return false;
    if (_user!.currency.coins < amount) return false;

    try {
      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins - amount,
        lastUpdated: DateTime.now(),
      );

      await _updateUserData({'currency': newCurrency.toMap()});

      _user = _user!.copyWith(currency: newCurrency);
      notifyListeners();

      print('✅ Spent $amount coins');
      return true;
    } catch (e) {
      print('❌ Error spending coins: $e');
      return false;
    }
  }

  /// إنفاق ذهب للمساعدة
  Future<bool> useHint(int cost) async {
    final success = await spendCoins(cost);
    if (success) {
      await updateQuestProgress('use_hints', 1);
    }
    return success;
  }

  /// إضافة ماس
  Future<void> addDiamonds(int amount) async {
    if (_user == null || amount <= 0) return;

    try {
      final newCurrency = _user!.currency.copyWith(
        diamonds: _user!.currency.diamonds + amount,
        lastUpdated: DateTime.now(),
      );

      await _updateUserData({'currency': newCurrency.toMap()});

      _user = _user!.copyWith(currency: newCurrency);
      notifyListeners();

      print('✅ Added $amount diamonds');
    } catch (e) {
      print('❌ Error adding diamonds: $e');
    }
  }

  /// إنفاق ماس
  Future<bool> spendDiamonds(int amount) async {
    if (_user == null || amount <= 0) return false;
    if (_user!.currency.diamonds < amount) return false;

    try {
      final newCurrency = _user!.currency.copyWith(
        diamonds: _user!.currency.diamonds - amount,
        lastUpdated: DateTime.now(),
      );

      await _updateUserData({'currency': newCurrency.toMap()});

      _user = _user!.copyWith(currency: newCurrency);
      notifyListeners();

      print('✅ Spent $amount diamonds');
      return true;
    } catch (e) {
      print('❌ Error spending diamonds: $e');
      return false;
    }
  }

  /// فحص إذا كان يستطيع الشراء
  bool canAfford({int? coins, int? diamonds, int? arenaTickets}) {
    if (_user == null) return false;
    if (arenaTickets != null && _user!.currency.arenaTickets < arenaTickets) return false;
    return _user!.currency.canAfford(coinCost: coins, diamondCost: diamonds);
  }

  /// إضافة تذاكر الساحة
  Future<void> addArenaTickets(int amount) async {
    if (_user == null || amount <= 0) return;

    try {
      final newCurrency = _user!.currency.copyWith(
        arenaTickets: _user!.currency.arenaTickets + amount,
        lastUpdated: DateTime.now(),
      );

      await _updateUserData({'currency': newCurrency.toMap()});

      _user = _user!.copyWith(currency: newCurrency);
      notifyListeners();

      print('✅ Added $amount arena tickets');
    } catch (e) {
      print('❌ Error adding arena tickets: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ❤️ ENERGY OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// استخدام قلب
  Future<bool> useHeart() async {
    if (_user == null) return false;
    if (!_user!.energy.hasEnergy()) return false;

    try {
      final newEnergy = _user!.energy.copyWith(
        currentHearts: _user!.energy.currentHearts - 1,
      );

      await _updateUserData({'energy': newEnergy.toMap()});

      _user = _user!.copyWith(energy: newEnergy);
      notifyListeners();

      // 🔔 Schedule heart refill notification if hearts are now 0
      if (newEnergy.currentHearts == 0) {
        final notificationService = NotificationService();
        await notificationService.scheduleHeartNotification(
          currentHearts: newEnergy.currentHearts,
          maxHearts: newEnergy.maxHearts,
          lastRefill: newEnergy.lastRefill ?? DateTime.now(),
          isArabic: _user?.profile.preferredLanguage == 'ar',
        );
      }

      print('✅ Used 1 heart');
      return true;
    } catch (e) {
      print('❌ Error using heart: $e');
      return false;
    }
  }

  /// إضافة قلوب
  Future<void> addHearts(int amount) async {
    if (_user == null || amount <= 0) return;

    try {
      final newHearts = (_user!.energy.currentHearts + amount)
          .clamp(0, _user!.energy.maxHearts);

      final newEnergy = _user!.energy.copyWith(
        currentHearts: newHearts,
        lastRefill: DateTime.now(),
      );

      await _updateUserData({'energy': newEnergy.toMap()});

      _user = _user!.copyWith(energy: newEnergy);
      notifyListeners();

      print('✅ Added $amount hearts');
    } catch (e) {
      print('❌ Error adding hearts: $e');
    }
  }

  /// تجديد قلب واحد (بناءً على الوقت)
  Future<void> refillHeart() async {
    if (_user == null) return;
    if (_user!.energy.isFull()) return;

    final newEnergy = _user!.energy.copyWith(
      currentHearts: _user!.energy.currentHearts + 1,
      lastRefill: DateTime.now(),
      nextRefill: DateTime.now().add(const Duration(minutes: 15)),
    );

    await _updateUserData({'energy': newEnergy.toMap()});

    _user = _user!.copyWith(energy: newEnergy);
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // 📈 XP & LEVEL OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// إضافة نقاط خبرة (XP)
  /// Returns true if leveled up
  Future<bool> addXP(int amount) async {
    if (_user == null || amount <= 0) return false;

    try {
      final oldProfile = _user!.profile;
      int newXP = oldProfile.currentXP + amount;
      int newLevel = oldProfile.level;
      int newMaxXP = oldProfile.maxXP;
      bool leveledUp = false;

      // Level Up Logic
      while (newXP >= newMaxXP) {
        leveledUp = true;
        newXP -= newMaxXP; // Carry over excess
        newLevel++;
        newMaxXP = newLevel * 100 + 500; // Formula: Level * 100 + 500
      }

      final updatedProfile = oldProfile.copyWith(
        level: newLevel,
        currentXP: newXP,
        maxXP: newMaxXP,
        totalScore: oldProfile.totalScore + amount,
      );

      Map<String, dynamic> updates = {
        'profile': updatedProfile.toMap(),
      };

      // Level Up Rewards
      if (leveledUp) {
        print('🎉 Level Up! New Level: $newLevel');
        
        // Reward: Refill Hearts
        final newEnergy = _user!.energy.copyWith(
          currentHearts: _user!.energy.maxHearts,
        );
        updates['energy'] = newEnergy.toMap();

        // Reward: 50 Coins
        final newCurrency = _user!.currency.copyWith(
          coins: _user!.currency.coins + 50,
          lastUpdated: DateTime.now(),
        );
        updates['currency'] = newCurrency.toMap();

        await _updateUserData(updates);

        _user = _user!.copyWith(
          profile: updatedProfile,
          energy: newEnergy,
          currency: newCurrency,
        );
      } else {
        await _updateUserData(updates);
        _user = _user!.copyWith(profile: updatedProfile);
      }

      notifyListeners();
      return leveledUp;
    } catch (e) {
      print('❌ Error adding XP: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📊 PROGRESS OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// تسجيل إكمال مستوى بالكامل
  Future<void> completeLevel({
    required int levelNumber,
    required int stars,
    required int score,
    required int timeInSeconds,
  }) async {
    if (_user == null) return;

    try {
      final oldProgress = _user!.progress;
      
      // Update Level Stats (Only if better)
      final existingStars = oldProgress.levelStars[levelNumber] ?? 0;
      final existingScore = oldProgress.levelHighScores[levelNumber] ?? 0;
      final existingTime = oldProgress.levelBestTimes[levelNumber] ?? 999999;

      final newStars = math.max(existingStars, stars);
      final newHighScore = math.max(existingScore, score);
      final newBestTime = math.min(existingTime, timeInSeconds);

      final Map<int, int> updatedStars = Map.from(oldProgress.levelStars)..[levelNumber] = newStars;
      final Map<int, int> updatedHighScores = Map.from(oldProgress.levelHighScores)..[levelNumber] = newHighScore;
      final Map<int, int> updatedBestTimes = Map.from(oldProgress.levelBestTimes)..[levelNumber] = newBestTime;

      // Saga Progression
      int newSagaLevel = oldProgress.currentLevel;
      if (levelNumber >= oldProgress.currentLevel) {
        newSagaLevel = levelNumber + 1;
      }

      // 🧹 Session Management: Clear any active session for this level upon completion
      final currentSessions = Map<String, dynamic>.from(oldProgress.activeLevelSessions);
      bool sessionCleared = false;
      if (currentSessions.containsKey(levelNumber.toString())) {
        currentSessions.remove(levelNumber.toString());
        sessionCleared = true;
      }

      final newProgress = oldProgress.copyWith(
        currentLevel: newSagaLevel,
        levelStars: updatedStars,
        levelHighScores: updatedHighScores,
        levelBestTimes: updatedBestTimes,
        activeLevelSessions: currentSessions,
        lastPlayed: DateTime.now(),
      );

      // 🔄 Optimistic Update
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      await _updateUserData({
        'progress': newProgress.toMap(),
      });
      
      if (sessionCleared) {
        print('🗑️ UserProvider: Session cleared for Level $levelNumber upon completion');
      }
      
      // 🎯 Update Quests with level details
      await updateQuestProgress('complete_levels', 1, 
        levelNumber: levelNumber, score: score, timeInSeconds: timeInSeconds);
      if (stars >= 3) {
        await updateQuestProgress('perfect_levels', 1,
          levelNumber: levelNumber, score: score, timeInSeconds: timeInSeconds);
      }

      notifyListeners();
      
      print('🏆 Level $levelNumber completed! Stars: $stars, Score: $score, Time: ${timeInSeconds}s');
    } catch (e) {
      print('❌ Error completing level: $e');
    }
  }

  /// تسجيل لغز تم حله
  Future<void> recordPuzzleSolved({
    required int scoreEarned,
    required int timeSpent,
    required int hintsUsed,
    int? sagaLevel,
  }) async {
    if (_user == null) return;

    try {
      // 🎯 Add XP
      final leveledUp = await addXP(scoreEarned);
      
      final oldProgress = _user!.progress;
      final newTotalSolved = oldProgress.totalPuzzlesSolved + 1;
      
      final newProgress = oldProgress.copyWith(
        totalPuzzlesSolved: newTotalSolved,
        totalPuzzlesAttempted: oldProgress.totalPuzzlesAttempted + 1,
        totalHintsUsed: oldProgress.totalHintsUsed + hintsUsed,
        currentStreak: oldProgress.currentStreak + 1,
        xpLevel: _user!.profile.level,
        lastPlayed: DateTime.now(),
      );

      // تحديث أفضل سلسلة
      final bestStreak = newProgress.currentStreak > oldProgress.bestStreak
          ? newProgress.currentStreak
          : oldProgress.bestStreak;

      // 🏆 Progress towards Victory Vault
      double vaultInc = 0.05; // 5% per puzzle
      double newVaultProgress = (oldProgress.victoryVaultProgress + vaultInc).clamp(0.0, 1.0);

      final finalProgress = newProgress.copyWith(
        bestStreak: bestStreak,
        victoryVaultProgress: newVaultProgress,
      );

      // 🎯 Update Quests
      await updateQuestProgress('solve_puzzles', 1);

      // 🔄 Optimistic Update
      _user = _user!.copyWith(
        progress: finalProgress,
      );
      notifyListeners();

      await _updateUserData({
        'progress': finalProgress.toMap(),
      });

      notifyListeners();
      
      if (leveledUp) {
        print('🎉 XP Level Up! Now level ${_user!.profile.level}');
      }
    } catch (e) {
      print('❌ Error recording puzzle: $e');
    }
  }

  /// تسجيل لغز فشل
  Future<void> recordPuzzleFailed() async {
    if (_user == null) return;

    try {
      final newProgress = _user!.progress.copyWith(
        totalPuzzlesAttempted: _user!.progress.totalPuzzlesAttempted + 1,
        currentStreak: 0, // إعادة تعيين السلسلة
        lastPlayed: DateTime.now(),
      );

      // 🔄 Optimistic Update
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      await _updateUserData({'progress': newProgress.toMap()});

      print('✅ Puzzle failed recorded');
    } catch (e) {
      print('❌ Error recording failed puzzle: $e');
    }
  }

  /// تسجيل تخطي لغز
  Future<void> recordPuzzleSkipped() async {
    if (_user == null) return;

    try {
      final newProgress = _user!.progress.copyWith(
        totalSkips: _user!.progress.totalSkips + 1,
        totalPuzzlesAttempted: _user!.progress.totalPuzzlesAttempted + 1,
      );

      // 🔄 Optimistic Update
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      await _updateUserData({'progress': newProgress.toMap()});
    } catch (e) {
      print('❌ Error recording skip: $e');
    }
  }

  /// تحديث تم المطالبة به من الإنجازات
  Future<void> updateClaimedMilestones(List<int> milestones) async {
    if (_user == null) return;

    try {
      final newProgress = _user!.progress.copyWith(
        claimedMilestones: milestones,
      );

      await _updateUserData({'progress': newProgress.toMap()});
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();
    } catch (e) {
      print('❌ Error updating claimed milestones: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💾 LEVEL PERSISTENCE (FIRESTORE)
  // ═══════════════════════════════════════════════════════════

  /// حفظ جلسة مستوى (عند الخروج أو الفوز بـ Wave)
  Future<void> saveLevelSession({
    required int levelNumber,
    required int waveIndex,
    required int currentScore,
    int? totalLevelTime, // ⏱️ Added this
    List<String>? foundWords, // For WordBuilder
  }) async {
    if (_user == null) return;

    try {
      final sessionData = {
        'level': levelNumber,
        'wave': waveIndex,
        'score': currentScore,
        'timestamp': Timestamp.now(),
        if (totalLevelTime != null) 'totalLevelTime': totalLevelTime, // ⏱️ Store it
        if (foundWords != null) 'foundWords': foundWords,
      };

      // Update the specific session in the map
      final currentSessions = Map<String, dynamic>.from(_user!.progress.activeLevelSessions);
      currentSessions[levelNumber.toString()] = sessionData;

      final newProgress = _user!.progress.copyWith(
        activeLevelSessions: currentSessions,
      );

      // Optimistic Update
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      // Fire & Forget Firestore Update (Non-blocking)
      _updateUserData({'progress': newProgress.toMap()}).catchError((e) {
        print('❌ Error syncing session to Firestore: $e');
      });
      
      print('💾 Level $levelNumber saved at wave $waveIndex');
    } catch (e) {
      print('❌ Error saving level session: $e');
    }
  }

  /// استرجاع جلسة مستوى
  Map<String, dynamic>? getLevelSession(int levelNumber) {
    if (_user == null) return null;
    final session = _user!.progress.activeLevelSessions[levelNumber.toString()];
    if (session != null) {
      print('📂 Found saved session for Level $levelNumber: $session');
      return Map<String, dynamic>.from(session);
    }
    return null;
  }

  /// مسح جلسة مستوى (عند الإكمال أو الفشل النهائي)
  Future<void> clearLevelSession(int levelNumber) async {
    if (_user == null) return;
    
    // Check if session exists first to avoid unnecessary writes
    if (!_user!.progress.activeLevelSessions.containsKey(levelNumber.toString())) {
      return;
    }

    try {
      final currentSessions = Map<String, dynamic>.from(_user!.progress.activeLevelSessions);
      currentSessions.remove(levelNumber.toString());

      final newProgress = _user!.progress.copyWith(
        activeLevelSessions: currentSessions,
      );

      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      await _updateUserData({'progress': newProgress.toMap()});
      print('🗑️ Cleared session for Level $levelNumber');
    } catch (e) {
      print('❌ Error clearing level session: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🏆 VICTORY VAULTS & STREAKS
  // ═══════════════════════════════════════════════════════════
  
  /// دفع رسوم الدخول للصندوق
  Future<bool> payVaultEntryFee(int amount) async {
    if (_user == null || amount <= 0) return false;
    if (_user!.currency.coins < amount) return false;

    try {
      final userId = _user!.uid;
      final userRef = _firebase.firestore.collection(FirebaseConstants.collectionUsers).doc(userId);

      // استخدام Transaction لضمان الدقة
      bool success = await _firebase.firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);
        if (!snapshot.exists) return false;

        final data = snapshot.data() as Map<String, dynamic>;
        final currency = Map<String, dynamic>.from(data['currency'] ?? {});
        int currentCoins = currency['coins'] ?? 0;

        if (currentCoins < amount) return false;

        // تحديث العملات محلياً في الـ map
        currency['coins'] = currentCoins - amount;
        currency['last_updated'] = FieldValue.serverTimestamp();

        transaction.update(userRef, {'currency': currency});
        return true;
      });

      if (success) {
        // تحديث الموديل المحلي
        final newCurrency = _user!.currency.copyWith(
          coins: _user!.currency.coins - amount,
          lastUpdated: DateTime.now(),
        );
        _user = _user!.copyWith(currency: newCurrency);
        notifyListeners();
        print('💰 Entry fee paid: $amount');
      }
      return success;
    } catch (e) {
      print('❌ Error paying entry fee: $e');
      return false;
    }
  }

  /// تحديث تقدم الصندوق وسلسلة الانتصارات
  /// Returns progress after update
  Future<double> updateVaultProgress({required bool isWin}) async {
    if (_user == null) return 0.0;

    try {
      final oldProgress = _user!.progress;
      int newWinStreak = isWin ? oldProgress.winStreak + 1 : 0;
      
      // معادلة التقدم: كل فوز يزيد التقدم بنحو 10%، وإذا كان هناك سلسلة يزيد أكثر
      double progressIncrement = isWin ? (0.1 + (newWinStreak * 0.02)) : 0.0;
      double newProgress = (oldProgress.victoryVaultProgress + progressIncrement).clamp(0.0, 1.0);

      // تحديث الموديل محلياً أولاً لسلاسة الـ UI
      final updatedProgress = oldProgress.copyWith(
        winStreak: newWinStreak,
        victoryVaultProgress: newProgress,
      );

      _user = _user!.copyWith(progress: updatedProgress);
      notifyListeners();

      // مزامنة مع Firestore
      await _updateUserData({'progress': updatedProgress.toMap()});

      print('🏆 Vault Progress: ${(newProgress * 100).toStringAsFixed(1)}%, Streak: $newWinStreak');
      
      return newProgress;
    } catch (e) {
      print('❌ Error updating vault progress: $e');
      return _user!.progress.victoryVaultProgress;
    }
  }

  /// تصفير تقدم الصندوق (بعد الفتح)
  Future<void> resetVaultProgress() async {
    if (_user == null) return;
    try {
      final newProgress = _user!.progress.copyWith(victoryVaultProgress: 0.0);
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();
      await _updateUserData({'progress': newProgress.toMap()});
    } catch (e) {
      print('❌ Error resetting vault progress: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💳 PURCHASES
  // ═══════════════════════════════════════════════════════════

  /// تسجيل شراء إزالة الإعلانات
  Future<void> purchaseRemoveAds() async {
    if (_user == null) return;

    try {
      final newPurchases = UserPurchases(
        removeAds: true,
        removeAdsPurchasedAt: DateTime.now(),
        totalSpentUsd: (_user?.purchases?.totalSpentUsd ?? 0) + 4.99,
        purchasedItems: [
          ...(_user?.purchases?.purchasedItems ?? []),
          'remove_ads',
        ],
      );

      await _updateUserData({'purchases': newPurchases.toMap()});

      _user = _user!.copyWith(purchases: newPurchases);
      notifyListeners();

      print('✅ Remove ads purchased');
    } catch (e) {
      print('❌ Error purchasing: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📜 DAILY QUESTS
  // ═══════════════════════════════════════════════════════════

  /// Check if quests need to be reset (every 24 hours)
  Future<void> _checkAndResetQuests() async {
    if (_user == null) return;
    
    final now = DateTime.now();
    final lastReset = _user!.progress.lastQuestReset;
    
    // If never reset or last reset was more than 24h ago
    if (lastReset == null || now.difference(lastReset).inHours >= 24) {
      print('🔄 Resetting Daily Quests...');
      
      final Map<String, DailyQuestState> defaultQuests = {
        'complete_levels': DailyQuestState(
          id: 'complete_levels',
          currentProgress: 0,
          target: 3,
          isClaimed: false,
          lastUpdated: now,
        ),
        'perfect_levels': DailyQuestState(
          id: 'perfect_levels',
          currentProgress: 0,
          target: 1,
          isClaimed: false,
          lastUpdated: now,
        ),
        'solve_puzzles': DailyQuestState(
          id: 'solve_puzzles',
          currentProgress: 0,
          target: 5,
          isClaimed: false,
          lastUpdated: now,
        ),
        'use_hints': DailyQuestState(
          id: 'use_hints',
          currentProgress: 0,
          target: 2,
          isClaimed: false,
          lastUpdated: now,
        ),
      };

      final updatedProgress = _user!.progress.copyWith(
        dailyQuests: defaultQuests,
        lastQuestReset: now,
      );

      await _updateUserData({'progress': updatedProgress.toMap()});
      _user = _user!.copyWith(progress: updatedProgress);
      notifyListeners();
    }
  }

  /// Update quest progress with Firestore Transaction
  Future<void> updateQuestProgress(String questId, int increment, {int? levelNumber, int? score, int? timeInSeconds}) async {
    if (_user == null) return;
    
    // Ensure quests are fresh
    await _checkAndResetQuests();

    final quests = Map<String, DailyQuestState>.from(_user!.progress.dailyQuests);
    if (!quests.containsKey(questId)) return;

    final quest = quests[questId]!;
    if (quest.isClaimed || quest.currentProgress >= quest.target) return;

    try {
      final userRef = _firebase.firestore.collection(FirebaseConstants.collectionUsers).doc(_user!.uid);
      
      await _firebase.firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);
        if (!snapshot.exists) return;
        
        final data = snapshot.data() as Map<String, dynamic>;
        final progressData = Map<String, dynamic>.from(data['progress'] ?? {});
        final dailyQuestsData = Map<String, dynamic>.from(progressData['daily_quests'] ?? {});
        
        if (dailyQuestsData.containsKey(questId)) {
          final qData = Map<String, dynamic>.from(dailyQuestsData[questId]);
          if (qData['is_claimed'] == true) return;
          
          int oldProgress = qData['current_progress'] ?? 0;
          int target = qData['target'] ?? 1;
          int newProgress = oldProgress + increment;
          
          qData['current_progress'] = newProgress;
          qData['last_updated'] = FieldValue.serverTimestamp();
          
          dailyQuestsData[questId] = qData;
          progressData['daily_quests'] = dailyQuestsData;
          
          transaction.update(userRef, {'progress': progressData});
          
          // Trigger local effects after transaction success
          if (newProgress >= target && oldProgress < target) {
             _onQuestAccomplished(questId, 
               levelNumber: levelNumber, score: score, timeInSeconds: timeInSeconds);
          }
        }
      });

      // Update local state after transaction
      final newLocalProgress = quest.currentProgress + increment;
      quests[questId] = quest.copyWith(currentProgress: newLocalProgress);
      _user = _user!.copyWith(progress: _user!.progress.copyWith(dailyQuests: quests));
      notifyListeners();

    } catch (e) {
      print('❌ Error updating quest progress: $e');
    }
  }

  Future<void> _onQuestAccomplished(String questId, {int? levelNumber, int? score, int? timeInSeconds}) async {
    HapticService.success();
    
    // 🌍 Get user's language preference from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code') ?? 'ar';
    final isArabic = languageCode == 'ar';
    
    String questName = questId;
    if (questId == 'complete_levels') {
      questName = isArabic ? 'إكمال المستويات' : 'Complete Levels';
    } else if (questId == 'perfect_levels') {
      questName = isArabic ? 'المستويات المثالية' : 'Perfect Levels';
    } else if (questId == 'solve_puzzles') {
      questName = isArabic ? 'حل الألغاز' : 'Solve Puzzles';
    } else if (questId == 'use_hints') {
      questName = isArabic ? 'استخدام التلميحات' : 'Use Hints';
    }
    
    // 🎯 Build detailed message with level info
    String detailedMessage;
    if (levelNumber != null && score != null) {
      if (isArabic) {
        detailedMessage = 'مهمة: $questName\n';
        detailedMessage += 'المستوى: $levelNumber | النقاط: $score';
        if (timeInSeconds != null) {
          final minutes = timeInSeconds ~/ 60;
          final seconds = timeInSeconds % 60;
          detailedMessage += '\nالوقت: ${minutes}:${seconds.toString().padLeft(2, '0')}';
        }
        detailedMessage += '\nاطلب مكافأتك!';
      } else {
        detailedMessage = 'Quest: $questName\n';
        detailedMessage += 'Level: $levelNumber | Score: $score';
        if (timeInSeconds != null) {
          final minutes = timeInSeconds ~/ 60;
          final seconds = timeInSeconds % 60;
          detailedMessage += '\nTime: ${minutes}:${seconds.toString().padLeft(2, '0')}';
        }
        detailedMessage += '\nClaim your reward!';
      }
    } else {
      detailedMessage = isArabic 
          ? 'لقد أكملت مهمة يومية: $questName. اطلب مكافأتك!'
          : 'You completed a daily quest: $questName. Claim your reward!';
    }
    
    NotificationService().showNotification(
      title: isArabic ? 'مهمة مكتملة! 🏆' : 'Mission Accomplished! 🏆',
      body: detailedMessage,
      channelId: NotificationService.channelDaily,
    );
  }

  Future<void> claimQuestReward(String questId) async {
    if (_user == null) return;
    
    final quests = Map<String, DailyQuestState>.from(_user!.progress.dailyQuests);
    if (!quests.containsKey(questId)) return;

    final quest = quests[questId]!;
    if (quest.isClaimed || quest.currentProgress < quest.target) return;

    int rewardCoins = 0;
    if (questId == 'complete_levels') rewardCoins = 50;
    else if (questId == 'perfect_levels') rewardCoins = 30;
    else if (questId == 'solve_puzzles') rewardCoins = 20;
    else if (questId == 'use_hints') rewardCoins = 20;

    try {
      final userRef = _firebase.firestore.collection(FirebaseConstants.collectionUsers).doc(_user!.uid);
      
      await _firebase.firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userRef);
        if (!snapshot.exists) return;
        
        final data = snapshot.data() as Map<String, dynamic>;
        final progressData = Map<String, dynamic>.from(data['progress'] ?? {});
        final dailyQuestsData = Map<String, dynamic>.from(progressData['daily_quests'] ?? {});
        final currencyData = Map<String, dynamic>.from(data['currency'] ?? {});

        if (dailyQuestsData.containsKey(questId)) {
          final qData = Map<String, dynamic>.from(dailyQuestsData[questId]);
          if (qData['is_claimed'] == true) return;

          qData['is_claimed'] = true;
          dailyQuestsData[questId] = qData;
          progressData['daily_quests'] = dailyQuestsData;
          
          currencyData['coins'] = (currencyData['coins'] ?? 0) + rewardCoins;
          currencyData['last_updated'] = FieldValue.serverTimestamp();

          transaction.update(userRef, {
            'progress': progressData,
            'currency': currencyData,
          });
        }
      });

      // Update local state
      quests[questId] = quest.copyWith(isClaimed: true);
      final newCurrency = _user!.currency.copyWith(coins: _user!.currency.coins + rewardCoins);
      
      _user = _user!.copyWith(
        progress: _user!.progress.copyWith(dailyQuests: quests),
        currency: newCurrency,
      );
      
      notifyListeners();
      HapticService.success();
      print('🎁 Claimed reward for $questId: $rewardCoins coins');
    } catch (e) {
      print('❌ Error claiming quest reward: $e');
    }
  }

  /// فحص إذا اشترى إزالة الإعلانات
  bool hasRemoveAds() {
    return _user?.purchases?.removeAds ?? false;
  }

  // ═══════════════════════════════════════════════════════════
  // 💎 STARTER PACK OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// فحص إذا كان حزمة البداية متاحة
  bool get isStarterPackAvailable {
    if (_user == null) return false;
    
    final progress = _user!.progress;
    
    // Check if pack is already disabled
    if (!progress.starterPackAvailable) return false;
    
    // Check if pack has expired (24 hours from account creation)
    if (progress.starterPackExpiresAt != null) {
      if (DateTime.now().isAfter(progress.starterPackExpiresAt!)) {
        return false;
      }
    }
    
    // Check if already purchased
    if (_user!.purchases?.purchasedItems.contains('starter_pack') ?? false) {
      return false;
    }
    
    return true;
  }

  /// شراء حزمة البداية
  Future<Map<String, dynamic>> purchaseStarterPack({
    required String productId,
    required double amountUsd,
  }) async {
    if (_user == null) return {'success': false, 'error': 'Not logged in'};
    if (!isStarterPackAvailable) {
      return {'success': false, 'error': 'Starter pack not available'};
    }

    try {
      // TODO: Verify IAP purchase with actual IAP service
      // For now, we'll mock the verification
      bool purchaseVerified = true; // Replace with actual IAP verification

      if (!purchaseVerified) {
        return {'success': false, 'error': 'Purchase verification failed'};
      }

      // Award starter pack rewards
      // Example: 1000 coins, 50 diamonds, 5 arena tickets
      final coinReward = 1000;
      final diamondReward = 50;
      final ticketReward = 5;

      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins + coinReward,
        diamonds: _user!.currency.diamonds + diamondReward,
        arenaTickets: _user!.currency.arenaTickets + ticketReward,
        lastUpdated: DateTime.now(),
      );

      // Disable starter pack after purchase
      final newProgress = _user!.progress.copyWith(
        starterPackAvailable: false,
      );

      // Update purchases record
      final newPurchases = UserPurchases(
        removeAds: _user?.purchases?.removeAds ?? false,
        removeAdsPurchasedAt: _user?.purchases?.removeAdsPurchasedAt,
        totalSpentUsd: (_user?.purchases?.totalSpentUsd ?? 0) + amountUsd,
        purchasedItems: [
          ...(_user?.purchases?.purchasedItems ?? []),
          productId,
        ],
      );

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'progress': newProgress.toMap(),
        'purchases': newPurchases.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        progress: newProgress,
        purchases: newPurchases,
      );

      notifyListeners();

      // 🔒 Log transaction using SecurityService (passive log)
      await _security.logTransaction(
        transactionType: 'starter_pack',
        productId: productId,
        amountUsd: amountUsd,
        rewards: {
          'coins': coinReward,
          'diamonds': diamondReward,
          'arena_tickets': ticketReward,
        },
      );

      HapticService.success();
      print('💎 Starter Pack purchased! Awarded: $coinReward coins, $diamondReward diamonds, $ticketReward tickets');

      return {
        'success': true,
        'coins': coinReward,
        'diamonds': diamondReward,
        'arenaTickets': ticketReward,
      };
    } catch (e) {
      print('❌ Error purchasing starter pack: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// تعطيل حزمة البداية (مثلاً بعد انتهاء الوقت)
  Future<void> disableStarterPack() async {
    if (_user == null) return;
    if (!_user!.progress.starterPackAvailable) return;

    try {
      final newProgress = _user!.progress.copyWith(
        starterPackAvailable: false,
      );

      await _updateUserData({'progress': newProgress.toMap()});
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();

      print('🚫 Starter pack disabled');
    } catch (e) {
      print('❌ Error disabling starter pack: $e');
    }
  }

  /// شراء الباقة المميزة (Premium Pass)
  /// Simulates IAP purchase with passive logging
  Future<Map<String, dynamic>> purchasePremiumPass({
    required String productId,
    required double amountUsd,
  }) async {
    if (_user == null) return {'success': false, 'error': 'Not logged in'};
    if (_user?.purchases?.isPremium ?? false) {
      return {'success': false, 'error': 'Already premium'};
    }

    try {
      // Simulate IAP verification (Free Tier Architecture)
      // In production, this would verify with actual IAP service
      bool purchaseVerified = true;

      if (!purchaseVerified) {
        return {'success': false, 'error': 'Purchase verification failed'};
      }

      // Award Premium Pass rewards
      // Example: 2000 coins, 100 diamonds, 10 arena tickets, premium status
      final coinReward = 2000;
      final diamondReward = 100;
      final ticketReward = 10;

      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins + coinReward,
        diamonds: _user!.currency.diamonds + diamondReward,
        arenaTickets: _user!.currency.arenaTickets + ticketReward,
        lastUpdated: DateTime.now(),
      );

      // Set premium status
      final newPurchases = UserPurchases(
        removeAds: true, // Premium includes ad removal
        removeAdsPurchasedAt: DateTime.now(),
        isPremium: true,
        premiumPurchasedAt: DateTime.now(),
        totalSpentUsd: (_user?.purchases?.totalSpentUsd ?? 0) + amountUsd,
        purchasedItems: [
          ...(_user?.purchases?.purchasedItems ?? []),
          productId,
        ],
      );

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'purchases': newPurchases.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        purchases: newPurchases,
      );

      notifyListeners();

      // 🔒 Log transaction using SecurityService (passive log)
      await _security.logTransaction(
        transactionType: 'premium_pass',
        productId: productId,
        amountUsd: amountUsd,
        rewards: {
          'coins': coinReward,
          'diamonds': diamondReward,
          'arena_tickets': ticketReward,
          'premium_status': true,
          'ads_removed': true,
        },
      );

      HapticService.success();
      print('💎 Premium Pass purchased! Awarded: $coinReward coins, $diamondReward diamonds, $ticketReward tickets');

      return {
        'success': true,
        'rewards': {
          'coins': coinReward,
          'diamonds': diamondReward,
          'arena_tickets': ticketReward,
        },
      };
    } catch (e) {
      print('❌ Error purchasing Premium Pass: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🏟️ ARENA OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// بدء جولة في الساحة
  Future<bool> startArenaRun({bool useTicket = false}) async {
    if (_user == null) return false;
    if (_user!.progress.currentArenaRun != null && _user!.progress.currentArenaRun!.isActive) {
      print('⚠️ Already in an active arena run');
      return false;
    }

    // 1. Check entry fee
    int coinsToSpend = useTicket ? 0 : 500;
    int ticketsToSpend = useTicket ? 1 : 0;

    if (!canAfford(coins: coinsToSpend, arenaTickets: ticketsToSpend)) {
      print('❌ Cannot afford arena entry');
      return false;
    }

    try {
      // 2. Deduct fee
      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins - coinsToSpend,
        arenaTickets: _user!.currency.arenaTickets - ticketsToSpend,
        lastUpdated: DateTime.now(),
      );

      // 3. Create Arena State
      final newArenaState = ArenaState(startedAt: DateTime.now());
      final newProgress = _user!.progress.copyWith(currentArenaRun: newArenaState);

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'progress': newProgress.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        progress: newProgress,
      );
      notifyListeners();

      print('🏟️ Arena run started!');
      return true;
    } catch (e) {
      print('❌ Error starting arena run: $e');
      return false;
    }
  }

  /// تسجيل فوز في الساحة
  Future<void> recordArenaWin() async {
    final arena = _user?.progress.currentArenaRun;
    if (arena == null || !arena.isActive) return;

    try {
      int newWins = arena.currentWins + 1;
      final updatedArena = arena.copyWith(currentWins: newWins);
      
      // If reached 5 wins, end run automatically
      if (newWins >= 5) {
        await endArenaRun(isCompleted: true);
      } else {
        final newProgress = _user!.progress.copyWith(currentArenaRun: updatedArena);
        await _updateUserData({'progress': newProgress.toMap()});
        _user = _user!.copyWith(progress: newProgress);
        notifyListeners();
      }
      
      print('🎉 Arena win recorded: $newWins/5');
    } catch (e) {
      print('❌ Error recording arena win: $e');
    }
  }

  /// تسجيل خسارة في الساحة
  Future<void> recordArenaLoss() async {
    final arena = _user?.progress.currentArenaRun;
    if (arena == null || !arena.isActive) return;

    try {
      int newLosses = arena.currentLosses + 1;
      final updatedArena = arena.copyWith(currentLosses: newLosses);
      
      // If reached 3 losses, end run automatically
      if (newLosses >= 3) {
        await endArenaRun(isCompleted: false);
      } else {
        final newProgress = _user!.progress.copyWith(currentArenaRun: updatedArena);
        await _updateUserData({'progress': newProgress.toMap()});
        _user = _user!.copyWith(progress: newProgress);
        notifyListeners();
      }
      
      print('💔 Arena loss recorded: $newLosses/3');
    } catch (e) {
      print('❌ Error recording arena loss: $e');
    }
  }

  /// إنهاء جولة الساحة وتوزيع الجوائز
  Future<void> endArenaRun({required bool isCompleted}) async {
    final arena = _user?.progress.currentArenaRun;
    if (arena == null) return;

    try {
      final finalArena = arena.copyWith(isActive: false);
      final wins = finalArena.currentWins;

      // Logic for Rewards:
      // 0 wins: 50 coins
      // 3 wins: 500 coins (Entry refund)
      // 5 wins: Grand Prize (Diamond Chest - e.g. 50 coins + 5 diamonds + 1 Arena Title)
      
      int coinsReward = 0;
      int diamondsReward = 0;

      if (wins >= 5) {
        coinsReward = 1000; // Grand Prize
        diamondsReward = 10;
      } else if (wins >= 3) {
        coinsReward = 500; // Refund
      } else if (wins > 0) {
        coinsReward = wins * 50; // Performance
      } else {
        coinsReward = 50; // Consolation
      }

      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins + coinsReward,
        diamonds: _user!.currency.diamonds + diamondsReward,
        lastUpdated: DateTime.now(),
      );

      final newProgress = _user!.progress.copyWith(currentArenaRun: finalArena);

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'progress': newProgress.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        progress: newProgress,
      );
      notifyListeners();

      print('🏁 Arena run ended. Wins: $wins. Reward: $coinsReward coins, $diamondsReward diamonds');
    } catch (e) {
      print('❌ Error ending arena run: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // ⚔️ ELO RATING OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// تحديث الـ ELO بعد مباراة
  Future<void> updateEloRating(int opponentElo, bool won) async {
    if (_user == null) return;

    final currentElo = _user!.progress.eloRating;
    const int kFactor = 32;

    // Expected Score
    double expectedScore = 1 / (1 + math.pow(10, (opponentElo - currentElo) / 400));
    double actualScore = won ? 1.0 : 0.0;

    int newElo = (currentElo + kFactor * (actualScore - expectedScore)).round();

    try {
      final newProgress = _user!.progress.copyWith(eloRating: newElo);
      await _updateUserData({'progress': newProgress.toMap()});
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();
      print('⚔️ ELO Updated: $currentElo -> $newElo');

      // 📜 Record match history
      await _firebase.firestore.collection('users').doc(_user!.uid).collection('match_history').add({
        'opponentElo': opponentElo,
        'won': won,
        'oldElo': currentElo,
        'newElo': newElo,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error updating ELO/History: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🛣️ BRANCHING PATHS OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// اختيار مسار (طريق آمن أو طريق خطر)
  Future<void> choosePath(int levelNumber, String pathType) async {
    if (_user == null) return;

    try {
      final currentPaths = Map<int, String>.from(_user!.progress.chosenPaths);
      if (currentPaths[levelNumber] == pathType) return;

      currentPaths[levelNumber] = pathType;
      final newProgress = _user!.progress.copyWith(chosenPaths: currentPaths);

      await _updateUserData({'progress': newProgress.toMap()});
      _user = _user!.copyWith(progress: newProgress);
      notifyListeners();
      print('🛣️ Path chosen for Level $levelNumber: $pathType');
    } catch (e) {
      print('❌ Error choosing path: $e');
    }
  }

  // 🏆 VICTORY VAULT OPERATIONS
  
  /// فتح صندوق النصر (Victory Vault) والحصول على الجوائز
  Future<Map<String, dynamic>> openVictoryVault() async {
    if (_user == null) return {'success': false, 'error': 'Not logged in'};
    if (_user!.progress.victoryVaultProgress < 1.0) {
      return {'success': false, 'error': 'Vault not ready'};
    }

    try {
      final random = math.Random();
      final coinReward = 200 + random.nextInt(300); // 200-500 coins
      final diamondReward = 5 + random.nextInt(10); // 5-15 diamonds
      
      // Update Currency
      final newCurrency = _user!.currency.copyWith(
        coins: _user!.currency.coins + coinReward,
        diamonds: _user!.currency.diamonds + diamondReward,
      );

      // Reset Vault Progress
      final newProgress = _user!.progress.copyWith(
        victoryVaultProgress: 0.0,
      );

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'progress': newProgress.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        progress: newProgress,
      );
      
      notifyListeners();

      return {
        'success': true,
        'coins': coinReward,
        'diamonds': diamondReward,
      };
    } catch (e) {
      print('❌ Error opening vault: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// فحص تقدم صندوق النصر بعد الفوز بالمستوى
  /// Called after level win to increment vault progress
  Future<void> checkVictoryVault(int score) async {
    if (_user == null) return;

    try {
      final oldProgress = _user!.progress;
      
      // Calculate progress increment based on score (5% per level win)
      double progressIncrement = 0.05;
      double newVaultProgress = (oldProgress.victoryVaultProgress + progressIncrement).clamp(0.0, 1.0);

      final updatedProgress = oldProgress.copyWith(
        victoryVaultProgress: newVaultProgress,
      );

      // Optimistic Update
      _user = _user!.copyWith(progress: updatedProgress);
      notifyListeners();

      await _updateUserData({'progress': updatedProgress.toMap()});

      print('🏆 Victory Vault Progress: ${(newVaultProgress * 100).toStringAsFixed(1)}%');

      // Trigger notification if vault is full
      if (newVaultProgress >= 1.0) {
        HapticService.success();
        NotificationService().showNotification(
          title: '🏆 Victory Vault Ready!',
          body: 'Your Victory Vault is full! Open it to claim your rewards!',
          channelId: NotificationService.channelDaily,
        );
      }
    } catch (e) {
      print('❌ Error checking victory vault: $e');
    }
  }

  /// فتح صندوق النصر (Victory Vault) بعد الشراء
  /// Verifies IAP purchase, awards gems, resets progress, and logs transaction
  Future<Map<String, dynamic>> unlockVictoryVault({
    required String productId,
    required double amountUsd,
  }) async {
    if (_user == null) return {'success': false, 'error': 'Not logged in'};
    if (_user!.progress.victoryVaultProgress < 1.0) {
      return {'success': false, 'error': 'Vault not ready'};
    }

    try {
      // TODO: Verify IAP purchase with actual IAP service
      // For now, we'll mock the verification
      bool purchaseVerified = true; // Replace with actual IAP verification

      if (!purchaseVerified) {
        return {'success': false, 'error': 'Purchase verification failed'};
      }

      // Award the gems (500 Diamonds)
      final diamondReward = 500;
      final newCurrency = _user!.currency.copyWith(
        diamonds: _user!.currency.diamonds + diamondReward,
        lastUpdated: DateTime.now(),
      );

      // Reset Vault Progress
      final newProgress = _user!.progress.copyWith(
        victoryVaultProgress: 0.0,
      );

      // Update purchases record
      final newPurchases = UserPurchases(
        removeAds: _user?.purchases?.removeAds ?? false,
        removeAdsPurchasedAt: _user?.purchases?.removeAdsPurchasedAt,
        totalSpentUsd: (_user?.purchases?.totalSpentUsd ?? 0) + amountUsd,
        purchasedItems: [
          ...(_user?.purchases?.purchasedItems ?? []),
          productId,
        ],
      );

      await _updateUserData({
        'currency': newCurrency.toMap(),
        'progress': newProgress.toMap(),
        'purchases': newPurchases.toMap(),
      });

      _user = _user!.copyWith(
        currency: newCurrency,
        progress: newProgress,
        purchases: newPurchases,
      );

      notifyListeners();

      // 🔒 Log transaction using SecurityService (passive log)
      await _security.logTransaction(
        transactionType: 'vault_unlock',
        productId: productId,
        amountUsd: amountUsd,
        rewards: {
          'diamonds': diamondReward,
          'vault_progress_before': 1.0,
          'vault_progress_after': 0.0,
        },
      );

      HapticService.success();
      print('💎 Victory Vault unlocked! Awarded $diamondReward diamonds');

      return {
        'success': true,
        'diamonds': diamondReward,
      };
    } catch (e) {
      print('❌ Error unlocking vault: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🛠️ HELPERS
  // ═══════════════════════════════════════════════════════════

  /// تحديث بيانات المستخدم في Firebase
  Future<void> _updateUserData(Map<String, dynamic> data) async {
    if (_user == null) return;

    await _firebase.firestore
        .collection(FirebaseConstants.collectionUsers)
        .doc(_user!.uid)
        .update(data);
  }

  /// تعيين حالة التحميل
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// إعادة تعيين
  void reset() {
    _user = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}