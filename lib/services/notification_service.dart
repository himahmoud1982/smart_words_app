// lib/services/notification_service.dart
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🔔 NOTIFICATION SERVICE - خدمة الإشعارات
// ═══════════════════════════════════════════════════════════════

class NotificationService {
  // Singleton
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Firebase Messaging
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  
  // Local Notifications
  final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  // Settings
  bool _isEnabled = true;
  bool get isEnabled => _isEnabled;

  // FCM Token
  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  // Tap Callback for Navigation
  void Function(String?)? onTapped; // 🎯 Added this

  // Notification Channel IDs
  static const String channelGeneral = 'smart_words_general';
  static const String channelEnergy = 'smart_words_energy';
  static const String channelDaily = 'smart_words_daily';
  static const String channelAchievement = 'smart_words_achievement';

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  Future<void> initialize() async {
    try {
      print('🔔 Initializing Notification Service...');

      // Load settings
      await _loadSettings();

      // Initialize timezone for scheduled notifications
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Amman')); // Default to Amman timezone

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Initialize FCM
      await _initializeFCM();

      // Check if app was launched from a local notification
      final notificationAppLaunchDetails =
          await _localNotifications.getNotificationAppLaunchDetails();
      if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
        final response = notificationAppLaunchDetails!.notificationResponse;
        if (response != null) {
          _onNotificationTapped(response);
        }
      }

      print('✅ Notification Service initialized');
    } catch (e) {
      print('❌ Notification Service initialization error: $e');
    }
  }

  Future<void> _initializeLocalNotifications() async {
    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize with named parameter (v20 API)
    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
  }

  Future<void> _createNotificationChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // General channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelGeneral,
          'General',
          description: 'General notifications',
          importance: Importance.defaultImportance,
        ),
      );

      // Energy channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelEnergy,
          'Energy',
          description: 'Energy refill notifications',
          importance: Importance.high,
          playSound: true,
        ),
      );

      // Daily challenge channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelDaily,
          'Daily Challenge',
          description: 'Daily challenge reminders',
          importance: Importance.high,
          playSound: true,
        ),
      );

      // Achievement channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          channelAchievement,
          'Achievements',
          description: 'Achievement unlocked notifications',
          importance: Importance.high,
          playSound: true,
        ),
      );
    }
  }

  Future<void> _initializeFCM() async {
    // Request permission
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('🔔 FCM Permission: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      // Get FCM token
      _fcmToken = await _fcm.getToken();
      print('🔔 FCM Token: $_fcmToken');
      
      // Save token to Firestore
      await _saveFcmTokenToFirestore(_fcmToken);

      // Listen to token refresh
      _fcm.onTokenRefresh.listen((token) async {
        _fcmToken = token;
        print('🔔 FCM Token refreshed: $token');
        await _saveFcmTokenToFirestore(token);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background messages
      FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

      // Handle notification tap when app is in background/terminated
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

      // Check for initial message (app launched from notification)
      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageOpenedApp(initialMessage);
      }

      // Subscribe to default topics for push notifications
      await subscribeToDefaultTopics();
      print('✅ Subscribed to push notification topics');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💾 SAVE FCM TOKEN TO FIRESTORE
  // ═══════════════════════════════════════════════════════════

  Future<void> _saveFcmTokenToFirestore(String? token) async {
    if (token == null) return;
    
    try {
      final user = FirebaseService().getCurrentUser();
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
          'fcm_token': token,
          'fcm_token_updated_at': FieldValue.serverTimestamp(),
        });
        print('✅ FCM Token saved to Firestore');
      }
    } catch (e) {
      print('⚠️ Could not save FCM token to Firestore: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📨 MESSAGE HANDLERS
  // ═══════════════════════════════════════════════════════════

  void _handleForegroundMessage(RemoteMessage message) {
    print('🔔 Foreground message: ${message.notification?.title}');
    
    showNotification(
      title: message.notification?.title ?? 'Smart Words',
      body: message.notification?.body ?? '',
      payload: message.data.toString(),
    );
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    print('🔔 Message opened app with data: ${message.data}');
    if (onTapped != null) {
      onTapped!(message.data['payload']?.toString() ?? message.data.toString());
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
    if (onTapped != null) {
      onTapped!(response.payload);
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔔 SHOW NOTIFICATIONS
  // ═══════════════════════════════════════════════════════════

  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = channelGeneral,
  }) async {
    if (!_isEnabled) return;

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == channelEnergy ? 'Energy' :
      channelId == channelDaily ? 'Daily Challenge' :
      channelId == channelAchievement ? 'Achievements' : 'General',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    // v20 API uses named parameters
    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  Future<void> showEnergyRefilled({bool isArabic = false}) async {
    await showNotification(
      title: isArabic ? '❤️ تم تجديد الطاقة!' : '❤️ Energy Refilled!',
      body: isArabic ? 'قلوبك ممتلئة الآن. عد للعب!' : 'Your hearts are full. Come back and play!',
      channelId: channelEnergy,
    );
  }

  Future<void> showDailyChallengeReminder({bool isArabic = false}) async {
    await showNotification(
      title: isArabic ? '🎯 التحدي اليومي!' : '🎯 Daily Challenge!',
      body: isArabic ? 'لا تفوت تحدي اليوم!' : 'Don\'t miss today\'s challenge!',
      channelId: channelDaily,
    );
  }

  Future<void> showAchievementUnlocked({
    required String achievementName,
    bool isArabic = false,
  }) async {
    await showNotification(
      title: isArabic ? '🏆 إنجاز جديد!' : '🏆 Achievement Unlocked!',
      body: achievementName,
      channelId: channelAchievement,
    );
  }

  Future<void> showNewPuzzlesAvailable({bool isArabic = false}) async {
    await showNotification(
      title: isArabic ? '🧩 ألغاز جديدة!' : '🧩 New Puzzles!',
      body: isArabic ? 'ألغاز جديدة متاحة!' : 'New puzzles are now available!',
      channelId: channelGeneral,
    );
  }

  Future<void> showStreakReminder({int days = 0, bool isArabic = false}) async {
    await showNotification(
      title: isArabic ? '🔥 حافظ على السلسلة!' : '🔥 Keep the streak!',
      body: isArabic 
          ? (days > 0 ? 'لديك سلسلة نجاح لمدة $days يوم! العب الآن للحفاظ عليها.' : 'عد للعب اليوم للحفاظ على تقدمك!')
          : (days > 0 ? 'You have a $days day streak! Play now to keep it alive.' : 'Play today to keep your progress!'),
      channelId: channelDaily,
      payload: 'map', // 📍 Go to map
    );
  }

  Future<void> showLevelCompleted({
    required int levelNumber, 
    required int score,
    required int timeInSeconds,
    bool isArabic = false,
  }) async {
    final minutes = timeInSeconds ~/ 60;
    final seconds = timeInSeconds % 60;
    final timeStr = isArabic 
        ? '$minutes:${seconds.toString().padLeft(2, '0')}' 
        : '$minutes:${seconds.toString().padLeft(2, '0')}';

    final body = isArabic 
        ? 'النقاط: $score | الوقت: $timeStr' 
        : 'Score: $score | Time: $timeStr';

    await showNotification(
      title: isArabic ? '🎉 تم إكمال المستوى $levelNumber!' : '🎉 Level $levelNumber Completed!',
      body: body,
      channelId: channelGeneral,
      payload: 'map_level_${levelNumber + 1}', // 📍 Go to map AND highlight next level
    );
  }

  /// جدولة تذكير السلسلة
  Future<void> scheduleStreakReminder({int days = 0, bool isArabic = false}) async {
    // Schedule for 8 PM tomorrow if not played today
    final now = DateTime.now();
    final tomorrow8PM = DateTime(now.year, now.month, now.day + 1, 20, 0);
    final delay = tomorrow8PM.difference(now);

    if (delay.isNegative) return;

    Future.delayed(delay, () {
      showStreakReminder(days: days, isArabic: isArabic);
    });
    
    print('🔔 Scheduled streak reminder for 8 PM tomorrow');
  }

  // ═══════════════════════════════════════════════════════════
  // ⏰ SCHEDULED NOTIFICATIONS
  // ═══════════════════════════════════════════════════════════

  /// Schedule heart refill notification when energy reaches 0
  ///
  /// Calculates when hearts will be full based on current hearts and max hearts
  /// Default refill time is 15 minutes per heart (from Config)
  Future<void> scheduleHeartNotification({
    required int currentHearts,
    required int maxHearts,
    required DateTime lastRefill,
    bool isArabic = false,
  }) async {
    if (!_isEnabled) return;
    if (currentHearts >= maxHearts) return; // Already full

    try {
      // Calculate hearts needed to refill
      final heartsNeeded = maxHearts - currentHearts;
      
      // Calculate time until full (15 minutes per heart)
      final minutesUntilFull = heartsNeeded * 15;
      final timeUntilFull = Duration(minutes: minutesUntilFull);
      
      // Calculate when hearts will be full
      final fullTime = lastRefill.add(timeUntilFull);
      
      // Schedule notification for when hearts are full
      final delay = fullTime.difference(DateTime.now());
      
      if (delay.isNegative) {
        // Should already be full, show immediately
        await showEnergyRefilled(isArabic: isArabic);
        return;
      }

      // Use zoned schedule for precise timing
      final androidDetails = AndroidNotificationDetails(
        channelEnergy,
        'Energy',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      await _localNotifications.zonedSchedule(
        id: notificationId,
        title: isArabic ? '❤️ تم تجديد الطاقة!' : '❤️ Energy Refilled!',
        body: isArabic ? 'قلوبك ممتلئة الآن. عد للعب!' : 'Your hearts are full. Come back and play!',
        scheduledDate: tz.TZDateTime.from(fullTime, tz.local).add(const Duration(seconds: 1)),
        notificationDetails: details,
        payload: 'energy_refill',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🔔 Scheduled heart refill notification for $fullTime (in ${delay.inMinutes} minutes)');
    } catch (e) {
      print('❌ Error scheduling heart notification: $e');
    }
  }

  /// Schedule daily bonus notification for 24 hours after last claim
  Future<void> scheduleDailyBonusNotification({
    required DateTime lastClaimTime,
    bool isArabic = false,
  }) async {
    if (!_isEnabled) return;

    try {
      // Schedule for 24 hours after last claim
      final nextClaimTime = lastClaimTime.add(const Duration(hours: 24));
      final delay = nextClaimTime.difference(DateTime.now());

      if (delay.isNegative) {
        // Should already be available, show immediately
        await showDailyChallengeReminder(isArabic: isArabic);
        return;
      }

      final androidDetails = AndroidNotificationDetails(
        channelDaily,
        'Daily Challenge',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      await _localNotifications.zonedSchedule(
        id: notificationId,
        title: isArabic ? '🎁 مكافأة اليومية!' : '🎁 Daily Bonus!',
        body: isArabic ? 'مكافأتك اليومية جاهزة للمطالبة!' : 'Your daily bonus is ready to claim!',
        scheduledDate: tz.TZDateTime.from(nextClaimTime, tz.local).add(const Duration(seconds: 1)),
        notificationDetails: details,
        payload: 'daily_bonus',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🔔 Scheduled daily bonus notification for $nextClaimTime (in ${delay.inHours} hours)');
    } catch (e) {
      print('❌ Error scheduling daily bonus notification: $e');
    }
  }

  /// Schedule retention notification if inactive for 3 days
  ///
  /// This should be called when the user last played
  Future<void> scheduleRetentionNotification({
    required DateTime lastPlayedTime,
    bool isArabic = false,
  }) async {
    if (!_isEnabled) return;

    try {
      // Schedule for 3 days after last played
      final retentionTime = lastPlayedTime.add(const Duration(days: 3));
      final delay = retentionTime.difference(DateTime.now());

      if (delay.isNegative) {
        // Already inactive for 3+ days, show immediately
        await showWeMissYouNotification(isArabic: isArabic);
        return;
      }

      final androidDetails = AndroidNotificationDetails(
        channelGeneral,
        'General',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      await _localNotifications.zonedSchedule(
        id: notificationId,
        title: isArabic ? '🎮 نفتقدك!' : '🎮 We miss you!',
        body: isArabic ? 'عد للعب واستمتع بألغاز جديدة!' : 'Come back and enjoy new puzzles!',
        scheduledDate: tz.TZDateTime.from(retentionTime, tz.local).add(const Duration(seconds: 1)),
        notificationDetails: details,
        payload: 'retention',
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );

      print('🔔 Scheduled retention notification for $retentionTime (in ${delay.inDays} days)');
    } catch (e) {
      print('❌ Error scheduling retention notification: $e');
    }
  }

  /// Show "We miss you" notification immediately
  Future<void> showWeMissYouNotification({bool isArabic = false}) async {
    await showNotification(
      title: isArabic ? '🎮 نفتقدك!' : '🎮 We miss you!',
      body: isArabic ? 'عد للعب واستمتع بألغاز جديدة!' : 'Come back and enjoy new puzzles!',
      channelId: channelGeneral,
      payload: 'retention',
    );
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAllScheduled() async {
    await _localNotifications.cancelAll();
    print('🔔 All notifications cancelled');
  }

  /// Cancel specific notification by ID
  Future<void> cancelNotification(int notificationId) async {
    await _localNotifications.cancel(id: notificationId);
  }

  /// Cancel all heart refill notifications
  Future<void> cancelHeartNotifications() async {
    // Note: This requires tracking notification IDs, for now we cancel all
    await cancelAllScheduled();
    print('🔔 Heart notifications cancelled');
  }

  /// Cancel all daily bonus notifications
  Future<void> cancelDailyBonusNotifications() async {
    await cancelAllScheduled();
    print('🔔 Daily bonus notifications cancelled');
  }

  /// Cancel all retention notifications
  Future<void> cancelRetentionNotifications() async {
    await cancelAllScheduled();
    print('🔔 Retention notifications cancelled');
  }

  // ═══════════════════════════════════════════════════════════
  // ⏰ LEGACY SCHEDULED NOTIFICATIONS (DEPRECATED - Use new methods above)
  // ═══════════════════════════════════════════════════════════

  @Deprecated('Use scheduleHeartNotification instead')
  Future<void> scheduleEnergyRefillNotification({
    required Duration delay,
    bool isArabic = false,
  }) async {
    if (!_isEnabled) return;

    Future.delayed(delay, () {
      showEnergyRefilled(isArabic: isArabic);
    });

    print('🔔 Scheduled energy notification');
  }

  // ═══════════════════════════════════════════════════════════
  // ⚙️ SETTINGS
  // ═══════════════════════════════════════════════════════════

  Future<void> toggleNotifications() async {
    _isEnabled = !_isEnabled;
    await _saveSettings();
    if (!_isEnabled) await cancelAllScheduled();
  }

  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    await _saveSettings();
    if (!_isEnabled) await cancelAllScheduled();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isEnabled = prefs.getBool('notifications_enabled') ?? true;
    } catch (e) {
      print('❌ Error loading notification settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notifications_enabled', _isEnabled);
    } catch (e) {
      print('❌ Error saving notification settings: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📱 TOPICS
  // ═══════════════════════════════════════════════════════════

  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
    print('🔔 Subscribed to: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
    print('🔔 Unsubscribed from: $topic');
  }

  Future<void> subscribeToDefaultTopics() async {
    await subscribeToTopic('all_users');
    await subscribeToTopic('announcements');
  }
}

// Background message handler (must be top-level)
@pragma('vm:entry-point')
Future<void> _handleBackgroundMessage(RemoteMessage message) async {
  print('🔔 Background message: ${message.notification?.title}');
}
