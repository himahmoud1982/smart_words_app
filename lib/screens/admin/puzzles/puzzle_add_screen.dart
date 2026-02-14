// lib/screens/admin/puzzles/puzzle_add_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/constants.dart';
import '../../../services/firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// ➕ PUZZLE ADD SCREEN - إضافة لغز جديد
// ═══════════════════════════════════════════════════════════════

class PuzzleAddScreen extends StatefulWidget {
  const PuzzleAddScreen({super.key});

  @override
  State<PuzzleAddScreen> createState() => _PuzzleAddScreenState();
}

class _PuzzleAddScreenState extends State<PuzzleAddScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _scrambledController = TextEditingController();
  final TextEditingController _hintController = TextEditingController();
  
  String _selectedCategory = 'home';
  String _selectedDifficulty = 'easy';
  String _selectedLanguage = 'ar';
  String _selectedType = 'anagram';
  bool _isActive = true;
  bool _needsReview = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _wordController.dispose();
    _scrambledController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  void _autoScramble() {
    final word = _wordController.text.trim();
    if (word.isEmpty) return;
    
    final chars = word.split('');
    chars.shuffle();
    
    // تأكد من أن الكلمة المبعثرة مختلفة عن الأصلية
    String scrambled = chars.join('');
    int attempts = 0;
    while (scrambled == word && attempts < 10) {
      chars.shuffle();
      scrambled = chars.join('');
      attempts++;
    }
    
    setState(() {
      _scrambledController.text = scrambled;
    });
  }
  Future<void> _savePuzzle() async {
    try {
      final word = _wordController.text.trim();
      
      // Duplicate Check
      final duplicateQuery = await _firestore.collection('puzzles')
          .where('word', isEqualTo: word)
          .where('language', isEqualTo: _selectedLanguage)
          .where('type', isEqualTo: _selectedType)
          .get();
          
      if (duplicateQuery.docs.isNotEmpty) {
        if (mounted) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('⚠️ لغز مكرر'),
              content: Text('الكلمة "$word" موجودة بالفعل. هل تريد الإضافة على أي حال؟'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('إضافة مكرر')),
              ],
            ),
          );
          if (confirm != true) {
            setState(() => _isLoading = false);
            return;
          }
        }
      }

      final currentUser = FirebaseService().getCurrentUser();
      final now = Timestamp.now();
      
      // Generate unique ID
      final id = 'puzzle_${_selectedLanguage}_${_selectedType}_${_selectedDifficulty}_${now.millisecondsSinceEpoch}';

      final puzzleData = {
        'id': id,
        'type': _selectedType,
        'language': _selectedLanguage,
        'category': _selectedCategory,
        'difficulty': _selectedDifficulty,
        'word': _wordController.text.trim(),
        'scrambled': _scrambledController.text.trim(),
        'hint': _hintController.text.trim(),
        'is_active': _needsReview ? false : _isActive,
        'status': _needsReview ? 'pending' : 'approved',
        'created_at': now,
        'created_by': currentUser?.uid ?? 'admin',
        'stats': {
          'play_count': 0,
          'solve_count': 0,
          'skip_count': 0,
          'avg_time_seconds': 0,
        },
      };

      await _firestore.collection('puzzles').doc(id).set(puzzleData);

      // Add to audit log
      await _firestore.collection('puzzles').doc(id)
          .collection('audit_log').add({
        'action': 'create',
        'user_id': currentUser?.uid ?? 'admin',
        'user_email': currentUser?.email ?? 'admin',
        'timestamp': now,
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_needsReview 
                ? '✅ تم إضافة اللغز (قيد المراجعة)'
                : '✅ تم إضافة اللغز بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ Error saving puzzle: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'إضافة لغز جديد',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Preview Card
            _buildPreviewCard(),
            
            const SizedBox(height: 24),

            // Main Info Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات اللغز',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Word Field
                    TextFormField(
                      controller: _wordController,
                      decoration: InputDecoration(
                        labelText: 'الكلمة الأصلية *',
                        hintText: 'مثال: منزل',
                        prefixIcon: const Icon(Icons.text_fields),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.shuffle),
                          tooltip: 'بعثرة تلقائية',
                          onPressed: _autoScramble,
                        ),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'مطلوب' : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Scrambled Field
                    TextFormField(
                      controller: _scrambledController,
                      decoration: InputDecoration(
                        labelText: 'الكلمة المبعثرة *',
                        hintText: 'مثال: لزنم',
                        prefixIcon: const Icon(Icons.text_rotation_none),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'مطلوب' : null,
                      onChanged: (_) => setState(() {}),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Hint Field
                    TextFormField(
                      controller: _hintController,
                      decoration: InputDecoration(
                        labelText: 'التلميح *',
                        hintText: 'مثال: مكان السكن',
                        prefixIcon: const Icon(Icons.lightbulb_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'مطلوب' : null,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Settings Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الإعدادات',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Category & Type Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(
                            label: 'الفئة',
                            value: _selectedCategory,
                            items: const [
                              {'key': 'home', 'label': '🏠 منزل'},
                              {'key': 'food', 'label': '🍎 طعام'},
                              {'key': 'animals', 'label': '🐾 حيوانات'},
                              {'key': 'nature', 'label': '🌿 طبيعة'},
                              {'key': 'body', 'label': '👤 جسم'},
                              {'key': 'clothes', 'label': '👕 ملابس'},
                              {'key': 'colors', 'label': '🎨 ألوان'},
                              {'key': 'numbers', 'label': '🔢 أرقام'},
                              {'key': 'family', 'label': '👨‍👩‍👧 عائلة'},
                              {'key': 'school', 'label': '📚 مدرسة'},
                            ],
                            onChanged: (v) => setState(() => _selectedCategory = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdown(
                            label: 'النوع',
                            value: _selectedType,
                            items: const [
                              {'key': 'anagram', 'label': '🔀 تبديل حروف'},
                              {'key': 'word_search', 'label': '🔍 بحث كلمات'},
                              {'key': 'fill_blank', 'label': '✏️ إملأ الفراغ'},
                            ],
                            onChanged: (v) => setState(() => _selectedType = v!),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Difficulty & Language Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(
                            label: 'الصعوبة',
                            value: _selectedDifficulty,
                            items: const [
                              {'key': 'easy', 'label': '🟢 سهل'},
                              {'key': 'medium', 'label': '🟡 متوسط'},
                              {'key': 'hard', 'label': '🔴 صعب'},
                            ],
                            onChanged: (v) => setState(() => _selectedDifficulty = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdown(
                            label: 'اللغة',
                            value: _selectedLanguage,
                            items: const [
                              {'key': 'ar', 'label': '🇸🇦 عربي'},
                              {'key': 'en', 'label': '🇺🇸 English'},
                            ],
                            onChanged: (v) => setState(() => _selectedLanguage = v!),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    const Divider(),
                    
                    // Active Switch
                    SwitchListTile(
                      title: const Text('نشط'),
                      subtitle: const Text('يظهر للمستخدمين مباشرة'),
                      value: _isActive,
                      onChanged: _needsReview ? null : (v) => setState(() => _isActive = v),
                    ),
                    
                    // Needs Review Switch
                    SwitchListTile(
                      title: const Text('يحتاج مراجعة'),
                      subtitle: const Text('إرسال للمراجعة قبل النشر'),
                      value: _needsReview,
                      onChanged: (v) => setState(() => _needsReview = v),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePuzzle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save),
                          const SizedBox(width: 8),
                          Text(
                            'حفظ اللغز',
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    final word = _wordController.text.trim();
    final scrambled = _scrambledController.text.trim();
    final hint = _hintController.text.trim();

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.accent.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.preview, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  'معاينة',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              scrambled.isEmpty ? '?' : scrambled,
              style: GoogleFonts.cairo(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                letterSpacing: 8,
              ),
            ),
            if (word.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '↓',
                style: TextStyle(fontSize: 24, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 8),
              Text(
                word,
                style: GoogleFonts.cairo(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
            if (hint.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lightbulb_outline, color: Colors.amber),
                    const SizedBox(width: 8),
                    Flexible(child: Text(hint)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<Map<String, String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item['key'],
              child: Text(item['label']!),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
