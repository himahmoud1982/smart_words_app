import 'package:flutter/material.dart';

enum WeatherEffect { rain, snow, storm, sunny }

class MapThemeData {
  final String name;
  final List<Color> gradientColors;
  final Color nodeThemeColor;
  
  MapThemeData({
    required this.name,
    required this.gradientColors,
    required this.nodeThemeColor,
    this.brightness = 1.0,
  });
  
  final double brightness;

  MapThemeData copyWith({double? brightness}) {
    return MapThemeData(
      name: name,
      gradientColors: gradientColors,
      nodeThemeColor: nodeThemeColor,
      brightness: brightness ?? this.brightness,
    );
  }
}

class MapThemeController extends ChangeNotifier {
  static final MapThemeData forestTheme = MapThemeData(
    name: 'forest',
    gradientColors: [const Color(0xFF064E3B), const Color(0xFF065F46)],
    nodeThemeColor: Colors.green,
  );

  static final MapThemeData desertTheme = MapThemeData(
    name: 'desert',
    gradientColors: [const Color(0xFF92400E), const Color(0xFF78350F)],
    nodeThemeColor: Colors.orange,
  );

  static final MapThemeData oceanTheme = MapThemeData(
    name: 'ocean',
    gradientColors: [const Color(0xFF0C4A6E), const Color(0xFF075985)],
    nodeThemeColor: Colors.blue,
  );

  static final MapThemeData magicalTheme = MapThemeData(
    name: 'magical',
    gradientColors: [const Color(0xFF581C87), const Color(0xFF4C1D95)],
    nodeThemeColor: Colors.purple,
  );

  static final MapThemeData volcanoTheme = MapThemeData(
    name: 'volcano',
    gradientColors: [const Color(0xFF450A0A), const Color(0xFF7F1D1D)],
    nodeThemeColor: Colors.red,
  );

  MapThemeData _currentTheme = forestTheme;
  WeatherEffect? _activeWeather;
  TimeOfDay _mapTime = TimeOfDay.now();

  MapThemeData get currentTheme => _currentTheme;
  WeatherEffect? get activeWeather => _activeWeather;
  TimeOfDay get mapTime => _mapTime;

  void setThemeByLevel(int level) {
    final themeIndex = ((level - 1) ~/ 10) % 5;
    final themes = [forestTheme, desertTheme, oceanTheme, magicalTheme, volcanoTheme];
    
    // Calculate brightness overlay based on real time
    final hour = DateTime.now().hour;
    double brightness;
    
    // 🌙 Night: 20:00 - 05:00
    if (hour >= 20 || hour <= 5) {
      brightness = 0.4;
    } 
    // 🌅 Sunset/Sunrise: 17:00-20:00 / 05:00-08:00
    else if ((hour >= 17 && hour < 20) || (hour >= 5 && hour < 8)) {
      brightness = 0.7;
    }
    // ☀️ Day: 08:00 - 17:00
    else {
      brightness = 1.0;
    }

    _currentTheme = themes[themeIndex].copyWith(brightness: brightness);
    notifyListeners();
  }

  void setWeather(WeatherEffect? effect) {
    _activeWeather = effect;
    notifyListeners();
  }

  void updateTime(TimeOfDay newTime) {
    _mapTime = newTime;
    notifyListeners();
  }
}
