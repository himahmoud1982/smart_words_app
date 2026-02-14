// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ═══════════════════════════════════════════════════════════════
// 🎨 THEME PROVIDER - التحكم بالوضع الداكن/الفاتح
// ═══════════════════════════════════════════════════════════════

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _graphicsKey = 'low_graphics_mode';
  
  ThemeMode _themeMode = ThemeMode.system;
  bool _lowGraphicsMode = false;
  bool _isInitialized = false;

  ThemeMode get themeMode => _themeMode;
  bool get lowGraphicsMode => _lowGraphicsMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLightMode => _themeMode == ThemeMode.light;
  bool get isSystemMode => _themeMode == ThemeMode.system;

  /// تهيئة الـ Theme من التخزين
  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      
      if (savedTheme != null) {
        _themeMode = _themeModeFromString(savedTheme);
      }
      
      _lowGraphicsMode = prefs.getBool(_graphicsKey) ?? false;
      
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      print('❌ Error loading theme: $e');
    }
  }

  /// تغيير الـ Theme
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, _themeModeToString(mode));
      print('✅ Theme saved: ${_themeModeToString(mode)}');
    } catch (e) {
      print('❌ Error saving theme: $e');
    }
  }

  /// تبديل بين Dark و Light
  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.dark) {
      await setThemeMode(ThemeMode.light);
    }
  }

  /// تغيير وضع الرسوميات
  Future<void> setLowGraphicsMode(bool value) async {
    if (_lowGraphicsMode == value) return;
    
    _lowGraphicsMode = value;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_graphicsKey, value);
      print('✅ Graphics mode saved: $value');
    } catch (e) {
      print('❌ Error saving graphics mode: $e');
    }
  }

  /// تحويل من String إلى ThemeMode
  ThemeMode _themeModeFromString(String value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  /// تحويل من ThemeMode إلى String
  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
    }
  }

  /// الحصول على اسم الوضع الحالي
  String getThemeModeName({bool isRTL = false}) {
    switch (_themeMode) {
      case ThemeMode.dark:
        return isRTL ? 'داكن' : 'Dark';
      case ThemeMode.light:
        return isRTL ? 'فاتح' : 'Light';
      case ThemeMode.system:
        return isRTL ? 'تلقائي' : 'System';
    }
  }

  /// الحصول على أيقونة الوضع الحالي
  IconData getThemeModeIcon() {
    switch (_themeMode) {
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎨 APP THEMES
// ═══════════════════════════════════════════════════════════════

class AppThemes {
  // ═══════════════════════════════════════
  // 🌞 LIGHT THEME
  // ═══════════════════════════════════════
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      
      // الألوان الأساسية
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF6C63FF),
        primaryContainer: Color(0xFFE8E6FF),
        secondary: Color(0xFFFF6B6B),
        secondaryContainer: Color(0xFFFFE5E5),
        surface: Color(0xFFFAFAFA),
        background: Color(0xFFF5F5F5),
        error: Color(0xFFE94560),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF1A1A2E),
        onBackground: Color(0xFF1A1A2E),
      ),
      
      // Scaffold
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      
      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1A1A2E),
        elevation: 0,
        centerTitle: true,
      ),
      
      // Cards
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      // Text
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: Color(0xFF1A1A2E),
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: Color(0xFF1A1A2E),
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: Color(0xFF1A1A2E)),
        bodyMedium: TextStyle(color: Color(0xFF1A1A2E)),
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: Colors.grey.shade200,
        thickness: 1,
      ),
      
      // ListTile
      listTileTheme: const ListTileThemeData(
        iconColor: Color(0xFF6C63FF),
      ),
    );
  }

  // ═══════════════════════════════════════
  // 🌙 DARK THEME
  // ═══════════════════════════════════════
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // الألوان الأساسية
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF8B83FF),
        primaryContainer: Color(0xFF3D3766),
        secondary: Color(0xFFFF8A8A),
        secondaryContainer: Color(0xFF663333),
        surface: Color(0xFF1E1E2E),
        background: Color(0xFF16161F),
        error: Color(0xFFFF6B6B),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFFE8E8E8),
        onBackground: Color(0xFFE8E8E8),
      ),
      
      // Scaffold
      scaffoldBackgroundColor: const Color(0xFF16161F),
      
      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E2E),
        foregroundColor: Color(0xFFE8E8E8),
        elevation: 0,
        centerTitle: true,
      ),
      
      // Cards
      cardTheme: CardThemeData(
        color: const Color(0xFF1E1E2E),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8B83FF),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      // Text
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: Color(0xFFE8E8E8),
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: Color(0xFFE8E8E8),
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(color: Color(0xFFE8E8E8)),
        bodyMedium: TextStyle(color: Color(0xFFE8E8E8)),
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFF2A2A3E),
        thickness: 1,
      ),
      
      // ListTile
      listTileTheme: const ListTileThemeData(
        iconColor: Color(0xFF8B83FF),
      ),
    );
  }
}
