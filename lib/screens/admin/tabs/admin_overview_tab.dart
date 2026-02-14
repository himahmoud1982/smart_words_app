// lib/screens/admin/tabs/admin_overview_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:convert';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';
import '../puzzles/puzzle_add_screen.dart';

// ═══════════════════════════════════════════════════════════════
// 📊 ADMIN OVERVIEW TAB
// ═══════════════════════════════════════════════════════════════

class AdminOverviewTab extends StatefulWidget {
  final AdminStats? stats;
  final bool isLoading;
  final VoidCallback onRefresh;
  final VoidCallback? onViewAllActivity;

  const AdminOverviewTab({
    super.key,
    this.stats,
    this.isLoading = false,
    required this.onRefresh,
    this.onViewAllActivity,
  });

  @override
  State<AdminOverviewTab> createState() => _AdminOverviewTabState();
}

class _AdminOverviewTabState extends State<AdminOverviewTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  List<AuditLog> _recentActivity = [];
  bool _isLoadingActivity = true;

  @override
  void initState() {
    super.initState();
    _loadRecentActivity();
  }

  Future<void> _loadRecentActivity() async {
    final logs = await _adminService.getAuditLogs(limit: 10);
    if (mounted) {
      setState(() {
        _recentActivity = logs;
        _isLoadingActivity = false;
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // 🎯 QUICK ACTIONS
  // ═══════════════════════════════════════════════════════════════

  void _addNewPuzzle() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PuzzleAddScreen()),
    );
  }

  void _sendNotification() {
    showDialog(
      context: context,
      builder: (context) => _SendNotificationDialog(adminService: _adminService),
    );
  }

  void _createOffer() {
    showDialog(
      context: context,
      builder: (context) => _CreateOfferDialog(adminService: _adminService),
    );
  }

  void _exportData() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AdminColors.primary),
      ),
    );

    try {
      final usersJson = await _adminService.exportUsersToJson();
      final puzzlesJson = await _adminService.exportPuzzlesToJson();
      
      Navigator.pop(context);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم تصدير ${usersJson.length} مستخدم و ${puzzlesJson.length} لغز'),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل التصدير: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  void _showBackupInfo() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).brightness == Brightness.dark 
            ? AdminColors.surface 
            : Colors.white,
        title: Row(
          children: [
            Icon(Icons.backup, color: AdminColors.secondary),
            const SizedBox(width: 8),
            Text(
              isArabic ? 'النسخ الاحتياطي' : 'Backup',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          isArabic 
            ? 'النسخ الاحتياطي يتم تلقائياً عبر Firebase.\n\nلاستعادة البيانات، يرجى التواصل مع فريق الدعم التقني.'
            : 'Backup is done automatically via Firebase.\n\nTo restore data, please contact technical support.',
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              isArabic ? 'حسناً' : 'OK',
              style: GoogleFonts.cairo(color: AdminColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () async {
        widget.onRefresh();
        await _loadRecentActivity();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             if (widget.isLoading)
                const SizedBox(
                  height: 400,
                  child: Center(
                    child: CircularProgressIndicator(color: AdminColors.primary),
                  ),
                )
             else ...[
                _buildStatsGrid(isDesktop, isDark, isArabic),
                const SizedBox(height: 24),
                _buildSocialStats(isDesktop, isDark, isArabic),
                const SizedBox(height: 24),
                isDesktop ? _buildChartsRowDesktop() : _buildChartsRowMobile(),
                const SizedBox(height: 24),
                isDesktop ? _buildBottomRowDesktop() : _buildBottomRowMobile(),
             ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(bool isDesktop, bool isDark, bool isArabic) {
    final stats = widget.stats ?? AdminStats.empty();
    final activePercent = stats.totalUsers > 0 
        ? ((stats.activeUsers / stats.totalUsers) * 100).toStringAsFixed(0) 
        : '0';
    final solvedPercent = stats.totalPuzzles > 0 
        ? ((stats.totalPuzzlesSolved / stats.totalPuzzles) * 100).toStringAsFixed(0) 
        : '0';

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: isDesktop ? 4 : 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: isDesktop ? 1.4 : 1.1,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        // المستخدمين
        _buildPremiumStatCard(
          title: 'المستخدمين',
          mainValue: '${stats.totalUsers}',
          mainLabel: 'إجمالي',
          secondaryValue: '${stats.activeUsers}',
          secondaryLabel: 'نشط',
          icon: Icons.people_alt_rounded,
          gradient: const [Color(0xFF667EEA), Color(0xFF764BA2)],
          badge: stats.newUsersToday > 0 ? '+${stats.newUsersToday} اليوم' : null,
          progress: double.tryParse(activePercent)! / 100,
          isDark: isDark,
        ).animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.95, 0.95)),
        
        // المستخدمين النشطين
        _buildPremiumStatCard(
          title: 'النشاط',
          mainValue: '$activePercent%',
          mainLabel: 'معدل النشاط',
          secondaryValue: '${stats.newUsersThisWeek}',
          secondaryLabel: 'جديد هذا الأسبوع',
          icon: Icons.trending_up_rounded,
          gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
          progress: double.tryParse(activePercent)! / 100,
          isDark: isDark,
        ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.95, 0.95)),
        
        // الألغاز
        _buildPremiumStatCard(
          title: 'الألغاز',
          mainValue: '${stats.totalPuzzles}',
          mainLabel: 'إجمالي',
          secondaryValue: '${stats.activePuzzles}',
          secondaryLabel: 'نشط',
          icon: Icons.extension_rounded,
          gradient: const [Color(0xFFF093FB), Color(0xFFF5576C)],
          badge: stats.activePuzzles < stats.totalPuzzles ? '${stats.totalPuzzles - stats.activePuzzles} معطل' : null,
          progress: stats.totalPuzzles > 0 ? stats.activePuzzles / stats.totalPuzzles : 0,
          isDark: isDark,
        ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.95, 0.95)),
        
        // الألغاز المحلولة
        _buildPremiumStatCard(
          title: 'الحلول',
          mainValue: '${stats.totalPuzzlesSolved}',
          mainLabel: 'تم حلها',
          secondaryValue: '$solvedPercent%',
          secondaryLabel: 'نسبة الحل',
          icon: Icons.emoji_events_rounded,
          gradient: const [Color(0xFFFFB347), Color(0xFFFFCC33)],
          progress: double.tryParse(solvedPercent)! / 100,
          isDark: isDark,
        ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.95, 0.95)),
      ],
    );
  }

  Widget _buildPremiumStatCard({
    required String title,
    required String mainValue,
    required String mainLabel,
    required String secondaryValue,
    required String secondaryLabel,
    required IconData icon,
    required List<Color> gradient,
    String? badge,
    double progress = 0,
    required bool isDark,
  }) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: isArabic ? Alignment.topRight : Alignment.topLeft,
          end: isArabic ? Alignment.bottomLeft : Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Pattern
          Positioned(
            right: isArabic ? null : -20,
            left: isArabic ? -20 : null,
            top: -20,
            child: Icon(
              icon,
              size: 100,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!isArabic) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                      if (badge != null) _buildBadge(badge),
                    ] else ...[
                      if (badge != null) _buildBadge(badge),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                    ],
                  ],
                ),
                
                const Spacer(),
                
                // Main Value - Larger and Bolder
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                  child: Text(
                    mainValue,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  mainLabel,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: Colors.white.withOpacity(0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 5,
                  ),
                ),
                
                const SizedBox(height: 6),
                
                // Secondary Info
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!isArabic) ...[
                      Flexible(
                        child: Text(
                          secondaryLabel,
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        secondaryValue,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else ...[
                      Text(
                        secondaryValue,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          secondaryLabel,
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.cairo(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildChartsRowDesktop() {
    final stats = widget.stats ?? AdminStats.empty();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    // Use app locale instead of text direction for language detection
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final dayNamesAr = ['الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
    final dayNamesEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    // Chart data in original order (oldest to newest, left to right)
    final chartData = stats.last7Days;
    final chartValues = chartData.map((d) => d.newUsers.toDouble()).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Line Chart - New Users
        Expanded(
          flex: 2,
          child: AdminInfoCard(
            title: isArabic ? '📈 المستخدمين الجدد (آخر 7 أيام)' : '📈 New Users (Last 7 Days)',
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: MiniLineChart(
                    data: chartValues,
                    color: AdminColors.accent,
                    showDots: true,
                    showArea: true,
                  ),
                ),
                const SizedBox(height: 16),
                // Date Labels - Force LTR to match chart direction
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: chartData.map((d) {
                      final dayNameAr = dayNamesAr[d.date.weekday % 7];
                      final dayNameEn = dayNamesEn[d.date.weekday % 7];
                      final isToday = d.date.day == DateTime.now().day && 
                                      d.date.month == DateTime.now().month;
                      return Column(
                        children: [
                          Text(
                            '${d.date.day}',
                            style: GoogleFonts.cairo(
                              color: isToday ? AdminColors.accent : AdminColors.textSecondary,
                              fontSize: 12,
                              fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                          Text(
                            isToday 
                                ? (isArabic ? 'اليوم' : 'Today') 
                                : (isArabic ? dayNameAr : dayNameEn),
                            style: GoogleFonts.cairo(
                              color: isToday ? AdminColors.accent : AdminColors.textSecondary,
                              fontSize: 9,
                            ),
                          ),
                          if (d.newUsers > 0)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AdminColors.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '+${d.newUsers}',
                                style: GoogleFonts.cairo(
                                  color: AdminColors.accent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 500.ms),
        ),

        const SizedBox(width: 24),

        // Puzzles by Difficulty - New Design
        Expanded(
          child: AdminInfoCard(
            title: isArabic ? '📊 الألغاز حسب الصعوبة' : '📊 Puzzles by Difficulty',
            child: Column(
              children: [
                // Difficulty Cards
                _buildDifficultyCard(
                  label: 'سهل',
                  labelEn: 'Easy',
                  count: stats.puzzlesByDifficulty['easy'] ?? 0,
                  total: stats.activePuzzles,
                  color: const Color(0xFF4CAF50),
                  icon: Icons.sentiment_satisfied_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _buildDifficultyCard(
                  label: 'متوسط',
                  labelEn: 'Medium',
                  count: stats.puzzlesByDifficulty['medium'] ?? 0,
                  total: stats.activePuzzles,
                  color: const Color(0xFFFF9800),
                  icon: Icons.sentiment_neutral_rounded,
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _buildDifficultyCard(
                  label: 'صعب',
                  labelEn: 'Hard',
                  count: stats.puzzlesByDifficulty['hard'] ?? 0,
                  total: stats.activePuzzles,
                  color: const Color(0xFFF44336),
                  icon: Icons.sentiment_dissatisfied_rounded,
                  isDark: isDark,
                ),
                
                const SizedBox(height: 16),
                
                // Total
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AdminColors.surfaceLight : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isArabic ? 'إجمالي الألغاز النشطة' : 'Total Active Puzzles',
                        style: GoogleFonts.cairo(
                          color: textColor,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${stats.activePuzzles}',
                        style: GoogleFonts.cairo(
                          color: AdminColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 600.ms),
        ),
      ],
    );
  }

  Widget _buildDifficultyCard({
    required String label,
    required String labelEn,
    required int count,
    required int total,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    final percent = total > 0 ? (count / total * 100).toStringAsFixed(0) : '0';
    final textColor = isDark ? Colors.white : Colors.black87;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final displayLabel = isArabic ? label : labelEn;
    final puzzleText = isArabic ? '$count لغز' : '$count puzzles';
    final percentText = isArabic ? '$percent% من الإجمالي' : '$percent% of total';
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      displayLabel,
                      style: GoogleFonts.cairo(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      puzzleText,
                      style: GoogleFonts.cairo(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: total > 0 ? count / total : 0,
                    backgroundColor: color.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  percentText,
                  style: GoogleFonts.cairo(
                    color: isDark ? AdminColors.textSecondary : Colors.grey[600],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsRowMobile() {
    final stats = widget.stats ?? AdminStats.empty();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final dayNamesAr = ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
    final dayNamesEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    // Chart data stays in original order (oldest to newest)
    final chartData = stats.last7Days;
    final chartValues = chartData.map((d) => d.newUsers.toDouble()).toList();

    return Column(
      children: [
        // Line Chart
        AdminInfoCard(
          title: isArabic ? '📈 المستخدمين الجدد (7 أيام)' : '📈 New Users (7 Days)',
          child: Column(
            children: [
              SizedBox(
                height: 150,
                child: MiniLineChart(
                  data: chartValues,
                  color: AdminColors.accent,
                  showDots: true,
                  showArea: true,
                ),
              ),
              const SizedBox(height: 12),
              // Compact Date Labels - Force LTR to match chart
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: chartData.map((d) {
                    final isToday = d.date.day == DateTime.now().day && 
                                    d.date.month == DateTime.now().month;
                    return Column(
                      children: [
                        Text(
                          '${d.date.day}',
                          style: GoogleFonts.cairo(
                            color: isToday ? AdminColors.accent : AdminColors.textSecondary,
                            fontSize: 12,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                        if (d.newUsers > 0)
                          Text(
                            '+${d.newUsers}',
                            style: GoogleFonts.cairo(
                              color: AdminColors.accent,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 500.ms),

        const SizedBox(height: 16),

        // Puzzles by Difficulty - New Design
        AdminInfoCard(
          title: isArabic ? '📊 الألغاز حسب الصعوبة' : '📊 Puzzles by Difficulty',
          child: Column(
            children: [
              _buildDifficultyCard(
                label: 'سهل',
                labelEn: 'Easy',
                count: stats.puzzlesByDifficulty['easy'] ?? 0,
                total: stats.activePuzzles,
                color: const Color(0xFF4CAF50),
                icon: Icons.sentiment_satisfied_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildDifficultyCard(
                label: 'متوسط',
                labelEn: 'Medium',
                count: stats.puzzlesByDifficulty['medium'] ?? 0,
                total: stats.activePuzzles,
                color: const Color(0xFFFF9800),
                icon: Icons.sentiment_neutral_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildDifficultyCard(
                label: 'صعب',
                labelEn: 'Hard',
                count: stats.puzzlesByDifficulty['hard'] ?? 0,
                total: stats.activePuzzles,
                color: const Color(0xFFF44336),
                icon: Icons.sentiment_dissatisfied_rounded,
                isDark: isDark,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 600.ms),
      ],
    );
  }

  Widget _buildBottomRowDesktop() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick Actions
        Expanded(
          child: AdminInfoCard(
            title: isArabic ? '⚡ إجراءات سريعة' : '⚡ Quick Actions',
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                QuickActionButton(
                  icon: Icons.add_box,
                  label: isArabic ? 'لغز جديد' : 'New Puzzle',
                  color: AdminColors.primary,
                  onTap: _addNewPuzzle,
                ),
                QuickActionButton(
                  icon: Icons.local_offer,
                  label: isArabic ? 'عرض جديد' : 'New Offer',
                  color: AdminColors.warning,
                  onTap: _createOffer,
                ),
                QuickActionButton(
                  icon: Icons.notifications_active,
                  label: isArabic ? 'إرسال إشعار' : 'Send Notification',
                  color: AdminColors.info,
                  onTap: _sendNotification,
                ),
                QuickActionButton(
                  icon: Icons.file_download,
                  label: context.l10n.exportData,
                  color: AdminColors.accent,
                  onTap: _exportData,
                ),
                QuickActionButton(
                  icon: Icons.backup,
                  label: context.l10n.backup,
                  color: AdminColors.secondary,
                  onTap: _showBackupInfo,
                ),
                QuickActionButton(
                  icon: Icons.refresh,
                  label: context.l10n.refresh,
                  color: AdminColors.success,
                  onTap: () {
                    widget.onRefresh();
                    _loadRecentActivity();
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 700.ms),
        ),

        const SizedBox(width: 24),

        // Recent Activity
        Expanded(
          child: AdminInfoCard(
            title: '🕐 ${context.l10n.recentActivity}',
            actions: [
              TextButton(
                onPressed: widget.onViewAllActivity,
                child: Text(
                  context.l10n.viewAll,
                  style: GoogleFonts.cairo(color: AdminColors.accent),
                ),
              ),
            ],
            child: _isLoadingActivity
                ? const Center(
                    child: CircularProgressIndicator(color: AdminColors.primary),
                  )
                : _recentActivity.isEmpty
                    ? Center(
                        child: Text(
                          context.l10n.noActivity,
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                          ),
                        ),
                      )
                    : Column(
                        children: _recentActivity.take(5).map((log) {
                          return ActivityItem(
                            icon: _getIconForAction(log.action),
                            iconColor: Color(log.actionColor),
                            title: log.actionName,
                            subtitle: log.description.length > 50
                                ? '${log.description.substring(0, 50)}...'
                                : log.description,
                            time: _formatTime(log.timestamp),
                          );
                        }).toList(),
                      ),
          ).animate().fadeIn(delay: 800.ms),
        ),
      ],
    );
  }

  Widget _buildBottomRowMobile() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return Column(
      children: [
        // Quick Actions
        AdminInfoCard(
          title: '⚡ ${context.l10n.quickActions}',
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              QuickActionButton(
                icon: Icons.add_box,
                label: isArabic ? 'لغز' : 'Puzzle',
                color: AdminColors.primary,
                onTap: _addNewPuzzle,
              ),
              QuickActionButton(
                icon: Icons.notifications_active,
                label: isArabic ? 'إشعار' : 'Notify',
                color: AdminColors.info,
                onTap: _sendNotification,
              ),
              QuickActionButton(
                icon: Icons.refresh,
                label: context.l10n.refresh,
                color: AdminColors.success,
                onTap: () {
                  widget.onRefresh();
                  _loadRecentActivity();
                },
              ),
            ],
          ),
        ).animate().fadeIn(delay: 700.ms),

        const SizedBox(height: 16),

        // Recent Activity
        AdminInfoCard(
          title: '🕐 ${context.l10n.recentActivity}',
          child: _isLoadingActivity
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: AdminColors.primary),
                  ),
                )
              : _recentActivity.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        context.l10n.noActivity,
                        style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                      ),
                    )
                  : Column(
                      children: _recentActivity.take(5).map((log) {
                        return ActivityItem(
                          icon: _getIconForAction(log.action),
                          iconColor: Color(log.actionColor),
                          title: log.actionName,
                          subtitle: log.description.length > 30
                              ? '${log.description.substring(0, 30)}...'
                              : log.description,
                          time: _formatTime(log.timestamp),
                        );
                      }).toList(),
                    ),
        ).animate().fadeIn(delay: 800.ms),
      ],
    );
  }

  IconData _getIconForAction(AuditAction action) {
    switch (action) {
      case AuditAction.userCreated:
      case AuditAction.userUpdated:
      case AuditAction.userDeleted:
        return Icons.person;
      case AuditAction.userBanned:
        return Icons.block;
      case AuditAction.userUnbanned:
        return Icons.check_circle;
      case AuditAction.userCoinsUpdated:
        return Icons.monetization_on;
      case AuditAction.userDiamondsUpdated:
        return Icons.diamond;
      case AuditAction.userHeartsUpdated:
        return Icons.favorite;
      case AuditAction.userLevelUpdated:
        return Icons.emoji_events;
      case AuditAction.puzzleCreated:
      case AuditAction.puzzleUpdated:
      case AuditAction.puzzleDeleted:
        return Icons.extension;
      case AuditAction.configUpdated:
        return Icons.settings;
      case AuditAction.adminLogin:
        return Icons.login;
      case AuditAction.adminLogout:
        return Icons.logout;
      default:
        return Icons.info;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    if (diff.inMinutes < 1) {
      return isArabic ? 'الآن' : 'Now';
    } else if (diff.inMinutes < 60) {
      return isArabic ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return isArabic ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    } else {
      return isArabic ? 'منذ ${diff.inDays} ي' : '${diff.inDays}d ago';
    }
  }

  Widget _buildSocialStats(bool isDesktop, bool isDark, bool isArabic) {
    final stats = widget.stats ?? AdminStats.empty();
    
    return AdminInfoCard(
      title: isArabic ? '📈 إحصائيات الإحالة والتواصل' : '📈 Referral & Social Stats',
      child: Row(
        children: [
          Expanded(
            child: _buildSimpleStat(
              label: isArabic ? 'إجمالي الإحالات' : 'Total Referrals',
              value: '${stats.totalReferrals}',
              icon: Icons.group_add,
              color: AdminColors.primary,
              isDark: isDark,
            ),
          ),
          const VerticalDivider(width: 32),
          Expanded(
            child: _buildSimpleStat(
              label: isArabic ? 'معدل التحويل' : 'Referral Rate',
              value: stats.totalUsers > 0 
                  ? '${(stats.totalReferrals / stats.totalUsers * 100).toStringAsFixed(1)}%'
                  : '0%',
              icon: Icons.auto_graph,
              color: AdminColors.success,
              isDark: isDark,
            ),
          ),
          if (isDesktop) ...[
            const VerticalDivider(width: 32),
            Expanded(
              child: _buildSimpleStat(
                label: isArabic ? 'متوسط الإحالات' : 'Avg. Referrals/User',
                value: stats.totalUsers > 0 
                    ? (stats.totalReferrals / stats.totalUsers).toStringAsFixed(2)
                    : '0.00',
                icon: Icons.star_border,
                color: AdminColors.warning,
                isDark: isDark,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSimpleStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                color: isDark ? AdminColors.textSecondary : Colors.grey[600],
                fontSize: 11,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.cairo(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔔 SEND NOTIFICATION DIALOG
// ═══════════════════════════════════════════════════════════════

class _SendNotificationDialog extends StatefulWidget {
  final EnhancedAdminService adminService;

  const _SendNotificationDialog({required this.adminService});

  @override
  State<_SendNotificationDialog> createState() => _SendNotificationDialogState();
}

class _SendNotificationDialogState extends State<_SendNotificationDialog> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return AlertDialog(
      backgroundColor: isDark ? AdminColors.surface : Colors.white,
      title: Row(
        children: [
          const Icon(Icons.notifications_active, color: AdminColors.info),
          const SizedBox(width: 8),
          Text(
            isArabic ? 'إرسال إشعار' : 'Send Notification',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: isArabic ? 'عنوان الإشعار' : 'Notification Title',
                labelStyle: GoogleFonts.cairo(),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.title),
              ),
              style: GoogleFonts.cairo(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bodyController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: isArabic ? 'نص الإشعار' : 'Notification Body',
                labelStyle: GoogleFonts.cairo(),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.message),
              ),
              style: GoogleFonts.cairo(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel, style: GoogleFonts.cairo()),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _sendNotification,
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.info,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(isArabic ? 'إرسال' : 'Send', style: GoogleFonts.cairo()),
        ),
      ],
    );
  }

  Future<void> _sendNotification() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    if (_titleController.text.isEmpty || _bodyController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic ? 'يرجى ملء جميع الحقول' : 'Please fill all fields',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final notification = AdminNotification(
        id: '',
        title: _titleController.text,
        titleAr: _titleController.text,
        body: _bodyController.text,
        bodyAr: _bodyController.text,
        type: 'info',
        targetUserIds: null, // null = all users
        scheduledAt: DateTime.now(),
        isSent: false,
        sentCount: 0,
        createdAt: DateTime.now(),
        createdBy: 'admin',
      );

      await widget.adminService.createNotification(notification);

      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تم إرسال الإشعار بنجاح' : 'Notification sent successfully',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'فشل إرسال الإشعار: $e' : 'Failed to send notification: $e',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏷️ CREATE OFFER DIALOG
// ═══════════════════════════════════════════════════════════════

class _CreateOfferDialog extends StatefulWidget {
  final EnhancedAdminService adminService;

  const _CreateOfferDialog({required this.adminService});

  @override
  State<_CreateOfferDialog> createState() => _CreateOfferDialogState();
}

class _CreateOfferDialogState extends State<_CreateOfferDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _discountController = TextEditingController(text: '20');
  bool _isLoading = false;
  String _selectedType = 'coins';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    return AlertDialog(
      backgroundColor: isDark ? AdminColors.surface : Colors.white,
      title: Row(
        children: [
          const Icon(Icons.local_offer, color: AdminColors.warning),
          const SizedBox(width: 8),
          Text(
            isArabic ? 'عرض جديد' : 'New Offer',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: isArabic ? 'اسم العرض' : 'Offer Name',
                  labelStyle: GoogleFonts.cairo(),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.title),
                ),
                style: GoogleFonts.cairo(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isArabic ? 'وصف العرض' : 'Offer Description',
                  labelStyle: GoogleFonts.cairo(),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.description),
                ),
                style: GoogleFonts.cairo(),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  labelText: isArabic ? 'نوع العرض' : 'Offer Type',
                  labelStyle: GoogleFonts.cairo(),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.category),
                ),
                items: [
                  DropdownMenuItem(value: 'coins', child: Text(isArabic ? 'عملات' : 'Coins', style: GoogleFonts.cairo())),
                  DropdownMenuItem(value: 'diamonds', child: Text(isArabic ? 'ماسات' : 'Diamonds', style: GoogleFonts.cairo())),
                  DropdownMenuItem(value: 'bundle', child: Text(isArabic ? 'باقة' : 'Bundle', style: GoogleFonts.cairo())),
                ],
                onChanged: (value) => setState(() => _selectedType = value!),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _discountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: isArabic ? 'نسبة الخصم %' : 'Discount %',
                  labelStyle: GoogleFonts.cairo(),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.percent),
                ),
                style: GoogleFonts.cairo(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel, style: GoogleFonts.cairo()),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _createOffer,
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.warning,
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(isArabic ? 'إنشاء' : 'Create', style: GoogleFonts.cairo()),
        ),
      ],
    );
  }

  Future<void> _createOffer() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic ? 'يرجى إدخال اسم العرض' : 'Please enter offer name',
            style: GoogleFonts.cairo(),
          ),
          backgroundColor: AdminColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final discountPercent = int.tryParse(_discountController.text) ?? 20;
      final offer = ShopOffer(
        id: '',
        title: _titleController.text,
        titleAr: _titleController.text,
        description: _descController.text.isNotEmpty ? _descController.text : 'عرض خاص',
        descriptionAr: _descController.text.isNotEmpty ? _descController.text : 'عرض خاص',
        type: _selectedType,
        originalPrice: 100,
        discountedPrice: (100 * (100 - discountPercent) / 100),
        discountPercent: discountPercent,
        coinsAmount: _selectedType == 'coins' ? 1000 : null,
        diamondsAmount: _selectedType == 'diamonds' ? 100 : null,
        heartsAmount: null,
        isActive: true,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 7)),
        maxPurchases: 0,
        currentPurchases: 0,
        createdAt: DateTime.now(),
      );

      await widget.adminService.createOffer(offer);

      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تم إنشاء العرض بنجاح' : 'Offer created successfully',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AdminColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'فشل إنشاء العرض: $e' : 'Failed to create offer: $e',
              style: GoogleFonts.cairo(),
            ),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }
}
