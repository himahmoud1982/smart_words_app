import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'firebase_service.dart';
import '../models/puzzle_model.dart';
import '../utils/constants.dart';
import '../utils/text_normalizer.dart';

// ═══════════════════════════════════════════════════════════════
// 🧩 PUZZLE REPOSITORY
// ═══════════════════════════════════════════════════════════════

class PuzzleRepository {
  // Singleton
  static final PuzzleRepository _instance = PuzzleRepository._internal();
  factory PuzzleRepository() => _instance;
  PuzzleRepository._internal();

  // Services
  final FirebaseService _firebase = FirebaseService();

  // ═══════════════════════════════════════════════════════════
  // 📥 GET PUZZLES
  // ═══════════════════════════════════════════════════════════

  /// جلب ألغاز حسب المعايير
  Future<List<Puzzle>> getPuzzles({
    required String language,
    required String type,
    required String difficulty,
    int limit = 20,
    bool isHard = false, // 💀 Target the hard collection
  }) async {
    try {
      // 1. Normalize data to lowercase to avoid Case Sensitivity issues
      final searchType = type.toLowerCase();
      final searchDiff = difficulty.toLowerCase();

      print('🔍 Fetching puzzles: lang=$language, type=$searchType, diff=$searchDiff, limit=$limit');

      // 🏰 SWITCH COLLECTION IF HARD
      final collectionName = isHard 
          ? FirebaseConstants.collectionExpertPuzzles 
          : FirebaseConstants.collectionPuzzles;

      final query = _firebase.firestore
          .collection(collectionName)
          .where('language', isEqualTo: language)
          .where('type', isEqualTo: searchType) // Use normalized value
          .where('difficulty', isEqualTo: searchDiff) // Use normalized value
          .where('is_active', isEqualTo: true)
          .orderBy(FieldPath.documentId); // DETERMINISTIC ORDERING: Critical for multiplayer sync

      final snapshot = await query.limit(limit).get();

      if (snapshot.docs.isEmpty) {
        print('⚠️ No puzzles found for: $language/$searchType/$searchDiff');
        return [];
      }

      // 2. Remove Strict Filter - Trust the DB query to avoid double filtering mismatches
      var puzzles = snapshot.docs
          .map((doc) => PuzzleFactory.fromFirestore(doc))
          .toList();
      
      print('✅ Fetched ${puzzles.length} puzzles successfully');
      return puzzles;
    } catch (e) {
      print('❌ Error fetching puzzles: $e');
      // If you see a link like https://console.firebase.google.com... it means a missing Index.
      return [];
    }
  }

  /// جلب مجموعة من الألغاز العشوائية
  Future<List<Puzzle>> getRandomPuzzles({
    required String language,
    required String type,
    required String difficulty,
    required int count,
    List<String>? excludeIds,
  }) async {
    try {
      final puzzles = await getPuzzles(
        language: language,
        type: type,
        difficulty: difficulty,
        limit: 200,
      );
      
      if (puzzles.isEmpty) return [];

      // Filter out excluded IDs
      var filtered = puzzles;
      if (excludeIds != null && excludeIds.isNotEmpty) {
        filtered = puzzles.where((p) => !excludeIds.contains(p.id)).toList();
      }

      // If we don't have enough filtered puzzles, fallback to using all available (except maybe strictly current)
      if (filtered.length < count) {
        filtered = puzzles;
      }

      filtered.shuffle();
      
      // Return up to 'count' puzzles
      return filtered.take(count).toList();
    } catch (e) {
      print('❌ Error getting random puzzles: $e');
      return [];
    }
  }

  /// جلب لغز واحد عشوائي
  Future<Puzzle?> getRandomPuzzle({
    required String language,
    required String type,
    required String difficulty,
    int? seed,
    List<String>? excludeIds,
  }) async {
    final puzzles = await getRandomPuzzles(
      language: language,
      type: type,
      difficulty: difficulty,
      count: 1,
      excludeIds: excludeIds,
    );
    return puzzles.isNotEmpty ? puzzles.first : null;
  }

