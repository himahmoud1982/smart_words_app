import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/admin_service_enhanced.dart';
import '../../widgets/admin_widgets.dart';

class PuzzleImportScreen extends StatefulWidget {
  final EnhancedAdminService adminService;

  const PuzzleImportScreen({super.key, required this.adminService});

  @override
  State<PuzzleImportScreen> createState() => _PuzzleImportScreenState();
}

class _PuzzleImportScreenState extends State<PuzzleImportScreen> {
  final TextEditingController _jsonController = TextEditingController();
  bool _isImporting = false;
  String? _statusMessage;
  bool _isError = false;
  bool _isExpertImport = false; // 💀 Expert/Hard Import Toggle

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  Future<void> _loadTemplate() async {
    final template = await widget.adminService.getImportTemplate();
    if (mounted) {
      setState(() {
        const encoder = JsonEncoder.withIndent('  ');
        _jsonController.text = encoder.convert(template);
        _statusMessage = "تم تحميل قالب Anagram بنجاح";
        _isError = false;
      });
    }
  }

  Future<void> _loadWordBuilderTemplate() async {
    final template = await widget.adminService.getWordBuilderImportTemplate();
    if (mounted) {
      setState(() {
        const encoder = JsonEncoder.withIndent('  ');
        _jsonController.text = encoder.convert(template);
        _statusMessage = "تم تحميل قالب Word Builder بنجاح";
        _isError = false;
      });
    }
  }

  Future<void> _saveAsTemplate() async {
    if (_jsonController.text.isEmpty) {
      setState(() {
        _statusMessage = "الرجاء إدخال بيانات JSON أولاً";
        _isError = true;
      });
      return;
    }

    try {
      final template = jsonDecode(_jsonController.text) as Map<String, dynamic>;
      
      // Prompt user for template type
      final String? type = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          return SimpleDialog(
            title: Text(
              'اختر نوع القالب لحفظه',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            children: [
              SimpleDialogOption(
                onPressed: () { Navigator.pop(context, 'anagram'); },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.extension, color: AdminColors.info),
                      const SizedBox(width: 10),
                      Text('قالب Anagram', style: GoogleFonts.cairo(fontSize: 16)),
                    ],
                  ),
                ),
              ),
              SimpleDialogOption(
                onPressed: () { Navigator.pop(context, 'word_builder'); },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.grid_on, color: AdminColors.accent),
                      const SizedBox(width: 10),
                      Text('قالب Word Builder', style: GoogleFonts.cairo(fontSize: 16)),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
      );

      if (type == null) return; // User cancelled

      final success = await widget.adminService.savePuzzleImportTemplate(template, type);
      
