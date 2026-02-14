// lib/screens/admin/tabs/admin_settings_tab.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../services/config_service.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../settings/word_builder_settings_screen.dart';
import '../settings/anagram_settings_screen.dart';
import '../../../widgets/game_templates_widget.dart';
import '../../../providers/config_provider.dart';
import 'package:provider/provider.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ ADMIN SETTINGS TAB
// ═══════════════════════════════════════════════════════════════

class AdminSettingsTab extends StatefulWidget {
  const AdminSettingsTab({super.key});

  @override
  State<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends State<AdminSettingsTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  final ConfigService _configService = ConfigService();

  Map<String, dynamic>? _config;
  List<String> _adminEmails = [];
  bool _isLoading = true;
  int _puzzlesPerLevel = 3;
  int _bossPuzzlesPerLevel = 7;
  int _quickPlayBatchSize = 10;
  int _totalPuzzles = 0;

  // Difficulty time controllers
  final _easyTimeController = TextEditingController();
  final _mediumTimeController = TextEditingController();
  final _hardTimeController = TextEditingController();

  // Points controllers
  final _easyPointsController = TextEditingController();
  final _mediumPointsController = TextEditingController();
  final _hardPointsController = TextEditingController();

  // New admin email controller
  final _newAdminController = TextEditingController();

  // Speed Bonus Tiers controllers
  final List<TextEditingController> _tierControllers = List.generate(5, (_) => TextEditingController());