  /// إنشاء لغز احتياطي عند عدم وجود بيانات
  Puzzle _generateFallbackPuzzle(String language, String type, String difficulty) {
    print('🎲 Generating fallback puzzle for $language - $type');
    
    if (type == 'anagram') {
      return AnagramPuzzle(
        id: 'fallback_anagram_${DateTime.now().millisecondsSinceEpoch}',
        language: language,
        difficulty: difficulty,
        word: language == 'ar' ? 'سعادة' : 'HEALTH',
        scrambled: language == 'ar' ? 'ةدعاس' : 'LTHEAH',
        hint: language == 'ar' ? 'شعور جميل' : 'Good physical condition',
        category: 'general',
        points: 10,
        hash: 'fallback_hash',
        isActive: true,
        createdAt: DateTime.now(),
      );
    } else {
      // Word Builder Fallback
      if (language == 'ar') {
        return WordBuilderPuzzle(
          id: 'fallback_wb_${DateTime.now().millisecondsSinceEpoch}',
          language: language,
          difficulty: difficulty,
          grid: [
            ['ك', 'ت', 'ا'],
            ['ب', 'ر', 'م'],
            ['ق', 'ل', 'م'],
          ],
          targetWords: ['كتب', 'قلم', 'رتب', 'قل', 'بكر', 'مر'],
          minWords: 3,
          totalPossible: 6,
          hint: 'أدوات الكتابة والقراءة',
          category: 'school',
          points: 15,
          hash: 'fallback_hash',
          isActive: true,
          createdAt: DateTime.now(),
        );
      } else {
        return WordBuilderPuzzle(
          id: 'fallback_wb_${DateTime.now().millisecondsSinceEpoch}',
          language: language,
          difficulty: difficulty,
          grid: [
            ['W', 'O', 'R'],
            ['D', 'S', 'E'],
            ['A', 'R', 'T'],
          ],
          targetWords: ['WORD', 'WORDS', 'READ', 'ART', 'EAR', 'RED'],
          minWords: 3,
          totalPossible: 6,
          hint: 'Language and Creativity',
          category: 'school',
          points: 15,
          hash: 'fallback_hash',
          isActive: true,
          createdAt: DateTime.now(),
        );
      }
    }
  }

  /// جلب لغز محدد بالـ ID
  Future<Puzzle?> getPuzzleById(String puzzleId) async {
    try {
      final doc = await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzleId)
          .get();

      if (!doc.exists) {
        print('⚠️ Puzzle not found: $puzzleId');
        return null;
      }

      return PuzzleFactory.fromFirestore(doc);
    } catch (e) {
      print('❌ Error fetching puzzle: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📤 CREATE PUZZLE
  // ═══════════════════════════════════════════════════════════

  /// إضافة لغز جديد
  Future<bool> addPuzzle(Puzzle puzzle) async {
    try {
      // 1. فحص التكرار
      final isDup = await isDuplicate(puzzle.hash);
      if (isDup) {
        print('⚠️ Duplicate puzzle detected');
        return false;
      }

      // 2. إضافة للـ Firestore
      await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzle.id)
          .set(puzzle.toMap());

      print('✅ Puzzle added successfully: ${puzzle.id}');
      return true;
    } catch (e) {
      print('❌ Error adding puzzle: $e');
      return false;
    }
  }

  /// إضافة ألغاز متعددة (Bulk)
  Future<Map<String, int>> addPuzzlesBulk(List<Puzzle> puzzles) async {
    int success = 0;
    int duplicates = 0;
    int errors = 0;

    for (var puzzle in puzzles) {
      try {
        final added = await addPuzzle(puzzle);
        if (added) {
          success++;
        } else {
          duplicates++;
        }
      } catch (e) {
        errors++;
      }
    }

    return {
      'success': success,
      'duplicates': duplicates,
      'errors': errors,
    };
  }

  // ═══════════════════════════════════════════════════════════
  // ✏️ UPDATE PUZZLE
  // ═══════════════════════════════════════════════════════════

  /// تحديث لغز
  Future<bool> updatePuzzle(String puzzleId, Map<String, dynamic> updates) async {
    try {
      await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzleId)
          .update({
        ...updates,
        'updated_at': FieldValue.serverTimestamp(),
      });

      print('✅ Puzzle updated: $puzzleId');
      return true;
    } catch (e) {
      print('❌ Error updating puzzle: $e');
      return false;
    }
  }

