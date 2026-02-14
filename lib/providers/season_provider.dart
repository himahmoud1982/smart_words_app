import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Season enum representing the four seasons
enum Season { spring, summer, autumn, winter }

/// Extension to get season display names
extension SeasonExtension on Season {
  String get displayName {
    switch (this) {
      case Season.spring:
        return 'الربيع';
      case Season.summer:
        return 'الصيف';
      case Season.autumn:
        return 'الخريف';
      case Season.winter:
        return 'الشتاء';
    }
  }

  String get displayNameEn {
    switch (this) {
      case Season.spring:
        return 'Spring';
      case Season.summer:
        return 'Summer';
      case Season.autumn:
        return 'Autumn';
      case Season.winter:
        return 'Winter';
    }
  }

  String get emoji {
    switch (this) {
      case Season.spring:
        return '🌸';
      case Season.summer:
        return '☀️';
      case Season.autumn:
        return '🍂';
      case Season.winter:
        return '❄️';
    }
  }
}

/// Provider for managing seasonal system
class SeasonProvider extends ChangeNotifier {
  Season _currentSeason = Season.spring;
  DateTime _lastSeasonUpdate = DateTime.now();

  SeasonProvider() {
    _updateSeason();
  }

  /// Get current season
  Season get currentSeason => _currentSeason;

  /// Get last season update time
  DateTime get lastSeasonUpdate => _lastSeasonUpdate;

  /// Get season colors for UI
  List<Color> get seasonColors {
    switch (_currentSeason) {
      case Season.spring:
        return [
          const Color(0xFFFF6B9D), // Pink
          const Color(0xFF4ADE80), // Green
          const Color(0xFFF472B6), // Light Pink
        ];
      case Season.summer:
        return [
          const Color(0xFFFBBF24), // Yellow
          const Color(0xFFF97316), // Orange
          const Color(0xFFFCD34D), // Light Yellow
        ];
      case Season.autumn:
        return [
          const Color(0xFFF97316), // Orange
          const Color(0xFFEF4444), // Red
          const Color(0xFFFBBF24), // Amber
        ];
      case Season.winter:
        return [
          const Color(0xFF3B82F6), // Blue
          const Color(0xFF06B6D4), // Cyan
          const Color(0xFF60A5FA), // Light Blue
        ];
    }
  }

  /// Get primary season color
  Color get primaryColor => seasonColors[0];

  /// Get secondary season color
  Color get secondaryColor => seasonColors[1];

  /// Get accent season color
  Color get accentColor => seasonColors[2];

  /// Get season background asset path
  String get seasonBackground {
    switch (_currentSeason) {
      case Season.spring:
        return 'assets/backgrounds/spring.png';
      case Season.summer:
        return 'assets/backgrounds/summer.png';
      case Season.autumn:
        return 'assets/backgrounds/autumn.png';
      case Season.winter:
        return 'assets/backgrounds/winter.png';
    }
  }

