import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// 🌐 LANGUAGE PROVIDER - إدارة اللغة
// ═══════════════════════════════════════════════════════════════

class LanguageProvider extends ChangeNotifier {
  // Current Languages
  String _appLanguage = GameConstants.langArabic; // لغة الواجهة
  String _puzzleLanguage = GameConstants.langArabic; // لغة الأسئلة
  double _fontSizeMultiplier = 1.0; // معامل تكبير الخط

  // Getters
  String get appLanguage => _appLanguage;
  String get puzzleLanguage => _puzzleLanguage;
  double get fontSizeMultiplier => _fontSizeMultiplier;
  Locale get locale => Locale(_appLanguage);
  Locale get currentLocale => Locale(_appLanguage);

  // Check if RTL
  bool get isRTL => _appLanguage == GameConstants.langArabic;

  // Display names
  String get appLanguageDisplayName => _appLanguage == GameConstants.langArabic ? 'العربية' : 'English';
  String get puzzleLanguageDisplayName {
    switch (_puzzleLanguage) {
      case GameConstants.langArabic:
        return 'العربية';
      case GameConstants.langEnglish:
        return 'English';
      case 'both':
        return isRTL ? 'كلاهما' : 'Both';
      case 'random':
        return isRTL ? 'عشوائي' : 'Random';
      default:
        return 'العربية';
    }
  }

  // Storage Keys
  static const String _keyAppLanguage = 'app_language';
  static const String _keyPuzzleLanguage = 'puzzle_language';
  static const String _keyFontSize = 'font_size_multiplier';

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  /// تحميل اللغة المحفوظة
  Future<void> loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _appLanguage = prefs.getString(_keyAppLanguage) ?? GameConstants.langArabic;
      _puzzleLanguage = prefs.getString(_keyPuzzleLanguage) ?? GameConstants.langArabic;
      _fontSizeMultiplier = prefs.getDouble(_keyFontSize) ?? 1.0;

