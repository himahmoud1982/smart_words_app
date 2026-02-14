import '../models/puzzle_model.dart';
import '../services/puzzle_repository.dart';
import 'text_normalizer.dart';

// ═══════════════════════════════════════════════════════════════
// 🌱 SEED PUZZLES - ألغاز تجريبية للبداية
// ═══════════════════════════════════════════════════════════════

class SeedPuzzles {
  static final PuzzleRepository _puzzleRepo = PuzzleRepository();

  // ═══════════════════════════════════════════════════════════
  // 🚀 إضافة جميع الألغاز
  // ═══════════════════════════════════════════════════════════

  static Future<void> seedAllPuzzles() async {
    print('🌱 Starting to seed puzzles...');

    // Arabic Anagrams
    await _seedArabicAnagrams();

    // English Anagrams
    await _seedEnglishAnagrams();

    // Arabic Word Builders
    await _seedArabicWordBuilders();

    // English Word Builders
    await _seedEnglishWordBuilders();

    print('✅ All puzzles seeded successfully!');
  }

  // ═══════════════════════════════════════════════════════════
  // 🇸🇦 ARABIC ANAGRAMS
  // ═══════════════════════════════════════════════════════════

  static Future<void> _seedArabicAnagrams() async {
    final puzzles = [
      // Easy
      _createAnagram('كتاب', 'نقرأ منه', 'education', 'ar', 'easy'),
      _createAnagram('قلم', 'نكتب به', 'education', 'ar', 'easy'),
      _createAnagram('باب', 'مدخل البيت', 'home', 'ar', 'easy'),
      _createAnagram('ماء', 'نشربه', 'nature', 'ar', 'easy'),
      _createAnagram('شمس', 'نجم النهار', 'nature', 'ar', 'easy'),
      _createAnagram('قمر', 'نجم الليل', 'nature', 'ar', 'easy'),
      _createAnagram('زهر', 'نبات جميل', 'nature', 'ar', 'easy'),
      _createAnagram('طير', 'يطير في السماء', 'animals', 'ar', 'easy'),
      _createAnagram('سمك', 'يعيش في الماء', 'animals', 'ar', 'easy'),
      _createAnagram('بحر', 'ماء كثير', 'nature', 'ar', 'easy'),

      // Medium
      _createAnagram('مدرسة', 'مكان التعليم', 'places', 'ar', 'medium'),
      _createAnagram('حديقة', 'مكان للنباتات', 'places', 'ar', 'medium'),
      _createAnagram('مكتبة', 'مكان الكتب', 'places', 'ar', 'medium'),
      _createAnagram('طائرة', 'تطير في السماء', 'transport', 'ar', 'medium'),
      _createAnagram('سيارة', 'وسيلة نقل', 'transport', 'ar', 'medium'),
      _createAnagram('حاسوب', 'جهاز إلكتروني', 'technology', 'ar', 'medium'),
      _createAnagram('تلفاز', 'نشاهده', 'technology', 'ar', 'medium'),
      _createAnagram('موبايل', 'هاتف محمول', 'technology', 'ar', 'medium'),
      _createAnagram('صديق', 'رفيق', 'people', 'ar', 'medium'),
      _createAnagram('عائلة', 'الأهل', 'people', 'ar', 'medium'),

      // Hard
      _createAnagram('مستشفى', 'مكان العلاج', 'places', 'ar', 'hard'),
      _createAnagram('جامعة', 'مكان التعليم العالي', 'places', 'ar', 'hard'),
      _createAnagram('مطعم', 'نأكل فيه', 'places', 'ar', 'hard'),
      _createAnagram('مستقبل', 'ما سيأتي', 'time', 'ar', 'hard'),
      _createAnagram('تكنولوجيا', 'علم الآلات', 'science', 'ar', 'hard'),
      _createAnagram('برمجة', 'كتابة الكود', 'technology', 'ar', 'hard'),
      _createAnagram('معلومات', 'بيانات', 'technology', 'ar', 'hard'),
      _createAnagram('اختراع', 'ابتكار جديد', 'science', 'ar', 'hard'),
    ];

    for (var puzzle in puzzles) {
      await _addPuzzle(puzzle);
    }

    print('✅ Arabic Anagrams seeded');
  }

