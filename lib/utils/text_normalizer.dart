import 'package:crypto/crypto.dart';
import 'dart:convert';

// ═══════════════════════════════════════════════════════════════
// 🔤 TEXT NORMALIZER - تطبيع النصوص
// ═══════════════════════════════════════════════════════════════

class TextNormalizer {
  // ═══════════════════════════════════════════════════════════
  // 🇸🇦 ARABIC NORMALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تطبيع النص العربي
  static String normalizeArabic(String text) {
    String normalized = text;

    // 1. إزالة التشكيل
    normalized = removeDiacritics(normalized);

    // 2. توحيد الألف
    normalized = normalized
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا'); // ألف الوصل

    // 3. توحيد التاء المربوطة والهاء
    normalized = normalized.replaceAll('ة', 'ه');

    // 4. توحيد الياء
    normalized = normalized
        .replaceAll('ى', 'ي')
        .replaceAll('ئ', 'ي')
        .replaceAll('ؤ', 'و');

    // 5. إزالة الهمزات من الألف
    normalized = normalized
        .replaceAll('ء', ''); // همزة منفصلة

    // 6. إزالة المسافات
    normalized = normalized.replaceAll(' ', '');

    // 7. Trim
    normalized = normalized.trim();

    // 8. Lower case (للحروف اللاتينية المختلطة)
    normalized = normalized.toLowerCase();

    return normalized;
  }

  /// إزالة التشكيل من النص العربي
  static String removeDiacritics(String text) {
    // الحركات العربية
    const diacritics = [
      '\u064B', // فتحتان
      '\u064C', // ضمتان
      '\u064D', // كسرتان
      '\u064E', // فتحة
      '\u064F', // ضمة
      '\u0650', // كسرة
      '\u0651', // شدة
      '\u0652', // سكون
      '\u0653', // مدة
      '\u0654', // همزة فوق
      '\u0655', // همزة تحت
      '\u0656', // علامة ممدودة
      '\u0657', // فتحة معكوسة
      '\u0658', // علامة النون
      '\u0670', // ألف قصيرة
    ];

    String result = text;
    for (var diacritic in diacritics) {
      result = result.replaceAll(diacritic, '');
    }
    return result;
  }

  // ═══════════════════════════════════════════════════════════
  // 🇺🇸 ENGLISH NORMALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تطبيع النص الإنجليزي
  static String normalizeEnglish(String text) {
    return text
        .toLowerCase()
        .replaceAll(' ', '')
        .trim();
  }

  // ═══════════════════════════════════════════════════════════
  // 🌐 GENERAL NORMALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تطبيع عام بناءً على اللغة
  static String normalize(String text, String language) {
    if (language == 'ar' || language == 'arabic') {
      return normalizeArabic(text);
    } else {
      return normalizeEnglish(text);
    }
  }

  /// تطبيع قائمة من الكلمات
  static List<String> normalizeList(List<String> words, String language) {
    return words.map((word) => normalize(word, language)).toList();
  }

  // ═══════════════════════════════════════════════════════════
  // ✅ COMPARISON HELPERS
  // ═══════════════════════════════════════════════════════════

  /// مقارنة نصين بعد التطبيع
  static bool areEqual(String text1, String text2, String language) {
    final normalized1 = normalize(text1, language);
    final normalized2 = normalize(text2, language);
    return normalized1 == normalized2;
  }

  /// فحص إذا كان النص يحتوي على نص آخر بعد التطبيع
  static bool contains(String text, String substring, String language) {
    final normalizedText = normalize(text, language);
    final normalizedSubstring = normalize(substring, language);
    return normalizedText.contains(normalizedSubstring);
  }

  // ═══════════════════════════════════════════════════════════
  // 🔀 STRING MANIPULATION
  // ═══════════════════════════════════════════════════════════

  /// خلط الأحرف (للـ Anagram)
  static String scramble(String word) {
    List<String> letters = word.split('');
    letters.shuffle();

    // التأكد من أن النتيجة مختلفة عن الأصل
    int attempts = 0;
    while (letters.join() == word && attempts < 10) {
      letters.shuffle();
      attempts++;
    }

    return letters.join();
  }