  /// Get season gradient for backgrounds
  LinearGradient get seasonGradient {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        primaryColor.withOpacity(0.3),
        secondaryColor.withOpacity(0.2),
        accentColor.withOpacity(0.1),
      ],
    );
  }

  /// Get season-specific particle colors
  List<Color> get particleColors {
    switch (_currentSeason) {
      case Season.spring:
        return [
          const Color(0xFFFFB6C1), // Light Pink
          const Color(0xFFFFC0CB), // Pink
          const Color(0xFFFF69B4), // Hot Pink
        ];
      case Season.summer:
        return [
          const Color(0xFFFFD700), // Gold
          const Color(0xFFFFA500), // Orange
          const Color(0xFFFFFF00), // Yellow
        ];
      case Season.autumn:
        return [
          const Color(0xFFD2691E), // Chocolate
          const Color(0xFF8B4513), // Saddle Brown
          const Color(0xFFA0522D), // Sienna
        ];
      case Season.winter:
        return [
          const Color(0xFFFFFFFF), // White
          const Color(0xFFE0FFFF), // Light Cyan
          const Color(0xFFB0E0E6), // Powder Blue
        ];
    }
  }

  /// Get season-specific weather effects
  String get weatherEffect {
    switch (_currentSeason) {
      case Season.spring:
        return 'petals'; // Falling petals
      case Season.summer:
        return 'sunbeams'; // Sun rays
      case Season.autumn:
        return 'leaves'; // Falling leaves
      case Season.winter:
        return 'snow'; // Snowflakes
    }
  }

  /// Get season-specific bonus multiplier
  double get bonusMultiplier {
    switch (_currentSeason) {
      case Season.spring:
        return 1.1; // 10% bonus
      case Season.summer:
        return 1.2; // 20% bonus
      case Season.autumn:
        return 1.15; // 15% bonus
      case Season.winter:
        return 1.25; // 25% bonus
    }
  }

  /// Get season-specific special events
  List<String> get specialEvents {
    switch (_currentSeason) {
      case Season.spring:
        return ['flower_festival', 'bloom_bonus'];
      case Season.summer:
        return ['sun_festival', 'heat_wave'];
      case Season.autumn:
        return ['harvest_festival', 'fall_bonus'];
      case Season.winter:
        return ['winter_wonderland', 'snow_bonus'];
    }
  }

  /// Update season based on current date
  void _updateSeason() {
    final now = DateTime.now();
    final month = now.month;

    // Determine season based on month (Northern Hemisphere)
    if (month >= 3 && month <= 5) {
      _currentSeason = Season.spring;
    } else if (month >= 6 && month <= 8) {
      _currentSeason = Season.summer;
    } else if (month >= 9 && month <= 11) {
      _currentSeason = Season.autumn;
    } else {
      _currentSeason = Season.winter;
    }

    _lastSeasonUpdate = now;
    notifyListeners();
  }

  /// Manually set season (for testing or special events)
  void setSeason(Season season) {
    _currentSeason = season;
    _lastSeasonUpdate = DateTime.now();
    notifyListeners();
  }

  /// Get days until next season
  int get daysUntilNextSeason {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentDay = now.day;

    int nextSeasonStartMonth;
    switch (_currentSeason) {
      case Season.spring:
        nextSeasonStartMonth = 6; // Summer starts in June
        break;
      case Season.summer:
        nextSeasonStartMonth = 9; // Autumn starts in September
        break;
      case Season.autumn:
        nextSeasonStartMonth = 12; // Winter starts in December
        break;
      case Season.winter:
        nextSeasonStartMonth = 3; // Spring starts in March
        break;
    }

    DateTime nextSeasonStart;
    if (nextSeasonStartMonth > currentMonth) {
      nextSeasonStart = DateTime(now.year, nextSeasonStartMonth, 1);
    } else {
      nextSeasonStart = DateTime(now.year + 1, nextSeasonStartMonth, 1);
    }

    return nextSeasonStart.difference(now).inDays;
  }

  /// Get season progress (0.0 to 1.0)
  double get seasonProgress {
    final now = DateTime.now();
    final month = now.month;
    final day = now.day;

    int startMonth, endMonth;
    switch (_currentSeason) {
      case Season.spring:
        startMonth = 3;
        endMonth = 5;
        break;
      case Season.summer:
        startMonth = 6;
        endMonth = 8;
        break;
      case Season.autumn:
        startMonth = 9;
        endMonth = 11;
        break;
      case Season.winter:
        startMonth = 12;
        endMonth = 2;
        break;
    }

    // Calculate days in current season
    int daysInSeason;
    int daysPassed;

    if (_currentSeason == Season.winter) {
      // Winter spans December to February
      if (month == 12) {
        daysPassed = day;
        daysInSeason = 31 + 31 + 28; // Dec + Jan + Feb (non-leap year)
      } else if (month == 1) {
        daysPassed = 31 + day;
        daysInSeason = 31 + 31 + 28;
      } else {
        daysPassed = 31 + 31 + day;
        daysInSeason = 31 + 31 + 28;
      }
    } else {
      // Other seasons are 3 months
      final seasonStart = DateTime(now.year, startMonth, 1);
      final seasonEnd = DateTime(now.year, endMonth + 1, 1);
      daysInSeason = seasonEnd.difference(seasonStart).inDays;
      daysPassed = now.difference(seasonStart).inDays;
    }

    return daysPassed / daysInSeason;
  }

  /// Check if a special event is active
  bool isEventActive(String eventId) {
    return specialEvents.contains(eventId);
  }

  /// Get season-specific greeting
  String get greeting {
    final hour = DateTime.now().hour;
    final timeGreeting = hour < 12 ? 'صباح الخير' : hour < 18 ? 'مساء الخير' : 'مساء الخير';
    return '$timeGreeting! ${_currentSeason.emoji} مرحباً في موسم ${_currentSeason.displayName}';
  }

  /// Get season-specific greeting in English
  String get greetingEn {
    final hour = DateTime.now().hour;
    final timeGreeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';
    return '$timeGreeting! ${_currentSeason.emoji} Welcome to ${_currentSeason.displayNameEn}';
  }
}