  // FCM Server Key controller
  final _fcmKeyController = TextEditingController();
  bool _fcmKeyObscured = true;
  Map<String, dynamic>? _fcmStatus;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  @override
  void dispose() {
    _easyTimeController.dispose();
    _mediumTimeController.dispose();
    _hardTimeController.dispose();
    _easyPointsController.dispose();
    _mediumPointsController.dispose();
    _hardPointsController.dispose();
    _newAdminController.dispose();
    _fcmKeyController.dispose();
    for (var controller in _tierControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadConfig() async {
    setState(() => _isLoading = true);

    final config = await _adminService.getGameConfig();

    if (mounted && config != null) {
      final difficultySettings = config['game_settings']?['difficulty'] ?? {};
      final pointsSettings = config['game_settings']?['points'] ?? {};

      _easyTimeController.text = '${difficultySettings['easy']?['time_limit'] ?? 120}';
      _mediumTimeController.text = '${difficultySettings['medium']?['time_limit'] ?? 90}';
      _hardTimeController.text = '${difficultySettings['hard']?['time_limit'] ?? 60}';

      _easyPointsController.text = '${pointsSettings['easy'] ?? 10}';
      _mediumPointsController.text = '${pointsSettings['medium'] ?? 20}';
      _hardPointsController.text = '${pointsSettings['hard'] ?? 30}';

      final tiers = config['game_settings']?['speed_bonus_tiers'] as List<dynamic>? ?? [100, 75, 50, 25, 10];
      for (int i = 0; i < _tierControllers.length; i++) {
        _tierControllers[i].text = '${tiers.length > i ? tiers[i] : 0}';
      }

      final totalPuzzles = await _adminService.getTotalPuzzlesCount();

      setState(() {
        _config = config;
        _puzzlesPerLevel = config['game_settings']?['puzzles_per_level'] ?? 3;
        _bossPuzzlesPerLevel = config['game_settings']?['boss_puzzles_per_level'] ?? 7;
        _quickPlayBatchSize = config['game_settings']?['quick_play_batch_size'] ?? 10;
        _totalPuzzles = totalPuzzles;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }

    // Load admin emails
    // This would need to be fetched from the admin service

    // Load FCM key (partial for security)
    _loadFcmKeyStatus();
  }

  Future<void> _loadFcmKeyStatus() async {
    final status = await _adminService.getFcmStatus();
    if (mounted) {
      setState(() => _fcmStatus = status);
    }
  }

  Future<void> _saveFcmKey() async {
    final key = _fcmKeyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال المفتاح'),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    final success = await _adminService.saveFcmServerKey(key);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? '✅ تم حفظ المفتاح بنجاح' : '❌ فشل حفظ المفتاح',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: success ? AdminColors.success : AdminColors.error,
        ),
      );

      if (success) {
        _fcmKeyController.clear();
        _loadFcmKeyStatus(); // Refresh status
      }
    }
  }

  Future<void> _pasteJsonConfig() async {
    final jsonController = TextEditingController();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.upload_file, color: AdminColors.accent),
            const SizedBox(width: 12),
            Text(
              'لصق Service Account JSON',
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          height: 300,
          child: TextField(
            controller: jsonController,
            maxLines: null,
            expands: true,
            style: GoogleFonts.sourceCodePro(color: AdminColors.textPrimary, fontSize: 11),
            decoration: InputDecoration(
              hintText: '{\n  "type": "service_account",\n  "project_id": "...",\n  ...\n}',
              hintStyle: GoogleFonts.sourceCodePro(
                color: AdminColors.textSecondary.withOpacity(0.5),
                fontSize: 11,
              ),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('إلغاء', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (jsonController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('يرجى لصق محتوى JSON'),
                    backgroundColor: AdminColors.error,
                  ),
                );
                return;
              }

              try {
                final json = jsonDecode(jsonController.text) as Map<String, dynamic>;
                
                // Validate JSON structure
                if (!json.containsKey('project_id') || !json.containsKey('private_key')) {
                  throw Exception('Invalid service account JSON');
                }

                final success = await _adminService.saveFcmServiceAccount(json);
                
                if (context.mounted) {
                  Navigator.pop(context, success);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('JSON غير صالح: $e'),
                      backgroundColor: AdminColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.accent),
            child: Text('حفظ', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ تم حفظ Service Account بنجاح',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AdminColors.success,
        ),
      );
      _loadFcmKeyStatus(); // Refresh status
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🎮 Game Modes & Templates Section (NEW)
          _buildGameModesSection(context),
          
          const SizedBox(height: 24),
          const Divider(color: AdminColors.divider),
          const SizedBox(height: 24),

          // Difficulty Settings
          AdminInfoCard(
            title: '⏱️ ${context.l10n.timeSettings}',
            child: Column(
              children: [
                _SettingRow(
                  icon: Icons.speed,
                  label: context.l10n.easy,
                  color: AdminColors.success,
                  controller: _easyTimeController,
                  suffix: context.l10n.second,
                ),
                const SizedBox(height: 16),
                _SettingRow(
                  icon: Icons.speed,
                  label: context.l10n.medium,
                  color: AdminColors.warning,
                  controller: _mediumTimeController,
                  suffix: context.l10n.second,
                ),
                const SizedBox(height: 16),
                _SettingRow(
                  icon: Icons.speed,
                  label: context.l10n.hard,
                  color: AdminColors.error,
                  controller: _hardTimeController,
                  suffix: context.l10n.second,
                ),
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 24),

          // Game Rules Settings
          AdminInfoCard(
            title: '🎮 ${context.isArabic ? 'قواعد اللعبة' : 'Game Rules'}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${context.isArabic ? 'عدد الألغاز لكل مستوى' : 'Puzzles Per Level'}: $_puzzlesPerLevel',
                      style: GoogleFonts.cairo(
                        color: AdminColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.extension, color: AdminColors.accent),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _puzzlesPerLevel.toDouble(),
                  min: 1,
                  max: 40,
                  divisions: 39,
                  activeColor: AdminColors.accent,
                  inactiveColor: AdminColors.surfaceLight,
                  onChanged: (value) {
                    setState(() {
                      _puzzlesPerLevel = value.toInt();
                    });
                  },
                ),
                Text(
                  context.isArabic 
                    ? 'يحدد هذا عدد "الموجات" أو الألغاز التي يجب على اللاعب حلها لإنهاء مستوى واحد في الخريطة.'
                    : 'This determines how many "waves" or puzzles a player must solve to finish one level on the map.',
                  style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.textSecondary),
                ),

                const SizedBox(height: 16),
                const Divider(color: AdminColors.divider),
                const SizedBox(height: 16),

                // 👹 Boss Puzzles Per Level
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${context.isArabic ? 'عدد ألغاز مستوى الـ Boss' : 'Boss Puzzles Per Level'}: $_bossPuzzlesPerLevel',
                      style: GoogleFonts.cairo(
                        color: AdminColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.stars_rounded, color: AdminColors.warning),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _bossPuzzlesPerLevel.toDouble(),
                  min: 1,
                  max: 40,
                  divisions: 39,
                  activeColor: AdminColors.warning,
                  inactiveColor: AdminColors.surfaceLight,
                  onChanged: (value) {
                    setState(() {
                      _bossPuzzlesPerLevel = value.toInt();
                    });
                  },
                ),
                Text(
                  context.isArabic 
                    ? 'يحدد هذا عدد الألغاز في مستويات الـ Boss (كل مستوى رقم 10، 20، إلخ).'
                    : 'This determines how many puzzles in Boss levels (every 10th, 20th, etc. level).',
                  style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.textSecondary),
                ),

                const SizedBox(height: 16),
                const Divider(color: AdminColors.divider),
                const SizedBox(height: 16),

                // 🚀 Quick Play Batch Size
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${context.isArabic ? 'عدد ألغاز اللعب السريع' : 'Quick Play Batch Size'}: $_quickPlayBatchSize',
                      style: GoogleFonts.cairo(
                        color: AdminColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.flash_on_rounded, color: AdminColors.warning),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _quickPlayBatchSize.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  activeColor: AdminColors.warning,
                  inactiveColor: AdminColors.surfaceLight,
                  onChanged: (value) {
                    setState(() {
                      _quickPlayBatchSize = value.toInt();
                    });
                  },
                ),
                Text(
                  context.isArabic 
                    ? 'عدد الألغاز التي يتم تحميلها في جلسة "اللعب السريع" قبل إظهار شاشة النتيجة النهائية.'
                    : 'Number of puzzles loaded in a "Quick Play" session before showing final score.',
                  style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.textSecondary),
                ),
                