  /// تحديث عداد الاستخدام
  Future<void> incrementUsageCount(String puzzleId) async {
    try {
      await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzleId)
          .update({
        'usage_count': FieldValue.increment(1),
      });
    } catch (e) {
      print('❌ Error incrementing usage: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🗑️ DELETE PUZZLE
  // ═══════════════════════════════════════════════════════════

  /// حذف لغز
  Future<bool> deletePuzzle(String puzzleId) async {
    try {
      await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzleId)
          .delete();

      print('✅ Puzzle deleted: $puzzleId');
      return true;
    } catch (e) {
      print('❌ Error deleting puzzle: $e');
      return false;
    }
  }

  /// تعطيل لغز (بدل الحذف)
  Future<bool> deactivatePuzzle(String puzzleId) async {
    return await updatePuzzle(puzzleId, {'is_active': false});
  }

  /// تفعيل لغز
  Future<bool> activatePuzzle(String puzzleId) async {
    return await updatePuzzle(puzzleId, {'is_active': true});
  }

  // ═══════════════════════════════════════════════════════════
  // 🔍 DUPLICATE CHECK
  // ═══════════════════════════════════════════════════════════

  /// فحص التكرار بالـ Hash
  Future<bool> isDuplicate(String hash) async {
    try {
      final snapshot = await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .where('hash', isEqualTo: hash)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Error checking duplicate: $e');
      return false;
    }
  }

  /// فحص تكرار Anagram
  Future<bool> isAnagramDuplicate({
    required String word,
    required String language,
  }) async {
    final hash = PuzzleHashGenerator.generateAnagramHash(
      word: word,
      language: language,
    );
    return await isDuplicate(hash);
  }

  /// فحص تكرار Word Builder
  Future<bool> isWordBuilderDuplicate({
    required List<String> targetWords,
    required List<List<String>> grid,
    required String language,
  }) async {
    final hash = PuzzleHashGenerator.generateWordBuilderHash(
      targetWords: targetWords,
      grid: grid,
      language: language,
    );
    return await isDuplicate(hash);
  }

  // ═══════════════════════════════════════════════════════════
  // 📊 STATISTICS
  // ═══════════════════════════════════════════════════════════

  /// الحصول على إحصائيات لغز
  Future<PuzzleStats?> getPuzzleStats(String puzzleId) async {
    try {
      final doc = await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .doc(puzzleId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      return PuzzleStats(
        puzzleId: puzzleId,
        usageCount: data['usage_count'] ?? 0,
        createdAt: (data['created_at'] as Timestamp).toDate(),
        isActive: data['is_active'] ?? true,
      );
    } catch (e) {
      print('❌ Error getting puzzle stats: $e');
      return null;
    }
  }

  /// عدد الألغاز الكلي
  Future<int> getTotalPuzzlesCount() async {
    try {
      final snapshot = await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .where('is_active', isEqualTo: true)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      print('❌ Error getting total count: $e');
      return 0;
    }
  }

  /// الحصول على أعداد الألغاز بشكل مفصل (هرمي)
  Future<Map<String, dynamic>> getDetailedPuzzleCounts() async {
    try {
      final snapshot = await _firebase.firestore
          .collection(FirebaseConstants.collectionPuzzles)
          .where('is_active', isEqualTo: true)
          .get();

      final Map<String, int> typeCounts = {};
      final Map<String, int> diffCounts = {}; // format: "type_diff"
      final Map<String, int> langCounts = {}; // format: "type_diff_lang"

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final type = data['type'] as String? ?? 'unknown';
        final diff = data['difficulty'] as String? ?? 'unknown';
        final lang = data['language'] as String? ?? 'unknown';

        // 1. Count by Type
        typeCounts[type] = (typeCounts[type] ?? 0) + 1;

        // 2. Count by Type + Difficulty
        final diffKey = '${type}_$diff';
        diffCounts[diffKey] = (diffCounts[diffKey] ?? 0) + 1;

        // 3. Count by Type + Difficulty + Language
        final langKey = '${type}_${diff}_$lang';
        langCounts[langKey] = (langCounts[langKey] ?? 0) + 1;
      }

      return {
        'types': typeCounts,
        'difficulties': diffCounts,
        'languages': langCounts,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      print('❌ Error getting detailed counts: $e');
      return {'types': {}, 'difficulties': {}, 'languages': {}, 'total': 0};
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎲 PUZZLE GENERATION HELPERS
  // ═══════════════════════════════════════════════════════════

  /// إنشاء Anagram puzzle
  Future<AnagramPuzzle> createAnagramPuzzle({
    required String word,
    required String hint,
    required String language,
    required String difficulty,
    String category = 'general',
  }) async {
    // خلط الكلمة
    final scrambled = TextNormalizer.scramble(word);

    // حساب النقاط
    final points = _calculatePoints(difficulty, word.length);

    // إنشاء Hash
    final hash = PuzzleHashGenerator.generateAnagramHash(
      word: word,
      language: language,
    );

    // إنشاء ID
    final id = 'auto_${language}_anag_${DateTime.now().millisecondsSinceEpoch}';

    return AnagramPuzzle(
      id: id,
      language: language,
      difficulty: difficulty,
      word: word,
      scrambled: scrambled,
      hint: hint,
      category: category,
      points: points,
      hash: hash,
      createdAt: DateTime.now(),
      creationMethod: 'manual',
    );
  }

  /// حساب النقاط حسب الصعوبة
  int _calculatePoints(String difficulty, int wordLength) {
    final basePoints = GameConstants.pointsByDifficulty[difficulty] ?? 10;
    return basePoints + (wordLength * 2);
  }

  /// جلب ألغاز تسلسلية حسب المستوى
  Future<List<Puzzle>> getSequentialPuzzles({
    required String language,
    required String type,
    required String difficulty,
    required int offset,
    required int limit,
    bool isHard = false, // 💀 Target the hard collection
  }) async {
    try {
      final searchType = type.toLowerCase();
      final searchDiff = difficulty.toLowerCase();
      
      // 🏰 SWITCH COLLECTION IF HARD
      final collectionName = isHard 
          ? FirebaseConstants.collectionExpertPuzzles 
          : FirebaseConstants.collectionPuzzles;

      // 1. Build Base Query
      final baseQuery = _firebase.firestore
          .collection(collectionName)
          .where('language', isEqualTo: language)
          .where('type', isEqualTo: searchType)
          .where('difficulty', isEqualTo: searchDiff)
          .where('is_active', isEqualTo: true)
          .orderBy(FieldPath.documentId);

      // 2. Get Total Count
      final countSnapshot = await baseQuery.count().get();
      final total = countSnapshot.count ?? 0;
      
      if (total == 0) return [];

      // 3. Cycle Determination
      final cycleNumber = offset ~/ total;
      final effectiveOffset = offset % total;
      
      print('🔄 Fetch Logic: Level Offset $offset | Cycle $cycleNumber | Effective Offset $effectiveOffset | Total $total');

      if (cycleNumber == 0) {
        // 🔹 FIRST PASS: Pure Sequential (as designed)
        final fetchLimit = min(total, effectiveOffset + limit);
        final snapshot = await baseQuery.limit(fetchLimit).get();
        
        var puzzles = snapshot.docs
            .skip(effectiveOffset)
            .map((doc) => PuzzleFactory.fromFirestore(doc))
            .toList();

        // Handle Wrap-around within cycle 0 if needed (edge case)
        if (puzzles.length < limit && total > puzzles.length) {
          final remaining = limit - puzzles.length;
          final wrapSnapshot = await baseQuery.limit(remaining).get();
          puzzles.addAll(wrapSnapshot.docs.map((doc) => PuzzleFactory.fromFirestore(doc)));
        }
        return puzzles.take(limit).toList();
      } else {
        // 🔀 HIGHER CYCLES: Smart Shuffling
        // Fetch all puzzles in the pool for this category (limit to 500 for performance)
        final snapshot = await baseQuery.limit(500).get();
        final allPuzzles = snapshot.docs.map((doc) => PuzzleFactory.fromFirestore(doc)).toList();
        
        // Use a deterministic seed based on the cycle number
        // This ensures the shuffle is "Random" but "Consistent" for this specific cycle
        allPuzzles.shuffle(Random(cycleNumber + 100)); // Fixed seed per cycle
        
        // Pick the slice from the shuffled pool
        List<Puzzle> result = [];
        for (int i = 0; i < limit; i++) {
          result.add(allPuzzles[(effectiveOffset + i) % allPuzzles.length]);
        }
        
        print('🔀 SHUFFLED PASS: Returned ${result.length} puzzles from cycle $cycleNumber');
        return result;
      }
    } catch (e) {
      print('❌ Error in getSequentialPuzzles: $e');
      return [];
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 PUZZLE STATS MODEL
// ═══════════════════════════════════════════════════════════════

class PuzzleStats {
  final String puzzleId;
  final int usageCount;
  final DateTime createdAt;
  final bool isActive;

  PuzzleStats({
    required this.puzzleId,
    required this.usageCount,
    required this.createdAt,
    required this.isActive,
  });
}