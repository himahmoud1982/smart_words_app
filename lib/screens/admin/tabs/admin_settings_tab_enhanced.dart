// lib/screens/admin/tabs/admin_settings_tab_enhanced.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../widgets/game_mode_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../../models/game_mode_settings_model.dart';

// ═══════════════════════════════════════════════════════════════
// ⚙️ ENHANCED ADMIN SETTINGS TAB
// ═══════════════════════════════════════════════════════════════

class AdminSettingsTabEnhanced extends StatefulWidget {
  const AdminSettingsTabEnhanced({super.key});

  @override
  State<AdminSettingsTabEnhanced> createState() => _AdminSettingsTabEnhancedState();
}

class _AdminSettingsTabEnhancedState extends State<AdminSettingsTabEnhanced> {
  final EnhancedAdminService _adminService = EnhancedAdminService();

  // Loading State
  bool _isLoading = true;
  String? _loadingMessage;

  // Configuration Data
  Map<String, dynamic>? _gameConfig;
  GameModeSettings? _anagramSettings;
  GameModeSettings? _wordBuilderSettings;
  int _puzzlesPerLevel = 3;
  
  // Difficulty Controllers
  final _easyTimeController = TextEditingController();
  final _mediumTimeController = TextEditingController();
  final _hardTimeController = TextEditingController();

  // Points Controllers
  final _easyPointsController = TextEditingController();
  final _mediumPointsController = TextEditingController();
  final _hardPointsController = TextEditingController();
  final _dcAttemptsController = TextEditingController();

  // Admin Management
  final _newAdminController = TextEditingController();

  // FCM Settings
  final _fcmKeyController = TextEditingController();
  bool _fcmKeyObscured = true;
  Map<String, dynamic>? _fcmStatus;

