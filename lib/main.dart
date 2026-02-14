import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'l10n/app_localizations.dart';
import 'services/firebase_service.dart';
import 'services/ad_service.dart';
import 'services/iap_service.dart';
import 'services/notification_service.dart';
import 'providers/language_provider.dart';
import 'providers/user_provider.dart';
import 'providers/game_provider.dart';
import 'providers/config_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/level_provider.dart';
import 'providers/league_provider.dart';
import 'providers/map_theme_provider.dart';
import 'providers/arena_provider.dart';
import 'providers/season_provider.dart';
import 'providers/world_event_provider.dart';
import 'providers/achievement_provider.dart';
import 'providers/guild_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';
import 'services/audio_service.dart';
import 'screens/map_screen.dart';
import 'widgets/auth_wrapper.dart';

// ═══════════════════════════════════════════════════════════════
// 🚀 MAIN ENTRY POINT
// ═══════════════════════════════════════════════════════════════

void main() async {
  // Preserve splash screen until initialization is complete
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Firebase
  String? firebaseError;
  try {
    await FirebaseService().initialize();
    print('✅ Firebase initialized successfully');
  } catch (e) {
    firebaseError = e.toString();
    print('❌ Firebase initialization failed: $e');
  }

  // Initialize AdMob
  try {
    await AdService().initialize();
    print('✅ AdMob initialized successfully');
  } catch (e) {
    print('❌ AdMob initialization failed: $e');
  }

  // Initialize IAP
  try {
    await IAPService().initialize();
    print('✅ IAP Service initialized successfully');
  } catch (e) {
    print('❌ IAP Service initialization failed: $e');
  }

  // Initialize Audio
  try {
    await AudioService().initialize();
    print('✅ Audio Service initialized successfully');
  } catch (e) {
    print('❌ Audio Service initialization failed: $e');
  }

  // 🔔 Register Notification Tap Handler EARLY
  final notificationService = NotificationService();
  notificationService.onTapped = (payload) {
    if (navigatorKey.currentState != null) {
      _handleNotificationNavigation(payload);
    } else {
      _pendingNotificationPayload = payload;
    }
  };

  try {
    await notificationService.initialize();
    print('✅ Notification Service initialized');
  } catch (e) {
    print('❌ Notification Service initialization failed: $e');
  }

  runApp(SmartWordsApp(firebaseError: firebaseError));
}

// 🗺️ Deep Linking State
String? _pendingNotificationPayload;

void _handleNotificationNavigation(String? payload) {
  print('🎯 Handling Notification Navigation: $payload');
  if (payload != null && payload.startsWith('map_level_')) {
    final levelStr = payload.replaceAll('map_level_', '');
    MapScreen.targetLevelToStart = int.tryParse(levelStr);
  }
  navigatorKey.currentState?.pushNamedAndRemoveUntil('/map', (route) => false);
}

// ═══════════════════════════════════════════════════════════════
// 🎮 SMART WORDS APP
// ═══════════════════════════════════════════════════════════════

// 🗺️ Global Navigator Key for navigation from background services/notifications
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class SmartWordsApp extends StatefulWidget {
  final String? firebaseError;

  const SmartWordsApp({super.key, this.firebaseError});

  @override
  State<SmartWordsApp> createState() => _SmartWordsAppState();
}

class _SmartWordsAppState extends State<SmartWordsApp> {
  @override
  void initState() {
    super.initState();
    
    // 🔔 Check for any pending notification from cold start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pendingNotificationPayload != null) {
        _handleNotificationNavigation(_pendingNotificationPayload);
        _pendingNotificationPayload = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.firebaseError != null) {
      return MaterialApp(
        home: ErrorScreen(error: widget.firebaseError!),
        debugShowCheckedModeBanner: false,
      );
    }

