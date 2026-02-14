import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../providers/level_provider.dart';
import '../providers/user_provider.dart';
import '../providers/language_provider.dart';
import '../providers/config_provider.dart';
import '../providers/game_provider.dart';
import '../providers/map_theme_provider.dart';
import '../providers/season_provider.dart';
import '../providers/world_event_provider.dart';
import '../providers/achievement_provider.dart';
import '../providers/guild_provider.dart';
import '../models/level_model.dart';
import '../models/chapter_model.dart';
import '../widgets/modern_widgets.dart';
import '../widgets/onboarding_overlay.dart';
import '../widgets/skeleton_loading.dart';
import 'package:collection/collection.dart';
import '../widgets/map/parallax_layers.dart';
import '../widgets/map/map_particles.dart';
import '../widgets/map/map_hud.dart';
import '../widgets/map/map_path_painter.dart';
import '../widgets/map/premium_level_node.dart';
import '../widgets/map/glass_dialog.dart';
import '../widgets/map/daily_portal.dart';
import '../widgets/map/map_collectibles.dart';
import '../widgets/map/map_audio_controller.dart';
import '../widgets/map/map_cinematics.dart';
import '../widgets/map/event_widget.dart';
import '../widgets/map/map_enhancements.dart';
import '../utils/constants.dart';
import '../services/haptic_service.dart';
import '../services/achievement_service.dart';
import 'gameplay/anagram_screen.dart';
import 'gameplay/word_builder_screen.dart';
import 'daily_challenge_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/dialogs/game_result_dialog.dart';
import '../widgets/player_avatar.dart';
import '../widgets/map/friend_marker.dart';
import '../widgets/map/friend_challenge_widget.dart';
import '../widgets/map/mini_game_widget.dart';
import '../models/secret_level_model.dart';
import '../widgets/map/interactive_3d_background.dart';
import '../widgets/map/enhanced_chapter_header.dart';
import '../widgets/map/story_overlay.dart';
import '../models/story_model.dart';
import '../widgets/map/world_event_widget.dart';
import '../widgets/map/achievement_showcase.dart';
import '../widgets/map/guild_widget.dart';

// ═══════════════════════════════════════════════════════════════
// 🗺️ SAGA MAP SCREEN - الخريطة الملحمية
// ═══════════════════════════════════════════════════════════════

// 🗝️ Path Type Enum for Multi-Path System
enum PathType { safe, danger, secret }

class MapScreen extends StatefulWidget {
  static int? targetLevelToStart; // 🎯 Deep link to specific level

  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener = ItemPositionsListener.create();
  
  // Social/Mock Friends Data
  final List<Map<String, dynamic>> _mockFriends = []; // ✅ Start empty - will be populated from Firestore
  
  // 🌍 World Events & Weather
  final List<Map<String, dynamic>> _activeWorldEvents = [];
  bool _isRaining = false;
  double _weatherModifier = 1.0;

  int? _lastMaxLevel;
  
  List<MapItem> _allMapItems = [];
  bool _initialized = false;
  late AnimationController _pathAnimationController;
  double _scale = 1.0;
  double _baseScale = 1.0;
  late TransformationController _transformationController;
  
  bool _dailyHasCompleted = false;
  final List<Map<String, dynamic>> _hiddenGifts = [];
  final Set<int> _collectedGifts = {};
  
  // ✅ Feature Unlock Tracking
  final Set<String> _unlockedFeatures = {};
  
  // 🗝️ Secret Path & Levels Tracking
  final Set<String> _discoveredSecretLevels = {};
  final Set<String> _completedSecretLevels = {};
  final List<SecretLevel> _allSecretLevels = SecretLevelsData.getAllSecretLevels();
  
  // 📖 Story Tracking
  final Set<String> _shownStories = {};
  
  // 🎮 Friend Challenges System
  final List<Map<String, dynamic>> _friendChallenges = [];
  
