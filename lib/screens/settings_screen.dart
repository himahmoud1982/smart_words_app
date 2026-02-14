import 'admin/admin_seed_screen.dart';
import 'admin/admin_login_screen.dart';
import 'profile_screen.dart';
import 'legal_text_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/constants.dart';
import '../services/audio_service.dart';
import '../services/firebase_service.dart';
import '../services/admin_service.dart';
import '../services/config_service.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ SETTINGS SCREEN
// ═══════════════════════════════════════════════════════════════

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isAdmin = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    final isAdmin = await AdminService().isCurrentUserAdmin();
    if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.t('settings')),
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(AppSizes.paddingL),
                children: [
                  // ═══════════════════════════════════════
                  // 👤 ACCOUNT SECTION - أولاً
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'الحساب' : 'Account',
                    Icons.person,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _AccountSettings(isAdmin: _isAdmin),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🌐 LANGUAGE SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'اللغة' : 'Language',
                    Icons.language,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _LanguageSettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🎨 THEME SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'المظهر' : 'Appearance',
                    Icons.palette,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _ThemeSettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🔊 AUDIO SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'الصوت' : 'Audio',
                    Icons.volume_up,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _AudioSettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🔔 NOTIFICATIONS SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'الإشعارات' : 'Notifications',
                    Icons.notifications,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _NotificationsSettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🤝 SOCIAL SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'التواصل الاجتماعي' : 'Social',
                    Icons.people,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _SocialSettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // ♿ ACCESSIBILITY SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'سهولة الوصول' : 'Accessibility',
                    Icons.accessibility_new,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _AccessibilitySettings(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // ℹ️ ABOUT SECTION
                  // ═══════════════════════════════════════
                  _buildSectionTitle(
                    context,
                    languageProvider.isRTL ? 'حول التطبيق' : 'About',
                    Icons.info_outline,
                  ),
                  const SizedBox(height: AppSizes.paddingS),
                  _AboutSection(),

                  const SizedBox(height: AppSizes.paddingXL),

                  // ═══════════════════════════════════════
                  // 🚪 LOGOUT BUTTON
                  // ═══════════════════════════════════════
                  _LogoutButton(),

                  const SizedBox(height: AppSizes.paddingXL),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon, {bool isAdmin = false}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isAdmin ? const Color(0xFFE94560) : AppColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: AppSizes.fontL,
            fontWeight: FontWeight.bold,
            color: isAdmin ? const Color(0xFFE94560) : AppColors.primary,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 👤 ACCOUNT SETTINGS
// ═══════════════════════════════════════════════════════════════

class _AccountSettings extends StatelessWidget {
  final bool isAdmin;

  const _AccountSettings({required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final user = FirebaseService().getCurrentUser();

    return Card(
      child: Column(
        children: [
          _SettingsItem(
            icon: Icons.person_outline,
            title: languageProvider.isRTL ? 'الملف الشخصي' : 'Profile',
            subtitle: '${languageProvider.isRTL ? "الحالة:" : "Status:"} ${isAdmin ? (languageProvider.isRTL ? "مسؤول" : "Admin") : (languageProvider.isRTL ? "مستخدم" : "User")}',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              );
            },
          ),
          if (isAdmin) 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _AdminPanelButton(),
            ),
          _SettingsItem(
            icon: Icons.email_outlined,
            title: languageProvider.isRTL ? 'البريد الإلكتروني' : 'Email',
            subtitle: user?.email ?? languageProvider.t('not_available'),
            onTap: () {
              // Handle email settings
            },
          ),
          _SettingsItem(
            icon: Icons.lock_outline,
            title: languageProvider.isRTL ? 'تغيير كلمة المرور' : 'Change Password',
            onTap: () {
              // Handle change password
            },
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧱 SETTINGS ITEM WIDGET
// ═══════════════════════════════════════════════════════════════

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? iconColor;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔧 ADMIN PANEL BUTTON
// ═══════════════════════════════════════════════════════════════

class _AdminPanelButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE94560), Color(0xFF533483)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE94560).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AdminLoginScreen(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageProvider.isRTL ? 'لوحة التحكم' : 'Admin Panel',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        languageProvider.isRTL 
                            ? 'إدارة الألغاز والمستخدمين' 
                            : 'Manage puzzles & users',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 20,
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
// 🎨 THEME SETTINGS
// ═══════════════════════════════════════════════════════════════

class _ThemeSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              themeProvider.getThemeModeIcon(),
              color: AppColors.primary,
            ),
            title: Text(languageProvider.isRTL ? 'الوضع' : 'Theme Mode'),
            subtitle: Text(themeProvider.getThemeModeName(isRTL: languageProvider.isRTL)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showThemeDialog(context),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.speed_rounded,
              color: themeProvider.lowGraphicsMode ? AppColors.warning : AppColors.primary,
            ),
            title: Text(
              languageProvider.isRTL ? 'وضع الأداء' : 'Performance Mode',
            ),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'تقليل المؤثرات البصرية لأداء أسرع'
                  : 'Reduce visual effects for better performance',
            ),
            value: themeProvider.lowGraphicsMode,
            onChanged: (value) {
              themeProvider.setLowGraphicsMode(value);
            },
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isRTL = languageProvider.isRTL;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isRTL ? 'اختر الوضع' : 'Choose Theme',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // System
            _buildThemeOption(
              context: context,
              icon: Icons.brightness_auto_rounded,
              title: isRTL ? 'تلقائي (حسب النظام)' : 'System (Auto)',
              isSelected: themeProvider.isSystemMode,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            
            const SizedBox(height: 8),
            
            // Light
            _buildThemeOption(
              context: context,
              icon: Icons.light_mode_rounded,
              title: isRTL ? 'فاتح' : 'Light',
              isSelected: themeProvider.isLightMode,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            
            const SizedBox(height: 8),
            
            // Dark
            _buildThemeOption(
              context: context,
              icon: Icons.dark_mode_rounded,
              title: isRTL ? 'داكن' : 'Dark',
              isSelected: themeProvider.isDarkMode,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primary.withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppColors.primary : null,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🌐 LANGUAGE SETTINGS
// ═══════════════════════════════════════════════════════════════

class _LanguageSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      child: Column(
        children: [
          // App Language
          ListTile(
            leading: const Icon(Icons.language, color: AppColors.primary),
            title: Text(languageProvider.t('app_language')),
            subtitle: Text(languageProvider.appLanguageDisplayName),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showLanguageDialog(context, isAppLanguage: true),
          ),

          const Divider(height: 1),

          // Puzzle Language
          ListTile(
            leading: const Icon(Icons.quiz, color: AppColors.accent),
            title: Text(languageProvider.t('puzzle_language')),
            subtitle: Text(languageProvider.puzzleLanguageDisplayName),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showLanguageDialog(context, isAppLanguage: false),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, {required bool isAppLanguage}) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final currentLanguage = isAppLanguage
        ? languageProvider.appLanguage
        : languageProvider.puzzleLanguage;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isAppLanguage
              ? languageProvider.t('app_language')
              : languageProvider.t('puzzle_language'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOption(
              title: 'العربية',
              subtitle: 'Arabic',
              value: GameConstants.langArabic,
              groupValue: currentLanguage,
              onChanged: (value) {
                if (isAppLanguage) {
                  languageProvider.setAppLanguage(value!);
                } else {
                  languageProvider.setPuzzleLanguage(value!);
                }
                Navigator.pop(context);
              },
            ),
            _LanguageOption(
              title: 'English',
              subtitle: 'الإنجليزية',
              value: GameConstants.langEnglish,
              groupValue: currentLanguage,
              onChanged: (value) {
                if (isAppLanguage) {
                  languageProvider.setAppLanguage(value!);
                } else {
                  languageProvider.setPuzzleLanguage(value!);
                }
                Navigator.pop(context);
              },
            ),
            if (!isAppLanguage) ...[
              _LanguageOption(
                title: languageProvider.isRTL ? 'كلاهما' : 'Both',
                subtitle: languageProvider.isRTL ? 'Both' : 'كلاهما',
                value: 'both',
                groupValue: currentLanguage,
                onChanged: (value) {
                  languageProvider.setPuzzleLanguage(value!);
                  Navigator.pop(context);
                },
              ),
              _LanguageOption(
                title: languageProvider.isRTL ? 'عشوائي' : 'Random',
                subtitle: languageProvider.isRTL ? 'Random' : 'عشوائي',
                value: 'random',
                groupValue: currentLanguage,
                onChanged: (value) {
                  languageProvider.setPuzzleLanguage(value!);
                  Navigator.pop(context);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔊 AUDIO SETTINGS
// ═══════════════════════════════════════════════════════════════

class _AudioSettings extends StatefulWidget {
  @override
  State<_AudioSettings> createState() => _AudioSettingsState();
}

class _AudioSettingsState extends State<_AudioSettings> {
  final AudioService _audioService = AudioService();

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      child: Column(
        children: [
          // Sound Effects Toggle
          SwitchListTile(
            secondary: Icon(
              _audioService.isSoundEnabled
                  ? Icons.volume_up
                  : Icons.volume_off,
              color: AppColors.primary,
            ),
            title: Text(
              languageProvider.isRTL ? 'المؤثرات الصوتية' : 'Sound Effects',
            ),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'أصوات اللعبة والتفاعلات'
                  : 'Game sounds and interactions',
            ),
            value: _audioService.isSoundEnabled,
            onChanged: (value) async {
              await _audioService.toggleSound();
              setState(() {});
            },
          ),

          const Divider(height: 1),

          // Background Music Toggle
          SwitchListTile(
            secondary: Icon(
              _audioService.isMusicEnabled
                  ? Icons.music_note
                  : Icons.music_off,
              color: AppColors.accent,
            ),
            title: Text(
              languageProvider.isRTL ? 'الموسيقى' : 'Background Music',
            ),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'موسيقى الخلفية'
                  : 'Ambient music during gameplay',
            ),
            value: _audioService.isMusicEnabled,
            onChanged: (value) async {
              await _audioService.toggleMusic();
              setState(() {});
            },
          ),

          const Divider(height: 1),

          // Vibration Toggle
          SwitchListTile(
            secondary: Icon(
              _audioService.isVibrateEnabled
                  ? Icons.vibration
                  : Icons.phone_android,
              color: AppColors.info,
            ),
            title: Text(
              languageProvider.isRTL ? 'الاهتزاز' : 'Vibration',
            ),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'ردود فعل لمسية'
                  : 'Haptic feedback',
            ),
            value: _audioService.isVibrateEnabled,
            onChanged: (value) async {
              await _audioService.toggleVibrate();
              setState(() {});
            },
          ),

          // Sound Volume Slider
          if (_audioService.isSoundEnabled) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.volume_up, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        languageProvider.isRTL
                            ? 'مستوى الصوت'
                            : 'Sound Volume',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: _audioService.soundVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: '${(_audioService.soundVolume * 100).round()}%',
                    onChanged: (value) async {
                      await _audioService.setSoundVolume(value);
                      setState(() {});
                    },
                    onChangeEnd: (value) {
                      _audioService.playButton();
                    },
                  ),
                ],
              ),
            ),
          ],

          // Music Volume Slider
          if (_audioService.isMusicEnabled) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.music_note, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        languageProvider.isRTL
                            ? 'مستوى الموسيقى'
                            : 'Music Volume',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Slider(
                    value: _audioService.musicVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    label: '${(_audioService.musicVolume * 100).round()}%',
                    onChanged: (value) async {
                      await _audioService.setMusicVolume(value);
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔔 NOTIFICATIONS SETTINGS
// ═══════════════════════════════════════════════════════════════

class _NotificationsSettings extends StatefulWidget {
  @override
  State<_NotificationsSettings> createState() => _NotificationsSettingsState();
}

class _NotificationsSettingsState extends State<_NotificationsSettings> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // Check if notifications are enabled in user preferences
    // This is a placeholder - implement based on your UserProvider
    setState(() {
      _notificationsEnabled = true; // Default to enabled
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    setState(() {
      _notificationsEnabled = value;
    });
    // Save preference to UserProvider
    // await userProvider.setNotificationsEnabled(value);
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: Icon(
              _notificationsEnabled ? Icons.notifications_active : Icons.notifications_off,
              color: _notificationsEnabled ? AppColors.primary : Colors.grey,
            ),
            title: Text(
              languageProvider.isRTL ? 'الإشعارات' : 'Notifications',
            ),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'تنبيهات القلوب والمكافآت اليومية'
                  : 'Heart refill and daily bonus alerts',
            ),
            value: _notificationsEnabled,
            onChanged: _toggleNotifications,
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ℹ️ ABOUT SECTION
// ═══════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════
// 🤝 SOCIAL SETTINGS
// ═══════════════════════════════════════════════════════════════

class _SocialSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final profile = userProvider.profile;

    return Card(
      child: Column(
        children: [
          _SettingsItem(
            icon: Icons.card_giftcard,
            title: languageProvider.isRTL ? 'كود الإحالة الخاص بك' : 'Your Referral Code',
            subtitle: profile?.referralCode ?? '------',
            onTap: profile?.referralCode == null ? () {} : () {
              Clipboard.setData(ClipboardData(text: profile!.referralCode!));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(languageProvider.isRTL ? 'تم نسخ الكود!' : 'Code copied!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          _SettingsItem(
            icon: Icons.person_add_outlined,
            title: languageProvider.isRTL ? 'إدخال كود إحالة' : 'Enter Referral Code',
            subtitle: profile?.referredBy != null 
                ? (languageProvider.isRTL ? 'تم تفعيل الكود' : 'Code already claimed')
                : (languageProvider.isRTL ? 'احصل على 50 ذهبة' : 'Get 50 coins'),
            onTap: profile?.referredBy != null ? () {} : () => _showReferralDialog(context),
          ),
        ],
      ),
    );
  }

  void _showReferralDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(languageProvider.isRTL ? 'إدخال كود إحالة' : 'Enter Referral Code'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'EX: ABC123',
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageProvider.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await userProvider.claimReferral(controller.text);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success 
                        ? (languageProvider.isRTL ? 'تم تفعيل الكود بنجاح! 🎉' : 'Code claimed successfully! 🎉')
                        : (languageProvider.isRTL ? 'كود غير صحيح' : 'Invalid code')),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: Text(languageProvider.t('ok')),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ♿ ACCESSIBILITY SETTINGS
// ═══════════════════════════════════════════════════════════════

class _AccessibilitySettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.text_fields, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  languageProvider.isRTL ? 'حجم الخط' : 'Font Size',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${(languageProvider.fontSizeMultiplier * 100).round()}%',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Slider(
              value: languageProvider.fontSizeMultiplier,
              min: 0.8,
              max: 1.5,
              divisions: 7,
              label: '${(languageProvider.fontSizeMultiplier * 100).round()}%',
              activeColor: AppColors.primary,
              onChanged: (value) {
                languageProvider.setFontSizeMultiplier(value);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingS),
              child: Text(
                languageProvider.isRTL
                    ? 'هذا هو نص تجريبي لرؤية حجم الخط المختار.'
                    : 'This is a sample text to see the selected font size.',
                style: TextStyle(
                  fontSize: AppSizes.fontM,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutSection extends StatefulWidget {
  @override
  State<_AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<_AboutSection> {
  String _appVersion = 'Loading...';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
  }

  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = packageInfo.version;
          _buildNumber = packageInfo.buildNumber;
        });
      }
    } catch (e) {
      print('❌ Error loading app info: $e');
      if (mounted) {
        setState(() {
          _appVersion = 'Unknown';
        });
      }
    }
  }

  Future<void> _showPrivacyPolicy(BuildContext context, LanguageProvider languageProvider) async {
    // Show loading indicator
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Fetch legal content with timeout
      final legalContent = await ConfigService().fetchLegalContent().timeout(
        const Duration(seconds: 3),
        onTimeout: () => ConfigService().getDefaultLegalContent(),
      );

      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog

      final content = languageProvider.isRTL
          ? legalContent['privacy_ar'] ?? legalContent['privacy_en'] ?? ''
          : legalContent['privacy_en'] ?? legalContent['privacy_ar'] ?? '';

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LegalTextScreen(
              title: languageProvider.isRTL ? 'سياسة الخصوصية' : 'Privacy Policy',
              content: content,
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      // Show error and use fallback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageProvider.isRTL
              ? 'جاري تحميل المحتوى الافتراضي...'
              : 'Loading default content...'),
          duration: const Duration(seconds: 1),
        ),
      );
      
      // Use default content
      final defaultContent = ConfigService().getDefaultLegalContent();
      final content = languageProvider.isRTL
          ? defaultContent['privacy_ar'] ?? ''
          : defaultContent['privacy_en'] ?? '';

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LegalTextScreen(
              title: languageProvider.isRTL ? 'سياسة الخصوصية' : 'Privacy Policy',
              content: content,
            ),
          ),
        );
      }
    }
  }

  Future<void> _showTermsOfService(BuildContext context, LanguageProvider languageProvider) async {
    // Show loading indicator
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Fetch legal content with timeout
      final legalContent = await ConfigService().fetchLegalContent().timeout(
        const Duration(seconds: 3),
        onTimeout: () => ConfigService().getDefaultLegalContent(),
      );

      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog

      final content = languageProvider.isRTL
          ? legalContent['terms_ar'] ?? legalContent['terms_en'] ?? ''
          : legalContent['terms_en'] ?? legalContent['terms_ar'] ?? '';

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LegalTextScreen(
              title: languageProvider.isRTL ? 'شروط الاستخدام' : 'Terms of Service',
              content: content,
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog
      
      // Show error and use fallback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageProvider.isRTL
              ? 'جاري تحميل المحتوى الافتراضي...'
              : 'Loading default content...'),
          duration: const Duration(seconds: 1),
        ),
      );
      
      // Use default content
      final defaultContent = ConfigService().getDefaultLegalContent();
      final content = languageProvider.isRTL
          ? defaultContent['terms_ar'] ?? ''
          : defaultContent['terms_en'] ?? '';

      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LegalTextScreen(
              title: languageProvider.isRTL ? 'شروط الاستخدام' : 'Terms of Service',
              content: content,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info, color: AppColors.info),
            title: Text(languageProvider.isRTL ? 'الإصدار' : 'Version'),
            subtitle: Text('$_appVersion ($_buildNumber)'),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.privacy_tip, color: AppColors.warning),
            title: Text(languageProvider.isRTL ? 'سياسة الخصوصية' : 'Privacy Policy'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showPrivacyPolicy(context, languageProvider),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.description, color: AppColors.success),
            title: Text(languageProvider.isRTL ? 'شروط الاستخدام' : 'Terms of Service'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showTermsOfService(context, languageProvider),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔧 ADMIN SECTION - أضف هذا في نهاية ملف settings_screen.dart
// ═══════════════════════════════════════════════════════════════

class _AdminSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Card(
      color: AppColors.warning.withOpacity(0.1),
      child: Column(
        children: [
          // Admin Dashboard - NEW
          ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: Color(0xFFE94560)),
            title: Text(languageProvider.isRTL ? 'لوحة التحكم' : 'Admin Dashboard'),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'إدارة اللاعبين والمتجر والإعدادات'
                  : 'Manage players, shop & settings',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AdminLoginScreen(),
                ),
              );
            },
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.cloud_upload, color: AppColors.primary),
            title: Text(languageProvider.isRTL ? 'إضافة الألغاز' : 'Seed Puzzles'),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'إضافة الألغاز التجريبية إلى قاعدة البيانات'
                  : 'Add seed puzzles to database',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AdminSeedScreen(),
                ),
              );
            },
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.delete, color: AppColors.error),
            title: Text(languageProvider.isRTL ? 'مسح البيانات' : 'Clear Data'),
            subtitle: Text(
              languageProvider.isRTL
                  ? 'مسح بيانات المستخدم والتقدم'
                  : 'Clear user data and progress',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showClearDataDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Warning'),
        content: Text(
          languageProvider.isRTL
              ? 'هل أنت متأكد؟ سيتم مسح جميع بياناتك!'
              : 'Are you sure? This will delete all your data!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(languageProvider.t('cancel')),
          ),
          TextButton(
            onPressed: () {
              // TODO: Clear data logic
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feature coming soon')),
              );
            },
            child: Text(
              languageProvider.isRTL ? 'مسح' : 'Clear',
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🚪 LOGOUT BUTTON
// ═══════════════════════════════════════════════════════════════

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton.icon(
        onPressed: () => _showLogoutDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error.withOpacity(0.1),
          foregroundColor: AppColors.error,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.error.withOpacity(0.3)),
          ),
        ),
        icon: const Icon(Icons.logout),
        label: Text(
          languageProvider.isRTL ? 'تسجيل الخروج' : 'Sign Out',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.logout, color: AppColors.error),
            const SizedBox(width: 8),
            Text(languageProvider.isRTL ? 'تسجيل الخروج' : 'Sign Out'),
          ],
        ),
        content: Text(
          languageProvider.isRTL
              ? 'هل أنت متأكد من تسجيل الخروج؟'
              : 'Are you sure you want to sign out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              languageProvider.isRTL ? 'إلغاء' : 'Cancel',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () async {
              Navigator.pop(context);
              
              // تسجيل الخروج
              await FirebaseService().signOut();
              
              // العودة لصفحة تسجيل الدخول
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
            child: Text(
              languageProvider.isRTL ? 'خروج' : 'Sign Out',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}