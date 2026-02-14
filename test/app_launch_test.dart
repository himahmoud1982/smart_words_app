import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/main.dart';
import 'package:smart_words/providers/language_provider.dart';
import 'package:smart_words/providers/theme_provider.dart';
import 'package:smart_words/providers/config_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/providers/game_provider.dart';
import 'package:smart_words/providers/level_provider.dart';
import 'package:smart_words/providers/league_provider.dart';
import 'package:smart_words/providers/map_theme_provider.dart';
import 'package:smart_words/providers/arena_provider.dart';
import 'package:smart_words/screens/splash_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 🚀 APP LAUNCH INTEGRATION TEST
// ═══════════════════════════════════════════════════════════════

/// Integration test to verify the app launches successfully
/// even when AdService fails or times out.
/// 
/// Test Case: "App should navigate from Splash to Home/Auth within 5 seconds"
/// 
/// This test ensures that:
/// 1. The splash screen is shown initially
/// 2. The app transitions to the main content within 5 seconds
/// 3. The transition happens even if AdService fails or times out
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('App Launch Integration Tests', () {
    testWidgets(
      'App should navigate from Splash to Home/Auth within 5 seconds',
      (WidgetTester tester) async {
        // ARRANGE: Build the app with all required providers
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => ConfigProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProxyProvider<UserProvider, ArenaProvider>(
                create: (context) => ArenaProvider(Provider.of<UserProvider>(context, listen: false)),
                update: (_, user, arena) => arena!..updateUserProvider(user),
              ),
              ChangeNotifierProxyProvider<UserProvider, GameProvider>(
                create: (_) => GameProvider(),
                update: (_, userProvider, gameProvider) => 
                    gameProvider!..updateUserProvider(userProvider),
              ),
              ChangeNotifierProvider(create: (_) => LevelProvider()),
              ChangeNotifierProvider(create: (_) => LeagueProvider()),
              ChangeNotifierProvider(create: (_) => MapThemeController()),
            ],
            child: MaterialApp(
              home: AppLifecycleManager(
                child: const Scaffold(
                  body: Center(child: Text('Home/Auth Screen')),
                ),
              ),
            ),
          ),
        );

        // ACT: Wait for the splash screen to appear
        await tester.pump();

        // ASSERT: Verify splash screen is shown initially
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.text('Home/Auth Screen'), findsNothing);

        // ACT: Pump frames to simulate time passing
        // The race strategy should trigger navigation within 3 seconds
        // We pump for 5 seconds to be safe and ensure the timeout works
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        // ASSERT: Verify the app has navigated away from splash screen
        // Even though AdService might have timed out, the app should have transitioned
        // due to the 3-second safety timer in the race strategy
        expect(find.byType(SplashScreen), findsNothing);
        expect(find.text('Home/Auth Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'AppLifecycleManager should show splash screen initially',
      (WidgetTester tester) async {
        // ARRANGE: Build the app with all required providers
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => ConfigProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProxyProvider<UserProvider, ArenaProvider>(
                create: (context) => ArenaProvider(Provider.of<UserProvider>(context, listen: false)),
                update: (_, user, arena) => arena!..updateUserProvider(user),
              ),
              ChangeNotifierProxyProvider<UserProvider, GameProvider>(
                create: (_) => GameProvider(),
                update: (_, userProvider, gameProvider) => 
                    gameProvider!..updateUserProvider(userProvider),
              ),
              ChangeNotifierProvider(create: (_) => LevelProvider()),
              ChangeNotifierProvider(create: (_) => LeagueProvider()),
              ChangeNotifierProvider(create: (_) => MapThemeController()),
            ],
            child: MaterialApp(
              home: AppLifecycleManager(
                child: const Scaffold(
                  body: Center(child: Text('Home/Auth Screen')),
                ),
              ),
            ),
          ),
        );

        // ACT: Initial pump
        await tester.pump();

        // ASSERT: Verify splash screen is shown initially
        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.text('Smart Words'), findsOneWidget);
        expect(find.text('Expand Your Vocabulary'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'AppLifecycleManager should transition to child widget after initialization',
      (WidgetTester tester) async {
        // ARRANGE: Build the app with all required providers
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => ConfigProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProxyProvider<UserProvider, ArenaProvider>(
                create: (context) => ArenaProvider(Provider.of<UserProvider>(context, listen: false)),
                update: (_, user, arena) => arena!..updateUserProvider(user),
              ),
              ChangeNotifierProxyProvider<UserProvider, GameProvider>(
                create: (_) => GameProvider(),
                update: (_, userProvider, gameProvider) => 
                    gameProvider!..updateUserProvider(userProvider),
              ),
              ChangeNotifierProvider(create: (_) => LevelProvider()),
              ChangeNotifierProvider(create: (_) => LeagueProvider()),
              ChangeNotifierProvider(create: (_) => MapThemeController()),
            ],
            child: MaterialApp(
              home: AppLifecycleManager(
                child: const Scaffold(
                  body: Center(child: Text('Home/Auth Screen')),
                ),
              ),
            ),
          ),
        );

        // ACT: Initial pump
        await tester.pump();

        // ASSERT: Verify splash screen is shown initially
        expect(find.byType(SplashScreen), findsOneWidget);

        // ACT: Pump frames to simulate time passing (3 seconds for safety timer)
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));

        // ASSERT: Verify the app has navigated away from splash screen
        // The finally block should have set _isLoading = false
        expect(find.byType(SplashScreen), findsNothing);
        expect(find.text('Home/Auth Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'AppLifecycleManager should handle widget disposal gracefully',
      (WidgetTester tester) async {
        // ARRANGE: Build the app with all required providers
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => ConfigProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProxyProvider<UserProvider, ArenaProvider>(
                create: (context) => ArenaProvider(Provider.of<UserProvider>(context, listen: false)),
                update: (_, user, arena) => arena!..updateUserProvider(user),
              ),
              ChangeNotifierProxyProvider<UserProvider, GameProvider>(
                create: (_) => GameProvider(),
                update: (_, userProvider, gameProvider) => 
                    gameProvider!..updateUserProvider(userProvider),
              ),
              ChangeNotifierProvider(create: (_) => LevelProvider()),
              ChangeNotifierProvider(create: (_) => LeagueProvider()),
              ChangeNotifierProvider(create: (_) => MapThemeController()),
            ],
            child: MaterialApp(
              home: AppLifecycleManager(
                child: const Scaffold(
                  body: Center(child: Text('Home/Auth Screen')),
                ),
              ),
            ),
          ),
        );

        // ACT: Initial pump
        await tester.pump();

        // ASSERT: Verify splash screen is shown initially
        expect(find.byType(SplashScreen), findsOneWidget);

        // ACT: Dispose the widget before initialization completes
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => LanguageProvider()),
              ChangeNotifierProvider(create: (_) => ThemeProvider()),
              ChangeNotifierProvider(create: (_) => ConfigProvider()),
              ChangeNotifierProvider(create: (_) => UserProvider()),
              ChangeNotifierProxyProvider<UserProvider, ArenaProvider>(
                create: (context) => ArenaProvider(Provider.of<UserProvider>(context, listen: false)),
                update: (_, user, arena) => arena!..updateUserProvider(user),
              ),
              ChangeNotifierProxyProvider<UserProvider, GameProvider>(
                create: (_) => GameProvider(),
                update: (_, userProvider, gameProvider) => 
                    gameProvider!..updateUserProvider(userProvider),
              ),
              ChangeNotifierProvider(create: (_) => LevelProvider()),
              ChangeNotifierProvider(create: (_) => LeagueProvider()),
              ChangeNotifierProvider(create: (_) => MapThemeController()),
            ],
            child: MaterialApp(
              home: const Scaffold(
                body: Center(child: Text('Different Screen')),
              ),
            ),
          ),
        );

        // ACT: Pump to allow disposal
        await tester.pump();

        // ASSERT: Verify the new screen is shown without errors
        expect(find.byType(SplashScreen), findsNothing);
        expect(find.text('Different Screen'), findsOneWidget);
      },
    );
  });
}
