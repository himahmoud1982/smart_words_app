// lib/screens/admin/settings/anagram_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../../../models/game_mode_settings_model.dart';
import '../../../providers/config_provider.dart';

class AnagramSettingsScreen extends StatefulWidget {
  const AnagramSettingsScreen({super.key});

  @override
  State<AnagramSettingsScreen> createState() => _AnagramSettingsScreenState();
}

class _AnagramSettingsScreenState extends State<AnagramSettingsScreen> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  bool _isLoading = true;
  bool _isSaving = false;
  GameModeSettings? _settings;

  // 1. Cyberpunk Design Constants
  final Color _bgColor = const Color(0xFF111118);
  final Color _cardColor = const Color(0xFF1E1E2E);
  final Color _accentColor = const Color(0xFF00E5FF); // Cyanea/Electric Blue
  final Color _descriptionColor = const Color(0xFFA0A0A0);

  // 2. Core Logic & Null Safety (Default fallbacks)
  final GameModeSettings _defaults = GameModeSettings(
    type: 'anagram',
    isEnabled: true,
    settings: AnagramSettings(
      maxAttempts: 5,
      noHintBonusPoints: 20,
      hintPenaltyPoints: 5,
    ).toMap(),
  );

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final map = await _adminService.getGameModeSettings('anagram');
      if (mounted) {
        setState(() {
          // If Firestore returns null, use _defaults immediately
          _settings = map != null ? GameModeSettings.fromMap(map) : _defaults;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _settings = _defaults;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveSettings() async {
    if (_settings == null) return;
    
    setState(() => _isSaving = true);
    
    final success = await _adminService.updateGameModeSettings(
      'anagram',
      _settings!.toMap(),
      context.isArabic ? 'تحديث إعدادات ترتيب الأحرف (نظام جديد)' : 'Update Anagram Settings (New System)'
    );

    if (mounted) {
      setState(() => _isSaving = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? context.l10n.settingsSaved : context.l10n.settingsFailed,
            style: GoogleFonts.cairo(color: Colors.white),
          ),
          backgroundColor: success ? const Color(0xFF00C853) : const Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );

      if (success) {
        Provider.of<ConfigProvider>(context, listen: false).refreshConfig();
      }
    }
  }

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _cardColor,
        title: Text(
          context.isArabic ? 'إعادة التعيين' : 'Reset to Defaults',
          style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          context.isArabic 
            ? 'هل أنت متأكد من إعادة جميع الإعدادات للقيم الافتراضية؟' 
            : 'Are you sure you want to reset all settings to their default values?',
          style: GoogleFonts.cairo(color: _descriptionColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.isArabic ? 'إلغاء' : 'Cancel', style: GoogleFonts.cairo(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              setState(() {
                _settings = _defaults;
              });
              Navigator.pop(context);
            },
            child: Text(context.isArabic ? 'تأكيد' : 'Confirm', style: GoogleFonts.cairo(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Text(
          context.l10n.anagramSettings, 
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)
        ),
        backgroundColor: _bgColor,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _resetToDefaults,
            tooltip: context.isArabic ? 'إعادة تعيين' : 'Reset to Defaults',
          ),
        ],
      ),
      floatingActionButton: _isLoading ? null : _buildFAB(),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  _buildHeaderCard(),
                  const SizedBox(height: 24),
                  _buildScoringCard(),
                  const SizedBox(height: 100), // Space for FAB
                ],
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
            ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: _isSaving ? null : _saveSettings,
      backgroundColor: _accentColor,
      label: _isSaving 
        ? const SizedBox(
            width: 24, 
            height: 24, 
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
          )
        : Text(
            context.l10n.save, 
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16)
          ),
      icon: _isSaving ? null : const Icon(Icons.save, color: Colors.black),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.gamepad, color: _accentColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.isArabic ? 'حالة اللعبة' : 'Game State',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      context.isArabic ? 'تفعيل أو تعطيل وضع اللعبة بالكامل' : 'Enable or disable this game mode entirely',
                      style: GoogleFonts.cairo(color: _descriptionColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            value: _settings!.isEnabled,
            onChanged: (val) {
              setState(() => _settings = _settings!.copyWith(isEnabled: val));
            },
            title: Text(
              _settings!.isEnabled ? context.l10n.enabled : context.l10n.disabled,
              style: GoogleFonts.cairo(
                color: _settings!.isEnabled ? const Color(0xFF00C853) : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              context.isArabic ? 'هل اللعبة متاحة للاعبين؟' : 'Is the game available for players?',
              style: GoogleFonts.cairo(color: _descriptionColor),
            ),
            activeColor: const Color(0xFF00C853),
            inactiveThumbColor: Colors.grey,
            inactiveTrackColor: Colors.white10,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          const SizedBox(height: 16),
          _buildCustomSlider(
            label: context.l10n.maxAttempts,
            description: context.isArabic ? "عدد القلوب المتاحة" : "Number of hearts available",
            value: AnagramSettings.fromMap(_settings!.settings).maxAttempts.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            color: Colors.redAccent,
            onChanged: (val) {
              final current = AnagramSettings.fromMap(_settings!.settings);
              setState(() {
                _settings = _settings!.copyWith(
                  settings: current.copyWith(maxAttempts: val.toInt()).toMap(),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScoringCard() {
    final anagramSettings = AnagramSettings.fromMap(_settings!.settings);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.stars, color: Colors.amber, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.isArabic ? 'النقاط والاقتصاد' : 'Scoring & Economy',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      context.isArabic ? 'التحكم في المكافآت والعقوبات' : 'Control rewards and penalties',
                      style: GoogleFonts.cairo(color: _descriptionColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildCustomSlider(
            label: context.isArabic ? 'نقاط إضافية (بدون تلميح)' : 'No Hint Bonus Points',
            description: context.isArabic ? "مكافأة ذكية للحل بدون تلميحات" : "Smart Bonus for solving without hints",
            value: anagramSettings.noHintBonusPoints.toDouble(),
            min: 0,
            max: 50,
            divisions: 50,
            color: Colors.greenAccent,
            onChanged: (val) {
              setState(() {
                _settings = _settings!.copyWith(
                  settings: anagramSettings.copyWith(noHintBonusPoints: val.toInt()).toMap(),
                );
              });
            },
          ),
          const SizedBox(height: 16),
          _buildCustomSlider(
            label: context.isArabic ? 'خصم التلميح' : 'Hint Penalty Points',
            description: context.isArabic ? "النقاط المخصومة عند استخدام تلميح" : "Points deducted for using a hint",
            value: anagramSettings.hintPenaltyPoints.toDouble(),
            min: 0,
            max: 20,
            divisions: 20,
            color: Colors.orangeAccent,
            onChanged: (val) {
              setState(() {
                _settings = _settings!.copyWith(
                  settings: anagramSettings.copyWith(hintPenaltyPoints: val.toInt()).toMap(),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCustomSlider({
    required String label,
    required String description,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    description,
                    style: GoogleFonts.cairo(color: _descriptionColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                value.toInt().toString(),
                style: GoogleFonts.cairo(color: color, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            activeTrackColor: color,
            inactiveTrackColor: Colors.white10,
            thumbColor: Colors.white,
            overlayColor: color.withOpacity(0.1),
            valueIndicatorColor: color,
            valueIndicatorTextStyle: GoogleFonts.cairo(color: Colors.black),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