  // ═══════════════════════════════════════════════════════════
  // 🇺🇸 ENGLISH ANAGRAMS
  // ═══════════════════════════════════════════════════════════

  static Future<void> _seedEnglishAnagrams() async {
    final puzzles = [
      // Easy
      _createAnagram('book', 'we read it', 'education', 'en', 'easy'),
      _createAnagram('pen', 'we write with it', 'education', 'en', 'easy'),
      _createAnagram('door', 'entrance', 'home', 'en', 'easy'),
      _createAnagram('water', 'we drink it', 'nature', 'en', 'easy'),
      _createAnagram('sun', 'star of day', 'nature', 'en', 'easy'),
      _createAnagram('moon', 'star of night', 'nature', 'en', 'easy'),
      _createAnagram('tree', 'tall plant', 'nature', 'en', 'easy'),
      _createAnagram('bird', 'flies in sky', 'animals', 'en', 'easy'),
      _createAnagram('fish', 'lives in water', 'animals', 'en', 'easy'),
      _createAnagram('cat', 'pet animal', 'animals', 'en', 'easy'),

      // Medium
      _createAnagram('school', 'place of learning', 'places', 'en', 'medium'),
      _createAnagram('garden', 'place for plants', 'places', 'en', 'medium'),
      _createAnagram('library', 'place for books', 'places', 'en', 'medium'),
      _createAnagram('airplane', 'flies in sky', 'transport', 'en', 'medium'),
      _createAnagram('computer', 'electronic device', 'technology', 'en', 'medium'),
      _createAnagram('keyboard', 'typing device', 'technology', 'en', 'medium'),
      _createAnagram('mobile', 'phone', 'technology', 'en', 'medium'),
      _createAnagram('friend', 'companion', 'people', 'en', 'medium'),
      _createAnagram('family', 'relatives', 'people', 'en', 'medium'),
      _createAnagram('teacher', 'educator', 'people', 'en', 'medium'),

      // Hard
      _createAnagram('hospital', 'medical center', 'places', 'en', 'hard'),
      _createAnagram('university', 'higher education', 'places', 'en', 'hard'),
      _createAnagram('restaurant', 'eating place', 'places', 'en', 'hard'),
      _createAnagram('technology', 'modern science', 'science', 'en', 'hard'),
      _createAnagram('programming', 'coding', 'technology', 'en', 'hard'),
      _createAnagram('information', 'data', 'technology', 'en', 'hard'),
      _createAnagram('invention', 'new creation', 'science', 'en', 'hard'),
      _createAnagram('education', 'learning process', 'general', 'en', 'hard'),
    ];

    for (var puzzle in puzzles) {
      await _addPuzzle(puzzle);
    }

    print('✅ English Anagrams seeded');
  }

  // ═══════════════════════════════════════════════════════════
  // 🏗️ ARABIC WORD BUILDERS
  // ═══════════════════════════════════════════════════════════

  static Future<void> _seedArabicWordBuilders() async {
    final puzzles = [
      // Easy
      _createWordBuilder(
        [
          ['ك', 'ت', 'ا', 'ب'],
          ['م', 'د', 'ر', 'س'],
          ['ق', 'ل', 'م', 'ه'],
          ['ب', 'ي', 'ت', 'ن'],
        ],
        ['كتاب', 'قلم', 'بيت', 'مدرسة'],
        'كلمات تعليمية',
        'education',
        'ar',
        'easy',
      ),

      // Medium
      _createWordBuilder(
        [
          ['ش', 'م', 'س', 'ق'],
          ['ق', 'م', 'ر', 'ب'],
          ['ن', 'ج', 'و', 'م'],
          ['ك', 'و', 'ك', 'ب'],
        ],
        ['شمس', 'قمر', 'نجم', 'كوكب'],
        'أجرام سماوية',
        'nature',
        'ar',
        'medium',
      ),
    ];

    for (var puzzle in puzzles) {
      await _addPuzzle(puzzle);
    }

    print('✅ Arabic Word Builders seeded');
  }

