// lib/screens/admin/tabs/admin_puzzles_tab.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../puzzle_import_screen.dart';
import '../../../utils/constants.dart';

// ═══════════════════════════════════════════════════════════════
// 🧩 ADMIN PUZZLES TAB
// ═══════════════════════════════════════════════════════════════

class AdminPuzzlesTab extends StatefulWidget {
  const AdminPuzzlesTab({super.key});

  @override
  State<AdminPuzzlesTab> createState() => _AdminPuzzlesTabState();
}

class _AdminPuzzlesTabState extends State<AdminPuzzlesTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _puzzles = [];
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  bool _isLoadingStats = true;

  // Filters
  String? _filterLanguage;
  String? _filterType;
  String? _filterDifficulty;
  bool? _filterActive;
  bool? _filterDuplicate;

  // Selection
  final Set<String> _selectedPuzzles = {};
  bool _isSelectionMode = false;
  bool _showStats = false; // 📈 Toggle for stats section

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

  Future<void> _loadPuzzles() async {
    setState(() {
      _isLoading = true;
      _selectedPuzzles.clear();
      _isSelectionMode = false;
    });

    final puzzles = await _adminService.getPuzzlesWithFilters(
      limit: _searchController.text.isNotEmpty ? 1000 : 500,
      searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
      language: _filterLanguage,
      type: _filterType,
      difficulty: _filterDifficulty,
      isActive: _filterActive,
      isDuplicate: _filterDuplicate,
    );

    if (mounted) {
      setState(() {
        _puzzles = puzzles;
        _isLoading = false;
      });
      _loadStats();
    }
  }

  Future<void> _loadStats() async {
    setState(() => _isLoadingStats = true);
    final stats = await _adminService.getDetailedPuzzleStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoadingStats = false;
      });
    }
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedPuzzles.contains(id)) {
        _selectedPuzzles.remove(id);
        if (_selectedPuzzles.isEmpty) _isSelectionMode = false;
      } else {
        _selectedPuzzles.add(id);
        _isSelectionMode = true;
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedPuzzles.clear();
      _isSelectionMode = false;
    });
  }

  void _selectAll() {
    setState(() {
      _selectedPuzzles.clear();
      _selectedPuzzles.addAll(_puzzles.map((p) => p['id'] as String));
      _isSelectionMode = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Column(
      children: [
        // Selection Toolbar (Sticky)
        if (_isSelectionMode) _buildSelectionToolbar(),

        // Stats Header
        if (!_isSelectionMode && _showStats) _buildStatsHeader(isDesktop),

        // Filter Bar (Sticky)
        _buildFilterBar(isDesktop),

        // Content
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AdminColors.primary),
                )
              : _puzzles.isEmpty
                  ? _buildEmptyState()
                  : _buildPuzzlesList(isDesktop),
        ),
      ],
    );
  }

  Widget _buildSelectionToolbar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AdminColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isSmall = constraints.maxWidth < 600;
          return Row(
            children: [
              IconButton(
                onPressed: _clearSelection,
                icon: const Icon(Icons.close, color: Colors.white),
                tooltip: 'إلغاء التحديد',
              ),
              const SizedBox(width: 8),
              if (_selectedPuzzles.length < _puzzles.length)
                TextButton.icon(
                  onPressed: _selectAll,
                  icon: const Icon(Icons.select_all, color: Colors.white),
                  label: Text('تحديد الكل', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 13)),
                ),
              const SizedBox(width: 8),
              if (!isSmall)
                Expanded(
                  child: Text(
                    'تم تحديد ${_selectedPuzzles.length}',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Text(
                  '${_selectedPuzzles.length}',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              const SizedBox(width: 8),
              // Bulk Actions - Scrollable to prevent overflow
              Expanded(
                flex: isSmall ? 1 : 0,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _BulkActionBtn(
                        icon: Icons.check_circle_outline,
                        label: 'تفعيل',
                        onPressed: () => _handleBulkUpdate({'is_active': true}),
                      ),
                      const SizedBox(width: 8),
                      _BulkActionBtn(
                        icon: Icons.pause_circle_outline,
                        label: 'تعطيل',
                        onPressed: () => _handleBulkUpdate({'is_active': false}),
                      ),
                      const SizedBox(width: 8),
                      _BulkActionBtn(
                        icon: Icons.delete_outline,
                        label: 'حذف',
                        isDanger: true,
                        onPressed: _handleBulkDelete,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ).animate().slideY(begin: -1, end: 0);
  }

  Widget _buildStatsHeader(bool isDesktop) {
    if (_isLoadingStats) return const SizedBox(height: 100);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: isDesktop ? Axis.horizontal : Axis.vertical,
            physics: const BouncingScrollPhysics(),
            child: isDesktop 
              ? Row(
                  children: [
                    _buildBasicStats(isDesktop),
                    const SizedBox(width: 32),
                    _buildTypeChart(),
                  ],
                )
              : Column(
                  children: [
                    _buildBasicStats(isDesktop),
                    const SizedBox(height: 20),
                    _buildTypeChart(),
                  ],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicStats(bool isDesktop) {
    final cardPadding = isDesktop ? 16.0 : 8.0;
    return Row(
      children: [
        SizedBox(
          width: isDesktop ? 200 : 110,
          child: AnimatedStatCard(
            title: 'إجمالي الألغاز',
            value: '${_stats['total'] ?? 0}',
            icon: Icons.extension,
            color: AdminColors.primary,
          ),
        ),
        SizedBox(width: cardPadding),
        SizedBox(
          width: isDesktop ? 200 : 110,
          child: AnimatedStatCard(
            title: 'نشط / معطل',
            value: '${_stats['active'] ?? 0} / ${_stats['inactive'] ?? 0}',
            icon: Icons.bolt,
            color: AdminColors.success,
          ),
        ),
        SizedBox(width: cardPadding),
        SizedBox(
          width: isDesktop ? 200 : 110,
          child: AnimatedStatCard(
            title: 'إجمالي الاستخدام',
            value: '${_stats['total_usage'] ?? 0}',
            icon: Icons.play_arrow,
            color: AdminColors.accent,
          ),
        ),
      ],
    );
  }

  Widget _buildTypeChart() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DonutChart(
          size: 100,
          strokeWidth: 12,
          data: [
            DonutChartData(
              label: 'Anagram',
              value: (_stats['by_type']?['anagram'] ?? 0).toDouble(),
              color: AdminColors.primary,
            ),
            DonutChartData(
              label: 'Word Builder',
              value: (_stats['by_type']?['word_builder'] ?? 0).toDouble(),
              color: AdminColors.accent,
            ),
          ],
          centerWidget: Text(
            'النوع',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 16),
        _buildLegend([
          _LegendItem('Anagram', AdminColors.primary),
          _LegendItem('Word Builder', AdminColors.accent),
        ]),
      ],
    );
  }

  Widget _buildFilterBar(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      decoration: BoxDecoration(
        color: AdminColors.background.withOpacity(0.5),
      ),
      child: Column(
        children: [
          // 🔍 Large Floating Search Bar
          Container(
            height: 50, // More compact
            decoration: BoxDecoration(
              color: AdminColors.surfaceLight.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AdminColors.divider),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => _loadPuzzles(),
                    style: GoogleFonts.cairo(color: AdminColors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'بحث...',
                      hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded, color: AdminColors.primary, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty 
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _loadPuzzles();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                  ),
                ),
                // 📊 Toggle Stats Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Tooltip(
                    message: _showStats ? 'إخفاء الإحصائيات' : 'إظهار الإحصائيات',
                    child: InkWell(
                      onTap: () => setState(() => _showStats = !_showStats),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _showStats ? AdminColors.primary.withOpacity(0.1) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _showStats ? Icons.bar_chart_rounded : Icons.show_chart_rounded,
                          color: _showStats ? AdminColors.primary : AdminColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 16),
          
          // 🏷️ Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _SaaSFilterChip(
                  label: 'الفئة',
                  selected: _filterType ?? 'all',
                  onTap: () => _showFilterPicker('type'),
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'الصعوبة',
                  selected: _filterDifficulty ?? 'all',
                  onTap: () => _showFilterPicker('difficulty'),
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'اللغة',
                  selected: _filterLanguage ?? 'all',
                  onTap: () => _showFilterPicker('language'),
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'نشط',
                  selected: _filterActive == null ? 'all' : (_filterActive! ? 'نشط' : 'معطل'),
                  onTap: () => _showFilterPicker('status'),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 16),

          // ⚡ Quick Actions
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTopActionBtn('إضافة لغز', Icons.add_rounded, AdminColors.primary, _showAddPuzzleDialog),
                const SizedBox(width: 12),
                _buildTopActionBtn('استيراد JSON', Icons.cloud_upload_rounded, AdminColors.info, _showImportDialog),
                const SizedBox(width: 12),
                _buildTopActionBtn('تصدير JSON', Icons.copy_all_rounded, AdminColors.success, _exportPuzzles),
                const SizedBox(width: 12),
                _buildTopActionBtn('إصلاح اللغات', Icons.auto_fix_high_rounded, AdminColors.warning, _repairLanguage),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  bool _hasActiveFilters() {
    return _filterLanguage != null ||
        _filterType != null ||
        _filterDifficulty != null ||
        _filterActive != null ||
        _filterDuplicate != null;
  }

  void _clearFilters() {
    setState(() {
      _filterLanguage = null;
      _filterType = null;
      _filterDifficulty = null;
      _filterActive = null;
      _filterDuplicate = null;
    });
    _loadPuzzles();
  }

  void _showFilterPicker(String filterType) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AdminColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  filterType == 'type' ? 'تصفية حسب النوع' :
                  filterType == 'difficulty' ? 'تصفية حسب الصعوبة' :
                  filterType == 'language' ? 'تصفية حسب اللغة' : 'تصفية حسب الحالة',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
              ),
              if (filterType == 'type') ...[
                _buildFilterOption('الكل', null, _filterType),
                _buildFilterOption('Anagram', 'anagram', _filterType),
                _buildFilterOption('Word Builder', 'word_builder', _filterType),
              ] else if (filterType == 'difficulty') ...[
                _buildFilterOption('الكل', null, _filterDifficulty),
                _buildFilterOption('سهل', 'easy', _filterDifficulty),
                _buildFilterOption('متوسط', 'medium', _filterDifficulty),
                _buildFilterOption('صعب', 'hard', _filterDifficulty),
                _buildFilterOption('خبير (Expert)', 'expert', _filterDifficulty), // 💀 Expert Option
              ] else if (filterType == 'language') ...[
                _buildFilterOption('الكل', null, _filterLanguage),
                _buildFilterOption('العربية', 'ar', _filterLanguage),
                _buildFilterOption('English', 'en', _filterLanguage),
              ] else if (filterType == 'status') ...[
                _buildFilterOption('الكل', null, _filterActive),
                _buildFilterOption('نشط', true, _filterActive),
                _buildFilterOption('معطل', false, _filterActive),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String label, dynamic value, dynamic groupValue) {
    final isSelected = value == groupValue;
    return ListTile(
      leading: Icon(
        isSelected ? Icons.check_circle : Icons.circle_outlined,
        color: isSelected ? AdminColors.primary : AdminColors.textSecondary,
      ),
      title: Text(label, style: GoogleFonts.cairo(color: Colors.white)),
      onTap: () {
        setState(() {
          if (value is bool) {
            _filterActive = value;
          } else if (value is String) {
            if (_isValidType(value)) _filterType = value;
            if (_isValidDifficulty(value)) _filterDifficulty = value;
            if (value == 'ar' || value == 'en') _filterLanguage = value;
          } else {
            if (_filterType == groupValue) _filterType = null;
            if (_filterDifficulty == groupValue) _filterDifficulty = null;
            if (_filterLanguage == groupValue) _filterLanguage = null;
            if (_filterActive == groupValue) _filterActive = null;
          }
          _loadPuzzles();
        });
        Navigator.pop(context);
      },
    );
  }
  
  bool _isValidType(String v) => ['anagram', 'word_builder'].contains(v);
  bool _isValidDifficulty(String v) => ['easy', 'medium', 'hard', 'expert'].contains(v);

  Future<void> _handleBulkUpdate(Map<String, dynamic> updates) async {
    final selectedDocs = _puzzles.where((p) => _selectedPuzzles.contains(p['id'])).toList();
    final count = await _adminService.bulkUpdatePuzzles(selectedDocs, updates);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم تحديث $count لغز بنجاح'), backgroundColor: AdminColors.success),
      );
      _clearSelection();
      _loadPuzzles();
    }
  }

  Future<void> _repairLanguage() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Text('إصلاح اللغات', style: GoogleFonts.cairo(color: AdminColors.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('سيقوم هذا بإضافة حقل اللغة "العربية" لجميع الألغاز التي تفتقده. هل أنت متأكد؟', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.warning),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إصلاح'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('جاري بدء عملية الإصلاح...'), backgroundColor: AdminColors.info),
      );
      
      final count = await _adminService.fixMissingLanguageFields();
      
      if (mounted) {
        if (count >= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تم إصلاح $count لغز بنجاح'), backgroundColor: AdminColors.success),
          );
          _loadPuzzles();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشلت عملية الإصلاح'), backgroundColor: AdminColors.error),
          );
        }
      }
    }
  }

  Future<void> _handleBulkDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Text('حذف جماعي', style: GoogleFonts.cairo(color: AdminColors.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف ${_selectedPuzzles.length} لغز؟', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final selectedDocs = _puzzles.where((p) => _selectedPuzzles.contains(p['id'])).toList();
      final count = await _adminService.bulkDeletePuzzles(selectedDocs);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم حذف $count لغز بنجاح'), backgroundColor: AdminColors.success),
        );
        _clearSelection();
        _loadPuzzles();
      }
    }
  }

  Future<void> _handleToggle(Map<String, dynamic> puzzle) async {
    final isActive = puzzle['is_active'] ?? true;
    final puzzleId = puzzle['id'] as String;
    
    // 🏰 Determine collection
    String collection;
    if (puzzle.containsKey('collection') && puzzle['collection'] != null) {
      collection = puzzle['collection'];
    } else {
      collection = (puzzle['difficulty'] == 'expert' || puzzle['difficulty'] == 'hard') ? 'expert_puzzles' : 'puzzles';
    }
    
    final success = await _adminService.updatePuzzleWithLog(
      puzzleId,
      {'is_active': !isActive},
      isActive ? AuditAction.puzzleDeactivated : AuditAction.puzzleActivated,
      'تم ${isActive ? "تعطيل" : "تفعيل"} اللغز: $puzzleId',
      collection: collection,
    );

    if (success && mounted) {
      _loadPuzzles();
    }
  }

  Future<void> _handleDelete(Map<String, dynamic> puzzle) async {
    final puzzleId = puzzle['id'] as String;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Text('حذف اللغز', style: GoogleFonts.cairo(color: AdminColors.textPrimary, fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف هذا اللغز نهائياً؟', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // 🏰 Determine collection
        String collection;
        if (puzzle.containsKey('collection') && puzzle['collection'] != null) {
          collection = puzzle['collection'];
        } else {
          collection = (puzzle['difficulty'] == 'expert' || puzzle['difficulty'] == 'hard') ? 'expert_puzzles' : 'puzzles';
        }
        
        await FirebaseFirestore.instance.collection(collection).doc(puzzleId).delete();
        await _adminService.logAction(
          action: AuditAction.puzzleDeleted,
          description: 'تم حذف اللغز: $puzzleId',
          targetId: puzzleId,
          targetType: 'puzzle',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حذف اللغز بنجاح'), backgroundColor: AdminColors.success),
          );
          _loadPuzzles();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('فشل الحذف: $e'), backgroundColor: AdminColors.error),
          );
        }
      }
    }
  }

  void _previewPuzzle(Map<String, dynamic> puzzle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.background,
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AdminColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      puzzle['type'] == 'anagram' ? Icons.shuffle : Icons.apps,
                      color: AdminColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'معاينة اللغز',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          'ID: ${puzzle['id']}',
                          style: GoogleFonts.courierPrime(
                            color: AdminColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Game Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AdminColors.divider),
                  boxShadow: [
                    BoxShadow(
                      color: AdminColors.primary.withValues(alpha: 0.2),
                      blurRadius: 20,
                      spreadRadius: -5,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    // Word / Scrambled
                    Text(
                      puzzle['type'] == 'anagram' 
                        ? (puzzle['scrambled'] ?? puzzle['scramled'] ?? '---').toString().toUpperCase() 
                        : (puzzle['word'] ?? '---').toString().toUpperCase(),
                      style: GoogleFonts.outfit(
                        color: AdminColors.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (puzzle['hint'] != null && puzzle['hint'].toString().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AdminColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          puzzle['hint'],
                          style: GoogleFonts.cairo(color: AdminColors.accent, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Details
              _PreviewRow('الكلمة الحل:', puzzle['word'] ?? '-'),
              _PreviewRow('النوع:', puzzle['type'] == 'anagram' ? 'Anagram' : 'Word Builder'),
              _PreviewRow('الصعوبة:', _getDifficultyLabel(puzzle['difficulty'])),
              _PreviewRow('اللغة:', puzzle['language'] == 'ar' ? 'العربية' : 'English'),
              _PreviewRow('النقاط:', '${puzzle['points'] ?? 10}'),
              
              if (puzzle['target_words'] != null)
                _PreviewRow('كلمات فرعية:', (puzzle['target_words'] as List).join('، ')),

              const SizedBox(height: 24),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text('إغلاق والمعاودة', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.extension_off,
            size: 80,
            color: AdminColors.textSecondary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد ألغاز',
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          GradientButton(
            text: 'إضافة لغز جديد',
            icon: Icons.add,
            gradient: AdminColors.primaryGradient,
            onPressed: () => _showAddPuzzleDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildPuzzlesList(bool isDesktop) {
    return RefreshIndicator(
      onRefresh: _loadPuzzles,
      child: isDesktop ? _buildPuzzlesTable() : _buildPuzzlesCards(),
    );
  }

  Widget _buildPuzzlesTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Count Display (Modern Card)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              gradient: AdminColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AdminColors.primary.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إجمالي الألغاز',
                      style: GoogleFonts.cairo(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_puzzles.length}',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.dashboard_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),

          Container(
            decoration: BoxDecoration(
              color: AdminColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.divider),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: const BoxDecoration(
                    color: AdminColors.secondary, // Dark Navy Header
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      // Index Header
                      SizedBox(
                        width: 40,
                        child: Text(
                          '#',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      
                      // Select All Checkbox
                      SizedBox(
                        width: 40,
                        child: Checkbox(
                          value: _selectedPuzzles.length == _puzzles.length && _puzzles.isNotEmpty,
                          onChanged: (val) {
                            if (val == true) {
                              _selectAll();
                            } else {
                              _clearSelection();
                            }
                          },
                          activeColor: AdminColors.primary,
                          checkColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                        ),
                      ),
                      const SizedBox(width: 12),

                      _TableHeader('الكلمة/اللغز', flex: 2, isWhite: true),
                      _TableHeader('النوع', flex: 1, isWhite: true),
                      _TableHeader('اللغة', flex: 1, isWhite: true),
                      _TableHeader('الصعوبة', flex: 1, isWhite: true),
                      _TableHeader('الحالة', flex: 1, isWhite: true),
                      _TableHeader('الاستخدام', flex: 1, isWhite: true),
                      _TableHeader('إجراءات', flex: 1, isWhite: true),
                    ],
                  ),
                ),

                // Rows
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _puzzles.length,
                  separatorBuilder: (context, index) => Divider(color: AdminColors.divider.withOpacity(0.4), height: 1),
                  itemBuilder: (context, index) {
                    final puzzle = _puzzles[index];
                    final puzzleId = puzzle['id'] as String;
                    return _PuzzleTableRow(
                      puzzle: puzzle,
                      index: index, // Passing Index
                      isSelected: _selectedPuzzles.contains(puzzleId),
                      onSelect: (val) => _toggleSelection(puzzleId),
                      onEdit: () => _editPuzzle(puzzle),
                      onToggle: () => _handleToggle(puzzle),
                      onDelete: () => _handleDelete(puzzle),
                      onPreview: () => _previewPuzzle(puzzle),
                    ).animate().fadeIn(delay: Duration(milliseconds: 30 * index)).slideX(begin: 0.05, end: 0);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPuzzlesCards() {
    return Column(
      children: [
        if (_puzzles.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Checkbox(
                  value: _selectedPuzzles.length == _puzzles.length && _puzzles.isNotEmpty,
                  onChanged: (val) {
                    if (val == true) {
                      _selectAll();
                    } else {
                      _clearSelection();
                    }
                  },
                  activeColor: AdminColors.primary,
                ),
                Text(
                  'تحديد الكل (${_puzzles.length})',
                  style: GoogleFonts.cairo(color: AdminColors.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _puzzles.length,
            itemBuilder: (context, index) {
              final puzzle = _puzzles[index];
              final puzzleId = puzzle['id'] as String;
              return _PuzzleCard(
                puzzle: puzzle,
                index: index, // Pass Index
                isSelected: _selectedPuzzles.contains(puzzleId),
                onSelect: (val) => _toggleSelection(puzzleId),
                onEdit: () => _editPuzzle(puzzle),
                onToggle: () => _handleToggle(puzzle),
                onDelete: () => _handleDelete(puzzle),
                onPreview: () => _previewPuzzle(puzzle),
              ).animate().fadeIn(delay: Duration(milliseconds: 50 * index));
            },
          ),
        ),
      ],
    );
  }

  void _showAddPuzzleDialog() {
    final wordController = TextEditingController();
    final hintController = TextEditingController();
    String selectedLanguage = 'ar';
    String selectedType = 'anagram';
    String selectedDifficulty = 'easy';
    bool isExpert = false; // 💀 Expert/Hard Toggle

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AdminColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'إضافة لغز جديد',
            style: GoogleFonts.cairo(
              color: AdminColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Language
                AdminDialogDropdown(
                  label: 'اللغة',
                  value: selectedLanguage,
                  items: const [
                    DropdownMenuItem(value: 'ar', child: Text('عربي')),
                    DropdownMenuItem(value: 'en', child: Text('إنجليزي')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedLanguage = v!),
                ),
                const SizedBox(height: 16),

                // Type
                AdminDialogDropdown(
                  label: 'النوع',
                  value: selectedType,
                  items: const [
                    DropdownMenuItem(value: 'anagram', child: Text('Anagram')),
                    DropdownMenuItem(value: 'word_builder', child: Text('Word Builder')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedType = v!),
                ),
                const SizedBox(height: 16),

                // Difficulty
                AdminDialogDropdown(
                  label: 'الصعوبة',
                  value: selectedDifficulty,
                  items: const [
                    DropdownMenuItem(value: 'easy', child: Text('سهل')),
                    DropdownMenuItem(value: 'medium', child: Text('متوسط')),
                    DropdownMenuItem(value: 'hard', child: Text('صعب')),
                  ],
                  onChanged: (v) => setDialogState(() => selectedDifficulty = v!),
                ),
                const SizedBox(height: 16),

                // Expert/Hard Toggle
                SwitchListTile(
                  title: Text('لغز للمحترفين (Hard Collection)', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                  subtitle: Text('سيتم حفظه في مجموعة الألغاز الصعبة جداً', style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
                  value: isExpert,
                  activeColor: AdminColors.error,
                  onChanged: (v) => setDialogState(() => isExpert = v),
                ),
                const SizedBox(height: 16),

                // Word
                AdminDialogTextField(
                  controller: wordController,
                  label: 'الكلمة',
                  hint: 'أدخل الكلمة...',
                ),
                const SizedBox(height: 16),

                // Hint
                AdminDialogTextField(
                  controller: hintController,
                  label: 'التلميح',
                  hint: 'أدخل التلميح...',
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'إلغاء',
                style: GoogleFonts.cairo(color: AdminColors.textSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
              ),
              onPressed: () async {
                if (wordController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الرجاء إدخال الكلمة')),
                  );
                  return;
                }

                try {
                  final word = wordController.text.trim();
                  final scrambled = (word.split('')..shuffle()).join('');
                  
                  // 🏰 Choose Collection based on Expert Toggle
                  final collectionName = isExpert 
                      ? FirebaseConstants.collectionExpertPuzzles 
                      : FirebaseConstants.collectionPuzzles;

                  await FirebaseFirestore.instance.collection(collectionName).add({
                    'word': word,
                    'scrambled': scrambled,
                    'hint': hintController.text,
                    'language': selectedLanguage,
                    'type': selectedType,
                    'difficulty': selectedDifficulty,
                    'points': selectedDifficulty == 'easy' ? 10 : selectedDifficulty == 'medium' ? 20 : 30,
                    'is_active': true,
                    'usage_count': 0,
                    'created_at': Timestamp.now(),
                    'hash': word.toLowerCase().hashCode.toString(),
                  });

                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إضافة اللغز'),
                        backgroundColor: AdminColors.success,
                      ),
                    );
                    _loadPuzzles();
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('فشل الإضافة: $e'),
                        backgroundColor: AdminColors.error,
                      ),
                    );
                  }
                }
              },
              child: Text(
                'إضافة',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImportDialog() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PuzzleImportScreen(adminService: _adminService),
      ),
    );

    if (result == true) {
      _loadPuzzles();
    }
  }

  Future<void> _exportPuzzles() async {
    final json = await _adminService.exportPuzzlesToJson(
      language: _filterLanguage,
      type: _filterType,
      difficulty: _filterDifficulty,
      puzzleIds: _selectedPuzzles.isNotEmpty ? _selectedPuzzles.toList() : null,
    );
    await Clipboard.setData(ClipboardData(text: json));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_selectedPuzzles.isNotEmpty 
            ? 'تم تصدير ${_selectedPuzzles.length} لغز بنجاح' 
            : 'تم تصدير كافة نتائج البحث بنجاح'),
          backgroundColor: AdminColors.success,
        ),
      );
    }
  }

  void _editPuzzle(Map<String, dynamic> puzzle) {
    AdminPuzzleEditDialog.show(context, puzzle, _loadPuzzles);
  }

  // End of _AdminPuzzlesTabState
  Widget _buildTopActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(label, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        shadowColor: color.withOpacity(0.4),
      ),
    );
  }
}

String _getDifficultyLabel(String? difficulty) {
  switch (difficulty) {
    case 'easy': return 'سهل';
    case 'medium': return 'متوسط';
    case 'hard': return 'صعب';
    default: return '-';
  }
}

Color _getDifficultyColor(String? difficulty) {
  switch (difficulty) {
    case 'easy': return AdminColors.success;
    case 'medium': return AdminColors.warning;
    case 'hard': return AdminColors.error;
    default: return AdminColors.textSecondary;
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _FilterDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AdminColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminColors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items,
          onChanged: onChanged,
          hint: Text(
            label,
            style: GoogleFonts.cairo(color: AdminColors.textSecondary),
          ),
          dropdownColor: AdminColors.surface,
          style: GoogleFonts.cairo(color: AdminColors.textPrimary),
          icon: const Icon(Icons.arrow_drop_down, color: AdminColors.textSecondary),
        ),
      ),
    );
  }
}


class _TableHeader extends StatelessWidget {
  final String text;
  final int flex;
  final bool isWhite;

  const _TableHeader(this.text, {this.flex = 1, this.isWhite = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: GoogleFonts.cairo(
          color: isWhite ? Colors.white : AdminColors.textSecondary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _PuzzleTableRow extends StatelessWidget {
  final Map<String, dynamic> puzzle;
  final int index; // Added index
  final bool isSelected;
  final ValueChanged<bool?> onSelect;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onPreview;

  const _PuzzleTableRow({
    required this.puzzle,
    required this.index, // Added index
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = puzzle['is_active'] ?? true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? AdminColors.primary.withOpacity(0.1) : null,
        border: Border(bottom: BorderSide(color: AdminColors.divider.withOpacity(0.4))),
      ),
      child: Row(
        children: [
          // Index Display
          SizedBox(
            width: 40,
            child: Text(
              '#${index + 1}',
              style: GoogleFonts.plusJakartaSans(
                color: AdminColors.textSecondary.withOpacity(0.3),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          
          // Select Checkbox
          SizedBox(
            width: 40,
            child: Checkbox(
              value: isSelected,
              onChanged: onSelect,
              activeColor: AdminColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),

          // Word & Details
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: onPreview,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      puzzle['word'] ?? puzzle['id'] ?? '-',
                      style: GoogleFonts.cairo(
                        color: AdminColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (puzzle['hint'] != null && puzzle['hint'].toString().isNotEmpty)
                      Text(
                        puzzle['hint'],
                        style: GoogleFonts.cairo(
                          color: AdminColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Type
          Expanded(
            child: StatusBadge(
              text: puzzle['type'] == 'anagram' ? 'Anagram' : 'Word Builder',
              color: puzzle['type'] == 'anagram'
                  ? AdminColors.primary
                  : AdminColors.accent,
            ),
          ),

          // Language
          Expanded(
            child: Text(
              puzzle['language'] == 'ar' ? '🇸🇦 عربي' : '🇺🇸 English',
              style: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 13),
            ),
          ),

          // Difficulty
          Expanded(
            child: StatusBadge(
              text: _getDifficultyLabel(puzzle['difficulty']),
              color: _getDifficultyColor(puzzle['difficulty']),
            ),
          ),

          // Status & Quick Toggle
          Expanded(
            child: Row(
              children: [
                Switch.adaptive(
                  value: isActive,
                  activeColor: AdminColors.success,
                  onChanged: (v) => onToggle(),
                ),
                const SizedBox(width: 4),
                StatusBadge(
                  text: isActive ? 'نشط' : 'معطل',
                  color: isActive ? AdminColors.success : AdminColors.error,
                  icon: isActive ? Icons.check_circle : Icons.cancel,
                ),
              ],
            ),
          ),

          // Actions
          SizedBox(
            width: 160,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _ActionButton(
                  icon: Icons.visibility_outlined,
                  color: AdminColors.info,
                  onPressed: onPreview,
                  tooltip: 'معاينة',
                ),
                _ActionButton(
                  icon: Icons.edit_outlined,
                  color: AdminColors.warning,
                  onPressed: onEdit,
                  tooltip: 'تعديل',
                ),
                _ActionButton(
                  icon: Icons.delete_outline,
                  color: AdminColors.error,
                  onPressed: onDelete,
                  tooltip: 'حذف',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: Colors.white),
      label: Text(label, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 3,
        shadowColor: color.withOpacity(0.4),
      ),
    );
  }
}

class _PuzzleCard extends StatelessWidget {
  final Map<String, dynamic> puzzle;
  final int index; // Added Index
  final bool isSelected;
  final ValueChanged<bool?> onSelect;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onPreview;

  const _PuzzleCard({
    required this.puzzle,
    required this.index, // Added Index
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = puzzle['is_active'] ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: isSelected 
                ? AdminColors.primary.withOpacity(0.2) 
                : Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: isSelected ? AdminColors.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPreview,
            onLongPress: () => onSelect(!isSelected),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Word and Type
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  puzzle['word'] ?? puzzle['id'] ?? '-',
                                  style: GoogleFonts.cairo(
                                    color: AdminColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '#${index + 1}',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: AdminColors.textSecondary.withOpacity(0.3),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(
                              text: puzzle['type'] == 'anagram' ? 'Anagram' : 'Word Builder',
                              color: puzzle['type'] == 'anagram'
                                  ? AdminColors.primary
                                  : AdminColors.accent,
                            ),
                          ],
                        ),
                      ),
                      
                      // Checkbox for selection
                      Checkbox(
                        value: isSelected,
                        onChanged: onSelect,
                        activeColor: AdminColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ],
                  ),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1),
                  ),
                  
                  Row(
                    children: [
                      _buildTag(
                        _getDifficultyLabel(puzzle['difficulty']),
                        _getDifficultyColor(puzzle['difficulty']),
                      ),
                      const SizedBox(width: 8),
                      _buildTag(
                        puzzle['language'] == 'ar' ? '🇸🇦 عربي' : '🇺🇸 English',
                        AdminColors.info,
                      ),
                      const Spacer(),
                      // Quick Status Toggle
                      Column(
                        children: [
                          Switch.adaptive(
                            value: isActive,
                            activeColor: AdminColors.success,
                            onChanged: (v) => onToggle(),
                          ),
                          Text(
                            isActive ? 'نشط' : 'معطل',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              color: isActive ? AdminColors.success : AdminColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ActionButton(
                        icon: Icons.visibility_outlined,
                        color: AdminColors.info,
                        onPressed: onPreview,
                        label: 'معاينة',
                      ),
                      _ActionButton(
                        icon: Icons.edit_outlined,
                        color: AdminColors.warning,
                        onPressed: onEdit,
                        label: 'تعديل',
                      ),
                      _ActionButton(
                        icon: Icons.delete_outline,
                        color: AdminColors.error,
                        onPressed: onDelete,
                        label: 'حذف',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎨 NEW HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════

class _BulkActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isDanger;

  const _BulkActionBtn({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withOpacity(0.1),
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _ToolbarBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _ToolbarBtn({required this.icon, required this.color, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 20),
        onPressed: onPressed,
      ),
    );
  }
}

class _StyleToggle extends StatelessWidget {
  final String label;
  final Map<String, String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const _StyleToggle({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label:',
          style: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AdminColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: options.entries.map((e) {
              final isSelected = selected == e.key;
              return GestureDetector(
                onTap: () => onSelected(e.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AdminColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    e.value,
                    style: GoogleFonts.cairo(
                      color: isSelected ? Colors.white : AdminColors.textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

Widget _buildFilterChips({
  required String label,
  required String? current,
  required Map<String, String> options,
  required ValueChanged<String?> onSelected,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$label:',
        style: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 13),
      ),
      const SizedBox(width: 8),
      Wrap(
        spacing: 8,
        children: options.entries.map((e) {
          final isSelected = current == e.key;
          return ChoiceChip(
            label: Text(e.value),
            selected: isSelected,
            onSelected: (val) => onSelected(val ? e.key : null),
            backgroundColor: AdminColors.surfaceLight,
            selectedColor: AdminColors.primary,
            labelStyle: GoogleFonts.cairo(
              color: isSelected ? Colors.white : AdminColors.textSecondary,
              fontSize: 12,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            side: BorderSide.none,
            showCheckmark: false,
          );
        }).toList(),
      ),
    ],
  );
}

Widget _buildLegend(List<_LegendItem> items) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: items,
  );
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendItem(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(label, style: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

Widget _buildTag(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Text(
      text,
      style: GoogleFonts.cairo(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final String? label;
  final String? tooltip;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
    this.label,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 16),
            label: Text(
              label!,
              style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color.withOpacity(0.15),
              foregroundColor: color,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      );
    }

    return IconButton(
      icon: Icon(icon, size: 20),
      color: color,
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.all(8),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.cairo(
                color: AdminColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaaSFilterChip extends StatelessWidget {
  final String label;
  final String selected;
  final VoidCallback onTap;

  const _SaaSFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = selected != 'all';
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: hasValue ? AdminColors.primary.withOpacity(0.15) : AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? AdminColors.primary : AdminColors.divider,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$label:',
              style: GoogleFonts.cairo(
                color: AdminColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              _getLabel(selected),
              style: GoogleFonts.cairo(
                color: hasValue ? AdminColors.primary : AdminColors.textPrimary,
                fontWeight: hasValue ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: hasValue ? AdminColors.primary : AdminColors.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  String _getLabel(String val) {
    switch (val) {
      case 'anagram': return 'Anagram';
      case 'word_builder': return 'Word Builder';
      case 'easy': return 'سهل';
      case 'medium': return 'متوسط';
      case 'hard': return 'صعب';
      case 'ar': return 'العربية';
      case 'en': return 'English';
      case 'all': return 'الكل';
      default: return val;
    }
  }
}




