import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/map_theme_provider.dart';

class AdvancedParallaxBackground extends StatelessWidget {
  final double scrollOffset;

  const AdvancedParallaxBackground({super.key, required this.scrollOffset});

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<MapThemeController>();
    final theme = themeController.currentTheme;

    return Stack(
      children: [
        // 1. Sky / Furthest Layer (Static - Always covers the background)
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: theme.gradientColors,
            ),
          ),
        ),

        // 2. Far Objects (Mountains/Clouds)
        _ParallaxLayer(
          scrollOffset: scrollOffset,
          speed: 0.05, // 🐌 Slower (Almost static)
          child: _ThemeDecor(theme: theme, layer: 0),
        ),
        
        // 3. Middle Objects (Hills)
        _ParallaxLayer(
          scrollOffset: scrollOffset,
          speed: 0.1, // 🐌 Slower
          child: _ThemeDecor(theme: theme, layer: 1),
        ),
        
        // 4. Near Objects (Trees/Rocks)
        _ParallaxLayer(
          scrollOffset: scrollOffset,
          speed: 0.15, // 🐌 Slower
          child: _ThemeDecor(theme: theme, layer: 2),
        ),

        // 5. Time of Day Overlay
        _TimeOfDayOverlay(time: themeController.mapTime),
        
        // 6. Weather Overlay (Rain/Snow etc)
        if (themeController.activeWeather != null)
          _WeatherOverlay(weather: themeController.activeWeather!),
      ],
    );
  }
}

class _ParallaxLayer extends StatelessWidget {
  final double scrollOffset;
  final double speed;
  final Widget child;

  const _ParallaxLayer({required this.scrollOffset, required this.speed, required this.child});

  @override
  Widget build(BuildContext context) {
    return child; // 🛑 No more scrolling translation: Layers are fixed to the map.
  }
}

class _ThemeDecor extends StatelessWidget {
  final MapThemeData theme;
  final int layer;
  const _ThemeDecor({required this.theme, required this.layer});

  @override
  Widget build(BuildContext context) {
    // Procedural decor based on layer and theme
    // In a real app, these would be Image.asset calls
    return Opacity(
      opacity: 0.3,
      child: Stack(
        children: List.generate(50, (index) {
          final top = index * 800.0;
          final left = (index % 2 == 0) ? -50.0 : null;
          final right = (index % 2 != 0) ? -50.0 : null;
          
          return Positioned(
            top: top,
            left: left,
            right: right,
            child: Icon(
              _getIconForTheme(theme.name, layer),
              size: 300 + (layer * 100).toDouble(),
              color: theme.gradientColors.last.withOpacity(0.5),
            ),
          );
        }),
      ),
    );
  }

  IconData _getIconForTheme(String name, int layer) {
    switch (name) {
      case 'forest': return layer == 2 ? Icons.forest : Icons.terrain_rounded;
      case 'ocean': return layer == 2 ? Icons.sailing : Icons.waves_rounded;
      case 'desert': return layer == 2 ? Icons.grass : Icons.terrain_rounded;
      case 'magical': return layer == 2 ? Icons.auto_awesome : Icons.filter_drama;
      default: return Icons.terrain;
    }
  }
}

class _TimeOfDayOverlay extends StatelessWidget {
  final TimeOfDay time;
  const _TimeOfDayOverlay({required this.time});

  @override
  Widget build(BuildContext context) {
    Color overlayColor = Colors.transparent;
    if (time.hour >= 18 || time.hour < 6) {
      overlayColor = Colors.indigo.withOpacity(0.3); // Night
    } else if (time.hour >= 17 || time.hour <= 7) {
      overlayColor = Colors.orange.withOpacity(0.2); // Sunset/Sunrise
    }

    return IgnorePointer(
      child: Container(
        color: overlayColor,
      ),
    );
  }
}

class _WeatherOverlay extends StatelessWidget {
  final WeatherEffect weather;
  const _WeatherOverlay({required this.weather});

  @override
  Widget build(BuildContext context) {
    // Placeholder for weather animations
    return Container(); 
  }
}
