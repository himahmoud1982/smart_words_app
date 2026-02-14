// lib/screens/admin/puzzles/puzzle_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/constants.dart';
import '../../../services/firebase_service.dart';

// ═══════════════════════════════════════════════════════════════
// 🔍 PUZZLE DETAIL SCREEN - تفاصيل اللغز
// ═══════════════════════════════════════════════════════════════

class PuzzleDetailScreen extends StatefulWidget {
  final String puzzleId;

  const PuzzleDetailScreen({super.key, required this.puzzleId});

  @override
  State<PuzzleDetailScreen> createState() => _PuzzleDetailScreenState();
}

class _PuzzleDetailScreenState extends State<PuzzleDetailScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  Map<String, dynamic>? _puzzleData;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _hasChanges = false;

  // Edit controllers
  late TextEditingController _wordController;
  late TextEditingController _scrambledController;
  late TextEditingController _hintController;
  String _selectedCategory = 'home';
  String _selectedDifficulty = 'easy';
  String _selectedLanguage = 'ar';
  bool _isActive = true;
  String _status = 'approved';

  @override
  void initState() {
    super.initState();
    _wordController = TextEditingController();
    _scrambledController = TextEditingController();
    _hintController = TextEditingController();
    _loadPuzzle();
  }

  @override
  void dispose() {
    _wordController.dispose();
    _scrambledController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  Future<void> _loadPuzzle() async {
    try {
      final doc = await _firestore.collection('puzzles').doc(widget.puzzleId).get();
      
      if (doc.exists) {
        setState(() {
          _puzzleData = doc.data();
          _wordController.text = _puzzleData!['word'] ?? _puzzleData!['original_word'] ?? '';
          _scrambledController.text = _puzzleData!['scrambled'] ?? '';
          _hintController.text = _puzzleData!['hint'] ?? '';
          _selectedCategory = _puzzleData!['category'] ?? 'home';
          _selectedDifficulty = _puzzleData!['difficulty'] ?? 'easy';
          _selectedLanguage = _puzzleData!['language'] ?? 'ar';
          _isActive = _puzzleData!['is_active'] ?? true;
          _status = _puzzleData!['status'] ?? 'approved';
          _isLoading = false;
        });
      } else {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('اللغز غير موجود')),
          );
        }
      }
    } catch (e) {
      print('❌ Error loading puzzle: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  Future<void> _savePuzzle() async {
    if (!_hasChanges) return;

    setState(() => _isLoading = true);

    try {
      final currentUser = FirebaseService().getCurrentUser();
      
      await _firestore.collection('puzzles').doc(widget.puzzleId).update({
        'word': _wordController.text.trim(),
        'scrambled': _scrambledController.text.trim(),
        'hint': _hintController.text.trim(),
        'category': _selectedCategory,
        'difficulty': _selectedDifficulty,
        'language': _selectedLanguage,
        'is_active': _isActive,
        'status': _status,
        'updated_at': Timestamp.now(),
        'updated_by': currentUser?.uid ?? 'admin',
        'last_modified': {
          'user_id': currentUser?.uid ?? 'admin',
          'user_email': currentUser?.email ?? 'admin',
          'timestamp': Timestamp.now(),
          'action': 'edit',
        },
      });

      // Add to audit log
      await _firestore.collection('puzzles').doc(widget.puzzleId)
          .collection('audit_log').add({
        'action': 'edit',
        'user_id': currentUser?.uid ?? 'admin',
        'user_email': currentUser?.email ?? 'admin',
        'timestamp': Timestamp.now(),
        'changes': {
          'word': _wordController.text.trim(),
          'category': _selectedCategory,
          'difficulty': _selectedDifficulty,
          'is_active': _isActive,
          'status': _status,
        },
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم حفظ التغييرات'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _isEditing = false;
          _hasChanges = false;
        });
      }
    } catch (e) {
      print('❌ Error saving puzzle: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في الحفظ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePuzzle() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف اللغز'),
        content: const Text('هل أنت متأكد من حذف هذا اللغز؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      
      try {
        await _firestore.collection('puzzles').doc(widget.puzzleId).delete();
        
        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ تم حذف اللغز')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _approvePuzzle() async {
    setState(() => _isLoading = true);
    
    try {
      final currentUser = FirebaseService().getCurrentUser();
      
      await _firestore.collection('puzzles').doc(widget.puzzleId).update({
        'status': 'approved',
        'is_active': true,
        'approved_at': Timestamp.now(),
        'approved_by': currentUser?.uid ?? 'admin',
      });

      await _firestore.collection('puzzles').doc(widget.puzzleId)
          .collection('audit_log').add({
        'action': 'approve',
        'user_id': currentUser?.uid ?? 'admin',
        'user_email': currentUser?.email ?? 'admin',
        'timestamp': Timestamp.now(),
      });

      setState(() {
        _status = 'approved';
        _isActive = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تمت الموافقة على اللغز'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _rejectPuzzle() async {
    setState(() => _isLoading = true);
    
    try {
      final currentUser = FirebaseService().getCurrentUser();
      
      await _firestore.collection('puzzles').doc(widget.puzzleId).update({
        'status': 'rejected',
        'is_active': false,
        'rejected_at': Timestamp.now(),
        'rejected_by': currentUser?.uid ?? 'admin',
      });

      await _firestore.collection('puzzles').doc(widget.puzzleId)
          .collection('audit_log').add({
        'action': 'reject',
        'user_id': currentUser?.uid ?? 'admin',
        'user_email': currentUser?.email ?? 'admin',
        'timestamp': Timestamp.now(),
      });

      setState(() {
        _status = 'rejected';
        _isActive = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ تم رفض اللغز'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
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
          _isEditing ? 'تعديل اللغز' : 'تفاصيل اللغز',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_isEditing && !_isLoading)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _isEditing = false;
                _loadPuzzle(); // Reset changes
              }),
            ),
          if (!_isLoading)
            PopupMenuButton(
              itemBuilder: (context) => [
                if (_status == 'pending') ...[
                  const PopupMenuItem(
                    value: 'approve',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text('موافقة'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'reject',
                    child: Row(
                      children: [
                        Icon(Icons.cancel, color: Colors.red),
                        SizedBox(width: 8),
                        Text('رفض'),
                      ],
                    ),
                  ),
                ],
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('حذف'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'approve':
                    _approvePuzzle();
                    break;
                  case 'reject':
                    _rejectPuzzle();
                    break;
                  case 'delete':
                    _deletePuzzle();
                    break;
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Banner
                  if (_status == 'pending')
                    _buildStatusBanner(
                      'قيد المراجعة',
                      Colors.orange,
                      Icons.pending_actions,
                    ),
                  if (_status == 'rejected')
                    _buildStatusBanner(
                      'مرفوض',
                      Colors.red,
                      Icons.cancel,
                    ),
                  if (!_isActive && _status != 'rejected')
                    _buildStatusBanner(
                      'معطل',
                      Colors.grey,
                      Icons.visibility_off,
                    ),

                  const SizedBox(height: 16),

                  // Preview Card
                  _buildPreviewCard(),

                  const SizedBox(height: 24),

                  // Edit Form
                  if (_isEditing) _buildEditForm() else _buildInfoCards(),

                  const SizedBox(height: 24),

                  // Stats Card
                  _buildStatsCard(),

                  const SizedBox(height: 24),

                  // Audit Log
                  _buildAuditLog(),
                ],
              ),
            ),
      bottomNavigationBar: _isEditing && _hasChanges
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _savePuzzle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'حفظ التغييرات',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatusBanner(String text, Color color, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'معاينة اللغز',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _scrambledController.text,
              style: GoogleFonts.cairo(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '↓',
              style: TextStyle(fontSize: 24, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 8),
            Text(
              _wordController.text,
              style: GoogleFonts.cairo(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(_hintController.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditForm() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(
              label: 'الكلمة',
              controller: _wordController,
              icon: Icons.text_fields,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: 'الكلمة المبعثرة',
              controller: _scrambledController,
              icon: Icons.shuffle,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              label: 'التلميح',
              controller: _hintController,
              icon: Icons.lightbulb_outline,
            ),
            const SizedBox(height: 16),
            _buildDropdown(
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
              onChanged: (v) => setState(() {
                _selectedCategory = v!;
                _hasChanges = true;
              }),
            ),
            const SizedBox(height: 16),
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
                    onChanged: (v) => setState(() {
                      _selectedDifficulty = v!;
                      _hasChanges = true;
                    }),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDropdown(
                    label: 'اللغة',
                    value: _selectedLanguage,
                    items: const [
                      {'key': 'ar', 'label': '🇸🇦 عربي'},
                      {'key': 'en', 'label': '🇺🇸 English'},
                    ],
                    onChanged: (v) => setState(() {
                      _selectedLanguage = v!;
                      _hasChanges = true;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('نشط'),
              subtitle: const Text('يظهر للمستخدمين في اللعبة'),
              value: _isActive,
              onChanged: (v) => setState(() {
                _isActive = v;
                _hasChanges = true;
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onChanged: (_) => setState(() => _hasChanges = true),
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

  Widget _buildInfoCards() {
    return Column(
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              _buildInfoTile('الفئة', _getCategoryLabel(_selectedCategory), Icons.category),
              const Divider(height: 1),
              _buildInfoTile('الصعوبة', _getDifficultyLabel(_selectedDifficulty), Icons.speed),
              const Divider(height: 1),
              _buildInfoTile('اللغة', _selectedLanguage == 'ar' ? 'عربي' : 'English', Icons.language),
              const Divider(height: 1),
              _buildInfoTile('الحالة', _isActive ? 'نشط' : 'معطل', Icons.visibility),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatsCard() {
    final stats = _puzzleData?['stats'] ?? {};
    final playCount = stats['play_count'] ?? 0;
    final solveCount = stats['solve_count'] ?? 0;
    final skipCount = stats['skip_count'] ?? 0;
    final solveRate = playCount > 0 ? (solveCount / playCount * 100).toStringAsFixed(1) : '0';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'إحصائيات',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatItem('مرات اللعب', '$playCount', Icons.play_arrow)),
                Expanded(child: _buildStatItem('تم الحل', '$solveCount', Icons.check_circle)),
                Expanded(child: _buildStatItem('تم التخطي', '$skipCount', Icons.skip_next)),
                Expanded(child: _buildStatItem('نسبة الحل', '$solveRate%', Icons.percent)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildAuditLog() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'سجل التعديلات',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('puzzles')
                  .doc(widget.puzzleId)
                  .collection('audit_log')
                  .orderBy('timestamp', descending: true)
                  .limit(10)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text('لا توجد سجلات');
                }

                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final action = data['action'] ?? 'unknown';
                    final email = data['user_email'] ?? 'Unknown';
                    final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
                    
                    IconData actionIcon;
                    Color actionColor;
                    String actionText;
                    
                    switch (action) {
                      case 'create':
                        actionIcon = Icons.add_circle;
                        actionColor = Colors.green;
                        actionText = 'إنشاء';
                        break;
                      case 'edit':
                        actionIcon = Icons.edit;
                        actionColor = Colors.blue;
                        actionText = 'تعديل';
                        break;
                      case 'approve':
                        actionIcon = Icons.check_circle;
                        actionColor = Colors.green;
                        actionText = 'موافقة';
                        break;
                      case 'reject':
                        actionIcon = Icons.cancel;
                        actionColor = Colors.red;
                        actionText = 'رفض';
                        break;
                      default:
                        actionIcon = Icons.info;
                        actionColor = Colors.grey;
                        actionText = action;
                    }

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(actionIcon, color: actionColor),
                      title: Text(actionText),
                      subtitle: Text(email),
                      trailing: timestamp != null
                          ? Text(
                              '${timestamp.day}/${timestamp.month}/${timestamp.year}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            )
                          : null,
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryLabel(String key) {
    const categories = {
      'home': '🏠 منزل',
      'food': '🍎 طعام',
      'animals': '🐾 حيوانات',
      'nature': '🌿 طبيعة',
      'body': '👤 جسم',
      'clothes': '👕 ملابس',
      'colors': '🎨 ألوان',
      'numbers': '🔢 أرقام',
      'family': '👨‍👩‍👧 عائلة',
      'school': '📚 مدرسة',
    };
    return categories[key] ?? key;
  }

  String _getDifficultyLabel(String key) {
    const difficulties = {
      'easy': '🟢 سهل',
      'medium': '🟡 متوسط',
      'hard': '🔴 صعب',
    };
    return difficulties[key] ?? key;
  }
}