                const SizedBox(height: 16),
                
                // 📊 Real-time Level Calculation Breakdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AdminColors.surfaceLight,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AdminColors.accent.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      _buildCalculationRow(
                        icon: Icons.inventory_2_rounded,
                        label: context.isArabic ? 'إجمالي الألغاز في القاعدة' : 'Total Puzzles in DB',
                        value: '$_totalPuzzles',
                        color: AdminColors.textPrimary,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Divider(color: AdminColors.divider, height: 1),
                      ),
                      _buildCalculationRow(
                        icon: Icons.map_rounded,
                        label: context.isArabic ? 'إجمالي المستويات المتوقعة' : 'Expected Total Levels',
                        value: '${_calculateEstimatedLevels()}',
                        color: AdminColors.accent,
                        isBold: true,
                      ),
                      
                      if (_totalPuzzles % _puzzlesPerLevel != 0) ...[
                         const SizedBox(height: 8),
                         Row(
                           children: [
                             const Icon(Icons.info_outline, color: AdminColors.warning, size: 14),
                             const SizedBox(width: 6),
                             Expanded(
                               child: Text(
                                 context.isArabic 
                                   ? 'سيتبقى ${_totalPuzzles % _puzzlesPerLevel} ألغاز لن تُستخدم في مستويات كاملة.'
                                   : 'There will be ${_totalPuzzles % _puzzlesPerLevel} puzzles leftover.',
                                 style: GoogleFonts.cairo(fontSize: 10, color: AdminColors.warning),
                               ),
                             ),
                           ],
                         ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 50.ms),

          const SizedBox(height: 24),

          // Points Settings
          AdminInfoCard(
            title: '🏆 ${context.l10n.pointsSettingsTitle}',
            child: Column(
              children: [
                _SettingRow(
                  icon: Icons.star,
                  label: context.l10n.easy,
                  color: AdminColors.success,
                  controller: _easyPointsController,
                  suffix: context.l10n.point,
                ),
                const SizedBox(height: 16),
                _SettingRow(
                  icon: Icons.star,
                  label: context.l10n.medium,
                  color: AdminColors.warning,
                  controller: _mediumPointsController,
                  suffix: context.l10n.point,
                ),
                const SizedBox(height: 16),
                _SettingRow(
                  icon: Icons.star,
                  label: context.l10n.hard,
                  color: AdminColors.error,
                  controller: _hardPointsController,
                  suffix: context.l10n.point,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 24),

          // 🚀 Global Speed Bonus Tiers
          AdminInfoCard(
            title: '⏱️ ${context.isArabic ? 'شرائح مكافأة السرعة (عالمي)' : 'Speed Bonus Tiers (Global)'}',
            child: Column(
              children: [
                _buildTierRow(0, 'Tier 1 (0-20% Time Used)', context.isArabic ? 'الشريحة 1 (0-20% من الوقت)' : null),
                const SizedBox(height: 12),
                _buildTierRow(1, 'Tier 2 (20-40% Time Used)', context.isArabic ? 'الشريحة 2 (20-40% من الوقت)' : null),
                const SizedBox(height: 12),
                _buildTierRow(2, 'Tier 3 (40-60% Time Used)', context.isArabic ? 'الشريحة 3 (40-60% من الوقت)' : null),
                const SizedBox(height: 12),
                _buildTierRow(3, 'Tier 4 (60-80% Time Used)', context.isArabic ? 'الشريحة 4 (60-80% من الوقت)' : null),
                const SizedBox(height: 12),
                _buildTierRow(4, 'Tier 5 (80-100% Time Used)', context.isArabic ? 'الشريحة 5 (80-100% من الوقت)' : null),
                
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                     context.isArabic 
                      ? 'ملاحظة: النسبة المئوية من النقاط الأساسية (مثلاً: 100 تعني مكافأة تعادل 100% من النقاط الأساسية).'
                      : 'Note: Percentage of base points (e.g., 100 means bonus equal to 100% of base points).',
                    style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.info),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: 24),

          // FCM Server Key Settings
          AdminInfoCard(
            title: '🔔 ${context.l10n.fcmSettings}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status indicator
                if (_fcmStatus != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: (_fcmStatus!['configured'] == true)
                          ? AdminColors.success.withOpacity(0.1)
                          : AdminColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (_fcmStatus!['configured'] == true)
                            ? AdminColors.success.withOpacity(0.3)
                            : AdminColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          (_fcmStatus!['configured'] == true)
                              ? Icons.check_circle
                              : Icons.warning,
                          color: (_fcmStatus!['configured'] == true)
                              ? AdminColors.success
                              : AdminColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _fcmStatus!['message'] ?? 'جاري التحقق...',
                            style: GoogleFonts.cairo(
                              fontSize: 12,
                              color: (_fcmStatus!['configured'] == true)
                                  ? AdminColors.success
                                  : AdminColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Text(
                  'مفتاح الخادم مطلوب لإرسال الإشعارات من التطبيق.\n'
                  'احصل عليه من: Firebase Console > Project Settings > Cloud Messaging',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _fcmKeyController,
                        obscureText: _fcmKeyObscured,
                        style: GoogleFonts.cairo(color: AdminColors.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'FCM Server Key (Legacy)',
                          labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                          hintText: 'AAAA... أو الصق المفتاح هنا',
                          hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary.withOpacity(0.5)),
                          filled: true,
                          fillColor: AdminColors.surfaceLight,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: const Icon(Icons.key, color: AdminColors.warning),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _fcmKeyObscured ? Icons.visibility : Icons.visibility_off,
                              color: AdminColors.textSecondary,
                            ),
                            onPressed: () => setState(() => _fcmKeyObscured = !_fcmKeyObscured),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _saveFcmKey,
                      icon: const Icon(Icons.save),
                      label: Text('حفظ', style: GoogleFonts.cairo()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // JSON Upload section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AdminColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.upload_file, color: AdminColors.accent),
                          const SizedBox(width: 8),
                          Text(
                            'أو استخدم Service Account JSON',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              color: AdminColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'الصق محتوى ملف JSON هنا (للـ FCM V1 API):',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _pasteJsonConfig,
                        icon: const Icon(Icons.content_paste),
                        label: Text('لصق JSON', style: GoogleFonts.cairo()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminColors.accent,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AdminColors.info.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AdminColors.info, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ملاحظة: FCM V1 API يتطلب Cloud Functions للإرسال الفعلي.\n'
                          'للإرسال المباشر من التطبيق، استخدم Legacy Server Key.',
                          style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.info),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: 24),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: GradientButton(
              text: context.l10n.saveSettings,
              icon: Icons.save,
              gradient: AdminColors.primaryGradient,
              onPressed: _saveSettings,
            ),
          ),

          const SizedBox(height: 32),

          // Admin Management
          AdminInfoCard(
            title: '👑 ${context.l10n.adminManagement}',
            child: Column(
              children: [
                // Add new admin
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newAdminController,
                        style: GoogleFonts.cairo(color: AdminColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: context.l10n.newAdminEmail,
                          hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                          filled: true,
                          fillColor: AdminColors.surfaceLight,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GradientButton(
                      text: context.l10n.add,
                      icon: Icons.person_add,
                      gradient: AdminColors.successGradient,
                      width: 120,
                      onPressed: _addAdmin,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Admin list hint
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AdminColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.info.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AdminColors.info),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.isArabic
                            ? 'لإدارة المشرفين، تحقق من Firestore > config > admins'
                            : 'To manage admins, check Firestore > config > admins',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 24),

          // Danger Zone
          AdminInfoCard(
            title: '⚠️ ${context.l10n.dangerZone}',
            child: Column(
              children: [
                _DangerButton(
                  icon: Icons.refresh,
                  label: context.l10n.resetSettings,
                  subtitle: context.l10n.resetSettingsDesc,
                  onTap: () => _resetSettings(),
                ),
                const SizedBox(height: 12),
                _DangerButton(
                  icon: Icons.cleaning_services,
                  label: context.l10n.cleanupPuzzles,
                  subtitle: context.l10n.cleanupPuzzlesDesc,
                  onTap: () => _cleanupPuzzles(),
                ),
                const SizedBox(height: 12),
                _DangerButton(
                  icon: Icons.delete_sweep,
                  label: context.l10n.cleanupAuditLogs,
                  subtitle: context.l10n.cleanupAuditLogsDesc,
                  onTap: () => _cleanupAuditLogs(),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    final isArabic = context.isArabic;
    
    final success = await _adminService.updateGameConfigWithLog(
      {
        'game_settings.difficulty.easy.time_limit':
            int.tryParse(_easyTimeController.text),
        'game_settings.difficulty.medium.time_limit':
            int.tryParse(_mediumTimeController.text),
        'game_settings.difficulty.hard.time_limit':
            int.tryParse(_hardTimeController.text),
        'game_settings.points.easy': int.tryParse(_easyPointsController.text),
        'game_settings.points.medium': int.tryParse(_mediumPointsController.text),
        'game_settings.points.hard': int.tryParse(_hardPointsController.text),
        'game_settings.speed_bonus_tiers': _tierControllers.map((c) => int.tryParse(c.text) ?? 0).toList(),
        'game_settings.puzzles_per_level': _puzzlesPerLevel,
        'game_settings.boss_puzzles_per_level': _bossPuzzlesPerLevel,
        'game_settings.quick_play_batch_size': _quickPlayBatchSize,
      },
      isArabic ? 'تحديث إعدادات الصعوبة والنقاط (puzzles: $_puzzlesPerLevel)' : 'Updated difficulty and points settings (puzzles: $_puzzlesPerLevel)',
    );
    print('💾 ADMIN SAVE - puzzles_per_level: $_puzzlesPerLevel');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
            ? context.l10n.settingsSaved 
            : context.l10n.settingsFailed),
          backgroundColor: success ? AdminColors.success : AdminColors.error,
        ),
      );

      if (success) {
        // Force refresh the global config provider
        Provider.of<ConfigProvider>(context, listen: false).refreshConfig();
      }
    }
  }

  Future<void> _addAdmin() async {
    if (_newAdminController.text.isEmpty) return;

    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'إضافة مشرف',
      message: 'هل تريد إضافة "${_newAdminController.text}" كمشرف؟',
      confirmText: 'إضافة',
      confirmColor: AdminColors.success,
      icon: Icons.person_add,
    );

    if (confirmed && mounted) {
      // TODO: Add admin via service
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إضافة المشرف'),
          backgroundColor: AdminColors.success,
        ),
      );
      _newAdminController.clear();
    }
  }

  Widget _buildCalculationRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: GoogleFonts.cairo(
            color: AdminColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.cairo(
            color: color,
            fontSize: 18,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
      ],
    );
  }

  int _calculateEstimatedLevels() {
    if (_totalPuzzles <= 0) return 0;
    
    int remaining = _totalPuzzles;
    int count = 0;
    
    while (remaining >= _puzzlesPerLevel) {
      count++;
      // Every 10th level is a boss level
      int puzzlesNeeded = (count % 10 == 0) ? _bossPuzzlesPerLevel : _puzzlesPerLevel;
      
      if (remaining >= puzzlesNeeded) {
        remaining -= puzzlesNeeded;
      } else {
        count--; // Can't complete this level
        break;
      }
    }
    
    return count;
  }

  Future<void> _resetSettings() async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'إعادة تعيين الإعدادات',
      message: 'سيتم إرجاع جميع الإعدادات للقيم الافتراضية. هل أنت متأكد؟',
      confirmText: 'إعادة تعيين',
      confirmColor: AdminColors.error,
      icon: Icons.refresh,
    );

    if (confirmed && mounted) {
      // TODO: Reset settings
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قريباً...')),
      );
    }
  }

  Future<void> _cleanupPuzzles() async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'تنظيف الألغاز',
      message: 'سيتم حذف جميع الألغاز المعطلة نهائياً. هذا الإجراء لا يمكن التراجع عنه.',
      confirmText: 'حذف',
      confirmColor: AdminColors.error,
      icon: Icons.cleaning_services,
    );

    if (confirmed && mounted) {
      // TODO: Cleanup puzzles
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قريباً...')),
      );
    }
  }

  Future<void> _cleanupAuditLogs() async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'مسح السجلات',
      message: 'سيتم حذف سجلات التدقيق الأقدم من 30 يوم. هذا الإجراء لا يمكن التراجع عنه.',
      confirmText: 'حذف',
      confirmColor: AdminColors.error,
      icon: Icons.delete_sweep,
    );

    if (confirmed && mounted) {
      // TODO: Cleanup audit logs
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قريباً...')),
      );
    }
  }


  Widget _buildGameModesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GameTemplatesWidget(
          onTemplateApplied: () async {
            await _loadConfig(); // Refresh config after template application
          },
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _GameModeButton(
                title: context.l10n.anagramSettings, 
                icon: Icons.text_fields,
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const AnagramSettingsScreen())
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _GameModeButton(
                title: context.l10n.wordBuilderSettings, 
                icon: Icons.grid_view,
                color: AdminColors.primary,
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (_) => const WordBuilderSettingsScreen())
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTierRow(int index, String label, String? labelAr) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            labelAr ?? label,
            style: GoogleFonts.cairo(color: AdminColors.textPrimary, fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: TextField(
            controller: _tierControllers[index],
            keyboardType: TextInputType.number,
            style: GoogleFonts.cairo(color: AdminColors.textPrimary),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              suffixText: '%',
              suffixStyle: const TextStyle(color: AdminColors.textSecondary),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GameModeButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GameModeButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: color.withOpacity(0.2), // Increased opacity
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.8), width: 1.5), // Stronger border
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2), // Lighter background for icon
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 28), // White icon for better contrast
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                title,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15, // Larger font
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final TextEditingController controller;
  final String suffix;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.controller,
    required this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surfaceLight.withOpacity(0.4), // Subtle, glass-like background
        borderRadius: BorderRadius.circular(20), // Softer corners
        border: Border.all(
          color: Colors.white.withOpacity(0.08), // Very subtle shimmer border
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2), // Soft shadow for depth
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 80,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              cursorColor: color,
              decoration: InputDecoration(
                filled: true,
                fillColor: AdminColors.background.withOpacity(0.5), // Darker inset for input
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.withOpacity(0.5), width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            suffix,
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _DangerButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AdminColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.error.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AdminColors.error),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.cairo(
                      color: AdminColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left,
              color: AdminColors.error,
            ),
          ],
        ),
      ),
    );
  }
}