  // ═══════════════════════════════════════════════════════════
  // 🏗️ ENGLISH WORD BUILDERS
  // ═══════════════════════════════════════════════════════════

  static Future<void> _seedEnglishWordBuilders() async {
    final puzzles = [
      // Easy
      _createWordBuilder(
        [
          ['c', 'a', 't', 's'],
          ['d', 'o', 'g', 'r'],
          ['b', 'i', 'r', 'd'],
          ['f', 'i', 's', 'h'],
        ],
        ['cat', 'dog', 'bird', 'fish'],
        'animals',
        'animals',
        'en',
        'easy',
      ),

      // Medium
      _createWordBuilder(
        [
          ['s', 'u', 'n', 'k'],
          ['m', 'o', 'o', 'n'],
          ['s', 't', 'a', 'r'],
          ['s', 'k', 'y', 'l'],
        ],
        ['sun', 'moon', 'star', 'sky'],
        'space words',
        'nature',
        'en',
        'medium',
      ),
    ];

    for (var puzzle in puzzles) {
      await _addPuzzle(puzzle);
    }

    print('✅ English Word Builders seeded');
  }

  // ═══════════════════════════════════════════════════════════
  // 🛠️ HELPER METHODS
  // ═══════════════════════════════════════════════════════════

  static AnagramPuzzle _createAnagram(
      String word,
      String hint,
      String category,
      String language,
      String difficulty,
      ) {
    final scrambled = TextNormalizer.scramble(word);
    final hash = PuzzleHashGenerator.generateAnagramHash(
      word: word,
      language: language,
    );
    final points = _calculatePoints(difficulty, word.length);

    return AnagramPuzzle(
      id: 'seed_${language}_anag_${difficulty}_${word.hashCode}',
      language: language,
      difficulty: difficulty,
      word: word,
      scrambled: scrambled,
      hint: hint,
      category: category,
      points: points,
      hash: hash,
      createdAt: DateTime.now(),
      creationMethod: 'seed',
    );
  }

  static WordBuilderPuzzle _createWordBuilder(
      List<List<String>> grid,
      List<String> targetWords,
      String hint,
      String category,
      String language,
      String difficulty,
      ) {
    final hash = PuzzleHashGenerator.generateWordBuilderHash(
      targetWords: targetWords,
      grid: grid,
      language: language,
    );
    final points = _calculatePoints(difficulty, targetWords.length * 5);
    final minWords = (targetWords.length * 0.6).ceil();

    return WordBuilderPuzzle(
      id: 'seed_${language}_wb_${difficulty}_${targetWords.first.hashCode}',
      language: language,
      difficulty: difficulty,
      grid: grid,
      targetWords: targetWords,
      minWords: minWords,
      totalPossible: targetWords.length,
      hint: hint,
      category: category,
      points: points,
      hash: hash,
      createdAt: DateTime.now(),
      creationMethod: 'seed',
    );
  }

  static int _calculatePoints(String difficulty, int baseValue) {
    final multipliers = {
      'easy': 1.0,
      'medium': 1.5,
      'hard': 2.0,
    };
    return ((baseValue * 2) * (multipliers[difficulty] ?? 1.0)).round();
  }

  static Future<void> _addPuzzle(Puzzle puzzle) async {
    try {
      await _puzzleRepo.addPuzzle(puzzle);
      print('  ✓ Added: ${puzzle.id}');
    } catch (e) {
      print('  ✗ Failed: ${puzzle.id} - $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🧪 TEST METHOD - للاستدعاء من أي مكان
  // ═══════════════════════════════════════════════════════════

  static Future<void> seedIfEmpty() async {
    final count = await _puzzleRepo.getTotalPuzzlesCount();

    if (count == 0) {
      print('📦 Database is empty. Seeding puzzles...');
      await seedAllPuzzles();
    } else {
      print('✅ Database already has $count puzzles');
    }
  }
}