// lib/screens/admin/puzzles/puzzle_list_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../utils/constants.dart';
import 'puzzle_detail_screen.dart';
import 'puzzle_add_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

// ═══════════════════════════════════════════════════════════════
// 🧩 PUZZLE LIST SCREEN - قائمة الألغاز
// ═══════════════════════════════════════════════════════════════

class PuzzleListScreen extends StatefulWidget {
  const PuzzleListScreen({super.key});

  @override
  State<PuzzleListScreen> createState() => _PuzzleListScreenState();
}

class _PuzzleListScreenState extends State<PuzzleListScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  
  // Filters
  String _selectedCategory = 'all';
  String _selectedDifficulty = 'all';
  String _selectedLanguage = 'all';
  String _selectedStatus = 'all';
  String _searchQuery = '';
  
  // Pagination
  static const int _pageSize = 30;
  DocumentSnapshot? _lastDocument;
  bool _hasMore = true;
  bool _isLoading = false;
  List<DocumentSnapshot> _puzzles = [];
  final Set<String> _selectedPuzzles = {};
  bool _isSelectionMode = false;
  int _totalCountInDb = 0; // Total count matching filters in DB

  final List<Map<String, String>> _categories = [
    {'key': 'all', 'ar': 'الكل', 'en': 'All'},
    {'key': 'home', 'ar': '🏠 منزل', 'en': '🏠 Home'},
    {'key': 'food', 'ar': '🍎 طعام', 'en': '🍎 Food'},
    {'key': 'animals', 'ar': '🐾 حيوانات', 'en': '🐾 Animals'},
    {'key': 'nature', 'ar': '🌿 طبيعة', 'en': '🌿 Nature'},
    {'key': 'body', 'ar': '👤 جسم', 'en': '👤 Body'},
    {'key': 'clothes', 'ar': '👕 ملابس', 'en': '👕 Clothes'},
    {'key': 'colors', 'ar': '🎨 ألوان', 'en': '🎨 Colors'},
    {'key': 'numbers', 'ar': '🔢 أرقام', 'en': '🔢 Numbers'},
    {'key': 'family', 'ar': '👨‍👩‍👧 عائلة', 'en': '👨‍👩‍👧 Family'},
    {'key': 'school', 'ar': '📚 مدرسة', 'en': '📚 School'},
  ];

  final List<Map<String, String>> _difficulties = [
    {'key': 'all', 'ar': 'الكل', 'en': 'All'},
    {'key': 'easy', 'ar': '🟢 سهل', 'en': '🟢 Easy'},
    {'key': 'medium', 'ar': '🟡 متوسط', 'en': '🟡 Medium'},
    {'key': 'hard', 'ar': '🔴 صعب', 'en': '🔴 Hard'},
  ];

  final List<Map<String, String>> _languages = [
    {'key': 'all', 'ar': 'الكل', 'en': 'All'},
    {'key': 'ar', 'ar': '🇸🇦 عربي', 'en': '🇸🇦 Arabic'},
    {'key': 'en', 'ar': '🇺🇸 إنجليزي', 'en': '🇺🇸 English'},
  ];

  final List<Map<String, String>> _statuses = [
    {'key': 'all', 'ar': 'الكل', 'en': 'All'},
    {'key': 'active', 'ar': '✅ نشط', 'en': '✅ Active'},
    {'key': 'pending', 'ar': '⏳ قيد المراجعة', 'en': '⏳ Pending'},
    {'key': 'inactive', 'ar': '❌ معطل', 'en': '❌ Inactive'},
  ];

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPuzzles({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      Query query = _firestore.collection('puzzles');

      // Apply filters
      if (_selectedCategory != 'all') {
        query = query.where('category', isEqualTo: _selectedCategory);
      }
      if (_selectedDifficulty != 'all') {
        query = query.where('difficulty', isEqualTo: _selectedDifficulty);
      }
      if (_selectedLanguage != 'all') {
        query = query.where('language', isEqualTo: _selectedLanguage);
      }
      if (_selectedStatus != 'all') {
        if (_selectedStatus == 'active') {
          query = query.where('is_active', isEqualTo: true);
        } else if (_selectedStatus == 'inactive') {
          query = query.where('is_active', isEqualTo: false);
        } else if (_selectedStatus == 'pending') {
          query = query.where('status', isEqualTo: 'pending');
        }
      }

      query = query.orderBy('created_at', descending: true);
      query = query.limit(_pageSize);

      if (!refresh && _lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      
      // Get total count matching these filters (for the counter)
      // Note: In production, you might want to use a separate count query or cloud function for better performance
      final countSnapshot = await _firestore.collection('puzzles')
          .where('category', isEqualTo: _selectedCategory == 'all' ? null : _selectedCategory)
          .where('difficulty', isEqualTo: _selectedDifficulty == 'all' ? null : _selectedDifficulty)
          .where('language', isEqualTo: _selectedLanguage == 'all' ? null : _selectedLanguage)
          .count()
          .get();
      
      _totalCountInDb = countSnapshot.count ?? 0;

      if (refresh) {
        _puzzles = snapshot.docs;
      } else {
        _puzzles.addAll(snapshot.docs);
      }

      _hasMore = snapshot.docs.length == _pageSize;
      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
      }
    } catch (e) {
      print('❌ Error loading puzzles: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل الألغاز: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetAndReload() {
    _puzzles.clear();
    _lastDocument = null;
    _hasMore = true;
    _loadPuzzles(refresh: true);
  }

  List<DocumentSnapshot> get _filteredPuzzles {
    List<DocumentSnapshot> filtered = _puzzles;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final word = (data['word'] ?? data['original_word'] ?? '').toString().toLowerCase();
        final scrambled = (data['scrambled'] ?? '').toString().toLowerCase();
        final hint = (data['hint'] ?? '').toString().toLowerCase();
        final id = doc.id.toLowerCase();
        
        return word.contains(_searchQuery.toLowerCase()) ||
               scrambled.contains(_searchQuery.toLowerCase()) ||
               hint.contains(_searchQuery.toLowerCase()) ||
               id.contains(_searchQuery.toLowerCase());
      }).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isSelectionMode ? _buildSelectionAppBar() : null,
      body: Stack(
        children: [
          Column(
            children: [
              // Search & Filters
              _buildSearchAndFilters(),
              
              // Stats Bar
              _buildStatsBar(),
              
              // Puzzle List
              Expanded(
                child: _buildPuzzleList(),
              ),
            ],
          ),
          // Floating Action Button
          if (!_isSelectionMode)
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton.extended(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PuzzleAddScreen()),
                  );
                  if (result == true) _resetAndReload();
                },
                icon: const Icon(Icons.add),
                label: const Text('إضافة'),
                backgroundColor: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildSelectionAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        onPressed: () => setState(() {
          _isSelectionMode = false;
          _selectedPuzzles.clear();
        }),
      ),
      title: Text(
        'تم تحديد ${_selectedPuzzles.length}',
        style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      ),
      actions: [
        IconButton(
          icon: Icon(
            _selectedPuzzles.length == _filteredPuzzles.length ? Icons.deselect : Icons.select_all,
            color: Colors.white,
          ),
          tooltip: _selectedPuzzles.length == _filteredPuzzles.length ? 'Deselect All' : 'Select All',
          onPressed: () {
            setState(() {
              if (_selectedPuzzles.length == _filteredPuzzles.length) {
                _selectedPuzzles.clear();
              } else {
                for (var doc in _filteredPuzzles) {
                  _selectedPuzzles.add(doc.id);
                }
              }
            });
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_sweep, color: Colors.white),
          onPressed: _bulkDelete,
        ),
      ],
    );
  }

  Future<void> _bulkDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ حذف جماعي'),
        content: Text('هل أنت متأكد من حذف ${_selectedPuzzles.length} لغز؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final batch = _firestore.batch();
      for (var id in _selectedPuzzles) {
        batch.delete(_firestore.collection('puzzles').doc(id));
      }
      await batch.commit();
      setState(() {
        _selectedPuzzles.clear();
        _isSelectionMode = false;
        _isLoading = false;
      });
      _resetAndReload();
    }
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: AdminColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // 🔎 Modern Search Bar
          Container(
            decoration: BoxDecoration(
              color: AdminColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.divider),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.cairo(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'بحث في الألغاز...',
                hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, color: AdminColors.primary),
                suffixIcon: _searchQuery.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20, color: AdminColors.textSecondary),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          
          const SizedBox(height: 16),
          
          // 🏷️ Horizontal Filter Chips (Scrollable)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'الفئة',
                  value: _selectedCategory,
                  items: _categories,
                  onChanged: (v) {
                    setState(() => _selectedCategory = v!);
                    _resetAndReload();
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'الصعوبة',
                  value: _selectedDifficulty,
                  items: _difficulties,
                  onChanged: (v) {
                    setState(() => _selectedDifficulty = v!);
                    _resetAndReload();
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'اللغة',
                  value: _selectedLanguage,
                  items: _languages,
                  onChanged: (v) {
                    setState(() => _selectedLanguage = v!);
                    _resetAndReload();
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required List<Map<String, String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value != 'all';
    final currentItem = items.firstWhere((i) => i['key'] == value, orElse: () => items.first);
    
    return PopupMenuButton<String>(
      onSelected: onChanged,
      offset: const Offset(0, 45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AdminColors.surface,
      itemBuilder: (context) => items.map((item) => PopupMenuItem(
        value: item['key'],
        child: Text(
          item['ar']!,
          style: GoogleFonts.cairo(
            color: item['key'] == value ? AdminColors.primary : Colors.white70,
            fontSize: 13,
          ),
        ),
      )).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary.withOpacity(0.1) : AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AdminColors.primary : AdminColors.divider,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 11),
            ),
            const SizedBox(width: 6),
            Text(
              currentItem['ar']!,
              style: GoogleFonts.cairo(
                color: isSelected ? AdminColors.primary : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more_rounded,
              size: 14,
              color: isSelected ? AdminColors.primary : AdminColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBar() {
    final filteredCount = _filteredPuzzles.length;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        border: Border(
          bottom: BorderSide(color: AdminColors.divider),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AdminColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$filteredCount من $_totalCountInDb',
              style: GoogleFonts.cairo(
                color: AdminColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const Spacer(),
          if (_isLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: AdminColors.primary),
            )
          else if (_filteredPuzzles.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                setState(() {
                  if (_selectedPuzzles.length == _filteredPuzzles.length) {
                    _selectedPuzzles.clear();
                    _isSelectionMode = false;
                  } else {
                    _isSelectionMode = true;
                    for (var doc in _filteredPuzzles) {
                      _selectedPuzzles.add(doc.id);
                    }
                  }
                });
              },
              icon: Icon(
                _selectedPuzzles.length == _filteredPuzzles.length 
                    ? Icons.check_box 
                    : Icons.check_box_outline_blank,
                size: 18,
                color: AdminColors.primary,
              ),
              label: Text(
                _selectedPuzzles.length == _filteredPuzzles.length ? 'إلغاء الكل' : 'تحديد الكل',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: AdminColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPuzzleList() {
    if (_puzzles.isEmpty && _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredPuzzles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'لا توجد ألغاز',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification &&
            notification.metrics.extentAfter < 200) {
          _loadPuzzles();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredPuzzles.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _filteredPuzzles.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          
          return _buildPuzzleCard(_filteredPuzzles[index]);
        },
      ),
    );
  }

  Widget _buildPuzzleCard(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final isSelected = _selectedPuzzles.contains(doc.id);
    
    final word = data['word'] ?? data['original_word'] ?? 
                 (data['target_words'] is List ? (data['target_words'] as List).join(', ') : 'N/A');
    final category = data['category'] ?? 'unknown';
    final difficulty = data['difficulty'] ?? 'easy';
    final language = data['language'] ?? 'ar';
    final isActive = data['is_active'] ?? true;
    final playCount = data['stats']?['play_count'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? AdminColors.primary : AdminColors.divider,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: AdminColors.primary.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onLongPress: () {
            setState(() {
              _isSelectionMode = true;
              _selectedPuzzles.add(doc.id);
            });
          },
          onTap: () async {
            if (_isSelectionMode) {
              setState(() {
                if (isSelected) {
                  _selectedPuzzles.remove(doc.id);
                  if (_selectedPuzzles.isEmpty) _isSelectionMode = false;
                } else {
                  _selectedPuzzles.add(doc.id);
                }
              });
              return;
            }
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PuzzleDetailScreen(puzzleId: doc.id),
              ),
            );
            if (result == true) _resetAndReload();
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: AdminColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          _getCategoryEmoji(category),
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            word,
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            doc.id.toUpperCase().substring(0, 8),
                            style: GoogleFonts.plusJakartaSans(
                              color: AdminColors.textSecondary,
                              fontSize: 10,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      text: isActive ? 'نشط' : 'معطل',
                      color: isActive ? AdminColors.success : AdminColors.error,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildSaaSTag(
                      _getDifficultyLabel(difficulty),
                      _getDifficultyColor(difficulty),
                    ),
                    const SizedBox(width: 8),
                    _buildSaaSTag(
                      language == 'ar' ? 'العربية' : 'English',
                      const Color(0xFF6366F1),
                    ),
                    const Spacer(),
                    Icon(Icons.play_circle_outline_rounded, size: 14, color: AdminColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '$playCount',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AdminColors.textSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AdminColors.divider),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSaaSTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.cairo(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getDifficultyLabel(String d) {
    if (d == 'easy') return 'سهل';
    if (d == 'medium') return 'متوسط';
    if (d == 'hard') return 'صعب';
    return d;
  }

  Color _getDifficultyColor(String d) {
    if (d == 'easy') return AdminColors.success;
    if (d == 'medium') return AdminColors.warning;
    if (d == 'hard') return AdminColors.error;
    return AdminColors.textSecondary;
  }

  String _getCategoryEmoji(String category) {
    switch (category) {
      case 'school': return '📚';
      default: return '🧩';
    }
  }
}