  /// فحص إذا كانت الكلمة scrambled version من الأصل
  static bool isAnagram(String word1, String word2) {
    if (word1.length != word2.length) return false;

    List<String> letters1 = word1.split('')..sort();
    List<String> letters2 = word2.split('')..sort();

    return letters1.join() == letters2.join();
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔐 PUZZLE HASH GENERATOR
// ═══════════════════════════════════════════════════════════════

class PuzzleHashGenerator {
  // ═══════════════════════════════════════════════════════════
  // 🔤 ANAGRAM HASH
  // ═══════════════════════════════════════════════════════════

  /// إنشاء hash لـ Anagram puzzle
  static String generateAnagramHash({
    required String word,
    required String language,
  }) {
    // تطبيع الكلمة
    final normalizedWord = TextNormalizer.normalize(word, language);

    // إنشاء الـ Hash
    final content = 'anagram_${normalizedWord}_$language';
    return _computeMD5(content);
  }

  // ═══════════════════════════════════════════════════════════
  // 🏗️ WORD BUILDER HASH
  // ═══════════════════════════════════════════════════════════

  /// إنشاء hash لـ Word Builder puzzle
  static String generateWordBuilderHash({
    required List<String> targetWords,
    required List<List<String>> grid,
    required String language,
  }) {
    // 1. تطبيع الكلمات المستهدفة
    List<String> normalizedWords = targetWords
        .map((w) => TextNormalizer.normalize(w, language))
        .toList();

    // 2. ترتيب alphabetically (لأن ترتيب الكلمات مش مهم)
    normalizedWords.sort();

    // 3. تطبيع الـ Grid (flatten + sort)
    List<String> flatGrid = [];
    for (var row in grid) {
      for (var cell in row) {
        flatGrid.add(TextNormalizer.normalize(cell, language));
      }
    }
    flatGrid.sort();

    // 4. إنشاء الـ Hash
    final content = 'word_builder_'
        '${normalizedWords.join('_')}_'
        '${flatGrid.join('')}_'
        '$language';

    return _computeMD5(content);
  }

  // ═══════════════════════════════════════════════════════════
  // 🔐 HASH COMPUTATION
  // ═══════════════════════════════════════════════════════════

  /// حساب MD5 hash
  static String _computeMD5(String content) {
    final bytes = utf8.encode(content);
    final digest = md5.convert(bytes);
    return digest.toString();
  }

  /// إنشاء hash عام
  static String generateHash(String content) {
    return _computeMD5(content);
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎲 WORD HELPERS
// ═══════════════════════════════════════════════════════════════

class WordHelpers {
  /// فحص إذا كانت الكلمة صالحة (لا تحتوي على أحرف غريبة)
  static bool isValidArabicWord(String word) {
    // نطاق الأحرف العربية: U+0600 to U+06FF
    final arabicRegex = RegExp(r'^[\u0600-\u06FF\s]+$');
    return arabicRegex.hasMatch(word);
  }

  /// فحص إذا كانت الكلمة إنجليزية صالحة
  static bool isValidEnglishWord(String word) {
    final englishRegex = RegExp(r'^[a-zA-Z\s]+$');
    return englishRegex.hasMatch(word);
  }

  /// فحص إذا كانت الكلمة صالحة حسب اللغة
  static bool isValidWord(String word, String language) {
    if (language == 'ar' || language == 'arabic') {
      return isValidArabicWord(word);
    } else {
      return isValidEnglishWord(word);
    }
  }

  /// حساب طول الكلمة (بعد إزالة المسافات)
  static int getWordLength(String word) {
    return word.replaceAll(' ', '').length;
  }

  /// فحص إذا كانت الكلمة قصيرة/متوسطة/طويلة
  static String getWordLengthCategory(String word) {
    final length = getWordLength(word);
    if (length <= 4) return 'short';
    if (length <= 7) return 'medium';
    return 'long';
  }

  /// توليد كلمة عشوائية من أحرف معينة
  static String generateRandomWord(List<String> letters, int length) {
    if (letters.isEmpty || length <= 0) return '';

    final random = letters.toList()..shuffle();
    return random.take(length).join();
  }
}