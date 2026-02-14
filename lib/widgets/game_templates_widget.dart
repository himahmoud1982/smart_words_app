// lib/widgets/game_templates_widget.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/admin_service_enhanced.dart';
import '../models/game_mode_settings_model.dart';
import '../l10n/l10n_extension.dart';
import 'admin_widgets.dart';

class GameTemplatesWidget extends StatelessWidget {
  final Future<void> Function() onTemplateApplied;

  const GameTemplatesWidget({
    super.key,
    required this.onTemplateApplied,
  });

  @override
  Widget build(BuildContext context) {
    final templates = SettingsTemplate.predefinedTemplates;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.style, color: AdminColors.textPrimary, size: 24),
            const SizedBox(width: 8),
            Text(
              context.l10n.templates,
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AdminColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.info_outline, color: AdminColors.textSecondary, size: 20),
              tooltip: 'ما هي القوالب؟',
              onPressed: () => _showTemplateInfo(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120, // Reduced height for more compact look
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: templates.length,
            separatorBuilder: (c, i) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final template = templates[index];
              return _buildTemplateCard(context, template);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateCard(BuildContext context, SettingsTemplate template) {
    // Distinct colors for each template
    final color = _getTemplateColor(template.id);
    final isArabic = context.isArabic;

    return InkWell(
      onTap: () => _applyTemplate(context, template),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Solid gradient for better visibility
          gradient: LinearGradient(
            colors: [
              color,
              color.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(_getTemplateIcon(template.id), color: Colors.white, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArabic ? template.nameAr : template.name,
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              isArabic ? template.descriptionAr : template.description,
              style: GoogleFonts.cairo(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.applyTemplate,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward, color: Colors.white, size: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1);
  }

  Color _getTemplateColor(String id) {
    switch (id) {
      case 'easy_mode':
        return Colors.green; // Solid Green
      case 'balanced':
        return Colors.blue; // Solid Blue
      case 'hardcore':
        return Colors.red; // Solid Red
      default:
        return Colors.purple;
    }
  }

  IconData _getTemplateIcon(String id) {
    switch (id) {
      case 'easy_mode':
        return Icons.spa;
      case 'balanced':
        return Icons.balance;
      case 'hardcore':
        return Icons.whatshot;
      default:
        return Icons.circle;
    }
  }

  Future<void> _showTemplateInfo(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Row(
          children: [
            const Icon(Icons.style, color: AdminColors.primary),
            const SizedBox(width: 12),
            Text(
              'نظام القوالب',
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary, 
                fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'القوالب هي إعدادات جاهزة ومحفوظة مسبقاً تطبق على جميع إعدادات اللعبة بضغطة واحدة.',
              style: GoogleFonts.cairo(color: AdminColors.textPrimary, height: 1.5),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.spa, 
              Colors.green, 
              'وضع سهل', 
              'مناسب للمبتدئين: وقت أطول، كلمات أقصر، وتلميحات أكثر.'
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.balance, 
              Colors.blue, 
              'متوازن', 
              'التجربة القياسية: توازن بين التحدي والمتعة.'
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.whatshot, 
              Colors.red, 
              'تحدي صعب', 
              'للخبراء: وقت قصير، كلمات طويلة، وبدون تلميحات.'
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('فهمت', style: GoogleFonts.cairo(color: AdminColors.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, Color color, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                desc,
                style: GoogleFonts.cairo(
                  color: AdminColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _applyTemplate(BuildContext context, SettingsTemplate template) async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: context.l10n.applyTemplate,
      message: '${context.l10n.applyTemplate} "${context.isArabic ? template.nameAr : template.name}"?',
      confirmText: context.l10n.confirm,
      icon: Icons.copy_all,
      confirmColor: _getTemplateColor(template.id),
    );

    if (confirmed) {
      final success = await EnhancedAdminService().applySettingsTemplate(
        template.id, 
        'Applied template: ${template.name}'
      );

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ ${context.l10n.success}'),
              backgroundColor: AdminColors.success,
            ),
          );
          onTemplateApplied();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${context.l10n.error}'),
              backgroundColor: AdminColors.error,
            ),
          );
        }
      }
    }
  }
}
