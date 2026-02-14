import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../utils/constants.dart';
import 'home_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 🌐 LANGUAGE SELECTION SCREEN
// ═══════════════════════════════════════════════════════════════

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
              AppColors.accent,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingXL),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo & Title
                    _buildHeader(),

                    const SizedBox(height: AppSizes.paddingXL * 2),

                    // Language Options
                    _buildLanguageOptions(),

                    const Spacer(),

                    // Info Text
                    _buildInfoText(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusXL),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.psychology_rounded,
            size: 50,
            color: AppColors.primary,
          ),
        ),

        const SizedBox(height: AppSizes.paddingL),

        // Title
        const Text(
          'Welcome!',
          style: TextStyle(
            fontSize: AppSizes.fontXXL,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: AppSizes.paddingS),

        Text(
          'Choose your language',
          style: TextStyle(
            fontSize: AppSizes.fontM,
            color: Colors.white.withOpacity(0.9),
          ),
        ),

        const SizedBox(height: AppSizes.paddingS),

        Text(
          'اختر لغتك',
          style: TextStyle(
            fontSize: AppSizes.fontM,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageOptions() {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Column(
      children: [
        // Arabic Option
        _LanguageCard(
          flag: '🇸🇦',
          language: 'العربية',
          subtitle: 'Arabic',
          isSelected: languageProvider.appLanguage == GameConstants.langArabic,
          onTap: () => _selectLanguage(GameConstants.langArabic),
        ),

        const SizedBox(height: AppSizes.paddingM),

        // English Option
        _LanguageCard(
          flag: '🇺🇸',
          language: 'English',
          subtitle: 'الإنجليزية',
          isSelected: languageProvider.appLanguage == GameConstants.langEnglish,
          onTap: () => _selectLanguage(GameConstants.langEnglish),
        ),
      ],
    );
  }

  Widget _buildInfoText() {
    return Text(
      'You can change this later in settings\n'
          'يمكنك تغيير هذا لاحقاً في الإعدادات',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: AppSizes.fontS,
        color: Colors.white.withOpacity(0.8),
      ),
    );
  }

  Future<void> _selectLanguage(String language) async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    await languageProvider.setAppLanguage(language);
    await languageProvider.setPuzzleLanguage(language);

    if (!mounted) return;

    // Navigate to Home Screen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎴 LANGUAGE CARD WIDGET
// ═══════════════════════════════════════════════════════════════

class _LanguageCard extends StatelessWidget {
  final String flag;
  final String language;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.flag,
    required this.language,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(AppSizes.paddingL),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.transparent,
            width: 3,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ]
              : [],
        ),
        child: Row(
          children: [
            // Flag
            Text(
              flag,
              style: const TextStyle(fontSize: 40),
            ),

            const SizedBox(width: AppSizes.paddingM),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language,
                    style: TextStyle(
                      fontSize: AppSizes.fontXL,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.textPrimary : Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: AppSizes.fontS,
                      color: isSelected
                          ? AppColors.textSecondary
                          : Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            // Checkmark
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.accent,
                size: 32,
              ),
          ],
        ),
      ),
    );
  }
}