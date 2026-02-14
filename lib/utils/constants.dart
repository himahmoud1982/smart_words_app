import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// 🎨 COLORS
// ═══════════════════════════════════════════════════════════════

class AppColors {
  // Primary Colors (Juicy & Vibrant)
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5548C8);
  static const Color primaryLight = Color(0xFF9D97FF);
  static const Color lightBlue = Color(0xFFF8F9FE);

  // Gradient Colors
  static const List<Color> primaryGradient = [Color(0xFF6C63FF), Color(0xFFC2BEFF)];
  static const List<Color> bgGradient = [Color(0xFF6C63FF), Color(0xFFF8F9FE)];
  static const List<Color> vibrantGradient = [Color(0xFF6C63FF), Color(0xFFF8F9FE)]; // Purple to Light Blue

  // Accent Colors
  static const Color accent = Color(0xFFFF6584);
  static const Color accentLight = Color(0xFFFF99AC);

  // Background
  static const Color background = Color(0xFFF8F9FE);
  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color cardBackground = Colors.white;
  static const Color cardBackgroundDark = Color(0xFF16213E);

  // Text
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textLight = Color(0xFFB2BEC3);
  static const Color textWhite = Colors.white;

  // Status Colors
  static const Color success = Color(0xFF00D9A3);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF2196F3);

  // Game Colors
  static const Color coin = Color(0xFFFFD700);
  static const Color diamond = Color(0xFF00D9FF);
  static const Color energy = Color(0xFFFF6B9D);

  // Difficulty Colors
  static const Color easy = Color(0xFF4CAF50);
  static const Color medium = Color(0xFFFF9800);
  static const Color hard = Color(0xFFE91E63);

  // Juicy Additions
  static const Color vibrantShadow = Color(0x4D6C63FF);
  static const Color glassWhite = Color(0xE6FFFFFF); // 0.9 Opacity White
}

// ═══════════════════════════════════════════════════════════════
// 📏 SIZES & SPACING
// ═══════════════════════════════════════════════════════════════

class AppSizes {
  // Padding
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusRound = 100.0;

  // Icon Sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // Font Sizes
  static const double fontXS = 12.0;
  static const double fontS = 14.0;
  static const double fontM = 16.0;
  static const double fontL = 20.0;
  static const double fontXL = 24.0;
  static const double fontXXL = 32.0;
}

// ═══════════════════════════════════════════════════════════════
// 🎮 GAME CONSTANTS
// ═══════════════════════════════════════════════════════════════

class GameConstants {
  // Puzzle Types
  static const String puzzleTypeAnagram = 'anagram';
  static const String puzzleTypeWordBuilder = 'word_builder';

  // Languages
  static const String langArabic = 'ar';
  static const String langEnglish = 'en';

  // Difficulty Levels
  static const String diffEasy = 'easy';
  static const String diffMedium = 'medium';
  static const String diffHard = 'hard';

  // Default Values (Fallback - سيتم تحديثها من Firebase)
  static const int defaultMaxHearts = 5;
  static const int defaultRefillTimeMinutes = 15;
  static const int defaultHintCost = 50;
  static const int defaultSkipCost = 100;
  static const int defaultAdReward = 100;
  static const int defaultDailyBonus = 50;
  static const int defaultDailyChallengeAttempts = 5;

  // Points by Difficulty
  static const Map<String, int> pointsByDifficulty = {
    diffEasy: 10,
    diffMedium: 20,
    diffHard: 50,
  };

  // Time Limits (seconds, 0 = unlimited)
  static const Map<String, int> timeLimitsByDifficulty = {
    diffEasy: 0,      // No limit
    diffMedium: 60,   // 1 minute
    diffHard: 45,     // 45 seconds
  };
}

// ═══════════════════════════════════════════════════════════════
// 🔥 FIREBASE CONSTANTS
// ═══════════════════════════════════════════════════════════════

class FirebaseConstants {
  // Collections
  static const String collectionConfig = 'config';
  static const String collectionPuzzles = 'puzzles';
  static const String collectionExpertPuzzles = 'expert_puzzles'; // 💀 THE EXPERT ZONE
  static const String collectionUsers = 'users';
  static const String collectionDailyChallenges = 'daily_challenges';
  static const String collectionLeaderboards = 'leaderboards';

  // Config Documents
  static const String docGameSettings = 'game_settings';
  static const String docMonetization = 'monetization';

  // Cache
  static const Duration configCacheDuration = Duration(minutes: 30);
  static const String cacheKeyConfig = 'cached_config';
  static const String cacheKeyConfigTimestamp = 'config_timestamp';
}

// ═══════════════════════════════════════════════════════════════
// 💰 MONETIZATION CONSTANTS
// ═══════════════════════════════════════════════════════════════

class MonetizationConstants {
  // AdMob Ad Unit IDs (TEST IDs - استبدلهم بـ IDs حقيقية لاحقاً)
  static const String adMobAppId = 'ca-app-pub-1396524021696834~9701932797'; // Real

  // Android
  static const String rewardedAdIdAndroid = 'ca-app-pub-1396524021696834/4856143687'; // Real
  static const String interstitialAdIdAndroid = 'ca-app-pub-1396524021696834/3267729843'; // Real

  // iOS
  static const String rewardedAdIdIOS = 'ca-app-pub-3940256099942544/1712485313'; // TEST
  static const String interstitialAdIdIOS = 'ca-app-pub-3940256099942544/4411468910'; // TEST

  // IAP Product IDs
  static const String iapRemoveAds = 'remove_ads';
  static const String iapStarterPack = 'starter_pack';
  static const String iapDiamonds50 = 'diamonds_50';
  static const String iapDiamonds120 = 'diamonds_120';
  static const String iapDiamonds300 = 'diamonds_300';
}

// ═══════════════════════════════════════════════════════════════
// 🌐 LOCALIZATION KEYS
// ═══════════════════════════════════════════════════════════════

class LocalizationKeys {
  // Common
  static const String appName = 'app_name';
  static const String loading = 'loading';
  static const String error = 'error';
  static const String retry = 'retry';
  static const String cancel = 'cancel';
  static const String ok = 'ok';

  // Home Screen
  static const String playNow = 'play_now';
  static const String dailyChallenge = 'daily_challenge';
  static const String leaderboard = 'leaderboard';
  static const String settings = 'settings';

  // Game
  static const String hint = 'hint';
  static const String skip = 'skip';
  static const String submit = 'submit';
  static const String timeUp = 'time_up';
  static const String wellDone = 'well_done';
  static const String tryAgain = 'try_again';

  // Languages
  static const String arabic = 'arabic';
  static const String english = 'english';
  static const String selectLanguage = 'select_language';

  static const String shop = 'shop';
}

// ═══════════════════════════════════════════════════════════════
// 🎭 ANIMATION DURATIONS
// ═══════════════════════════════════════════════════════════════

class AnimationDurations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
}

// ═══════════════════════════════════════════════════════════════
// 📱 APP INFO
// ═══════════════════════════════════════════════════════════════

class AppInfo {
  static const String appName = 'Smart Words';
  static const String appNameArabic = 'كلمات ذكية';
  static const String version = '1.0.0';
  static const String buildNumber = '1';

  // Links (سيتم تحديثها لاحقاً)
  static const String privacyPolicyUrl = 'https://smartwords.app/privacy';
  static const String termsOfServiceUrl = 'https://smartwords.app/terms';
  static const String supportEmail = 'support@smartwords.app';
}