      if (mounted) {
        setState(() {
          _statusMessage = success ? "تم حفظ القالب ($type) بنجاح" : "فشل حفظ القالب";
          _isError = !success;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = "بيانات JSON غير صالحة";
          _isError = true;
        });
      }
    }
  }

  Future<void> _processImport() async {
    if (_jsonController.text.isEmpty) {
      setState(() {
        _statusMessage = "الرجاء إدخال بيانات JSON";
        _isError = true;
      });
      return;
    }

    setState(() {
      _isImporting = true;
      _statusMessage = "جاري معالجة البيانات...";
      _isError = false;
    });

    try {
      final jsonContent = _jsonController.text;
      
      // 🏰 Determine Collection
      final collectionName = _isExpertImport ? 'expert_puzzles' : 'puzzles';
      
      final result = await widget.adminService.importPuzzlesFromJson(
        jsonContent, 
        collection: collectionName,
      );
      
      if (mounted) {
        final successCount = result['success'] ?? 0;
        final duplicateCount = result['duplicates'] ?? 0;
        final errorCount = result['errors'] ?? 0;

        setState(() {
          _isImporting = false;
          _statusMessage = "نجح: $successCount | مكرر: $duplicateCount | أخطاء: $errorCount";
          _isError = errorCount > 0 && successCount == 0;
        });
        
        if (successCount > 0) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم استيراد $successCount لغز بنجاح'), 
                backgroundColor: AdminColors.success
              ),
            );
            // Delay slightly to let user see success message before navigating back
            await Future.delayed(const Duration(seconds: 2));
            if(mounted) Navigator.pop(context, true); 
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _statusMessage = "حدث خطأ غير متوقع: $e";
          _isError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.secondary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'استيراد الألغاز',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          alignment: Alignment.topCenter,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 900),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Info Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AdminColors.primary.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AdminColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.cloud_upload_outlined, color: AdminColors.info, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إدخال بيانات الألغاز (JSON)',
                              style: GoogleFonts.cairo(
                                color: AdminColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'قم بلصق كود JSON الخاص بالألغاز هنا. نوصي باستخدام القوالب الجاهزة أدناه لضمان تنسيق البيانات الصحيح.',
                              style: GoogleFonts.cairo(
                                color: AdminColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AdminColors.accent.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AdminColors.accent.withOpacity(0.1)),
                              ),
                              child: Text(
                                '💡 ملاحظة لبناء الكلمات: تأكد من إضافة target_words (الكلمات المستهدفة) و letters (الحروف المتاحة) كقوائم في ملف الـ JSON.',
                                style: GoogleFonts.cairo(
                                  color: AdminColors.accent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),

                // Quick Actions Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AdminColors.divider.withOpacity(0.5)),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _ActionButton(
                        onPressed: _loadTemplate,
                        icon: Icons.extension_rounded,
                        label: 'قالب Anagram',
                        color: AdminColors.info,
                      ),
                      _ActionButton(
                        onPressed: _loadWordBuilderTemplate,
                        icon: Icons.grid_on_rounded,
                        label: 'قالب Word Builder',
                        color: AdminColors.accent,
                      ),
                      _ActionButton(
                        onPressed: _saveAsTemplate,
                        icon: Icons.save_rounded,
                        label: 'حفظ كافتراضي',
                        color: AdminColors.warning,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Editor Area
                Container(
                  height: 500, // Fixed height for editor to prevent infinite expansion
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AdminColors.divider),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: const BoxDecoration(
                          color: AdminColors.secondary,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.code, color: Colors.white, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'JSON Editor / Code View',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const Spacer(),
                            if (_statusMessage != null)
                              Flexible(
                                child: _StatusChip(message: _statusMessage!, isError: _isError),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _isImporting 
                            ? const Center(child: CircularProgressIndicator(color: AdminColors.primary))
                            : TextField(
                                controller: _jsonController,
                                maxLines: null,
                                expands: true,
                                textAlign: TextAlign.left,
                                textDirection: TextDirection.ltr,
                                style: GoogleFonts.firaCode(
                                  fontSize: 13,
                                  color: AdminColors.textPrimary,
                                  height: 1.6,
                                ),
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(20),
                                  border: InputBorder.none,
                                  hintText: '// Paste your JSON data here...\n{\n  "puzzles": [...]\n}',
                                  hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Expert/Hard Toggle
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.divider),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      'استيراد إلى مجموعة المحترفين (Hard Collection)',
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      'سيتم حفظ الألغاز في مجموعة الألغاز الصعبة جداً (expert_puzzles)',
                      style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary),
                    ),
                    value: _isExpertImport,
                    activeColor: AdminColors.error,
                    contentPadding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onChanged: (v) => setState(() => _isExpertImport = v),
                  ),
                ),

                const SizedBox(height: 32),

                // Bottom Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'إلغاء التغييرات',
                        style: GoogleFonts.cairo(
                          color: AdminColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: _isImporting ? null : _processImport,
                      icon: _isImporting 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.rocket_launch_rounded, size: 20),
                      label: Text(_isImporting ? 'جاري الاستيراد...' : 'بدء عملية الاستيراد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AdminColors.primary.withOpacity(0.4),
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;

  const _ActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String message;
  final bool isError;

  const _StatusChip({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isError ? AdminColors.error.withOpacity(0.1) : AdminColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isError ? AdminColors.error : AdminColors.success,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            size: 14,
            color: isError ? AdminColors.error : AdminColors.success,
          ),
          const SizedBox(width: 8),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: GoogleFonts.cairo(
                color: isError ? AdminColors.error : AdminColors.success,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
