import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/config_provider.dart';
import '../utils/constants.dart';
import 'gameplay/anagram_screen.dart';
import 'gameplay/word_builder_screen.dart';
import '../providers/user_provider.dart';
import 'shop_screen.dart';
import '../services/audio_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🎮 GAME SETUP SCREEN
// ═══════════════════════════════════════════════════════════════

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  String _selectedType = GameConstants.puzzleTypeAnagram;
  String _selectedDifficulty = GameConstants.diffEasy;
  String _selectedLanguage = GameConstants.langArabic;

  @override
  void initState() {
    super.initState();
    // Set default language from user preference
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    _selectedLanguage = languageProvider.puzzleLanguage;

    // 🔄 Auto-refresh puzzle counts on entry
    Future.microtask(() {
      if (mounted) {
        Provider.of<ConfigProvider>(context, listen: false).loadConfig();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.isRTL ? 'إعداد اللعبة' : 'Game Setup'),
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: AppSizes.paddingL,
              right: AppSizes.paddingL,
              top: AppSizes.paddingL,
              bottom: AppSizes.paddingL + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Game Type Selection
                _buildSectionTitle(
                  languageProvider.isRTL ? 'نوع اللعبة' : 'Game Type',
                ),
                const SizedBox(height: AppSizes.paddingM),
                _buildTypeSelection(),

                const SizedBox(height: AppSizes.paddingXL),

                // Difficulty Selection
                _buildSectionTitle(
                  languageProvider.t('select_difficulty'),
                ),
                const SizedBox(height: AppSizes.paddingM),
                _buildDifficultySelection(),

                const SizedBox(height: AppSizes.paddingXL),

                // Language Selection
                _buildSectionTitle(
                  languageProvider.t('puzzle_language'),
                ),
                const SizedBox(height: AppSizes.paddingM),
                _buildLanguageSelection(),

                const SizedBox(height: AppSizes.paddingXL),

                // Game Info
                _buildGameInfo(),

                const SizedBox(height: AppSizes.paddingXL),

                // Start Button
                _buildStartButton(),

                // Extra padding at bottom
                const SizedBox(height: AppSizes.paddingXL),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: AppSizes.fontL,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTypeSelection() {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);

    final anagramCount = configProvider.getCount(type: GameConstants.puzzleTypeAnagram);
    final wordBuilderCount = configProvider.getCount(type: GameConstants.puzzleTypeWordBuilder);

    return Row(
      children: [
        // Anagram
        Expanded(
          child: _GameTypeCard(
            icon: Icons.shuffle,
            title: languageProvider.isRTL ? 'ترتيب الأحرف' : 'Anagram',
            subtitle: languageProvider.isRTL ? 'رتب الأحرف لتكوين كلمة' : 'Arrange letters',
            count: anagramCount,
            isSelected: _selectedType == GameConstants.puzzleTypeAnagram,
            onTap: () => setState(() => _selectedType = GameConstants.puzzleTypeAnagram),
          ),
        ),

        const SizedBox(width: AppSizes.paddingM),

        // Word Builder
        Expanded(
          child: _GameTypeCard(
            icon: Icons.grid_view,
            title: languageProvider.isRTL ? 'بناء الكلمات' : 'Word Builder',
            subtitle: languageProvider.isRTL ? 'ابحث عن الكلمات' : 'Find words',
            count: wordBuilderCount,
            isSelected: _selectedType == GameConstants.puzzleTypeWordBuilder,
            onTap: () => setState(() => _selectedType = GameConstants.puzzleTypeWordBuilder),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySelection() {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);

    final easyCount = configProvider.getCount(type: _selectedType, diff: GameConstants.diffEasy);
    final mediumCount = configProvider.getCount(type: _selectedType, diff: GameConstants.diffMedium);
    final hardCount = configProvider.getCount(type: _selectedType, diff: GameConstants.diffHard);

    return Column(
      children: [
        _DifficultyOption(
          icon: Icons.sentiment_satisfied,
          color: AppColors.easy,
          title: languageProvider.t('easy'),
          count: easyCount,
          isSelected: _selectedDifficulty == GameConstants.diffEasy,
          onTap: () => setState(() => _selectedDifficulty = GameConstants.diffEasy),
        ),
        const SizedBox(height: AppSizes.paddingS),
        _DifficultyOption(
          icon: Icons.sentiment_neutral,
          color: AppColors.medium,
          title: languageProvider.t('medium'),
          count: mediumCount,
          isSelected: _selectedDifficulty == GameConstants.diffMedium,
          onTap: () => setState(() => _selectedDifficulty = GameConstants.diffMedium),
        ),
        const SizedBox(height: AppSizes.paddingS),
        _DifficultyOption(
          icon: Icons.sentiment_very_dissatisfied,
          color: AppColors.hard,
          title: languageProvider.t('hard'),
          count: hardCount,
          isSelected: _selectedDifficulty == GameConstants.diffHard,
          onTap: () => setState(() => _selectedDifficulty = GameConstants.diffHard),
        ),
      ],
    );
  }

  Widget _buildLanguageSelection() {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);

    // Filter counts based on current Type and Difficulty
    final arCount = configProvider.getCount(type: _selectedType, diff: _selectedDifficulty, lang: 'ar');
    final enCount = configProvider.getCount(type: _selectedType, diff: _selectedDifficulty, lang: 'en');
    final totalForFilters = arCount + enCount;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LanguageCard(
                label: languageProvider.t('arabic'),
                icon: Icons.menu_book,
                color: const Color(0xFF1B5E20),
                count: arCount,
                isSelected: _selectedLanguage == GameConstants.langArabic,
                onTap: () => setState(() => _selectedLanguage = GameConstants.langArabic),
              ),
            ),
            const SizedBox(width: AppSizes.paddingS),
            Expanded(
              child: _LanguageCard(
                label: languageProvider.t('english'),
                icon: Icons.spellcheck,
                color: const Color(0xFF0D47A1),
                count: enCount,
                isSelected: _selectedLanguage == GameConstants.langEnglish,
                onTap: () => setState(() => _selectedLanguage = GameConstants.langEnglish),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingS),
        Row(
          children: [
            Expanded(
              child: _LanguageCard(
                label: languageProvider.t('both'),
                icon: Icons.translate,
                color: const Color(0xFF4A148C),
                count: totalForFilters,
                isSelected: _selectedLanguage == 'both',
                onTap: () => setState(() => _selectedLanguage = 'both'),
              ),
            ),
            const SizedBox(width: AppSizes.paddingS),
            Expanded(
              child: _LanguageCard(
                label: languageProvider.t('random'),
                icon: Icons.casino,
                color: const Color(0xFFE65100),
                count: totalForFilters,
                isSelected: _selectedLanguage == 'random',
                onTap: () => setState(() => _selectedLanguage = 'random'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGameInfo() {
    final configProvider = Provider.of<ConfigProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);

    final timeLimit = configProvider.getTimeLimit(_selectedDifficulty);
    final points = configProvider.getBasePoints(_selectedDifficulty);

    return Card(
      color: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _InfoItem(
                  icon: Icons.timer,
                  label: languageProvider.isRTL ? 'الوقت' : 'Time',
                  value: timeLimit > 0 ? '${timeLimit}s' : '∞',
                ),
                _InfoItem(
                  icon: Icons.star,
                  label: languageProvider.isRTL ? 'النقاط' : 'Points',
                  value: '+$points',
                ),
                _InfoItem(
                  icon: Icons.favorite,
                  label: languageProvider.isRTL ? 'الطاقة' : 'Energy',
                  value: '-1',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartButton() {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return ElevatedButton(
      onPressed: _startGame,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingL),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.play_arrow, size: 28),
          const SizedBox(width: AppSizes.paddingS),
          Text(
            languageProvider.isRTL ? 'ابدأ اللعب' : 'Start Game',
            style: const TextStyle(
              fontSize: AppSizes.fontL,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _startGame() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // ⚡ Energy Check
    if (!(userProvider.energy?.hasEnergy() ?? false)) {
      _showNoEnergyDialog(context);
      return;
    }

    // Determine actual language
    String actualLanguage = _selectedLanguage;
    if (_selectedLanguage == 'both' || _selectedLanguage == 'random') {
      final languages = [GameConstants.langArabic, GameConstants.langEnglish];
      languages.shuffle();
      actualLanguage = languages.first;
    }

    // Navigate to game screen
    if (_selectedType == GameConstants.puzzleTypeAnagram) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AnagramScreen(
            language: actualLanguage,
            difficulty: _selectedDifficulty,
          ),
        ),
      );
    } else if (_selectedType == GameConstants.puzzleTypeWordBuilder) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WordBuilderScreen(
            language: actualLanguage,
            difficulty: _selectedDifficulty,
          ),
        ),
      );
    }
  }

  void _showNoEnergyDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusM)),
        title: Row(
          children: [
            const Icon(Icons.favorite, color: AppColors.energy),
            const SizedBox(width: 8),
            Text(languageProvider.t('energy')),
          ],
        ),
        content: Text(
          languageProvider.isRTL
              ? 'ليس لديك طاقة كافية! انتظر أو اشتري المزيد.'
              : 'Not enough energy! Wait or buy more.',
          style: const TextStyle(fontSize: AppSizes.fontM),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              languageProvider.t('ok'),
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.radiusS)),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ShopScreen()),
              );
            },
            child: Text(
              languageProvider.isRTL ? 'المتجر' : 'Shop',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎴 GAME TYPE CARD
// ═══════════════════════════════════════════════════════════════

class _GameTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _GameTypeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 40,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              title,
              style: TextStyle(
                fontSize: AppSizes.fontM,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppSizes.fontXS,
                color: isSelected ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white24 : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 DIFFICULTY OPTION
// ═══════════════════════════════════════════════════════════════

class _DifficultyOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _DifficultyOption({
    required this.icon,
    required this.color,
    required this.title,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.white : color, size: 28),
            const SizedBox(width: AppSizes.paddingM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppSizes.fontM,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                Text(
                  '$count ${languageProvider.t('puzzles')}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? Colors.white70 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🌐 LANGUAGE CHIP
// ═══════════════════════════════════════════════════════════════

class _LanguageCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [color, color.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            else
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white24 : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ℹ️ INFO ITEM
// ═══════════════════════════════════════════════════════════════

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.fontXS,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}