    // ربط جميع الـ Providers
    return MultiProvider(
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
        // 🌍 Phase 3: World Improvements
        ChangeNotifierProvider(create: (_) => SeasonProvider()),
        ChangeNotifierProvider(create: (_) => WorldEventProvider()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()),
        ChangeNotifierProvider(create: (_) => GuildProvider()),
      ],
      child: Consumer2<LanguageProvider, ThemeProvider>(
        builder: (context, languageProvider, themeProvider, child) {
          return MaterialApp(
            navigatorKey: navigatorKey, // 🎯 Attach Global Key
            title: AppInfo.appName,
            debugShowCheckedModeBanner: false,
            locale: languageProvider.locale,
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
            ],
            routes: {
              '/map': (context) => const MapScreen(), // 🎯 Navigate directly to map
            },
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: _buildLightTheme(),
            darkTheme: _buildDarkTheme(),
            themeMode: themeProvider.themeMode,
            builder: (context, child) {
              // تطبيق اتجاه الكتابة ومعامل حجم الخط
              return Directionality(
                textDirection: languageProvider.isRTL 
                    ? TextDirection.rtl 
                    : TextDirection.ltr,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(languageProvider.fontSizeMultiplier),
                  ),
                  child: child!,
                ),
              );
            },
            home: const AppLifecycleManager(
              child: AuthWrapper(),
            ),
          );
        },
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.cardBackground,
        error: AppColors.error,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // For light background
          statusBarBrightness: Brightness.light,    // For iOS
        ),
        titleTextStyle: GoogleFonts.cairo(
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),

      textTheme: TextTheme(
        displayLarge: GoogleFonts.cairo(
          fontSize: AppSizes.fontXXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        displayMedium: GoogleFonts.cairo(
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.cairo(
          fontSize: AppSizes.fontM,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.cairo(
          fontSize: AppSizes.fontS,
          color: AppColors.textSecondary,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingL,
            vertical: AppSizes.paddingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: AppSizes.fontM,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.backgroundDark,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.cardBackgroundDark,
        error: AppColors.error,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light, // For dark background
          statusBarBrightness: Brightness.dark,     // For iOS
        ),
        titleTextStyle: GoogleFonts.cairo(
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textWhite,
        ),
        iconTheme: const IconThemeData(color: AppColors.textWhite),
      ),

      textTheme: TextTheme(
        displayLarge: GoogleFonts.cairo(
          fontSize: AppSizes.fontXXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textWhite,
        ),
        displayMedium: GoogleFonts.cairo(
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textWhite,
        ),
        bodyLarge: GoogleFonts.cairo(
          fontSize: AppSizes.fontM,
          color: AppColors.textWhite,
        ),
        bodyMedium: GoogleFonts.cairo(
          fontSize: AppSizes.fontS,
          color: AppColors.textLight,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.cardBackgroundDark,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ❌ ERROR SCREEN
// ═══════════════════════════════════════════════════════════════

class ErrorScreen extends StatelessWidget {
  final String error;

  const ErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.error, Color(0xFFD32F2F)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingXL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 80, color: Colors.white),
                const SizedBox(height: AppSizes.paddingL),
                Text(
                  'Firebase Error',
                  style: GoogleFonts.cairo(
                    fontSize: AppSizes.fontXXL,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingM),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  child: SelectableText(
                    error,
                    style: GoogleFonts.courierPrime(
                      fontSize: AppSizes.fontS,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔄 APP LIFECYCLE MANAGER
// ═══════════════════════════════════════════════════════════════

/// Manages app lifecycle and ensures App Open Ad is shown before navigation
/// This creates a seamless experience: Native Splash -> Animated Splash -> Home
class AppLifecycleManager extends StatefulWidget {
  final Widget child;

  const AppLifecycleManager({super.key, required this.child});

  @override
  State<AppLifecycleManager> createState() => _AppLifecycleManagerState();
}

class _AppLifecycleManagerState extends State<AppLifecycleManager>
    with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _hasShownAd = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Show App Open Ad when app is resumed from background (only after initial ad)
    if (state == AppLifecycleState.resumed && _hasShownAd) {
      AdService().showAppOpenAdIfAvailable();
    }
  }

  /// Initialize app with enforced 3-second splash screen
  ///
  /// STRATEGY:
  /// 1. Remove native splash immediately to reveal animated splash
  /// 2. Start ad load in background (fire and forget, don't await)
  /// 3. Wait exactly 3 seconds - this is the ONLY thing holding the UI
  /// 4. After 3 seconds, check if ad loaded and show it if available
  /// 5. FORCE navigation regardless of ad service state
  ///
  /// This guarantees the animated splash is visible for exactly 3 seconds.
  void _init() async {
    // CRITICAL: Remove native splash immediately so animated splash is visible
    FlutterNativeSplash.remove();
    
    // Start the timer and the ad load simultaneously
    final minSplashTimer = Future.delayed(const Duration(seconds: 3));
    final adFuture = AdService().loadAppOpenAd(); // Don't await yet - use singleton instance
    
    // Wait for the timer to finish (Critical Step - ensures 3 second splash)
    await minSplashTimer;
    
    // Optional: Wait for ad if it's almost done, but don't block forever.
    // For simplicity, just check ad status or show if ready.
    
    if (mounted) {
      AdService().showAppOpenAdIfAvailable(); // Use singleton instance
      _hasShownAd = true;
      setState(() { _isLoading = false; }); // Now reveal the app
    }
  }

  @override
  Widget build(BuildContext context) {
    // CRITICAL: Return SplashScreen when _isLoading is true
    if (_isLoading) {
      return const SplashScreen();
    }
    return widget.child;
  }
}