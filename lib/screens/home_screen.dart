// lib/screens/home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';
import 'game_setup_screen.dart';
import 'settings_screen.dart';
import 'daily_challenge_screen.dart';
import 'shop_screen.dart';
import 'profile_screen.dart';
import 'map_screen.dart';
import 'leaderboard_screen.dart';
import '../services/audio_service.dart';
import '../services/chapter_seeder.dart';
import '../providers/level_provider.dart';
import '../widgets/progress_indicators.dart';
import '../widgets/modern_widgets.dart';
import 'multiplayer_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 🏠 HOME SCREEN
// ═══════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
    
    // 🎯 Notification Navigation: Auto-push MapScreen if deep-linked
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (MapScreen.targetLevelToStart != null && mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MapScreen()),
        );
      }
    });

    // Check if we need to seed (for demo/development) - defer to after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialSeeding();
    });
  }

  Future<void> _checkInitialSeeding() async {
    final levelProvider = Provider.of<LevelProvider>(context, listen: false);
    await levelProvider.loadChapters();
    if (levelProvider.chapters.isEmpty) {
      print('🌳 No chapters found, seeding database...');
      await ChapterSeeder.seedInitialChapters();
      await levelProvider.loadChapters();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: VibrantBackground(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark, // Using dark icons for vibrant light bg
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // App Bar
                    _buildAppBar(languageProvider),

                    // Content
                    SliverPadding(
                      padding: const EdgeInsets.all(AppSizes.paddingL),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // User Info Card
                          _UserInfoCard(),

                          const SizedBox(height: AppSizes.paddingL),

                          // Currency & Energy
                          _CurrencyEnergyRow(),

                          const SizedBox(height: AppSizes.paddingXL),

                          // Play Now Button
                          _PlayNowButton(),

                          const SizedBox(height: AppSizes.paddingM),

                          // Saga Map Button (New)
                          _ExploreLevelsButton(),

                          const SizedBox(height: AppSizes.paddingL),

                          // Quick Actions
                          _QuickActionsGrid(),

                          const SizedBox(height: AppSizes.paddingXL),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(LanguageProvider languageProvider) {
    return SliverAppBar(
      floating: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: Text(
        languageProvider.t('app_name'),
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontXL,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        // Settings Button
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: AppColors.textPrimary),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          },
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 👤 USER INFO CARD
// ═══════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════
// 👤 USER INFO CARD (نسخة مستقرة ومحمية)
// ═══════════════════════════════════════════════════════════════

class _UserInfoCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final profile = userProvider.profile;
    final progress = userProvider.progress;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.accent.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar - Tappable to open Profile
                GestureDetector(
                  onTap: () {
                    AudioService().playTap();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Builder(
                    builder: (context) {
                      final avatar = profile?.avatar;
                      final isImagePath = avatar != null && 
                          (avatar.contains('/') || avatar.contains('\\'));
                      
                      return Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: isImagePath ? null : const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          image: isImagePath ? DecorationImage(
                            image: FileImage(File(avatar!)),
                            fit: BoxFit.cover,
                          ) : null,
                        ),
                        child: isImagePath 
                          ? null 
                          : Center(
                              child: Text(
                                avatar ?? '👤',
                                style: const TextStyle(fontSize: 30),
                              ),
                            ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: AppSizes.paddingM),

                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.username ?? 'Player',
                        style: const TextStyle(
                          fontSize: AppSizes.fontL,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // We'll show the level badge in the progress bar below
                      Text(
                        languageProvider.isRTL ? 'اللاعب النشط' : 'Active Player',
                        style: const TextStyle(
                          fontSize: AppSizes.fontS,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Score
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${profile?.totalScore ?? 0}',
                      style: const TextStyle(
                        fontSize: AppSizes.fontXL,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      languageProvider.t('score'),
                      style: const TextStyle(
                        fontSize: AppSizes.fontXS,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: AppSizes.paddingM),

            // ✨ Level Progress Bar
            LevelProgressBar(
              currentLevel: profile?.level ?? 1,
              currentXP: profile?.currentXP ?? 0,
              requiredXP: profile?.maxXP ?? 600,
              color: AppColors.primary,
              isRTL: languageProvider.isRTL,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 💰 CURRENCY & ENERGY ROW
// ═══════════════════════════════════════════════════════════════

class _CurrencyEnergyRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final currency = userProvider.currency;
    final energy = userProvider.energy;

    return Row(
      children: [
        // Coins
        Expanded(
          child: _InfoCard(
            icon: Icons.monetization_on,
            iconColor: AppColors.coin,
            label: languageProvider.t('coins'),
            value: '${currency?.coins ?? 0}',
          ),
        ),

        const SizedBox(width: AppSizes.paddingM),

        // Diamonds
        Expanded(
          child: _InfoCard(
            icon: Icons.diamond,
            iconColor: AppColors.diamond,
            label: languageProvider.t('diamonds'),
            value: '${currency?.diamonds ?? 0}',
          ),
        ),

        const SizedBox(width: AppSizes.paddingM),

        // ❤️ Energy - طاقة القلوب
        Expanded(
          child: _InfoCard(
            icon: Icons.favorite,
            iconColor: AppColors.energy,
            label: languageProvider.t('hearts'),
            value: '${energy?.currentHearts ?? 0}/${energy?.maxHearts ?? 5}',
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredShadowCard(
      shadowColor: iconColor,
      shadowBlur: 12,
      shadowOffset: const Offset(0, 4),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlowIcon(icon: icon, color: iconColor, size: 24, glowRadius: 6),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: AppSizes.fontM,
              fontWeight: FontWeight.bold,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: AppSizes.fontXS,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎮 PLAY NOW BUTTON
// ═══════════════════════════════════════════════════════════════

class _PlayNowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return BounceButton(
      onTap: () {
        // 🎵 صوت الزر
        audioService.playButton();

        if (userProvider.energy?.hasEnergy() ?? false) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MapScreen()),
          );
        } else {
          _showNoEnergyDialog(context);
        }
      },
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.accent,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.5),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const GlowIcon(
                icon: Icons.play_circle_fill,
                size: 48,
                color: Colors.white,
                glowRadius: 12,
              ),
              const SizedBox(width: AppSizes.paddingM),
              Text(
                languageProvider.t('play_now'),
                style: const TextStyle(
                  fontSize: AppSizes.fontXXL,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNoEnergyDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.t('energy')),
        content: Text(
          languageProvider.isRTL
              ? 'ليس لديك طاقة كافية! انتظر أو اشتري المزيد.'
              : 'Not enough energy! Wait or buy more.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageProvider.t('ok')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              );
            },
            child: Text(languageProvider.isRTL ? 'متجر' : 'Shop'),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ⚡ QUICK ACTIONS GRID
// ═══════════════════════════════════════════════════════════════

class _QuickActionsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSizes.paddingM,
      crossAxisSpacing: AppSizes.paddingM,
      childAspectRatio: 1.2 / languageProvider.fontSizeMultiplier,
      children: [
        _QuickActionCard(
          icon: Icons.flash_on,
          iconColor: AppColors.primary,
          title: languageProvider.isRTL ? 'تحدي مباشر' : 'Live Challenge',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MultiplayerScreen()),
            );
          },
        ),
        _QuickActionCard(
          icon: Icons.calendar_today,
          iconColor: AppColors.warning,
          title: languageProvider.t('daily_challenge'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const DailyChallengeScreen()),
            );
          },
        ),
        _QuickActionCard(
          icon: Icons.leaderboard,
          iconColor: AppColors.success,
          title: languageProvider.t('leaderboard'),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
            );
          },
        ),
        _QuickActionCard(
          icon: Icons.shopping_bag,
          iconColor: AppColors.accent,
          title: languageProvider.isRTL ? 'المتجر' : 'Shop',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ShopScreen()),
            );
          },
        ),
        _QuickActionCard(
          icon: Icons.grid_on,
          iconColor: AppColors.primary,
          title: languageProvider.isRTL ? 'بناء الكلمات' : 'Word Builder',
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GameSetupScreen()),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingS,
            vertical: AppSizes.paddingM,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28, color: iconColor),
              const SizedBox(height: AppSizes.paddingXS),
              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppSizes.fontS,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🗺️ EXPLORE LEVELS BUTTON (SAGA MAP)
// ═══════════════════════════════════════════════════════════════

class _ExploreLevelsButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return BounceButton(
      onTap: () {
        AudioService().playButton();
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MapScreen()),
        );
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          color: Colors.white,
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map, color: AppColors.primary),
            const SizedBox(width: AppSizes.paddingS),
            Text(
              languageProvider.isRTL ? 'خارطة الطريق' : 'Explore Levels',
              style: const TextStyle(
                fontSize: AppSizes.fontL,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
