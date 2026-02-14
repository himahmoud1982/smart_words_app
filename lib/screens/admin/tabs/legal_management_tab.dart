// lib/screens/admin/tabs/legal_management_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/config_service.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

// ═══════════════════════════════════════════════════════════════
// 📄 LEGAL MANAGEMENT TAB
// ═══════════════════════════════════════════════════════════════

class LegalManagementTab extends StatefulWidget {
  const LegalManagementTab({super.key});

  @override
  State<LegalManagementTab> createState() => _LegalManagementTabState();
}

class _LegalManagementTabState extends State<LegalManagementTab> {
  final ConfigService _configService = ConfigService();

  // Legal Content controllers
  final _privacyArController = TextEditingController();
  final _privacyEnController = TextEditingController();
  final _termsArController = TextEditingController();
  final _termsEnController = TextEditingController();
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadLegalContent();
  }

  @override
  void dispose() {
    _privacyArController.dispose();
    _privacyEnController.dispose();
    _termsArController.dispose();
    _termsEnController.dispose();
    super.dispose();
  }

  Future<void> _loadLegalContent() async {
    setState(() => _isLoading = true);
    try {
      final legalContent = await _configService.fetchLegalContent();
      if (mounted) {
        setState(() {
          _privacyArController.text = legalContent['privacy_ar'] ?? '';
          _privacyEnController.text = legalContent['privacy_en'] ?? '';
          _termsArController.text = legalContent['terms_ar'] ?? '';
          _termsEnController.text = legalContent['terms_en'] ?? '';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${context.isArabic ? 'فشل تحميل المحتوى' : 'Failed to load content'}: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  Future<void> _saveLegalContent() async {
    final data = {
      'privacy_ar': _privacyArController.text.trim(),
      'privacy_en': _privacyEnController.text.trim(),
      'terms_ar': _termsArController.text.trim(),
      'terms_en': _termsEnController.text.trim(),
    };

    // Validate that at least one field has content
    if (data.values.every((v) => v.isEmpty)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.isArabic ? 'يرجى إدخال محتوى في حقل واحد على الأقل' : 'Please enter content in at least one field'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _configService.updateLegalContent(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.isArabic ? '✅ تم حفظ المحتوى القانوني بنجاح' : '✅ Legal content saved successfully'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${context.isArabic ? 'فشل حفظ المحتوى' : 'Failed to save content'}: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          AdminInfoCard(
            title: '📄 ${context.isArabic ? 'إدارة المحتوى القانوني' : 'Legal Content Management'}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.isArabic
                    ? 'إدارة سياسة الخصوصية وشروط الاستخدام للتطبيق'
                    : 'Manage Privacy Policy and Terms of Service for the app',
                  style: GoogleFonts.cairo(
                    color: AdminColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 24),

          // Privacy Policy Section
          _buildLegalSection(
            context,
            title: context.isArabic ? 'سياسة الخصوصية' : 'Privacy Policy',
            icon: Icons.privacy_tip,
            arController: _privacyArController,
            enController: _privacyEnController,
            arLabel: context.isArabic ? 'النص بالعربية' : 'Arabic Text',
            enLabel: context.isArabic ? 'النص بالإنجليزية' : 'English Text',
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 24),

          // Terms of Service Section
          _buildLegalSection(
            context,
            title: context.isArabic ? 'شروط الاستخدام' : 'Terms of Service',
            icon: Icons.description,
            arController: _termsArController,
            enController: _termsEnController,
            arLabel: context.isArabic ? 'النص بالعربية' : 'Arabic Text',
            enLabel: context.isArabic ? 'النص بالإنجليزية' : 'English Text',
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveLegalContent,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                context.isArabic ? 'حفظ المحتوى القانوني' : 'Save Legal Content',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.success,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AdminColors.success.withOpacity(0.5),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 32),

          // Info Card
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
                      ? 'يتم حفظ المحتوى في Firestore ويمكن للمستخدمين الوصول إليه من شاشة الإعدادات.'
                      : 'Content is saved in Firestore and accessible to users from the Settings screen.',
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms),
        ],
      ),
    );
  }

  Widget _buildLegalSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required TextEditingController arController,
    required TextEditingController enController,
    required String arLabel,
    required String enLabel,
  }) {
    return AdminInfoCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Arabic Text Field
          TextField(
            controller: arController,
            maxLines: 8,
            style: GoogleFonts.cairo(color: AdminColors.textPrimary),
            decoration: InputDecoration(
              labelText: arLabel,
              labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AdminColors.primary, width: 2),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // English Text Field
          TextField(
            controller: enController,
            maxLines: 8,
            style: GoogleFonts.cairo(color: AdminColors.textPrimary),
            decoration: InputDecoration(
              labelText: enLabel,
              labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AdminColors.primary, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