      print('✅ Languages loaded: App=$_appLanguage, Puzzle=$_puzzleLanguage');
      notifyListeners();
    } catch (e) {
      print('❌ Error loading language: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 CHANGE LANGUAGE
  // ═══════════════════════════════════════════════════════════

  /// تغيير لغة الواجهة
  Future<void> setAppLanguage(String language) async {
    if (_appLanguage == language) return;

    try {
      _appLanguage = language;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyAppLanguage, language);

      print('✅ App language changed to: $language');
      notifyListeners();
    } catch (e) {
      print('❌ Error setting app language: $e');
    }
  }

  /// تغيير معامل تكبير الخط
  Future<void> setFontSizeMultiplier(double value) async {
    if (_fontSizeMultiplier == value) return;

    try {
      _fontSizeMultiplier = value;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyFontSize, value);

      print('✅ Font size multiplier changed to: $value');
      notifyListeners();
    } catch (e) {
      print('❌ Error setting font size multiplier: $e');
    }
  }

  /// تغيير لغة الأسئلة
  Future<void> setPuzzleLanguage(String language) async {
    if (_puzzleLanguage == language) return;

    try {
      _puzzleLanguage = language;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyPuzzleLanguage, language);

      print('✅ Puzzle language changed to: $language');
      notifyListeners();
    } catch (e) {
      print('❌ Error setting puzzle language: $e');
    }
  }

  /// تبديل لغة الواجهة (عربي ↔ إنجليزي)
  Future<void> toggleAppLanguage() async {
    final newLang = _appLanguage == GameConstants.langArabic
        ? GameConstants.langEnglish
        : GameConstants.langArabic;
    await setAppLanguage(newLang);
  }

  // ═══════════════════════════════════════════════════════════
  // 🎯 HELPERS
  // ═══════════════════════════════════════════════════════════

  /// الحصول على لغة فعلية للأسئلة (في حالة both أو random)
  String getActualPuzzleLanguage() {
    if (_puzzleLanguage == 'both' || _puzzleLanguage == 'random') {
      return ([GameConstants.langArabic, GameConstants.langEnglish]..shuffle()).first;
    }
    return _puzzleLanguage;
  }

  /// فحص إذا كانت لغة معينة محددة
  bool isPuzzleLanguageSpecific() {
    return _puzzleLanguage == GameConstants.langArabic ||
        _puzzleLanguage == GameConstants.langEnglish;
  }

  /// ترجمة بسيطة (مؤقتة - سنستبدلها بـ proper localization لاحقاً)
  String translate(String key) {
    final translations = {
      // Common
      'app_name': isRTL ? 'كلمات ذكية' : 'Smart Words',
      'anagram_title': isRTL ? 'ترتيب الأحرف' : 'Anagram',
      'next_puzzle': isRTL ? 'اللغز التالي' : 'Next Puzzle',
      'loading': isRTL ? 'جاري التحميل...' : 'Loading...',
      'error': isRTL ? 'خطأ' : 'Error',
      'retry': isRTL ? 'إعادة المحاولة' : 'Retry',
      'cancel': isRTL ? 'إلغاء' : 'Cancel',
      'ok': isRTL ? 'موافق' : 'OK',
      'continue': isRTL ? 'متابعة' : 'Continue',

      // Home Screen
      'play_now': isRTL ? 'العب الآن' : 'Play Now',
      'daily_challenge': isRTL ? 'التحدي اليومي' : 'Daily Challenge',
      'leaderboard': isRTL ? 'لوحة المتصدرين' : 'Leaderboard',
      'settings': isRTL ? 'الإعدادات' : 'Settings',
      'shop': isRTL ? 'المتجر' : 'Shop',

      // Game
      'hint': isRTL ? 'تلميح' : 'Hint',
      'skip': isRTL ? 'تخطي' : 'Skip',
      'submit': isRTL ? 'إرسال' : 'Submit',
      'time_up': isRTL ? 'انتهى الوقت!' : 'Time\'s Up!',
      'well_done': isRTL ? 'أحسنت!' : 'Well Done!',
      'try_again': isRTL ? 'حاول مرة أخرى' : 'Try Again',
      'correct': isRTL ? 'صحيح!' : 'Correct!',
      'wrong': isRTL ? 'خطأ!' : 'Wrong!',

      // Languages
      'arabic': isRTL ? 'العربية' : 'Arabic',
      'english': isRTL ? 'الإنجليزية' : 'English',
      'select_language': isRTL ? 'اختر اللغة' : 'Select Language',
      'app_language': isRTL ? 'لغة التطبيق' : 'App Language',
      'puzzle_language': isRTL ? 'لغة الأسئلة' : 'Puzzle Language',
      'both': isRTL ? 'كلاهما' : 'Both',
      'random': isRTL ? 'عشوائي' : 'Random',

      // Difficulty
      'easy': isRTL ? 'سهل' : 'Easy',
      'medium': isRTL ? 'متوسط' : 'Medium',
      'hard': isRTL ? 'صعب' : 'Hard',
      'select_difficulty': isRTL ? 'اختر الصعوبة' : 'Select Difficulty',

      // Energy
      'energy': isRTL ? 'الطاقة' : 'Energy',
      'hearts': isRTL ? 'قلوب' : 'Hearts',
      'refill_in': isRTL ? 'التجديد خلال' : 'Refill in',

      // Currency
      'coins': isRTL ? 'ذهب' : 'Coins',
      'diamonds': isRTL ? 'ماس' : 'Diamonds',

      // Stats
      'level': isRTL ? 'المستوى' : 'Level',
      'score': isRTL ? 'النقاط' : 'Score',
      'streak': isRTL ? 'السلسلة' : 'Streak',
      'progress': isRTL ? 'التقدم' : 'Progress',

      // Exit Dialog
      'exit_game': isRTL ? 'الخروج من اللعبة؟' : 'Exit Game?',
      'exit_confirm': isRTL ? 'هل أنت متأكد من الخروج؟' : 'Are you sure you want to exit?',
      'exit': isRTL ? 'خروج' : 'Exit',

      // Game Messages
      'no_energy': isRTL ? 'لا توجد طاقة!' : 'No energy!',
      'no_puzzles': isRTL ? 'لا توجد ألغاز متاحة!' : 'No puzzles available!',
      'not_enough_coins': isRTL ? 'لا توجد عملات كافية!' : 'Not enough coins!',
      'complete_word': isRTL ? 'أكمل الكلمة!' : 'Complete the word!',
      'already_found': isRTL ? 'تم إيجادها بالفعل!' : 'Already found!',
      'invalid_word': isRTL ? 'كلمة غير صحيحة!' : 'Invalid word!',
      'found_words': isRTL ? 'الكلمات المكتشفة:' : 'Found Words:',
      'clear': isRTL ? 'مسح' : 'Clear',
      'completed': isRTL ? 'مكتمل! 🎉' : 'Completed! 🎉',
      'word_builder': isRTL ? 'بناء الكلمات' : 'Word Builder',
      'delete': isRTL ? 'حذف' : 'Delete',
      'play_again': isRTL ? 'العب مرة أخرى' : 'Play Again',
      'back_to_menu': isRTL ? 'العودة للرئيسية' : 'Back to Menu',
      'auto_redirecting': isRTL ? 'سيتم تحويلك تلقائياً' : 'Auto-redirecting',

      // Daily Challenge
      'how_to_play': isRTL ? 'كيف تلعب' : 'How to Play',
      'how_to_play_desc': isRTL
          ? '🟩 أخضر: حرف صحيح في المكان الصحيح\n🟧 برتقالي: حرف صحيح في مكان خاطئ\n⬜ رمادي: حرف غير موجود\n\nلديك 5 محاولات!'
          : '🟩 Green: Correct letter in correct position\n🟧 Orange: Correct letter in wrong position\n⬜ Gray: Letter not in word\n\nYou have 5 attempts!',
      'got_it': isRTL ? 'فهمت' : 'Got it',
      'challenge_complete': isRTL ? '🎉 التحدي مكتمل!' : '🎉 Challenge Complete!',
      'failed': isRTL ? 'فشل ❌' : 'Failed ❌',
      'the_word_was': isRTL ? 'الكلمة كانت:' : 'The word was:',
      'next': isRTL ? 'التالي' : 'Next',
      'left': isRTL ? 'المتبقي' : 'Left',
      'no_daily_challenge': isRTL ? 'لا يوجد تحدي يومي متاح' : 'No daily challenge available',
      
      // Daily Challenge - New
      'guess_the_word': isRTL ? 'خمن الكلمة!' : 'Guess the Word!',
      'daily_challenge_desc': isRTL 
          ? 'اكتشف الكلمة المخفية في 5 محاولات أو أقل'
          : 'Find the hidden word in 5 attempts or less',
      'letters_hint': isRTL ? 'الحروف المتاحة:' : 'Available letters:',
      'win_reward': isRTL ? '🏆 الفوز: +50 ذهب' : '🏆 Win: +50 coins',
      'lose_penalty': isRTL ? '❌ الخسارة: انتهاء السلسلة' : '❌ Lose: Streak ends',
      'attempts_info': isRTL ? 'المحاولات:' : 'Attempts:',
      'puzzles': isRTL ? 'لغز' : 'puzzles',
      
      // Game Over
      'game_over': isRTL ? 'انتهت اللعبة' : 'Game Over',
      'no_more_attempts': isRTL ? 'نفدت المحاولات!' : 'No more attempts!',
      'watch_ad_save': isRTL ? 'شاهد إعلان (+15ث)' : 'Watch Ad (+15s)',
      'pay_coins_save': isRTL ? 'ادفع 100 عملة' : 'Pay 100 Coins',
      'save_me_title': isRTL ? 'أنقذني!' : 'Save Me!',
      'save_me_desc': isRTL ? 'لم يتبق الكثير! احصل على وقت إضافي للاستمرار.' : 'So close! Get extra time to keep going.',

      // Map Screen
      'level_locked': isRTL ? 'المستوى مقفل! عليك إنهاء المستويات السابقة أولاً. 🔒' : 'Level Locked! Solve previous levels first. 🔒',
      'found_50_coins': isRTL ? 'لقد وجدت 50 عملة! 💰' : 'You found 50 coins! 💰',
      'world': isRTL ? 'العالم' : 'WORLD',
      'boss_level': isRTL ? 'مستوى الزعيم' : 'BOSS Level',
      'length': isRTL ? 'الطول' : 'Length',
      'best_time': isRTL ? 'أفضل وقت' : 'Best Time',
      'high_score': isRTL ? 'أعلى نتيجة' : 'High Score', 
      'resume_level': isRTL ? 'استئناف' : 'Resume',
      'close': isRTL ? 'إغلاق' : 'Close',
      'guide_welcome': isRTL ? 'أهلاً بك!' : 'Welcome!',

      // Arena
      'arena': isRTL ? 'الساحة' : 'Arena',
      'arena_tickets': isRTL ? 'تذاكر الساحة' : 'Arena Tickets',
      'start_arena': isRTL ? 'دخول الساحة' : 'Start Arena',
      'wins': isRTL ? 'فوز' : 'Wins',
      'losses': isRTL ? 'خسارة' : 'Losses',
      'rewards': isRTL ? 'الجوائز' : 'Rewards',

      // Social/Multiplayer
      'victory': isRTL ? 'انتصار! 🔥' : 'VICTORY! 🔥',
      'share_victory': isRTL ? 'مشاركة الفوز' : 'Share Victory',
      'passed_friend': isRTL ? 'لقد تجاوزت %name! 🔥' : 'You passed %name! 🔥',
    };

    return translations[key] ?? key;
  }

  /// اختصار للترجمة
  String t(String key) => translate(key);
}