  // 🎮 Mini-Games System
  final List<MiniGameData> _availableMiniGames = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); // 🔄 Listen to app lifecycle
    _transformationController = TransformationController();
    _pathAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _itemPositionsListener.itemPositions.addListener(_onPositionsChanged);
    _initializeData();
    _checkDailyStatus();
    _listenToWorldEvents();
    _listenToFriends();
    _simulateWeather();
    _generateDailyGifts();
    _initializeFriendChallenges();
    _initializeMiniGames();
  }

  void _listenToFriends() {
    final userProvider = context.read<UserProvider>();
    final userId = userProvider.user?.uid;
    
    if (userId == null) return;
    
    // Listen to user's friends from Firestore
    FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('friends')
        .snapshots()
        .listen((snapshot) {
      if (mounted && snapshot.docs.isNotEmpty) {
        setState(() {
          _mockFriends.clear();
          for (var doc in snapshot.docs) {
            final data = doc.data();
          _mockFriends.add({
            'name': data['name'] ?? 'Friend',
            'level': data['currentLevel'] ?? 1,
            'avatar': data['avatar'] ?? '👤',
            'photoURL': data['photoURL'], // 🆕 Real photo URL
            'uid': doc.id,
          });
          }
        });
      }
    });
  }

  void _listenToWorldEvents() {
    // Listen to 'world_events' collection in Firestore
    FirebaseFirestore.instance
        .collection('world_events')
        .where('is_active', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        setState(() {
          _activeWorldEvents.clear();
          for (var doc in snapshot.docs) {
             final Map<String, dynamic> eventData = {'id': doc.id};
             eventData.addAll(doc.data()); 
             _activeWorldEvents.add(eventData);
          }
        });
      }
    });
  }

  void _simulateWeather() {
    // Randomly set rain for 1 hour every 4 hours (Simulation)
    final hour = DateTime.now().hour;
    if (hour % 4 == 0) {
      setState(() {
        _isRaining = true;
        _weatherModifier = 1.1; // 10% slower (lasts 10% longer)
      });
    }
  }

  void _checkOvertaking(int newLevel) {
    for (var friend in _mockFriends) {
      if (friend['level'] == newLevel - 1) {
        Future.microtask(() => _showPassToast(friend['name']));
      }
    }
  }

  void _showPassToast(String name) {
    if (!mounted) return;
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.flash_on, color: Colors.amber),
            const SizedBox(width: 10),
            Text(lp.t('passed_friend').replaceAll('%name', name)),
          ],
        ),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _checkDailyStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userProvider = context.read<UserProvider>();
    final userId = userProvider.user?.uid ?? 'guest';
    final today = DateTime.now().toString().split(' ')[0];
    final lastDate = prefs.getString('dc_last_date_$userId');
    
    if (lastDate == today) {
      final completed = prefs.getBool('dc_completed_$userId') ?? false;
      if (mounted) setState(() => _dailyHasCompleted = completed);
    }
  }

  void _onPositionsChanged() {
    if (_allMapItems.isEmpty) return;
    
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    // Get the first visible item index
    final firstIndex = positions.elementAt(0).index;
    final item = _allMapItems[math.min(firstIndex, _allMapItems.length - 1)];
    
    // Update Theme based on visible chapter/level
    int levelNum = 1;
    if (item.type == MapItemType.level) {
      levelNum = item.level?.levelNumber ?? 1;
    } else {
      levelNum = item.chapter?.chapterNumber != null ? (item.chapter!.chapterNumber - 1) * 10 + 1 : 1;
    }
    
    context.read<MapThemeController>().setThemeByLevel(levelNum);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // 🧹 Clean up observer
    _pathAnimationController.dispose();
    _transformationController.dispose();
    super.dispose();
  }

  // 🔄 Auto-refresh when app resumes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      // Refresh user data when returning to app
      final userProvider = context.read<UserProvider>();
      userProvider.loadUser(); // ✅ Fixed: loadUser instead of loadUserData
      
      // Refresh friends list
      _listenToFriends();
      
      print('🔄 MapScreen: Auto-refreshed data on app resume');
    }
  }

  Future<void> _initializeData() async {
    final levelProvider = context.read<LevelProvider>();
    final configProvider = context.read<ConfigProvider>();
    
    // Force refresh config to get latest puzzlesPerLevel setting
    await configProvider.refreshConfig();
    print('🗺️ Map Config Loaded - puzzlesPerLevel: ${configProvider.config?.gameSettings.puzzlesPerLevel}');
    
    await levelProvider.loadChapters();
    _flattenLevels();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentLevel();
      
      // 🎯 Auto-start level if deep-linked (from notification)
      if (MapScreen.targetLevelToStart != null) {
        final levelNum = MapScreen.targetLevelToStart!;
        MapScreen.targetLevelToStart = null; // Clear it immediately
        
        print('🎯 Attempting to auto-start Level $levelNum');
        
        final targetItem = _allMapItems.firstWhereOrNull((item) => 
          item.type == MapItemType.level && item.level?.levelNumber == levelNum
        );
            
        if (targetItem != null && targetItem.level != null) {
          final currentProgress = context.read<UserProvider>().progress?.currentLevel ?? 1;
          final isUnlocked = levelNum <= currentProgress;
          
          if (isUnlocked) {
            Future.delayed(const Duration(milliseconds: 1200), () {
               if (mounted) {
                 _handleLevelTap(targetItem.level!, true);
               }
            });
          }
        }
      }
    });
  }

  void _flattenLevels() {
    final levelProvider = context.read<LevelProvider>();
    final List<MapItem> items = [];
    
    for (var chapter in levelProvider.chapters) {
      // Add Chapter Header
      items.add(MapItem(type: MapItemType.header, chapter: chapter));
      
      // Add Levels
      for (var level in chapter.levels) {
        items.add(MapItem(type: MapItemType.level, level: level, chapter: chapter));
      }
    }

    // Add Bonus Levels (if any puzzles are left)
    final totalDynamic = levelProvider.totalLevels;
    int maxLevel = items.where((i) => i.type == MapItemType.level).length;
    
    if (totalDynamic > maxLevel) {
      items.add(MapItem(
        type: MapItemType.header, 
        chapter: Chapter(
          id: 'bonus', 
          chapterNumber: (levelProvider.chapters.length + 1), 
          title: 'Bonus World', 
          themeColor: Colors.deepPurple, 
          levels: []
        )
      ));
      
      for (int i = maxLevel + 1; i <= totalDynamic; i++) {
        final levelInfo = levelProvider.getLevelInfo(i);
        if (levelInfo != null) {
          items.add(MapItem(type: MapItemType.level, level: levelInfo, chapter: items.last.chapter));
        }
      }
    }

    setState(() {
      _allMapItems = items;
      _initialized = true;
    });
    
    // 📖 Check for story segments to show
    _checkAndShowStories();
  }
  
  // 📖 Check and show story segments
  void _checkAndShowStories() {
    final userProvider = context.read<UserProvider>();
    final currentLevel = userProvider.progress?.currentLevel ?? 1;
    
    // Find story segments for current level
    try {
      final story = StoryData.getStoryForLevel(currentLevel);
      
      // Only show if not already shown and story exists
      if (story != null && !_shownStories.contains(story.id)) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _showStoryOverlay(story);
          }
        });
      }
    } catch (e) {
      // No story for this level, that's fine
    }
  }
  
  // 📖 Show story overlay
  void _showStoryOverlay(StorySegment story) {
    setState(() {
      _shownStories.add(story.id);
    });
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StoryOverlay(
        story: story,
        onContinue: () {
          Navigator.pop(context);
          // Mark story as completed
          _markStoryAsCompleted(story.id);
        },
        onSkip: () {
          Navigator.pop(context);
        },
      ),
    );
  }
  
  // 📖 Mark story as completed
  void _markStoryAsCompleted(String storyId) {
    // This would typically save to user progress
    // For now, we just track it in memory
    print('📖 Story completed: $storyId');
  }

  void _scrollToCurrentLevel() {
    if (_allMapItems.isEmpty) return;
    
    final userProvider = context.read<UserProvider>();
    final currentLevel = userProvider.progress?.currentLevel ?? 1;
    
    int targetIndex = _allMapItems.indexWhere(
      (item) => item.type == MapItemType.level && item.level?.levelNumber == currentLevel
    );
    
    if (targetIndex != -1) {
      _itemScrollController.jumpTo(index: targetIndex, alignment: 0.4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapTheme = context.watch<MapThemeController>().currentTheme;
    final lp = context.watch<LanguageProvider>();
    
    // 🚀 Performance Optimization: Centralized state selection
    final currentLevel = context.select<UserProvider, int>((p) => p.progress?.currentLevel ?? 1);
    final levelStars = context.select<UserProvider, Map<int, int>>((p) => p.progress?.levelStars ?? {});
    final userProfileAvatar = context.select<UserProvider, String?>((p) => p.profile?.photoURL ?? p.profile?.avatar);
    final currentStreak = context.select<UserProvider, int>((p) => p.progress?.currentStreak ?? 0);

    // Social Overtaking Check
    if (currentLevel != _lastMaxLevel) {
      if (_lastMaxLevel != null && currentLevel > _lastMaxLevel!) {
        _checkOvertaking(currentLevel);
      }
      _lastMaxLevel = currentLevel;
    }

    if (!_initialized) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: ListView.builder(
          itemCount: 5,
          itemBuilder: (context, index) => const SkeletonLevelNode(),
        ),
      );
    }

    return OnboardingTutorial(
      tutorialKey: 'map_main',
      steps: [
        TutorialStep(
          title: 'خريطة الألغاز',
          description: 'تنقل بين المستويات واكتشف عوالم الكلمات!',
          icon: Icons.map_rounded,
        ),
        TutorialStep(
          title: 'المستوى الحالي',
          description: 'اضغط على المستوى المفتوح لتبدأ اللعب وحل الألغاز.',
          icon: Icons.play_circle_filled_rounded,
        ),
      ],
      child: Scaffold(
        backgroundColor: mapTheme.gradientColors.last,
        body: InteractiveViewer(
          transformationController: _transformationController,
          minScale: 0.5,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(100),
          onInteractionUpdate: (details) {
            setState(() {
              _scale = _transformationController.value.getMaxScaleOnAxis();
            });
          },
            child: Stack(
              children: [
                // 1. Interactive 3D Background
                ValueListenableBuilder<Iterable<ItemPosition>>(
                  valueListenable: _itemPositionsListener.itemPositions,
                  builder: (context, positions, _) {
                    double scrollOffset = 0;
                    if (positions.isNotEmpty) {
                      final first = positions.first;
                      final itemHeight = 200.0 * _scale; // 📈 Updated height
                      scrollOffset = (first.index * itemHeight) - (first.itemLeadingEdge * itemHeight);
                    }
                    final mapTheme = context.watch<MapThemeController>().currentTheme;
                    return Interactive3DBackground(
                      scrollOffset: scrollOffset,
                      theme: mapTheme.name,
                    );
                  },
                ),

                // 🎁 Hidden Easter Eggs Layer
                ..._buildHiddenGifts(),

                // 🌫️ Atmosphere Layer (Particles & Static Clouds)
                Consumer<MapThemeController>(
                  builder: (context, themeCtrl, _) => Stack(
                    children: [
                      MapParticleSystem(theme: themeCtrl.currentTheme.name),
                      if (_isRaining)
                        MapParticleSystem(theme: 'rain', particleCount: 100).animate().fadeIn(),
                    ],
                  ),
                ),

                // ☁️ Static Clouds Layer
                ...List.generate(5, (index) => _buildCloud(index)),

              // 3. The Winding Path
              Directionality(
                textDirection: TextDirection.ltr,
                child: ScrollablePositionedList.builder(
                  padding: const EdgeInsets.only(top: 350, bottom: 100), // 📏 Increased from 220 to prevent HUD overlap
                  itemCount: _allMapItems.length,
                  itemScrollController: _itemScrollController,
                  itemPositionsListener: _itemPositionsListener,
                  physics: const BouncingScrollPhysics(),
                  itemBuilder: (context, index) {
                    final item = _allMapItems[index];
                    return _buildMapItem(item, index, currentLevel, levelStars, userProfileAvatar, currentStreak);
                  },
                ),
              ),

              // 5. 🌍 WORLD EVENTS WIDGET (Phase 3)
              const WorldEventsCarousel(),

              // 6. 🏆 ACHIEVEMENT SHOWCASE (Phase 3)
              const AchievementShowcase(),

              // 7. 🏰 GUILD INFO WIDGET (Phase 3)
              const GuildInfoWidget(),

              // 8. Live Events Widget (Dynamic)
              if (_activeWorldEvents.isNotEmpty)
                ..._activeWorldEvents.map((event) => Positioned(
                  bottom: 120 + (_activeWorldEvents.indexOf(event) * 70),
                  right: 10,
                  child: EventWidget(
                    title: lp.isRTL ? (event['title_ar'] ?? 'حدث عالمي') : (event['title'] ?? 'World Event'),
                    timer: _calculateEventTimer(event),
                    icon: Icons.auto_awesome,
                    onTap: () {
                       _startWorldEvent(event);
                    },
                  ).animate().slideX(begin: 1.0, end: 0.0),
                )),

              // 9. 🎮 ZOOM CONTROLS - Fixed positioning to prevent off-screen
              Positioned(
                right: 16,
                bottom: 120,
                child: IgnorePointer(
                  ignoring: false,
                  child: _buildZoomControls(),
                ),
              ),

              // 10. 🎮 MINI-GAMES WIDGET
              if (_availableMiniGames.isNotEmpty)
                MiniGameWidget(
                  games: _availableMiniGames,
                  onShowAll: () => _showAllMiniGames(),
                ),

              // 11. 🎮 FRIEND CHALLENGES WIDGET
              if (_friendChallenges.isNotEmpty)
                FriendChallengeWidget(
                  challenges: _friendChallenges,
                  onShowAll: () => _showAllChallenges(),
                ),

              // 12. Floating HUD
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Semantics(
                  label: 'صفحة التحكم العلوي',
                  child: MapHUD(
                    onBack: () => Navigator.pop(context),
                    onCenterMap: _scrollToCurrentLevel, // 🎯 Center map on current level
                    isRaining: _isRaining,
                    weatherModifier: _weatherModifier,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  

  // 🎮 Zoom Controls Widget
  Widget _buildZoomControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton.small(
          heroTag: 'zoom_in',
          onPressed: _zoomIn,
          backgroundColor: Colors.white.withOpacity(0.9),
          child: const Icon(Icons.add, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        FloatingActionButton.small(
          heroTag: 'zoom_out',
          onPressed: _zoomOut,
          backgroundColor: Colors.white.withOpacity(0.9),
          child: const Icon(Icons.remove, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        FloatingActionButton.small(
          heroTag: 'zoom_reset',
          onPressed: _resetZoom,
          backgroundColor: Colors.white.withOpacity(0.9),
          child: const Icon(Icons.center_focus_strong, color: Colors.black87, size: 20),
        ),
      ],
    );
  }

  // ☁️ Static Clouds Widget
  Widget _buildCloud(int index) {
    // 🎨 Deterministic random positions based on index
    final double leftPos = 20.0 + (index * 60.0) % 200.0;
    final double topPos = 400.0 + (index * 500.0);
    
    return Positioned(
      top: topPos,
      left: leftPos,
      child: Icon(
        Icons.cloud_rounded, 
        color: Colors.white.withOpacity(0.15), 
        size: 120 + (index * 10),
      ),
    );
  }

  void _zoomIn() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale * 1.2).clamp(0.5, 2.5);
    _animateZoom(newScale);
  }

  void _zoomOut() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final newScale = (currentScale / 1.2).clamp(0.5, 2.5);
    _animateZoom(newScale);
  }

  void _resetZoom() {
    _animateZoom(1.0);
  }

  void _animateZoom(double targetScale) {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    final scaleChange = targetScale / currentScale;
    
    final newValue = Matrix4.identity()..scale(targetScale);
    
    _transformationController.value = newValue;
    setState(() {
      _scale = targetScale;
    });
  }

  // 🎁 Generate Daily Hidden Gifts
  void _generateDailyGifts() {
    final today = DateTime.now();
    final seed = today.year * 10000 + today.month * 100 + today.day;
    final random = math.Random(seed);
    
    _hiddenGifts.clear();
    
    // Generate 8-10 gifts at random positions
    final giftCount = 8 + random.nextInt(3);
    
    for (int i = 0; i < giftCount; i++) {
      _hiddenGifts.add({
        'id': i,
        'top': 400.0 + (i * 300) + random.nextDouble() * 200,
        'left': 30.0 + random.nextDouble() * 300,
        'coins': (5 + random.nextInt(10)) * 5, // 5-50 coins
        'icon': [Icons.stars, Icons.diamond, Icons.card_giftcard, Icons.emoji_events][random.nextInt(4)],
        'color': [Colors.amberAccent, Colors.purpleAccent, Colors.cyanAccent, Colors.greenAccent][random.nextInt(4)],
      });
    }
  }
  
  // 🎮 Initialize Friend Challenges System
  void _initializeFriendChallenges() {
    // Listen to friend challenges from Firestore
    final userProvider = context.read<UserProvider>();
    final userId = userProvider.user?.uid;
    
    if (userId == null) return;
    
    FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('challenges')
        .where('status', isEqualTo: 'pending')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        setState(() {
          _friendChallenges.clear();
          for (var doc in snapshot.docs) {
            final data = doc.data();
            _friendChallenges.add({
              'id': doc.id,
              'friendName': data['friendName'] ?? 'Friend',
              'friendAvatar': data['friendAvatar'] ?? '👤',
              'level': data['level'] ?? 1,
              'score': data['score'] ?? 0,
              'time': data['time'] ?? 0,
              'timestamp': data['timestamp'] != null
                  ? (data['timestamp'] as Timestamp).toDate()
                  : DateTime.now(),
            });
          }
        });
      }
    });
  }
  
  // 🎮 Initialize Mini-Games System
  void _initializeMiniGames() {
    final userProvider = context.read<UserProvider>();
    final currentLevel = userProvider.progress?.currentLevel ?? 1;
    
    // Get unlocked mini-games based on current level
    setState(() {
      _availableMiniGames.clear();
      _availableMiniGames.addAll(MiniGameData.getUnlockedMiniGames(currentLevel));
    });
  }

  // 🎁 Build Multiple Hidden Gifts
  List<Widget> _buildHiddenGifts() {
    return _hiddenGifts.asMap().entries.map((entry) {
      final index = entry.key;
      final gift = entry.value;
      
      if (_collectedGifts.contains(index)) {
        return const SizedBox.shrink();
      }
      
      return Positioned(
        top: gift['top'] as double,
        left: gift['left'] as double,
        child: GestureDetector(
          onTap: () {
            HapticService.heavy();
            final coins = gift['coins'] as int;
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('🍀 وجدت هدية سرية! +$coins عملات'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
            
            context.read<UserProvider>().addCoins(coins);
            
            setState(() {
              _collectedGifts.add(index);
            });
          },
          child: Icon(
            gift['icon'] as IconData,
            color: gift['color'] as Color,
            size: 30,
          )
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 5.seconds)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.2, 1.2),
              duration: 1.seconds,
            )
            .shimmer(duration: 2.seconds),
        ),
      );
    }).toList();
  }


  Widget _buildMapItem(MapItem item, int index, int currentLevel, Map<int, int> levelStars, String? userProfileAvatar, int currentStreak) {
    if (item.type == MapItemType.header) {
      return _ChapterHeader(chapter: item.chapter!);
    }

    final stars = levelStars[item.level!.levelNumber] ?? 0;
    
    final isUnlocked = item.level!.levelNumber <= currentLevel;
    final isCurrent = item.level!.levelNumber == currentLevel;
    final isBranchPoint = item.level!.levelNumber % 5 == 0;
    
    final lp = context.read<LanguageProvider>();
    final userProvider = context.read<UserProvider>();
    final chosenPaths = userProvider.progress?.chosenPaths ?? {};
    final myPath = chosenPaths[item.level!.levelNumber];

    final screenWidth = MediaQuery.of(context).size.width;
    final isBoss = (item.level?.levelNumber ?? 0) % 10 == 0;
    final nodeSize = isBoss ? 100.0 : 85.0;
    
    // 📐 STRICT SAFE LAYOUT (نظام الأعمدة الآمن)
    // We define 3 fixed columns to GUARANTEE safety:
    // 1. Center: 50%
    // 2. Left: 35% (Safe from edge)
    // 3. Right: 65% (Safe from edge)
    
    double getXPosition(int levelNum, {String? path}) {
       // Center start of chapters
       if ((levelNum - 1) % 10 == 0) return screenWidth * 0.5;
       
       if (path == 'danger') return screenWidth * 0.58; // 🛡️ RADICAL: Very narrow
       if (path == 'safe') return screenWidth * 0.42;   // 🛡️ RADICAL: Very narrow
       if (path == 'secret') return screenWidth * 0.50; // 🗝️ Secret path in center
       
       // Even -> Left (46%), Odd -> Right (54%) - 🛡️ STRICT CENTER ZONE
       return (levelNum % 2 == 0) ? screenWidth * 0.46 : screenWidth * 0.54;
    }

    final currentX = getXPosition(item.level!.levelNumber, path: myPath);
    
    // Calculate Next Node Position
    final nextItem = (index + 1 < _allMapItems.length) ? _allMapItems[index + 1] : null;
    
    return Container(
      height: 200 * _scale,
      width: double.infinity,
      clipBehavior: Clip.none, // 🛑 CRITICAL: Prevent horizontal clipping lines
      child: Stack(
        clipBehavior: Clip.none, // 🛑 CRITICAL: Allow paths to flow across items
        children: [
          // Path Painting (Branching Logic)
          if (nextItem != null && nextItem.type == MapItemType.level) 
            AnimatedBuilder(
              animation: _pathAnimationController,
              builder: (context, _) {
                final nextChosenPath = chosenPaths[nextItem.level!.levelNumber];
                final isCurrentBranchStart = (item.level!.levelNumber % 5 == 0 && item.level!.levelNumber % 10 != 0);
                
                // If it's a branch start and NO choice made for next level, show BOTH paths
                if (isCurrentBranchStart && nextChosenPath == null) {
                  final isSecretUnlocked = _isSecretPathUnlocked(item.level!.levelNumber);
                  
                  return Stack(
                    children: [
                      // SAFE PATH (Blue)
                      CustomPaint(
                        size: Size(screenWidth, 200 * _scale),
                        painter: MapPathPainter(
                          startX: currentX,
                          endX: getXPosition(nextItem.level!.levelNumber, path: 'safe'),
                          color: Colors.blue,
                          isUnlocked: isUnlocked,
                          isDanger: false,
                          animationValue: _pathAnimationController.value,
                        ),
                      ),
                      // DANGER PATH (Red/Fire)
                      CustomPaint(
                        size: Size(screenWidth, 200 * _scale),
                        painter: MapPathPainter(
                          startX: currentX,
                          endX: getXPosition(nextItem.level!.levelNumber, path: 'danger'),
                          color: Colors.red,
                          isUnlocked: isUnlocked,
                          isDanger: true,
                          animationValue: _pathAnimationController.value,
                        ),
                      ),
                      // 🗝️ SECRET PATH (Purple) - Only if unlocked
                      if (isSecretUnlocked)
                        CustomPaint(
                          size: Size(screenWidth, 200 * _scale),
                          painter: MapPathPainter(
                            startX: currentX,
                            endX: getXPosition(nextItem.level!.levelNumber, path: 'secret'),
                            color: Colors.purple,
                            isUnlocked: isUnlocked,
                            isDanger: false,
                            isSecret: true,
                            animationValue: _pathAnimationController.value,
                          ),
                        ),
                    ],
                  );
                }

                // Default single path
                return CustomPaint(
                  size: Size(screenWidth, 200 * _scale),
                  painter: MapPathPainter(
                    startX: currentX,
                    endX: getXPosition(nextItem.level!.levelNumber, path: nextChosenPath),
                    color: item.chapter?.themeColor ?? Colors.blue,
                    isUnlocked: isUnlocked && (nextItem.level!.levelNumber <= currentLevel),
                    isDanger: nextChosenPath == 'danger',
                    animationValue: _pathAnimationController.value,
                  ),
                );
              },
            ),

          // The Node itself
          Positioned(
            left: currentX - (nodeSize * _scale / 2),
            top: 100 * _scale - (nodeSize * _scale / 2), // 📈 Centered in new height
            child: Transform.scale(
              scale: _scale,
              child: PremiumLevelNode(
                level: item.level!,
                isUnlocked: isUnlocked,
                isCurrent: isCurrent,
                stars: stars,
                themeColor: AchievementService.isSecretLevel(item.level!.levelNumber)
                            ? Colors.purpleAccent
                            : (AchievementService.isMilestoneLevel(item.level!.levelNumber) 
                                ? Colors.amber 
                                : (item.chapter?.themeColor ?? Colors.blue)),
                isDanger: myPath == 'danger',
                onTap: () {
                  if (isUnlocked) {
                    if (isBranchPoint && myPath == null) {
                      _showPathSelection(item.level!.levelNumber);
                    } else {
                      _handleLevelTap(item.level!, isUnlocked);
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(lp.t('level_locked'))),
                    );
                  }
                },
              ),
            ),
          ),
          
          // 👻 SHADOW RUN GHOST (Only if level has a pro time)
          if (isUnlocked && item.level!.levelNumber % 3 == 0) // Mock pro levels
            Positioned(
              left: currentX + 30,
              top: 70 * _scale - 35,
              child: const Icon(Icons.directions_run, color: Colors.white54, size: 20)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: -5, end: 5, duration: 1.seconds)
                .fadeIn(),
            ),

          if (isCurrent) ...[
            // 👤 Player Avatar specifically at current level
            Positioned(
              left: currentX - 22, 
              top: 100 * _scale - 95,
              child: Builder(
                builder: (context) {
                  final userProvider = context.watch<UserProvider>();
                  final photoURL = userProvider.user?.profile.photoURL;
                  
                  // 🐛 Debug logging for avatar
                  print('🖼️ Avatar Debug: photoURL=$photoURL, isCurrent=$isCurrent, level=${item.level!.levelNumber}');
                  
                  return PlayerAvatar(
                    photoURL: photoURL,
                    fallbackEmoji: userProvider.user?.profile.avatar,
                    size: 45,
                    isCurrentPlayer: true,
                    showBorder: true,
                  );
                },
              ),
            ),
            
            // 🌟 Daily Portal (Moved to the side for clarity)
            Positioned(
              left: currentX + (nodeSize * _scale / 2) + 10, 
              top: 100 * _scale - 42,
              child: DailyPortal(
                hasCompleted: _dailyHasCompleted,
                streakDays: currentStreak,
                onTap: () async {
                  HapticService.selection();
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => DailyChallengeScreen()));
                  _checkDailyStatus();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractable(MapItem item, int index, double nodeCenterX) {
    if (item.type != MapItemType.level) return const SizedBox.shrink();
    
    final levelNum = item.level!.levelNumber;
    final lp = Provider.of<LanguageProvider>(context);
    
    // Add Guide NPC after Level 1
    if (levelNum == 1) {
      return Positioned(
        left: nodeCenterX + 50, // To the right of the node
        top: 30,
        child: MapNPC(name: lp.isRTL ? 'المرشد' : 'Guide', dialogue: lp.t('guide_welcome')),
      );
    }
    
    // Add Treasure Chest after Level 5
    if (levelNum == 5) {
      return Positioned(
        left: nodeCenterX - 110, // To the left of the node
        top: 40,
        child: MapTreasureChest(onTap: () {
          MapAudioController().playLevelUnlock();
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text(lp.t('found_50_coins'))),
          );
        }),
      );
    }
    
    // 👥 ADD FRIEND MARKERS AT THEIR LEVELS
    for (var friend in _mockFriends) {
      if (friend['level'] == levelNum) {
        final userProvider = context.read<UserProvider>();
        final currentLevel = userProvider.progress?.currentLevel ?? 1;
        final isAhead = friend['level'] > currentLevel;
        
        return Positioned(
          right: nodeCenterX > MediaQuery.of(context).size.width / 2 
              ? MediaQuery.of(context).size.width - nodeCenterX + 50
              : null,
          left: nodeCenterX <= MediaQuery.of(context).size.width / 2 
              ? nodeCenterX + 50
              : null,
          top: 25,
          child: FriendMarker(
            photoURL: friend['photoURL'], // 🆕 Real photo
            fallbackEmoji: friend['avatar'],
            name: friend['name'],
            level: friend['level'],
            isAhead: isAhead,
            onTap: () {
              HapticService.selection();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(lp.isRTL 
                    ? 'جاري إرسال تحدي لـ ${friend['name']}...' 
                    : 'Sending challenge to ${friend['name']}...'),
                  backgroundColor: Colors.amber,
                ),
              );
            },
          ),
        );
      }
    }
    
    return const SizedBox.shrink();
  }

  void _handleLevelTap(GameLevel level, bool isUnlocked) async {
    if (!isUnlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Provider.of<LanguageProvider>(context, listen: false).t('level_locked'))),
      );
      return;
    }
    
    // 🏆 If already completed AND not the current level, show Result Dialog with replay option
    final up = context.read<UserProvider>();
    final currentLevel = up.progress?.currentLevel ?? 1;
    final stars = up.progress?.levelStars[level.levelNumber] ?? 0;
    
    // Only show result dialog if level is completed AND it's not the current level
    if (stars > 0 && level.levelNumber < currentLevel) {
      MapAudioController().playNodeTap();
      final lp = context.read<LanguageProvider>();
      
      // Show result dialog immediately for completed levels
      final action = await showDialog<String>(
        context: context,
        barrierDismissible: true,
        builder: (context) => GameResultDialog(
          isLevelMode: true,
          scoreOverride: up.progress?.levelHighScores[level.levelNumber],
          onNextLevel: () {
            Navigator.pop(context, 'next');
          },
          onRetry: () {
            Navigator.pop(context, 'retry');
          },
          onMap: () => Navigator.pop(context, 'map'),
          onHome: () => Navigator.pop(context, 'home'),
        ),
      );
      
      // Handle dialog result
      if (action == 'retry') {
        _showLevelInfoDialog(level); // Show level info to start replay
      } else if (action == 'next') {
        _handleNextLevelNavigation(level.levelNumber);
      } else if (action == 'home') {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
      return;
    }

    MapAudioController().playNodeTap();
    _showLevelInfoDialog(level);
  }
  
  // ✅ Check Feature Unlocks on level completion
  void _checkFeatureUnlocks(int levelNumber) {
    final allUnlocks = _getFeatureUnlocks();
    
    for (var unlock in allUnlocks) {
      if (levelNumber >= unlock['unlockLevel'] && !_unlockedFeatures.contains(unlock['featureId'])) {
        // Feature unlocked!
        _showFeatureUnlockNotification(unlock['featureId']);
      }
    }
  }
  
  List<Map<String, dynamic>> _getFeatureUnlocks() {
    return [
      {
        'featureId': 'danger_path',
        'unlockLevel': 5,
        'title': '🔥 طريق الخطر',
        'message': 'مسار صعب مع جوائز مضاعفة!',
      },
      {
        'featureId': 'secret_path',
        'unlockLevel': 10,
        'title': '🗝️ المسار السري',
        'message': 'ألغاز سرية ومستويات مخفية!',
      },
      {
        'featureId': 'guilds',
        'unlockLevel': 15,
        'title': '🏰 الجمعيات',
        'message': 'انضم لجمعية وتنافس مع أصدقائك!',
      },
      {
        'featureId': 'marketplace',
        'unlockLevel': 20,
        'title': '🛒️ المتجر',
        'message': 'اشترِ عناصر خاصة بجوائزك!',
      },
      {
        'featureId': 'world_events',
        'unlockLevel': 25,
        'title': '🌍 الأحداث العالمية',
        'message': 'شارك في أحداث خاصة مع جوائز نادرة!',
      },
    ];
  }

  void _showLevelInfoDialog(GameLevel level) {
     final userProvider = context.read<UserProvider>();
    final stats = userProvider.progress!;
    final stars = stats.levelStars[level.levelNumber] ?? 0;
    final highScore = stats.levelHighScores[level.levelNumber] ?? 0;
    final bestTime = stats.levelBestTimes[level.levelNumber];
    final isRTL = context.read<LanguageProvider>().isRTL;
    final lang = context.read<LanguageProvider>();

    final mapTheme = context.read<MapThemeController>().currentTheme;
    final gameProvider = context.read<GameProvider>();
    final isBoss = level.levelNumber % 10 == 0;
    
    // 📊 Calculate Dynamic Length
    final puzzlesPerLevel = context.read<ConfigProvider>().config?.gameSettings.puzzlesPerLevel ?? 3;
    final levelLength = isBoss ? 7 : puzzlesPerLevel;

    // ⚡ Check stored path to show correct difficulty in dialog
    final path = userProvider.progress?.chosenPaths[level.levelNumber] ?? 'safe';
    final isDanger = path == 'danger';
    final displayDifficulty = isDanger ? 'expert' : level.difficulty;

    showDialog(
      context: context,
      builder: (context) => FutureBuilder<bool>(
        future: gameProvider.hasSavedSession(level.levelNumber),
        builder: (context, snapshot) {
          final hasSaved = snapshot.data ?? false;
          
          return Center(
            child: Material(
              color: Colors.transparent,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                child: GlassCard(
                  padding: const EdgeInsets.only(top: 0, left: 24, right: 24, bottom: 24),
                  borderRadius: BorderRadius.circular(30),
                  color: mapTheme.gradientColors.last, 
                  opacity: 0.95,
                  borderColor: Colors.white.withOpacity(0.1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.translate(
                        offset: const Offset(0, -30),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isBoss ? Colors.redAccent : (level.type == 'anagram' ? Colors.orange : Colors.blue),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (isBoss ? Colors.redAccent : (level.type == 'anagram' ? Colors.orange : Colors.blue)).withOpacity(0.4),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: Icon(
                            isBoss ? Icons.workspace_premium_rounded : (level.type == 'anagram' ? Icons.sort_by_alpha_rounded : Icons.grid_view_rounded),
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ),
    
                      Text(
                        isBoss ? '${lang.t('boss_level')} ${level.levelNumber}'
                              : '${lang.t('level')} ${level.levelNumber}',
                        style: GoogleFonts.cairo(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: isBoss ? Colors.redAccent : Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          (level.type == 'anagram' ? lang.t('anagram_title') : lang.t('word_builder')) + ' • ' + lang.t(displayDifficulty),
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            color: Colors.amberAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // 📏 NEW: Level Length Display
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.format_list_numbered_rounded, color: Colors.white70, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '${lang.t('length')}: $levelLength ${lang.t('puzzles')}',
                            style: GoogleFonts.cairo(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) => Icon(
                          Icons.star_rounded, 
                          size: 54, 
                          color: i < stars ? Colors.amber : Colors.white.withOpacity(0.05)
                        )).animate(interval: 100.ms).scale(duration: 400.ms, curve: Curves.elasticOut),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      if (highScore > 0) ...[
                        _buildStatRow(Icons.emoji_events_rounded, lang.t('high_score'), '$highScore', Colors.amber),
                        const SizedBox(height: 10),
                        if (bestTime != null)
                          _buildStatRow(Icons.timer_rounded, lang.t('best_time'), '${bestTime}s', Colors.cyanAccent),
                      ],
                      
                      const SizedBox(height: 24),
                      
                      JuicyButton(
                        onPressed: () {
                          // 🛣️ BRANCHING LOGIC: If branch level and no path chosen, show choice first
                          final up = context.read<UserProvider>();
                          final hasChosen = up.progress?.chosenPaths.containsKey(level.levelNumber) ?? false;
                          final isBranch = level.levelNumber % 5 == 0 && level.levelNumber % 10 != 0; // Branch at 5, 15, 25...

                          if (isBranch && !hasChosen && !hasSaved) {
                            Navigator.pop(context);
                            _showPathSelection(level.levelNumber);
                            return;
                          }

                          Navigator.pop(context);
                          MapCinematics.playLevelStartAnimation(
                            context: context,
                            nodePosition: Offset.zero, 
                            onComplete: () => _startGame(level),
                          );
                        },
                        label: hasSaved ? lang.t('resume_level').toUpperCase() 
                                       : lang.t('play_now').toUpperCase(),
                        icon: hasSaved ? Icons.history_rounded : Icons.play_arrow_rounded,
                        color: hasSaved ? Colors.orangeAccent : Colors.greenAccent,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          lang.t('close').toUpperCase(),
                          style: GoogleFonts.cairo(color: Colors.white38, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Text(label, style: GoogleFonts.cairo(color: Colors.white70, fontSize: 16)),
          const Spacer(),
          Text(value, style: GoogleFonts.cairo(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Future<void> _startGame(GameLevel level) async {
    // Check path type from provider
    final up = context.read<UserProvider>();
    final gameProvider = context.read<GameProvider>();
    final path = up.progress?.chosenPaths[level.levelNumber] ?? 'safe';
    final isDanger = path == 'danger';

    // ⚡ OVERRIDE DIFFICULTY FOR DANGER PATH
    GameLevel effectiveLevel = level;
    if (isDanger) {
      effectiveLevel = level.copyWith(difficulty: 'expert');
    }
    
    // 🔥 Check if should show difficulty choice due to hard mode failures
    if (isDanger && gameProvider.shouldShowDifficultyChoice) {
      _showHardModeRetryDialog(level.levelNumber);
      return;
    }

    final proTime = (level.levelNumber % 3 == 0) ? 15 : null; // Mock pro time

    final result = await Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (_) => effectiveLevel.type == 'anagram' 
            ? AnagramScreen(
                level: effectiveLevel, 
                language: 'ar',
                isDangerPath: isDanger,
                weatherModifier: _weatherModifier,
                ghostTime: proTime,
              )
            : WordBuilderScreen(
                level: effectiveLevel, 
                language: 'ar',
                isDangerPath: isDanger,
                weatherModifier: _weatherModifier,
                ghostTime: proTime,
              )
      )
    );
    
    // 🔄 REFRESH DATA (Progress, Stars, etc.) when returning from game
    if (mounted) {
      await _initializeData();
    }
    
    // 🚀 Handle Completion: Show Result Dialog on Map Screen
    if (result == 'level_completed' && mounted) {
      // 🔥 Reset hard mode tracking on success
      if (isDanger) {
        gameProvider.resetHardModeTracking();
      }
      
      // 🗝️ Check for Secret Level Unlocks
      _checkSecretLevelUnlock(level.levelNumber);
      
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => GameResultDialog(
          isLevelMode: true,
          onNextLevel: () {
             Navigator.of(context).pop('next_level');
          },
          onMap: () {
             Navigator.of(context).pop();
             _scrollToCurrentLevel();
          },
          onHome: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ).then((dialogResult) async {
          if (dialogResult == 'next_level') {
             _handleNextLevelNavigation(level.levelNumber);
          }
      });
    } else if (result == 'level_failed' && mounted) {
      // 🔥 Increment hard mode attempts on failure
      if (isDanger) {
        gameProvider.incrementHardModeAttempts();
        
        // Check if should show difficulty choice
        if (gameProvider.shouldShowDifficultyChoice) {
          _showHardModeRetryDialog(level.levelNumber);
        } else {
          // Show regular retry option
          _showPathSelection(level.levelNumber);
        }
      }
    }
  }

  void _handleNextLevelNavigation(int currentLevelNumber) async {
    final nextLevelNum = currentLevelNumber + 1;
    final levelProvider = context.read<LevelProvider>();
    
    // Check if next level exists in our data
    if (nextLevelNum > levelProvider.totalLevels) {
      print('🏁 Reached the end of the world! No Level $nextLevelNum found.');
      return;
    }

    // 1. Find next item index in flattened map
    int targetIndex = _allMapItems.indexWhere(
      (item) => item.type == MapItemType.level && item.level?.levelNumber == nextLevelNum
    );
    
    if (targetIndex != -1) {
      print('🗺️ Scrolling to Level $nextLevelNum at index $targetIndex');
      
      // 2. Animate Scroll to center the next node
      // We align to 0.4 to keep it slightly above the center for better visibility
      await _itemScrollController.scrollTo(
        index: targetIndex, 
        duration: const Duration(milliseconds: 1200), // Professional smooth scroll
        curve: Curves.easeInOutCubic,
        alignment: 0.4
      );
      
      // 3. Auto-start the next level
      // The user wants 'Next Level' to actually 'Go' to it.
      if (mounted) {
        HapticService.selection();
        
        // Find the level object
        final nextItem = _allMapItems[targetIndex];
        if (nextItem.level != null) {
          // Add a small delay for the scroll animation to start/finish
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _startGame(nextItem.level!);
          });
        }
      }
    }
  }
  
  double _calculateLevelOffset(int levelNum, double amplitude) {
    // 1. Center the first level of every chapter (1, 11, 21...)
    if ((levelNum - 1) % 10 == 0) return 0.0;
    
    // 2. Even levels go Left, Odd levels go Right (Inverted)
    return (levelNum % 2 == 0) ? -amplitude : amplitude;
  }

  void _showPathSelection(int levelNumber) {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final isSecretPathUnlocked = _isSecretPathUnlocked(levelNumber);
    
    showDialog(
      context: context,
      builder: (context) => GlassDialog(
        title: lp.isRTL ? 'اختر طريقك' : 'Choose Your Path',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPathOption(
              title: lp.isRTL ? 'طريق الأمان' : 'Safe Path',
              desc: lp.isRTL ? 'صعوبة عادية وجوائز قياسية' : 'Standard difficulty & rewards',
              icon: Icons.shield,
              color: Colors.blueAccent,
              onTap: () => _handlePathChoice(levelNumber, 'safe'),
            ),
            const SizedBox(height: 15),
            _buildPathOption(
              title: lp.isRTL ? 'طريق الخطر 🔥' : 'Danger Path 🔥',
              desc: lp.isRTL ? 'صعوبة مرعبة وجوائز مضاعفة' : 'Hardcore difficulty & 2x rewards',
              icon: Icons.local_fire_department,
              color: Colors.redAccent,
              onTap: () => _handlePathChoice(levelNumber, 'danger'),
            ),
            // 🗝️ Secret Path Option (only if unlocked)
            if (isSecretPathUnlocked) ...[
              const SizedBox(height: 15),
              _buildPathOption(
                title: lp.isRTL ? 'الطريق السري 🗝️' : 'Secret Path 🗝️',
                desc: lp.isRTL ? 'ألغاز سرية وجوائز خاصة' : 'Secret puzzles & special rewards',
                icon: Icons.lock_open,
                color: Colors.purpleAccent,
                onTap: () => _handlePathChoice(levelNumber, 'secret'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPathOption({required String title, required String desc, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
                  Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
          ],
        ),
      ),
    );
  }

  void _startWorldEvent(Map<String, dynamic> event) {
    final lp = context.read<LanguageProvider>();
    
    // Show event details dialog
    showDialog(
      context: context,
      builder: (ctx) => GlassDialog(
        title: lp.isRTL ? (event['title_ar'] ?? 'حدث عالمي') : (event['title'] ?? 'World Event'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber, size: 60),
            const SizedBox(height: 16),
            Text(
              lp.isRTL ? (event['description_ar'] ?? '') : (event['description'] ?? ''),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                // Start special event level
                final level = GameLevel(
                  id: event['id'] ?? 'event_id',
                  levelNumber: 999,
                  type: event['type'] ?? 'anagram',
                  difficulty: event['difficulty'] ?? 'hard',
                  rewards: {'coins': event['reward_coins'] ?? 500, 'xp': event['reward_xp'] ?? 1000},
                );
                _startGame(level);
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(lp.isRTL ? 'ابدأ التحدي' : 'Start Challenge'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _calculateEventTimer(Map<String, dynamic> event) {
    try {
      final endTime = DateTime.parse(event['end_time'] ?? DateTime.now().toIso8601String());
      final now = DateTime.now();
      final difference = endTime.difference(now);
      
      if (difference.isNegative) return '00:00:00';
      
      final hours = difference.inHours.toString().padLeft(2, '0');
      final minutes = (difference.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (difference.inSeconds % 60).toString().padLeft(2, '0');
      
      return '$hours:$minutes:$seconds';
    } catch (e) {
      return '00:00:00';
    }
  }

  void _handlePathChoice(int levelNumber, String path) async {
    final up = context.read<UserProvider>();
    await up.choosePath(levelNumber, path);
    
    // ✅ Feature Unlock Tracking
    if (!_unlockedFeatures.contains(path)) {
      setState(() {
        _unlockedFeatures.add(path);
      });
      _showFeatureUnlockNotification(path);
    }
    
    // ✅ Red Gems for Danger Path
    if (path == 'danger') {
      // Add 5 red gems for choosing danger path
      // Note: This requires CurrencyProvider to be implemented
      // final currencyProvider = context.read<CurrencyProvider>();
      // currencyProvider.addRedGems(5);
    }
    
    // 🗝️ Secret Path Special Rewards
    if (path == 'secret') {
      _showSecretPathWelcome();
    }
    
    if (mounted) {
      Navigator.pop(context);
      final levelItem = _allMapItems.firstWhere((i) => i.level?.levelNumber == levelNumber);
      if (levelItem.level != null) {
        _startGame(levelItem.level!);
      }
    }
  }
  
  // 🗝️ Check if Secret Path is unlocked for a specific level
  bool _isSecretPathUnlocked(int levelNumber) {
    // Secret path unlocks at level 10
    if (levelNumber < 10) return false;
    
    // Check if user has discovered any secret level
    final userProvider = context.read<UserProvider>();
    final currentLevel = userProvider.progress?.currentLevel ?? 1;
    
    // Secret path is available if user has reached level 10
    return currentLevel >= 10;
  }
  
  // 🗝️ Show Secret Path Welcome Dialog
  void _showSecretPathWelcome() {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.lock_open, color: Colors.purpleAccent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      lp.isRTL ? '🗝️ دخلت الطريق السري!' : '🗝️ Secret Path Entered!',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      lp.isRTL 
                        ? 'اكتشف الألغاز السرية والمستويات المخفية!'
                        : 'Discover secret puzzles and hidden levels!',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          backgroundColor: Colors.purple,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
  
  // 🗝️ Check for Secret Level Unlock after completing a level
  void _checkSecretLevelUnlock(int levelNumber) {
    final userProvider = context.read<UserProvider>();
    final userProgress = userProvider.progress;
    
    if (userProgress == null) return;
    
    final stars = userProgress.levelStars[levelNumber] ?? 0;
    final bestTime = userProgress.levelBestTimes[levelNumber];
    final comboCount = userProgress.maxComboCount ?? 0;
    
    // Find secret levels that can be unlocked at this level
    final unlockableSecrets = _allSecretLevels.where((secret) {
      return secret.unlockLevel == levelNumber && 
             !_discoveredSecretLevels.contains(secret.id) &&
             secret.canUnlock(
               stars: stars,
               bestTime: bestTime,
               comboCount: comboCount,
             );
    }).toList();
    
    // Show discovery dialog for each unlockable secret level
    for (var secret in unlockableSecrets) {
      _showSecretLevelDiscovered(secret);
    }
  }
  
  // 🗝️ Show Secret Level Discovery Dialog
  void _showSecretLevelDiscovered(SecretLevel secretLevel) {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    
    setState(() {
      _discoveredSecretLevels.add(secretLevel.id);
    });
    
    HapticService.heavy();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GlassDialog(
        title: lp.isRTL ? '🗝️ مستوى سري مكتشف!' : '🗝️ Secret Level Discovered!',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_open,
              color: Colors.purpleAccent,
              size: 80,
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text(
              lp.isRTL 
                ? 'لقد أتممت المستوى ${secretLevel.unlockLevel} بامتياز!'
                : 'You completed Level ${secretLevel.unlockLevel} with excellence!',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              secretLevel.hint,
              style: const TextStyle(color: Colors.purpleAccent, fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildSecretRewardsDisplay(secretLevel.rewards),
          ],
        ),
        actions: [
          JuicyButton(
            label: lp.isRTL ? 'اكتشف المستوى السري' : 'Discover Secret Level',
            icon: Icons.explore,
            color: Colors.purpleAccent,
            onPressed: () {
              Navigator.pop(context);
              _navigateToSecretLevel(secretLevel);
            },
          ),
        ],
      ),
    );
  }
  
  // 🗝️ Build Secret Rewards Display
  Widget _buildSecretRewardsDisplay(Map<String, dynamic> rewards) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            Provider.of<LanguageProvider>(context, listen: false).isRTL 
              ? '🎁 الجوائز السرية'
              : '🎁 Secret Rewards',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (rewards['coins'] != null)
                _buildRewardItem(Icons.monetization_on, '${rewards['coins']}', Colors.amber),
              if (rewards['xp'] != null)
                _buildRewardItem(Icons.star, '${rewards['xp']}', Colors.cyanAccent),
              if (rewards['gems'] != null)
                _buildRewardItem(Icons.diamond, '${rewards['gems']}', Colors.purpleAccent),
            ],
          ),
        ],
      ),
    );
  }
  
  // 🗝️ Build Reward Item Widget
  Widget _buildRewardItem(IconData icon, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }
  
  // 🗝️ Navigate to Secret Level
  void _navigateToSecretLevel(SecretLevel secretLevel) {
    // Create a special game level for the secret level
    final secretGameLevel = GameLevel(
      id: secretLevel.id,
      levelNumber: 999, // Special number for secret levels
      type: 'anagram', // Secret levels are always anagrams
      difficulty: 'expert', // Secret levels are always expert
      rewards: secretLevel.rewards.map((key, value) => MapEntry(key, value is int ? value : int.parse(value.toString()))),
    );
    
    _startGame(secretGameLevel);
  }
  
  void _showFeatureUnlockNotification(String feature) {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    String title = '';
    String message = '';
    
    switch (feature) {
      case 'danger':
        title = lp.isRTL ? '🔥 طريق الخطر مفتوح!' : 'Danger Path Unlocked!';
        message = lp.isRTL 
          ? 'يمكنك الآن تجربة الألغاز الصعبة مع جوائز مضاعفة!'
          : 'You can now experience hard puzzles with 2x rewards!';
        break;
      case 'secret':
        title = lp.isRTL ? '🗝️ المسار السري مفتوح!' : 'Secret Path Unlocked!';
        message = lp.isRTL 
          ? 'اكتشف الألغاز السرية والمستويات المخفية!'
          : 'Discover secret puzzles and hidden levels!';
        break;
      case 'guilds':
        title = lp.isRTL ? '🏰 الجمعيات مفتوحة!' : 'Guilds Unlocked!';
        message = lp.isRTL 
          ? 'انضم لجمعية وتنافس مع أصدقائك!'
          : 'Join a guild and compete with your friends!';
        break;
      case 'marketplace':
        title = lp.isRTL ? '🛒️ المتجر مفتوح!' : 'Marketplace Unlocked!';
        message = lp.isRTL 
          ? 'اشترِ عناصر خاصة بجوائزك!'
          : 'Buy special items with your rewards!';
        break;
      case 'world_events':
        title = lp.isRTL ? '🌍 الأحداث العالمية مفتوحة!' : 'World Events Unlocked!';
        message = lp.isRTL 
          ? 'شارك في أحداث خاصة مع جوائز نادرة!'
          : 'Participate in special events with rare rewards!';
        break;
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(message, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }
  
  // 🔥 Show Hard Mode Retry Dialog after max attempts
  void _showHardModeRetryDialog(int levelNumber) {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final gameProvider = context.read<GameProvider>();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GlassDialog(
        title: lp.isRTL ? 'المستوى الصعب' : 'Hard Mode',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              lp.isRTL 
                ? 'لقد فشلت ${gameProvider.hardModeAttempts} مرات في المستوى الصعب.\nهل تريد المحاولة مرة أخرى أم اختيار المستوى العادي؟'
                : 'You have failed ${gameProvider.hardModeAttempts} times in hard mode.\nDo you want to try again or choose normal mode?',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Try Hard Mode Again
            JuicyButton(
              label: lp.isRTL ? 'المحاولة مرة أخرى (صعب)' : 'Try Again (Hard)',
              icon: Icons.local_fire_department,
              color: Colors.redAccent,
              onPressed: () async {
                Navigator.pop(context);
                gameProvider.resetHardModeTracking();
                final up = context.read<UserProvider>();
                await up.choosePath(levelNumber, 'danger');
                if (mounted) {
                  final levelItem = _allMapItems.firstWhere((i) => i.level?.levelNumber == levelNumber);
                  if (levelItem.level != null) {
                    _startGame(levelItem.level!);
                  }
                }
              },
            ),
            
            const SizedBox(height: 12),
            
            // Switch to Normal Mode
            JuicyButton(
              label: lp.isRTL ? 'اختيار المستوى العادي' : 'Choose Normal Mode',
              icon: Icons.shield,
              color: Colors.blueAccent,
              onPressed: () async {
                Navigator.pop(context);
                gameProvider.resetHardModeTracking();
                final up = context.read<UserProvider>();
                await up.choosePath(levelNumber, 'safe');
                if (mounted) {
                  final levelItem = _allMapItems.firstWhere((i) => i.level?.levelNumber == levelNumber);
                  if (levelItem.level != null) {
                    _startGame(levelItem.level!);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
  
  // 🎮 Show All Mini-Games Dialog
  void _showAllMiniGames() {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final isRTL = lp.isRTL;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: BorderRadius.circular(25),
          color: Colors.orange.withOpacity(0.2),
          borderColor: Colors.amberAccent.withOpacity(0.4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.videogame_asset, color: Colors.amberAccent, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    isRTL ? 'الألعاب المصغرة' : 'Mini Games',
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Games List
              Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _availableMiniGames.length,
                  itemBuilder: (context, index) {
                    final game = _availableMiniGames[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: MiniGameCard(
                        game: game,
                        onTap: () {
                          Navigator.pop(context);
                          _startMiniGame(game);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // 🎮 Start Mini-Game
  void _startMiniGame(MiniGameData game) {
    HapticService.selection();
    
    // Show game start dialog
    showDialog(
      context: context,
      builder: (ctx) => MiniGameStartDialog(game: game),
    );
  }
  
  // 🎮 Show All Challenges Dialog
  void _showAllChallenges() {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final isRTL = lp.isRTL;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          borderRadius: BorderRadius.circular(25),
          color: Colors.purple.withOpacity(0.2),
          borderColor: Colors.purpleAccent.withOpacity(0.4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.emoji_events, color: Colors.purpleAccent, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    isRTL ? 'تحديات الأصدقاء' : 'Friend Challenges',
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.close, color: Colors.white54),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Challenges List
              if (_friendChallenges.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, color: Colors.white38, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        isRTL ? 'لا توجد تحديات حالياً' : 'No challenges yet',
                        style: GoogleFonts.cairo(
                          color: Colors.white54,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _friendChallenges.length,
                    itemBuilder: (context, index) {
                      final challenge = _friendChallenges[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: FriendChallengeCard(
                          challenge: challenge,
                          onAccept: () {
                            Navigator.pop(context);
                            _acceptChallenge(challenge);
                          },
                          onDecline: () {
                            Navigator.pop(context);
                            _declineChallenge(challenge);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  // 🎮 Accept Friend Challenge
  void _acceptChallenge(Map<String, dynamic> challenge) {
    HapticService.selection();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Challenge accepted! Starting level ${challenge['level']}...',
                style: GoogleFonts.cairo(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    // Navigate to the challenge level
    // This would typically trigger navigation to the specific level
    // For now, we'll just show a notification
  }

  // 🎮 Decline Friend Challenge
  void _declineChallenge(Map<String, dynamic> challenge) {
    HapticService.light();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.cancel, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Challenge declined',
                style: GoogleFonts.cairo(),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}


// 🏢 CHAPTER HEADER - Now using EnhancedChapterHeader
class _ChapterHeader extends StatelessWidget {
  final Chapter chapter;
  const _ChapterHeader({required this.chapter});

  @override
  Widget build(BuildContext context) {
    // Use the enhanced chapter header with story progress
    return EnhancedChapterHeader(
      chapter: chapter,
      storyProgress: _getStoryProgress(context),
    );
  }
  
  // Get story progress for the chapter
  StoryProgress? _getStoryProgress(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    final currentLevel = userProvider.progress?.currentLevel ?? 1;
    
    // Calculate story progress
    final allStories = StoryData.getAllStorySegments();
    final chapterStories = StoryData.getStoriesForChapter(chapter.chapterNumber);
    final completedStories = chapterStories.where((s) => s.isCompleted).length;
    
    return StoryProgress(
      currentChapter: chapter.chapterNumber,
      currentLevel: currentLevel,
      completedStoryIds: allStories.where((s) => s.isCompleted).map((s) => s.id).toList(),
      totalStories: allStories.length,
      completedStories: completedStories,
    );
  }
}




// 📦 MODELS
enum MapItemType { header, level }
class MapItem {
  final MapItemType type;
  final GameLevel? level;
  final Chapter? chapter;
  MapItem({required this.type, this.level, this.chapter});
}
