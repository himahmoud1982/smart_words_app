import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════
// 🧩 PUZZLE MODEL - Base Class
// ═══════════════════════════════════════════════════════════════

abstract class Puzzle {
  final String id;
  final String type;
  final String language;
  final String difficulty;
  final String hint;
  final String category;
  final int points;
  final String hash;
  final bool isActive;
  final DateTime createdAt;
  final String creationMethod; // 'manual' or 'auto'
  final int usageCount;

  Puzzle({
    required this.id,
    required this.type,
    required this.language,
    required this.difficulty,
    required this.hint,
    required this.category,
    required this.points,
    required this.hash,
    this.isActive = true,
    required this.createdAt,
    this.creationMethod = 'manual',
    this.usageCount = 0,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap();

  // Factory method - سيتم override في كل subclass
  factory Puzzle.fromFirestore(DocumentSnapshot doc) {
    throw UnimplementedError('Use specific puzzle type fromFirestore');
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔤 ANAGRAM PUZZLE
// ═══════════════════════════════════════════════════════════════

class AnagramPuzzle extends Puzzle {
  final String word;          // الكلمة الصحيحة
  final String scrambled;     // الأحرف المخلوطة

  AnagramPuzzle({
    required super.id,
    required super.language,
    required super.difficulty,
    required this.word,
    required this.scrambled,
    required super.hint,
    required super.category,
    required super.points,
    required super.hash,
    super.isActive,
    required super.createdAt,
    super.creationMethod,
    super.usageCount,
  }) : super(
    type: 'anagram',
  );

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'language': language,
      'difficulty': difficulty,
      'word': word,
      'scrambled': scrambled,
      'hint': hint,
      'category': category,
      'points': points,
      'hash': hash,
      'is_active': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'creation_method': creationMethod,
      'usage_count': usageCount,
    };
  }

  factory AnagramPuzzle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return AnagramPuzzle(
      id: data['id'] ?? doc.id,
      language: data['language'] ?? 'en',
      difficulty: data['difficulty'] ?? 'easy',
      word: data['word'] ?? data['original_word'] ?? '',
      // Support both 'scrambled' and 'scramled' (typo in some seeds)
      scrambled: data['scrambled'] ?? data['scramled'] ?? '',
      hint: data['hint'] ?? '',
      category: data['category'] ?? 'general',
      points: data['points'] ?? 10,
      hash: data['hash'] ?? '',
      isActive: data['is_active'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      creationMethod: data['creation_method'] ?? 'manual',
      usageCount: data['usage_count'] ?? 0,
    );
  }

  factory AnagramPuzzle.fromMap(Map<String, dynamic> data) {
    return AnagramPuzzle(
      id: data['id'] ?? '',
      language: data['language'] ?? 'en',
      difficulty: data['difficulty'] ?? 'easy',
      word: data['word'] ?? data['original_word'] ?? '',
      // Support both 'scrambled' and 'scramled' (typo in some seeds)
      scrambled: data['scrambled'] ?? data['scramled'] ?? '',
      hint: data['hint'] ?? '',
      category: data['category'] ?? 'general',
      points: data['points'] ?? 10,
      hash: data['hash'] ?? '',
      isActive: data['is_active'] ?? true,
      createdAt: data['created_at'] is Timestamp
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      creationMethod: data['creation_method'] ?? 'manual',
      usageCount: data['usage_count'] ?? 0,
    );
  }

  // Check if the answer is correct
  bool checkAnswer(String answer) {
    // Normalize both strings for comparison
    return answer.trim().toLowerCase() == word.trim().toLowerCase();
  }

  // Copy with
  AnagramPuzzle copyWith({
    String? id,
    String? language,
    String? difficulty,
    String? word,
    String? scrambled,
    String? hint,
    String? category,
    int? points,
    String? hash,
    bool? isActive,
    DateTime? createdAt,
    String? creationMethod,
    int? usageCount,
  }) {
    return AnagramPuzzle(
      id: id ?? this.id,
      language: language ?? this.language,
      difficulty: difficulty ?? this.difficulty,
      word: word ?? this.word,
      scrambled: scrambled ?? this.scrambled,
      hint: hint ?? this.hint,
      category: category ?? this.category,
      points: points ?? this.points,
      hash: hash ?? this.hash,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      creationMethod: creationMethod ?? this.creationMethod,
      usageCount: usageCount ?? this.usageCount,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏗️ WORD BUILDER PUZZLE
// ═══════════════════════════════════════════════════════════════

class WordBuilderPuzzle extends Puzzle {
  final List<List<String>> grid;      // شبكة الأحرف
  final List<String> targetWords;     // الكلمات المستهدفة
  final List<String> bonusWords;      // الكلمات الإضافية (Coins)
  final int minWords;                 // الحد الأدنى للنجاح
  final int totalPossible;            // العدد الكلي الممكن

  WordBuilderPuzzle({
    required super.id,
    required super.language,
    required super.difficulty,
    required this.grid,
    required this.targetWords,
    this.bonusWords = const [],
    required this.minWords,
    required this.totalPossible,
    required super.hint,
    required super.category,
    required super.points,
    required super.hash,
    super.isActive,
    required super.createdAt,
    super.creationMethod,
    super.usageCount,
  }) : super(
    type: 'word_builder',
  );

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'language': language,
      'difficulty': difficulty,
      'grid': grid,
      'target_words': targetWords,
      'bonus_words': bonusWords,
      'min_words': minWords,
      'total_possible': totalPossible,
      'hint': hint,
      'category': category,
      'points': points,
      'hash': hash,
      'is_active': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'creation_method': creationMethod,
      'usage_count': usageCount,
    };
  }

  factory WordBuilderPuzzle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // 🏗️ Handle Grid Logic
    List<List<String>> grid = [];
    if (data['grid'] != null) {
      grid = (data['grid'] as List<dynamic>)
          .map((row) {
            if (row is String) return row.split('');
            return (row as List).map((e) => e.toString()).toList();
          })
          .toList()
          .cast<List<String>>();
    } else if (data['letters'] != null || data['puzzle_letters'] != null) {
      // Convert flat list to grid (e.g., 9 letters -> 3x3)
      final flatLetters = (data['letters'] ?? data['puzzle_letters'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [];
      
      if (flatLetters.isNotEmpty) {
        // Better square grid calculation
        int len = flatLetters.length;
        int size = (len <= 4) ? 2 : (len <= 9 ? 3 : (len <= 16 ? 4 : 5));
        
        for (var i = 0; i < len; i += size) {
          final end = (i + size < len) ? i + size : len;
          grid.add(flatLetters.sublist(i, end));
        }
      }
    }

    final targetWords = (data['target_words'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final bonusWords = (data['bonus_words'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return WordBuilderPuzzle(
      id: data['id'] ?? doc.id,
      language: data['language'] ?? 'en',
      difficulty: data['difficulty'] ?? 'easy',
      grid: grid,
      targetWords: targetWords,
      bonusWords: bonusWords,
      minWords: data['min_words'] ?? (targetWords.length > 3 ? 3 : 1),
      totalPossible: data['total_possible'] ?? targetWords.length,
      hint: data['hint'] ?? '',
      category: data['category'] ?? 'general',
      points: data['points'] ?? 10,
      hash: data['hash'] ?? '',
      isActive: data['is_active'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      creationMethod: data['creation_method'] ?? 'manual',
      usageCount: data['usage_count'] ?? 0,
    );
  }

  // Check if a word is valid
  bool isValidWord(String word) {
    final normalized = word.trim().toLowerCase();
    return targetWords.any(
          (target) => target.trim().toLowerCase() == normalized,
    );
  }

  // Check if a word is a bonus word
  bool isBonusWord(String word) {
    final normalized = word.trim().toLowerCase();
    // Bonus word must be in bonusWords list AND not in targetWords
    return bonusWords.any(
      (bonus) => bonus.trim().toLowerCase() == normalized,
    ) && !isValidWord(word);
  }

  // Check if puzzle is solved
  bool isSolved(List<String> foundWords) {
    return foundWords.length >= minWords;
  }

  // Calculate stars (1-3) based on found words
  int calculateStars(List<String> foundWords) {
    final percentage = foundWords.length / totalPossible;
    if (percentage >= 1.0) return 3; // All words found
    if (percentage >= 0.7) return 2; // 70%+ found
    if (foundWords.length >= minWords) return 1; // Minimum met
    return 0; // Failed
  }

  // Copy with
  WordBuilderPuzzle copyWith({
    String? id,
    String? language,
    String? difficulty,
    List<List<String>>? grid,
    List<String>? targetWords,
    int? minWords,
    int? totalPossible,
    String? hint,
    String? category,
    int? points,
    String? hash,
    bool? isActive,
    DateTime? createdAt,
    String? creationMethod,
    int? usageCount,
  }) {
    return WordBuilderPuzzle(
      id: id ?? this.id,
      language: language ?? this.language,
      difficulty: difficulty ?? this.difficulty,
      grid: grid ?? this.grid,
      targetWords: targetWords ?? this.targetWords,
      minWords: minWords ?? this.minWords,
      totalPossible: totalPossible ?? this.totalPossible,
      hint: hint ?? this.hint,
      category: category ?? this.category,
      points: points ?? this.points,
      hash: hash ?? this.hash,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      creationMethod: creationMethod ?? this.creationMethod,
      usageCount: usageCount ?? this.usageCount,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 PUZZLE FACTORY - للتحويل من Firestore
// ═══════════════════════════════════════════════════════════════

class PuzzleFactory {
  static Puzzle fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final type = data['type'] as String?;

    switch (type) {
      case 'anagram':
        return AnagramPuzzle.fromFirestore(doc);
      case 'word_builder':
        return WordBuilderPuzzle.fromFirestore(doc);
      default:
        throw Exception('Unknown puzzle type: $type');
    }
  }
}