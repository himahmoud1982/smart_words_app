// lib/screens/admin/tabs/admin_chapters_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

class AdminChaptersTab extends StatefulWidget {
  const AdminChaptersTab({super.key});

  @override
  State<AdminChaptersTab> createState() => _AdminChaptersTabState();
}

class _AdminChaptersTabState extends State<AdminChaptersTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _chapters = [];
  int _totalPuzzles = 0;
  int _remainingPuzzles = 0;
  int _puzzlesPerLevel = 3;
  int _bossPuzzlesPerLevel = 7;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final chapters = await _adminService.getChapters();
      final stats = await _adminService.getDetailedPuzzleStats();
      final config = await _adminService.getGameConfig();
      
      int puzzlesPerLevel = config?['game_settings']?['puzzles_per_level'] ?? 3;
      int bossPuzzlesPerLevel = config?['game_settings']?['boss_puzzles_per_level'] ?? 7;

      // Calculate remaining puzzles
      int puzzlesUsed = 0;
      for (var ch in chapters) {
        final levels = ch['levels'] as List? ?? [];
        for (var l in levels) {
          int levelNum = l['level_number'] as int? ?? 0;
          puzzlesUsed += (levelNum % 10 == 0) ? bossPuzzlesPerLevel : puzzlesPerLevel;
        }
      }
      
      final totalActive = stats['active'] as int? ?? 0;

      setState(() {
        _chapters = chapters;
        _totalPuzzles = totalActive;
        _remainingPuzzles = totalActive - puzzlesUsed;
        _puzzlesPerLevel = puzzlesPerLevel;
        _bossPuzzlesPerLevel = bossPuzzlesPerLevel;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading chapters data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGenerate() async {
    setState(() => _isGenerating = true);
    final result = await _adminService.autoGenerateChapters();
    setState(() => _isGenerating = false);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم توليد ${result['generated']} فصل جديد بنجاح!', style: GoogleFonts.cairo()),
          backgroundColor: AdminColors.success,
        ),
      );
      _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'فشل التوليد', style: GoogleFonts.cairo()),
          backgroundColor: AdminColors.error,
        ),
      );
    }
  }

  Future<void> _handleDeleteLast() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: Text('حذف الفصل الأخير', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف الفصل رقم ${_chapters.last['chapter_number']}؟ لا يمكن التراجع عن هذه الخطوة.', style: GoogleFonts.cairo()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('إلغاء', style: GoogleFonts.cairo())),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
            child: Text('حذف', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await _adminService.deleteLastChapter();
      if (success) {
        _loadData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AdminColors.primary));
    }

    final int totalLevels = _chapters.fold(0, (sum, ch) => sum + (ch['levels'] as List? ?? []).length);
    final bool canGenerate = _remainingPuzzles >= 60;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📊 Stats Header
            _buildHeaderStats(totalLevels),
            
            const SizedBox(height: 32),

            // 🚀 Smart Action Card
            if (_remainingPuzzles > 0)
              _buildActionCard(canGenerate),

            const SizedBox(height: 32),

            // 📜 Chapters List
            _buildChaptersList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStats(int totalLevels) {
    return Row(
      children: [
        Expanded(child: _buildStatCard('إجمالي الفصول', '${_chapters.length}', Icons.map_rounded, AdminColors.primary)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('إجمالي المستويات', '$totalLevels', Icons.layers_rounded, AdminColors.accent)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('ألغاز متاحة', '$_remainingPuzzles', Icons.extension_rounded, AdminColors.success)),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildChaptersList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'قائمة الفصول',
              style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: AdminColors.textPrimary),
            ),
            if (_chapters.isNotEmpty)
              TextButton.icon(
                onPressed: _handleDeleteLast,
                icon: const Icon(Icons.delete_sweep_rounded, color: AdminColors.error),
                label: Text('حذف الفصل الأخير', style: GoogleFonts.cairo(color: AdminColors.error)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_chapters.isEmpty)
          _buildEmptyState()
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _chapters.length,
            itemBuilder: (context, index) => _buildChapterCard(_chapters[index]),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.map_outlined, size: 80, color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 16),
            Text('لا توجد فصول حالياً. ابدأ بتوليد فصول جديدة!', style: GoogleFonts.cairo(color: Colors.white54)),
          ],
        ),
      ).animate().fadeIn(),
    );
  }

  Widget _buildChapterCard(Map<String, dynamic> chapter) {
    final levels = chapter['levels'] as List? ?? [];
    final themeColor = Color(int.parse(chapter['theme_color'] ?? '0xFF4CAF50'));
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AdminColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: AdminColors.divider),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: themeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text('${chapter['chapter_number']}', style: TextStyle(color: themeColor, fontWeight: FontWeight.bold))),
          ),
          title: Text(chapter['title'] ?? 'فصل بدون عنوان', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
          subtitle: Text('${levels.length} مستوى • المظهر: ${chapter['theme_name']}', style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
          trailing: IconButton(
            icon: const Icon(Icons.edit_note_rounded, color: AdminColors.primary),
            onPressed: () => _showChapterEditDialog(chapter),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: levels.map<Widget>((l) => _buildLevelChip(chapter, l)).toList(),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms * _chapters.indexOf(chapter)).slideX(begin: 0.05);
  }

  Widget _buildLevelChip(Map<String, dynamic> chapter, Map<String, dynamic> level) {
    final isBoss = (level['level_number'] as int) % 10 == 0;
    return InkWell(
      onTap: () => _showLevelDetails(chapter, level),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isBoss ? AdminColors.warning.withOpacity(0.1) : AdminColors.surfaceLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isBoss ? AdminColors.warning.withOpacity(0.5) : AdminColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'L${level['level_number']}',
              style: GoogleFonts.cairo(fontSize: 11, color: isBoss ? AdminColors.warning : AdminColors.textPrimary),
            ),
            if (isBoss) ...[
              const SizedBox(width: 4),
              const Icon(Icons.stars_rounded, size: 12, color: AdminColors.warning),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showLevelDetails(Map<String, dynamic> chapter, Map<String, dynamic> level) async {
    final int levelNum = level['level_number'];
    
    // Calculate offset based on puzzles per level logic
    int offset = 0;
    for (int i = 1; i < levelNum; i++) {
       offset += (i % 10 == 0) ? _bossPuzzlesPerLevel : _puzzlesPerLevel;
    }
    final int limit = (levelNum % 10 == 0) ? _bossPuzzlesPerLevel : _puzzlesPerLevel;

    showModalBottomSheet(
      context: context,
      backgroundColor: AdminColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => _LevelDetailsSheet(
        chapter: chapter,
        level: level,
        offset: offset,
        limit: limit,
        adminService: _adminService,
        onUpdate: _loadData,
      ),
    );
  }

  Future<void> _showChapterEditDialog(Map<String, dynamic> chapter) async {
    final titleController = TextEditingController(text: chapter['title']);
    String? selectedTheme = chapter['theme_name'];
    
    final themes = [
      {'name': 'forest', 'color': '0xFF4CAF50'},
      {'name': 'desert', 'color': '0xFFFF9800'},
      {'name': 'ocean', 'color': '0xFF2196F3'},
      {'name': 'magical', 'color': '0xFF9C27B0'},
      {'name': 'volcano', 'color': '0xFFF44336'},
    ];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AdminColors.surface,
          title: Text('تعديل الفصل ${chapter['chapter_number']}', style: GoogleFonts.cairo(color: AdminColors.textPrimary)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdminDialogTextField(controller: titleController, label: 'عنوان الفصل', hint: 'أدخل العنوان...'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedTheme,
                dropdownColor: AdminColors.surface,
                style: GoogleFonts.cairo(color: AdminColors.textPrimary),
                decoration: _fieldDecoration('الثيم'),
                items: themes.map((t) => DropdownMenuItem(
                  value: t['name'],
                  child: Row(
                    children: [
                      Container(width: 12, height: 12, color: Color(int.parse(t['color']!))),
                      const SizedBox(width: 8),
                      Text(t['name'] ?? ''),
                    ],
                  ),
                )).toList(),
                onChanged: (val) => setDialogState(() => selectedTheme = val),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('إلغاء')),
            ElevatedButton(
              onPressed: () async {
                final updates = {
                  'title': titleController.text,
                  'theme_name': selectedTheme,
                  'theme_color': themes.firstWhere((t) => t['name'] == selectedTheme)['color'],
                };
                await _adminService.updateChapter(chapter['id'], updates);
                if (mounted) Navigator.pop(ctx);
                _loadData();
              },
              child: Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
      filled: true,
      fillColor: AdminColors.surfaceLight,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.divider),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(value, style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
          Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildActionCard(bool canGenerate) {
    final int possibleChapters = _remainingPuzzles ~/ 60;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AdminColors.primary.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AdminColors.primary.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: -5,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AdminColors.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.auto_awesome_rounded, color: AdminColors.primary, size: 40),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  canGenerate ? 'ذكاء اصطناعي مكاني متاح!' : 'تحتاج للمزيد من الألغاز',
                  style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: AdminColors.textPrimary),
                ),
                Text(
                  canGenerate 
                    ? 'لديك ألغاز كافية لتوليد $possibleChapters فصول جديدة تلقائياً.'
                    : 'التوليد التلقائي يتطلب 60 لغزاً على الأقل للفصل الواحد (20 مستوى × 3 ألغاز).',
                  style: GoogleFonts.cairo(fontSize: 13, color: AdminColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          if (_isGenerating)
            const CircularProgressIndicator(color: AdminColors.primary)
          else
            ElevatedButton(
              onPressed: canGenerate ? _handleGenerate : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: Text(
                canGenerate ? 'توليد الفصول' : 'بانتظار الألغاز',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }
}

// ═══════════════════════════════════════════════════════════════
// 📑 LEVEL DETAILS SHEET (The "Global Control" Part)
// ═══════════════════════════════════════════════════════════════

class _LevelDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> chapter;
  final Map<String, dynamic> level;
  final int offset;
  final int limit;
  final EnhancedAdminService adminService;
  final VoidCallback onUpdate;

  const _LevelDetailsSheet({
    required this.chapter,
    required this.level,
    required this.offset,
    required this.limit,
    required this.adminService,
    required this.onUpdate,
  });

  @override
  State<_LevelDetailsSheet> createState() => _LevelDetailsSheetState();
}

class _LevelDetailsSheetState extends State<_LevelDetailsSheet> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _puzzles = [];
  late String _selectedType;
  late String _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.level['type'] ?? 'anagram';
    _selectedDifficulty = widget.level['difficulty'] ?? 'easy';
    _fetchPuzzles();
  }

  Future<void> _fetchPuzzles() async {
    setState(() => _isLoading = true);
    
    // 🛡️ 1. Get total count for this specific filter to calculate Circular Offset
    // We assume 'ar' as default language for now, or fetch from config
    final totalAvailable = await widget.adminService.countPuzzles(
      type: _selectedType,
      difficulty: _selectedDifficulty,
      language: 'ar', 
    );

    // 🔄 2. Calculate Circular Offset: This ensures we ALWAYS show puzzles even if pool is small
    final int effectiveOffset = totalAvailable > 0 ? (widget.offset % totalAvailable) : 0;
    
    print('🧩 Map Preview: Level ${widget.level['level_number']} | Real Offset: ${widget.offset} | Total Avail: $totalAvailable | Effective: $effectiveOffset');

    // 🚀 3. Fetch based on standard map logic but with circular offset
    final results = await widget.adminService.getPuzzlesWithFilters(
      limit: widget.limit,
      offset: effectiveOffset,
      type: _selectedType,
      difficulty: _selectedDifficulty,
      language: 'ar',
    );
    
    setState(() {
      _puzzles = results;
      _isLoading = false;
    });
  }

  Future<void> _handleSave() async {
    final updates = {
      'type': _selectedType,
      'difficulty': _selectedDifficulty,
    };
    final success = await widget.adminService.updateLevelData(
      widget.chapter['id'],
      widget.level['level_number'],
      updates,
    );
    if (success) {
      widget.onUpdate();
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('المستوى ${widget.level['level_number']}', style: GoogleFonts.cairo(fontSize: 24, fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
                  Text('الفصل ${widget.chapter['chapter_number']}: ${widget.chapter['title']}', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
                ],
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: AdminColors.textSecondary)),
            ],
          ),
          const Divider(height: 32, color: AdminColors.divider),
          
          // 🛠️ Settings Section
          Row(
            children: [
              Expanded(
                child: _buildDropdown('النوع', _selectedType, ['anagram', 'word_builder'], (val) {
                  if (val != null) setState(() => _selectedType = val);
                }),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDropdown('الصعوبة', _selectedDifficulty, ['easy', 'medium', 'hard'], (val) {
                  if (val != null) setState(() => _selectedDifficulty = val);
                }),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الألغاز المتوقعة لهذا المستوى 🧩', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
              TextButton.icon(onPressed: _fetchPuzzles, icon: const Icon(Icons.refresh, size: 16), label: Text('تحديث التوقعات', style: GoogleFonts.cairo(fontSize: 12))),
            ],
          ),
          const SizedBox(height: 8),
          
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _puzzles.isEmpty 
                  ? Center(child: Text('لا توجد ألغاز مطابقة للمعايير حالياً!', style: GoogleFonts.cairo(color: AdminColors.error)))
                  : ListView.builder(
                      itemCount: _puzzles.length,
                      itemBuilder: (context, idx) => _buildPuzzleItem(_puzzles[idx], idx),
                    ),
          ),
          
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text('تعديل وحفظ الإعدادات', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AdminColors.surfaceLight, borderRadius: BorderRadius.circular(12)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: AdminColors.surface,
              style: GoogleFonts.cairo(color: AdminColors.textPrimary),
              items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPuzzleItem(Map<String, dynamic> puzzle, int index) {
    return InkWell(
      onTap: () => AdminPuzzleEditDialog.show(context, puzzle, _fetchPuzzles),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AdminColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AdminColors.divider),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AdminColors.primary.withOpacity(0.1),
              radius: 15,
              child: Text('${index + 1}', style: const TextStyle(fontSize: 12, color: AdminColors.primary)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(puzzle['word'] ?? puzzle['id'], style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
                  Text(puzzle['hint'] ?? 'بدون تلميح', style: GoogleFonts.cairo(fontSize: 11, color: AdminColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            StatusBadge(text: puzzle['difficulty'], color: _getDiffColor(puzzle['difficulty'])),
            const SizedBox(width: 8),
            const Icon(Icons.edit_note_rounded, color: AdminColors.primary, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05);
  }

  Color _getDiffColor(String? diff) {
    switch (diff) {
      case 'easy': return AdminColors.success;
      case 'medium': return AdminColors.warning;
      case 'hard': return AdminColors.error;
      default: return AdminColors.textSecondary;
    }
  }
}

