// lib/utils/page_transitions.dart
import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// 🎬 CUSTOM PAGE TRANSITIONS
// ═══════════════════════════════════════════════════════════════

class PageTransitions {
  // ═══════════════════════════════════════════════════════════
  // 1️⃣ SLIDE TRANSITION
  // ═══════════════════════════════════════════════════════════

  static Route<T> slideTransition<T>({
    required Widget page,
    RouteSettings? settings,
    SlideDirection direction = SlideDirection.right,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        switch (direction) {
          case SlideDirection.left:
            begin = const Offset(-1.0, 0.0);
            break;
          case SlideDirection.right:
            begin = const Offset(1.0, 0.0);
            break;
          case SlideDirection.up:
            begin = const Offset(0.0, -1.0);
            break;
          case SlideDirection.down:
            begin = const Offset(0.0, 1.0);
            break;
        }

        const end = Offset.zero;
        const curve = Curves.easeInOut;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 2️⃣ FADE TRANSITION
  // ═══════════════════════════════════════════════════════════

  static Route<T> fadeTransition<T>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 3️⃣ SCALE TRANSITION
  // ═══════════════════════════════════════════════════════════

  static Route<T> scaleTransition<T>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.elasticOut;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return ScaleTransition(
          scale: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 4️⃣ ROTATION TRANSITION
  // ═══════════════════════════════════════════════════════════

  static Route<T> rotationTransition<T>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return RotationTransition(
          turns: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 5️⃣ SIZE TRANSITION (للـ Dialogs)
  // ═══════════════════════════════════════════════════════════

  static Route<T> sizeTransition<T>({
    required Widget page,
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      opaque: false,
      barrierColor: Colors.black54,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return Center(
          child: SizeTransition(
            sizeFactor: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 6️⃣ MIXED TRANSITION (Slide + Fade)
  // ═══════════════════════════════════════════════════════════

  static Route<T> slideFadeTransition<T>({
    required Widget page,
    RouteSettings? settings,
    SlideDirection direction = SlideDirection.right,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        switch (direction) {
          case SlideDirection.left:
            begin = const Offset(-0.3, 0.0);
            break;
          case SlideDirection.right:
            begin = const Offset(0.3, 0.0);
            break;
          case SlideDirection.up:
            begin = const Offset(0.0, -0.3);
            break;
          case SlideDirection.down:
            begin = const Offset(0.0, 0.3);
            break;
        }

        return SlideTransition(
          position: Tween<Offset>(begin: begin, end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📐 SLIDE DIRECTION ENUM
// ═══════════════════════════════════════════════════════════════

enum SlideDirection {
  left,
  right,
  up,
  down,
}

// ═══════════════════════════════════════════════════════════════
// 🎯 استخدام Page Transitions
// ═══════════════════════════════════════════════════════════════

/*
مثال 1: Slide من اليمين
Navigator.of(context).push(
  PageTransitions.slideTransition(
    page: const GameSetupScreen(),
    direction: SlideDirection.right,
  ),
);

مثال 2: Fade
Navigator.of(context).push(
  PageTransitions.fadeTransition(
    page: const SettingsScreen(),
  ),
);

مثال 3: Scale (للـ Success Dialog)
Navigator.of(context).push(
  PageTransitions.scaleTransition(
    page: const SuccessScreen(),
  ),
);

مثال 4: Slide + Fade (الأكثر استخداماً)
Navigator.of(context).push(
  PageTransitions.slideFadeTransition(
    page: const DailyChallengeScreen(),
    direction: SlideDirection.up,
  ),
);
*/

// ═══════════════════════════════════════════════════════════════
// 💫 تطبيق في المشروع
// ═══════════════════════════════════════════════════════════════

// في home_screen.dart - Play Button:
/*
Navigator.of(context).push(
  PageTransitions.slideFadeTransition(
    page: const GameSetupScreen(),
    direction: SlideDirection.right,
  ),
);
*/

// في home_screen.dart - Settings:
/*
Navigator.of(context).push(
  PageTransitions.slideTransition(
    page: const SettingsScreen(),
    direction: SlideDirection.left,
  ),
);
*/

// في game_setup_screen.dart - Start Game:
/*
Navigator.of(context).push(
  PageTransitions.scaleTransition(
    page: AnagramScreen(
      language: actualLanguage,
      difficulty: _selectedDifficulty,
    ),
  ),
);
*/