  // Templates
  final List<SettingsTemplate> _templates = SettingsTemplate.predefinedTemplates;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  @override
  void dispose() {
    _easyTimeController.dispose();
    _mediumTimeController.dispose();
    _hardTimeController.dispose();
    _easyPointsController.dispose();
    _mediumPointsController.dispose();
    _hardPointsController.dispose();
    _dcAttemptsController.dispose();
    _newAdminController.dispose();
    _fcmKeyController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _loadingMessage = 'Loading configuration...';
    });

    try {
      // 1. Load Game Config (Difficulty & Points)
      final config = await _adminService.getGameConfig();
      if (config != null) {
        _gameConfig = config;
        _populateConfigControllers(config);
      }

      // 2. Load Game Mode Settings
      final anagramMap = await _adminService.getGameModeSettings('anagram');
      _anagramSettings = anagramMap != null 
          ? GameModeSettings.fromMap(anagramMap) 
          : GameModeSettings(
              type: 'anagram', 
              settings: AnagramSettings().toMap()
            );

      final wordBuilderMap = await _adminService.getGameModeSettings('word_builder');
      _wordBuilderSettings = wordBuilderMap != null 
          ? GameModeSettings.fromMap(wordBuilderMap) 
          : GameModeSettings(
              type: 'word_builder', 
              settings: WordBuilderSettings().toMap()
            );

      // 3. Load FCM Status
      final fcmStatus = await _adminService.getFcmStatus();
      _fcmStatus = fcmStatus;

      setState(() => _isLoading = false);
    } catch (e) {
      print('Error loading settings: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading settings: $e'), backgroundColor: AdminColors.error),
        );
      }
    }
  }

  void _populateConfigControllers(Map<String, dynamic> config) {
    final difficultySettings = config['game_settings']?['difficulty_settings'] ?? {};

    _easyTimeController.text = '${difficultySettings['easy']?['time_limit'] ?? 120}';
    _mediumTimeController.text = '${difficultySettings['medium']?['time_limit'] ?? 90}';
    _hardTimeController.text = '${difficultySettings['hard']?['time_limit'] ?? 60}';

    _easyPointsController.text = '${difficultySettings['easy']?['points'] ?? 10}';
    _mediumPointsController.text = '${difficultySettings['medium']?['points'] ?? 20}';
    _hardPointsController.text = '${difficultySettings['hard']?['points'] ?? 30}';
    _dcAttemptsController.text = '${config['game_settings']?['game_rules']?['daily_challenge_attempts'] ?? 5}';
    _puzzlesPerLevel = config['game_settings']?['puzzles_per_level'] ?? 3;
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎮 GAME MODES LOGIC
  // ═══════════════════════════════════════════════════════════════

  Future<void> _saveAnagramSettings() async {
    if (_anagramSettings == null) return;
    
    await _adminService.updateGameModeSettings(
      'anagram', 
      _anagramSettings!.toMap(), 
      context.isArabic ? 'تحديث إعدادات ترتيب الأحرف' : 'Update Anagram Settings'
    );
    
    if (mounted) _showSuccessSnackBar();
  }

  Future<void> _saveWordBuilderSettings() async {
    if (_wordBuilderSettings == null) return;

    await _adminService.updateGameModeSettings(
      'word_builder',
      _wordBuilderSettings!.toMap(),
      context.isArabic ? 'تحديث إعدادات بناء الكلمات' : 'Update Word Builder Settings'
    );

    if (mounted) _showSuccessSnackBar();
  }

  // ═══════════════════════════════════════════════════════════════
  // 💾 GENERAL SETTINGS LOGIC
  // ═══════════════════════════════════════════════════════════════

  Future<void> _saveGeneralSettings() async {
    final isArabic = context.isArabic;
    
    final success = await _adminService.updateGameConfigWithLog(
      {
        'game_settings.difficulty_settings.easy.time_limit': int.tryParse(_easyTimeController.text),
        'game_settings.difficulty_settings.medium.time_limit': int.tryParse(_mediumTimeController.text),
        'game_settings.difficulty_settings.hard.time_limit': int.tryParse(_hardTimeController.text),
        'game_settings.difficulty_settings.easy.points': int.tryParse(_easyPointsController.text),
        'game_settings.difficulty_settings.medium.points': int.tryParse(_mediumPointsController.text),
        'game_settings.difficulty_settings.hard.points': int.tryParse(_hardPointsController.text),
        'game_settings.game_rules.daily_challenge_attempts': int.tryParse(_dcAttemptsController.text),
        'game_settings.puzzles_per_level': _puzzlesPerLevel,
      },
      isArabic ? 'تحديث إعدادات الصعوبة والنقاط' : 'Updated difficulty and points settings',
    );

    if (mounted) {
      if (success) _showSuccessSnackBar();
      else _showErrorSnackBar();
    }
  }

  Future<void> _saveFcmKey() async {
    final key = _fcmKeyController.text.trim();
    if (key.isEmpty) return;

    final success = await _adminService.saveFcmServerKey(key);
    if (mounted) {
      if (success) {
        _showSuccessSnackBar(message: context.l10n.keySaved);
        _fcmKeyController.clear();
        _loadFcmKeyStatus();
      } else {
        _showErrorSnackBar(message: context.l10n.keyFailed);
      }
    }
  }

  Future<void> _loadFcmKeyStatus() async {
    final status = await _adminService.getFcmStatus();
    if (mounted) setState(() => _fcmStatus = status);
  }

  Future<void> _pasteJsonConfig() async {
    final jsonController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Text('Service Account JSON', style: GoogleFonts.cairo(color: Colors.white)),
        content: SizedBox(
          width: 500,
          height: 300,
          child: TextField(
            controller: jsonController,
            maxLines: null,
            expands: true,
            decoration: const InputDecoration(
              filled: true,
              fillColor: AdminColors.surfaceLight,
              hintText: '{ ... }',
            ),
            style: GoogleFonts.sourceCodePro(color: Colors.white),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel, style: const TextStyle(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final json = jsonDecode(jsonController.text);
                await _adminService.saveFcmServiceAccount(json);
                if (context.mounted) Navigator.pop(context, true);
              } catch (e) {
                // Error handling
              }
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      _showSuccessSnackBar();
      _loadFcmKeyStatus();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🔨 ACTIONS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _addAdmin() async {
    if (_newAdminController.text.isEmpty) return;
    // Implementation placeholder - same as original
    _showSuccessSnackBar(message: 'Admin added (simulation)');
    _newAdminController.clear();
  }

  Future<void> _applyTemplate(SettingsTemplate template) async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: context.l10n.applyTemplate,
      message: '${context.l10n.applyTemplate} "${context.isArabic ? template.nameAr : template.name}"?',
      confirmText: context.l10n.confirm,
      icon: Icons.copy_all,
    );

    if (confirmed && mounted) {
      setState(() => _isLoading = true);
      
      final success = await _adminService.applySettingsTemplate(
        template.id, 
        'Applied template: ${template.name}'
      );

      if (success && mounted) {
        await _loadAllData(); // Reload all data to reflect changes
        _showSuccessSnackBar(message: 'Template applied successfully');
      } else if (mounted) {
        _showErrorSnackBar();
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSuccessSnackBar({String? message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? context.l10n.settingsSaved),
        backgroundColor: AdminColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar({String? message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? context.l10n.settingsFailed),
        backgroundColor: AdminColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎨 UI BUILDER
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AdminColors.primary),
            const SizedBox(height: 16),
            Text(
              _loadingMessage ?? 'Loading...',
              style: GoogleFonts.cairo(color: AdminColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Templates Section (Quick Start)
          _buildTemplatesSection(),
          const SizedBox(height: 32),

          // 2. Game Modes Section (The main request)
          Text(
            '🎮 ${context.l10n.gameModes}',
            style: GoogleFonts.cairo(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ).animate().fadeIn().slideX(),
          const SizedBox(height: 16),
          
          _buildAnagramCard(),
          _buildWordBuilderCard(),
          const SizedBox(height: 32),

          // 3. Game Rules
          _buildGameRulesCard(),
          const SizedBox(height: 32),

          // 4. General Settings (Difficulty & Points)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildDifficultyCard()),
              const SizedBox(width: 24),
              Expanded(child: _buildPointsCard()),
            ],
          ),

          const SizedBox(height: 32),

          // 4. FCM & Admin
          _buildFcmCard(),
          const SizedBox(height: 32),
          _buildAdminManagementCard(),
          const SizedBox(height: 32),
          
          // 5. Danger Zone
          _buildDangerZoneCard(),
        ],
      ),
    );
  }

  Widget _buildTemplatesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📋 ${context.l10n.templates}',
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _templates.length,
            separatorBuilder: (c, i) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final template = _templates[index];
              return _buildTemplateCard(template);
            },
          ),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildTemplateCard(SettingsTemplate template) {
    final isArabic = context.isArabic;
    return InkWell(
      onTap: () => _applyTemplate(template),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AdminColors.primary.withOpacity(0.2),
              AdminColors.primary.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AdminColors.primary.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(Icons.style, color: AdminColors.accent, size: 20),
                const SizedBox(width: 8),
                Text(
                  isArabic ? template.nameAr : template.name,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isArabic ? template.descriptionAr : template.description,
              style: GoogleFonts.cairo(
                color: AdminColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AdminColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                context.l10n.applyTemplate,
                style: GoogleFonts.cairo(
                  color: AdminColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnagramCard() {
    if (_anagramSettings == null) return const SizedBox();
    
    final settings = AnagramSettings.fromMap(_anagramSettings!.settings);

    return GameModeCard(
      title: context.l10n.anagramSettings,
      icon: Icons.sort_by_alpha,
      color: Colors.orange,
      isEnabled: _anagramSettings!.isEnabled,
      onEnabledChanged: (val) {
        setState(() {
          _anagramSettings = _anagramSettings!.copyWith(isEnabled: val);
        });
        _saveAnagramSettings();
      },
      settingsContent: Column(
        children: [
          SettingSlider(
            label: context.l10n.minWordLength,
            value: settings.minWordLength.toDouble(),
            min: 3,
            max: 10,
            divisions: 7,
            onChanged: (val) {
              setState(() {
                _anagramSettings = _anagramSettings!.copyWith(
                  settings: settings.copyWith(minWordLength: val.toInt()).toMap()
                );
              });
            },
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          SettingSlider(
            label: context.l10n.maxWordLength,
            value: settings.maxWordLength.toDouble(),
            min: 5,
            max: 15,
            divisions: 10,
            onChanged: (val) {
               setState(() {
                _anagramSettings = _anagramSettings!.copyWith(
                  settings: settings.copyWith(maxWordLength: val.toInt()).toMap()
                );
              });
            },
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          SettingToggle(
            label: context.l10n.allowHints,
            value: settings.allowHints,
            onChanged: (val) {
               setState(() {
                _anagramSettings = _anagramSettings!.copyWith(
                  settings: settings.copyWith(allowHints: val).toMap()
                );
              });
            },
            color: Colors.orange,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveAnagramSettings,
              icon: const Icon(Icons.save),
              label: Text(context.l10n.save),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildWordBuilderCard() {
    if (_wordBuilderSettings == null) return const SizedBox();
    
    final settings = WordBuilderSettings.fromMap(_wordBuilderSettings!.settings);

    return GameModeCard(
      title: context.l10n.wordBuilderSettings,
      icon: Icons.grid_view,
      color: Colors.purple,
      isEnabled: _wordBuilderSettings!.isEnabled,
      onEnabledChanged: (val) {
        setState(() {
          _wordBuilderSettings = _wordBuilderSettings!.copyWith(isEnabled: val);
        });
        _saveWordBuilderSettings();
      },
      settingsContent: Column(
        children: [
          GridSizeSelector(
            selectedSize: settings.gridSize,
            onChanged: (val) {
              setState(() {
                _wordBuilderSettings = _wordBuilderSettings!.copyWith(
                  settings: settings.copyWith(gridSize: val).toMap()
                );
              });
            },
            color: Colors.purple,
          ),
          const SizedBox(height: 24),
          SettingSlider(
            label: context.l10n.minWords,
            value: settings.minWords.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (val) {
              setState(() {
                _wordBuilderSettings = _wordBuilderSettings!.copyWith(
                  settings: settings.copyWith(minWords: val.toInt()).toMap()
                );
              });
            },
            color: Colors.purple,
          ),
          const SizedBox(height: 16),
          SettingToggle(
            label: context.l10n.allowDiagonal,
            value: settings.allowDiagonal,
            onChanged: (val) {
               setState(() {
                _wordBuilderSettings = _wordBuilderSettings!.copyWith(
                  settings: settings.copyWith(allowDiagonal: val).toMap()
                );
              });
            },
            color: Colors.purple,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveWordBuilderSettings,
              icon: const Icon(Icons.save),
              label: Text(context.l10n.save),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  // Helper Wrappers for existing Cards to fit improved layout
  
  Widget _buildDifficultyCard() {
    return AdminInfoCard(
      title: '⏱️ ${context.l10n.timeSettings}',
      child: Column(
        children: [
          _buildCompactSettingRow(context.l10n.easy, _easyTimeController, AdminColors.success),
          const SizedBox(height: 12),
          _buildCompactSettingRow(context.l10n.medium, _mediumTimeController, AdminColors.warning),
          const SizedBox(height: 12),
          _buildCompactSettingRow(context.l10n.hard, _hardTimeController, AdminColors.error),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveGeneralSettings,
              icon: const Icon(Icons.save, size: 18),
              label: Text(context.l10n.save, style: const TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPointsCard() {
    return AdminInfoCard(
      title: '🏆 ${context.l10n.pointsSettingsTitle}',
      child: Column(
        children: [
          _buildCompactSettingRow(context.l10n.easy, _easyPointsController, AdminColors.success),
          const SizedBox(height: 12),
          _buildCompactSettingRow(context.l10n.medium, _mediumPointsController, AdminColors.warning),
          const SizedBox(height: 12),
          _buildCompactSettingRow(context.l10n.hard, _hardPointsController, AdminColors.error),
          const SizedBox(height: 12),
          const Divider(color: AdminColors.divider),
          const SizedBox(height: 12),
          _buildCompactSettingRow(
            context.isArabic ? 'محاولات التحدي اليومي' : 'Daily Challenge Attempts',
            _dcAttemptsController,
            AdminColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactSettingRow(String label, TextEditingController controller, Color color) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: GoogleFonts.cairo(color: Colors.white, fontSize: 13)),
        ),
        SizedBox(
          width: 60,
          child: TextField(
            controller: controller,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFcmCard() {
     // Reusing logic from original but with better UI
    return AdminInfoCard(
      title: '🔔 ${context.l10n.fcmSettings}',
      child: Column(
        children: [
           // Status section
           if (_fcmStatus != null) _buildFcmStatusChip(),
           const SizedBox(height: 16),
           
           Row(
             children: [
               Expanded(
                 child: TextField(
                   controller: _fcmKeyController,
                   obscureText: _fcmKeyObscured,
                   style: const TextStyle(color: Colors.white),
                   decoration: InputDecoration(
                     filled: true,
                     fillColor: AdminColors.surfaceLight,
                     hintText: 'Server Key',
                     hintStyle: const TextStyle(color: Colors.grey),
                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                     suffixIcon: IconButton(
                        icon: Icon(_fcmKeyObscured ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                        onPressed: () => setState(() => _fcmKeyObscured = !_fcmKeyObscured),
                     ),
                   ),
                 ),
               ),
               const SizedBox(width: 12),
               ElevatedButton(
                 onPressed: _saveFcmKey,
                 style: ElevatedButton.styleFrom(backgroundColor: AdminColors.primary),
                 child: const Icon(Icons.save),
               ),
             ],
           ),
           const SizedBox(height: 12),
           OutlinedButton.icon(
             onPressed: _pasteJsonConfig,
             icon: const Icon(Icons.upload_file),
             label: const Text('Use Service Account JSON'),
             style: OutlinedButton.styleFrom(foregroundColor: AdminColors.accent),
           ),
        ],
      )
    );
  }

  Widget _buildFcmStatusChip() {
    final configured = _fcmStatus!['configured'] == true;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: configured ? AdminColors.success.withOpacity(0.1) : AdminColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: configured ? AdminColors.success.withOpacity(0.3) : AdminColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(configured ? Icons.check_circle : Icons.warning, color: configured ? AdminColors.success : AdminColors.warning, size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(_fcmStatus!['message'] ?? '', style: GoogleFonts.cairo(color: configured ? AdminColors.success : AdminColors.warning, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildAdminManagementCard() {
    return AdminInfoCard(
      title: '👑 ${context.l10n.adminManagement}',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newAdminController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AdminColors.surfaceLight,
                    hintText: context.l10n.newAdminEmail,
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _addAdmin,
                style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.success),
                child: const Icon(Icons.person_add),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameRulesCard() {
    return AdminInfoCard(
      title: '🎮 ${context.isArabic ? 'قواعد اللعبة' : 'Game Rules'}',
      child: Column(
        children: [
          SettingSlider(
            label: context.isArabic ? 'الألغاز لكل مستوى' : 'Puzzles Per Level',
            value: _puzzlesPerLevel.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (val) {
              setState(() => _puzzlesPerLevel = val.toInt());
            },
            color: AdminColors.accent,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AdminColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              context.isArabic
                  ? 'هذا الإعداد يحدد عدد الألغاز التي يجب حلها لإكمال مستوى واحد في الخريطة.'
                  : 'This setting determines how many puzzles must be solved to complete a single level on the map.',
              style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.info),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveGeneralSettings,
              icon: const Icon(Icons.save),
              label: Text(context.l10n.save),
              style: ElevatedButton.styleFrom(backgroundColor: AdminColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZoneCard() {
    return AdminInfoCard(
        title: '⚠️ ${context.l10n.dangerZone}',
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.restore, color: AdminColors.error),
              title: Text(context.l10n.resetSettings,
                  style: GoogleFonts.cairo(
                      color: AdminColors.error, fontWeight: FontWeight.bold)),
              onTap: () {},
            ),
          ],
        ));
  }
}
