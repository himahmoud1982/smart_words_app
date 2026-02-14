// lib/screens/admin/admin_seed_screen.dart
import 'package:flutter/material.dart';
import '../../utils/seed_puzzles.dart';
import '../../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// 🔧 ADMIN SEED SCREEN - لإضافة الألغاز التجريبية
// ═══════════════════════════════════════════════════════════════

class AdminSeedScreen extends StatefulWidget {
  const AdminSeedScreen({super.key});

  @override
  State<AdminSeedScreen> createState() => _AdminSeedScreenState();
}

class _AdminSeedScreenState extends State<AdminSeedScreen> {
  bool _isSeeding = false;
  String _status = '';
  Map<String, int>? _results;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Admin - Seed Database'),
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Warning Card
              Card(
                color: AppColors.warning.withOpacity(0.1),
                child: const Padding(
                  padding: EdgeInsets.all(AppSizes.paddingM),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: AppColors.warning),
                      SizedBox(width: AppSizes.paddingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تحذير / Warning',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'هذا سيضيف الألغاز التجريبية إلى قاعدة البيانات\n'
                                  'This will add seed puzzles to the database',
                              style: TextStyle(fontSize: AppSizes.fontS),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.paddingXL),

              // Seed Button
              ElevatedButton.icon(
                onPressed: _isSeeding ? null : _seedDatabase,
                icon: _isSeeding
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : const Icon(Icons.cloud_upload),
                label: Text(
                  _isSeeding ? 'جاري الإضافة...' : 'إضافة الألغاز / Add Puzzles',
                  style: const TextStyle(fontSize: AppSizes.fontL),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingL),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.paddingL),

              // Status Display
              if (_status.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _status.contains('✅')
                                  ? Icons.check_circle
                                  : _status.contains('❌')
                                  ? Icons.error
                                  : Icons.info,
                              color: _status.contains('✅')
                                  ? AppColors.success
                                  : _status.contains('❌')
                                  ? AppColors.error
                                  : AppColors.info,
                            ),
                            const SizedBox(width: AppSizes.paddingS),
                            const Text(
                              'Status',
                              style: TextStyle(
                                fontSize: AppSizes.fontL,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        Text(
                          _status,
                          style: const TextStyle(fontSize: AppSizes.fontM),
                        ),
                      ],
                    ),
                  ),
                ),

              // Results Display
              if (_results != null) ...[
                const SizedBox(height: AppSizes.paddingM),
                Card(
                  color: AppColors.success.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.paddingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📊 Results',
                          style: TextStyle(
                            fontSize: AppSizes.fontL,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        _buildResultRow('✅ Success', _results!['success'] ?? 0, AppColors.success),
                        _buildResultRow('🔄 Duplicates', _results!['duplicates'] ?? 0, AppColors.warning),
                        _buildResultRow('❌ Errors', _results!['errors'] ?? 0, AppColors.error),
                        const Divider(),
                        _buildResultRow('📦 Total',
                          (_results!['success'] ?? 0) +
                              (_results!['duplicates'] ?? 0) +
                              (_results!['errors'] ?? 0),
                          AppColors.primary,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const Spacer(),

              // Info Card
              Card(
                color: AppColors.info.withOpacity(0.1),
                child: const Padding(
                  padding: EdgeInsets.all(AppSizes.paddingM),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ℹ️ Info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.info,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Arabic Anagrams: ~28 puzzles\n'
                            '• English Anagrams: ~28 puzzles\n'
                            '• Arabic Word Builders: ~2 puzzles\n'
                            '• English Word Builders: ~2 puzzles\n'
                            '• Total: ~60 puzzles',
                        style: TextStyle(fontSize: AppSizes.fontS),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, int value, Color color, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontM,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: AppSizes.fontL,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _seedDatabase() async {
    setState(() {
      _isSeeding = true;
      _status = '🔄 Starting seed process...';
      _results = null;
    });

    try {
      // Call seed function
      setState(() => _status = '📦 Adding puzzles to Firebase...');
      await SeedPuzzles.seedAllPuzzles();

      setState(() {
        _status = '✅ Successfully seeded database!\n\n'
            'الألغاز تمت إضافتها بنجاح!\n'
            'يمكنك الآن العودة وبدء اللعب.';
        _isSeeding = false;
      });

      // Show success dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('✅ Success'),
            content: const Text(
              'Puzzles added successfully!\n\n'
                  'الألغاز تمت إضافتها بنجاح!\n\n'
                  'You can now go back and start playing.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to previous screen
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = '❌ Error seeding database:\n$e';
        _isSeeding = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}