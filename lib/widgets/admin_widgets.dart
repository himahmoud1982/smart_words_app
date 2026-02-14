// lib/widgets/admin_widgets.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/admin_service_enhanced.dart';
import '../models/audit_log_model.dart';

// ═══════════════════════════════════════════════════════════════
// 🌐 ADMIN LOCALIZATION HELPER
// ═══════════════════════════════════════════════════════════════

/// Helper class for admin panel translations
class AdminL10n {
  /// Check if current locale is Arabic
  static bool isArabic(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'ar';
  }

  /// Get translated text based on locale
  static String tr(BuildContext context, String ar, String en) {
    return isArabic(context) ? ar : en;
  }

  // ═══════════════════════════════════════════════════════════════
  // 📝 COMMON TRANSLATIONS
  // ═══════════════════════════════════════════════════════════════
  
  // Actions
  static String save(BuildContext c) => tr(c, 'حفظ', 'Save');
  static String cancel(BuildContext c) => tr(c, 'إلغاء', 'Cancel');
  static String delete(BuildContext c) => tr(c, 'حذف', 'Delete');
  static String edit(BuildContext c) => tr(c, 'تعديل', 'Edit');
  static String add(BuildContext c) => tr(c, 'إضافة', 'Add');
  static String search(BuildContext c) => tr(c, 'بحث', 'Search');
  static String refresh(BuildContext c) => tr(c, 'تحديث', 'Refresh');
  static String close(BuildContext c) => tr(c, 'إغلاق', 'Close');
  static String yes(BuildContext c) => tr(c, 'نعم', 'Yes');
  static String no(BuildContext c) => tr(c, 'لا', 'No');
  static String confirm(BuildContext c) => tr(c, 'تأكيد', 'Confirm');
  static String loading(BuildContext c) => tr(c, 'جاري التحميل...', 'Loading...');
  static String success(BuildContext c) => tr(c, 'نجاح', 'Success');
  static String error(BuildContext c) => tr(c, 'خطأ', 'Error');
  
  // Navigation
  static String overview(BuildContext c) => tr(c, 'نظرة عامة', 'Overview');
  static String users(BuildContext c) => tr(c, 'المستخدمون', 'Users');
  static String puzzles(BuildContext c) => tr(c, 'الألغاز', 'Puzzles');
  static String shop(BuildContext c) => tr(c, 'المتجر', 'Shop');
  static String settings(BuildContext c) => tr(c, 'الإعدادات', 'Settings');
  static String auditLog(BuildContext c) => tr(c, 'سجل النشاط', 'Audit Log');
  
  // User Management
  static String allUsers(BuildContext c) => tr(c, 'الكل', 'All');
  static String activeUsers(BuildContext c) => tr(c, 'نشط', 'Active');
  static String bannedUsers(BuildContext c) => tr(c, 'محظور', 'Banned');
  static String newUsers(BuildContext c) => tr(c, 'جديد', 'New');
  static String searchUsers(BuildContext c) => tr(c, 'بحث باسم المستخدم أو البريد...', 'Search by username or email...');
  static String ban(BuildContext c) => tr(c, 'حظر', 'Ban');
  static String unban(BuildContext c) => tr(c, 'إلغاء الحظر', 'Unban');
  static String viewDetails(BuildContext c) => tr(c, 'عرض التفاصيل', 'View Details');
  static String noUsers(BuildContext c) => tr(c, 'لا يوجد مستخدمون', 'No users found');
  static String level(BuildContext c) => tr(c, 'المستوى', 'Level');
  static String coins(BuildContext c) => tr(c, 'العملات', 'Coins');
  static String diamonds(BuildContext c) => tr(c, 'الماس', 'Diamonds');
  
  // Puzzle Management
  static String searchPuzzles(BuildContext c) => tr(c, 'بحث في الألغاز...', 'Search puzzles...');
  static String importPuzzles(BuildContext c) => tr(c, 'استيراد', 'Import');
  static String exportPuzzles(BuildContext c) => tr(c, 'تصدير', 'Export');
  static String addPuzzle(BuildContext c) => tr(c, 'إضافة لغز', 'Add Puzzle');
  static String noPuzzles(BuildContext c) => tr(c, 'لا توجد ألغاز', 'No puzzles found');
  static String language(BuildContext c) => tr(c, 'اللغة', 'Language');
  static String type(BuildContext c) => tr(c, 'النوع', 'Type');
  static String difficulty(BuildContext c) => tr(c, 'الصعوبة', 'Difficulty');
  static String active(BuildContext c) => tr(c, 'نشط', 'Active');
  static String inactive(BuildContext c) => tr(c, 'غير نشط', 'Inactive');
  static String easy(BuildContext c) => tr(c, 'سهل', 'Easy');
  static String medium(BuildContext c) => tr(c, 'متوسط', 'Medium');
  static String hard(BuildContext c) => tr(c, 'صعب', 'Hard');
  
  // Shop
  static String offers(BuildContext c) => tr(c, 'العروض', 'Offers');
  static String costs(BuildContext c) => tr(c, 'التكاليف', 'Costs');
  static String statistics(BuildContext c) => tr(c, 'الإحصائيات', 'Statistics');
  static String addOffer(BuildContext c) => tr(c, 'إضافة عرض', 'Add Offer');
  static String noOffers(BuildContext c) => tr(c, 'لا توجد عروض', 'No offers');
  static String purchases(BuildContext c) => tr(c, 'المشتريات', 'Purchases');
  static String revenue(BuildContext c) => tr(c, 'الإيرادات', 'Revenue');
  static String activeOffers(BuildContext c) => tr(c, 'العروض النشطة', 'Active Offers');
  static String adsWatched(BuildContext c) => tr(c, 'الإعلانات', 'Ads Watched');
  static String thisMonth(BuildContext c) => tr(c, 'هذا الشهر', 'This month');
  static String today(BuildContext c) => tr(c, 'اليوم', 'Today');
  static String noRecords(BuildContext c) => tr(c, 'لا توجد سجلات', 'No records');
  static String purchaseHistory(BuildContext c) => tr(c, 'سجل المشتريات الأخيرة', 'Recent Purchase History');
  static String noPurchases(BuildContext c) => tr(c, 'لا توجد مشتريات', 'No purchases');
  
  // Settings
  static String gameSettings(BuildContext c) => tr(c, 'إعدادات اللعبة', 'Game Settings');
  static String difficultySettings(BuildContext c) => tr(c, 'إعدادات الصعوبة', 'Difficulty Settings');
  static String pointsSettings(BuildContext c) => tr(c, 'إعدادات النقاط', 'Points Settings');
  static String timeLimit(BuildContext c) => tr(c, 'الوقت (ثانية)', 'Time (seconds)');
  static String points(BuildContext c) => tr(c, 'النقاط', 'Points');
  static String admins(BuildContext c) => tr(c, 'المشرفين', 'Admins');
  static String addAdmin(BuildContext c) => tr(c, 'إضافة مشرف', 'Add Admin');
  static String removeAdmin(BuildContext c) => tr(c, 'إزالة مشرف', 'Remove Admin');
  static String fcmSettings(BuildContext c) => tr(c, 'إعدادات الإشعارات', 'Notification Settings');
  static String enterKey(BuildContext c) => tr(c, 'يرجى إدخال المفتاح', 'Please enter the key');
  static String keySaved(BuildContext c) => tr(c, 'تم حفظ المفتاح بنجاح', 'Key saved successfully');
  static String keyFailed(BuildContext c) => tr(c, 'فشل حفظ المفتاح', 'Failed to save key');
  
  // Audit Log
  static String activityLog(BuildContext c) => tr(c, 'سجل النشاط', 'Activity Log');
  static String noLogs(BuildContext c) => tr(c, 'لا توجد سجلات', 'No logs');
  static String filterByAction(BuildContext c) => tr(c, 'تصفية حسب الإجراء', 'Filter by action');
  static String filterByDate(BuildContext c) => tr(c, 'تصفية حسب التاريخ', 'Filter by date');
  
  // Dashboard
  static String exitDashboard(BuildContext c) => tr(c, 'الخروج من لوحة التحكم', 'Exit Dashboard');
  static String exitConfirm(BuildContext c) => tr(c, 'هل أنت متأكد من الخروج من لوحة التحكم؟', 'Are you sure you want to exit the dashboard?');
  static String logout(BuildContext c) => tr(c, 'تسجيل الخروج', 'Logout');
  
  // Notifications
  static String notifications(BuildContext c) => tr(c, 'الإشعارات', 'Notifications');
  static String sendNotification(BuildContext c) => tr(c, 'إرسال إشعار', 'Send Notification');
  static String noNotifications(BuildContext c) => tr(c, 'لا توجد إشعارات', 'No notifications');
  
  // Quick Actions
  static String quickActions(BuildContext c) => tr(c, 'إجراءات سريعة', 'Quick Actions');
  static String newPuzzle(BuildContext c) => tr(c, 'لغز جديد', 'New Puzzle');
  static String newOffer(BuildContext c) => tr(c, 'عرض جديد', 'New Offer');
  static String exportData(BuildContext c) => tr(c, 'تصدير البيانات', 'Export Data');
  static String backup(BuildContext c) => tr(c, 'نسخ احتياطي', 'Backup');
  
  // Settings Tab
  static String timeSettings(BuildContext c) => tr(c, 'إعدادات الوقت (بالثواني)', 'Time Settings (seconds)');
  static String pointsSettingsTitle(BuildContext c) => tr(c, 'إعدادات النقاط', 'Points Settings');
  static String second(BuildContext c) => tr(c, 'ثانية', 'second');
  static String point(BuildContext c) => tr(c, 'نقطة', 'point');
  static String fcmSettingsTab(BuildContext c) => tr(c, 'إعدادات الإشعارات (FCM)', 'Notification Settings (FCM)');
  static String adminManagement(BuildContext c) => tr(c, 'إدارة المشرفين', 'Admin Management');
  static String dangerZone(BuildContext c) => tr(c, 'منطقة الخطر', 'Danger Zone');
  static String resetSettings(BuildContext c) => tr(c, 'إعادة تعيين الإعدادات', 'Reset Settings');
  static String resetSettingsDesc(BuildContext c) => tr(c, 'إرجاع جميع الإعدادات للقيم الافتراضية', 'Reset all settings to default values');
  static String cleanupPuzzles(BuildContext c) => tr(c, 'تنظيف الألغاز المعطلة', 'Cleanup Disabled Puzzles');
  static String cleanupPuzzlesDesc(BuildContext c) => tr(c, 'حذف جميع الألغاز المعطلة نهائياً', 'Permanently delete all disabled puzzles');
  static String cleanupAuditLogs(BuildContext c) => tr(c, 'مسح سجل التدقيق', 'Clear Audit Logs');
  static String cleanupAuditLogsDesc(BuildContext c) => tr(c, 'حذف سجلات التدقيق القديمة (أكثر من 30 يوم)', 'Delete audit logs older than 30 days');
  static String saveSettings(BuildContext c) => tr(c, 'حفظ الإعدادات', 'Save Settings');
  static String settingsSaved(BuildContext c) => tr(c, 'تم حفظ الإعدادات', 'Settings saved');
  static String settingsFailed(BuildContext c) => tr(c, 'فشل في حفظ الإعدادات', 'Failed to save settings');
  static String newAdminEmail(BuildContext c) => tr(c, 'البريد الإلكتروني للمشرف الجديد', 'New admin email');
  
  // Overview Tab
  static String recentActivity(BuildContext c) => tr(c, 'النشاط الأخير', 'Recent Activity');
  static String viewAll(BuildContext c) => tr(c, 'عرض الكل', 'View All');
  static String noActivity(BuildContext c) => tr(c, 'لا يوجد نشاط', 'No activity');
  static String newUsersLast7Days(BuildContext c) => tr(c, 'المستخدمين الجدد (آخر 7 أيام)', 'New Users (Last 7 Days)');
  static String puzzlesByDifficulty(BuildContext c) => tr(c, 'الألغاز حسب الصعوبة', 'Puzzles by Difficulty');
  static String todayLabel(BuildContext c) => tr(c, 'اليوم', 'Today');
  
  // Time Formatting
  static String now(BuildContext c) => tr(c, 'الآن', 'Now');
  static String minutesAgo(BuildContext c, int min) => tr(c, 'منذ $min د', '$min min ago');
  static String hoursAgo(BuildContext c, int hours) => tr(c, 'منذ $hours س', '$hours h ago');
  static String daysAgo(BuildContext c, int days) => tr(c, 'منذ $days ي', '$days d ago');
  
  // Dashboard
  static String adminDashboard(BuildContext c) => tr(c, 'لوحة التحكم', 'Admin Dashboard');
  static String players(BuildContext c) => tr(c, 'اللاعبين', 'Players');
  static String game(BuildContext c) => tr(c, 'اللعبة', 'Game');
  
  // Shop Tab  
  static String coinsCosts(BuildContext c) => tr(c, 'تكاليف العملات', 'Coins Costs');
  static String hintCost(BuildContext c) => tr(c, 'تكلفة التلميح', 'Hint Cost');
  static String hintCostDesc(BuildContext c) => tr(c, 'عدد العملات لكل تلميح', 'Coins per hint');
  static String skipCost(BuildContext c) => tr(c, 'تكلفة التخطي', 'Skip Cost');
  static String skipCostDesc(BuildContext c) => tr(c, 'عدد العملات لتخطي لغز', 'Coins to skip a puzzle');
  static String adReward(BuildContext c) => tr(c, 'مكافأة الإعلان', 'Ad Reward');
  static String adRewardDesc(BuildContext c) => tr(c, 'عملات لكل إعلان', 'Coins per ad');
  static String energyCost(BuildContext c) => tr(c, 'تكلفة الطاقة', 'Energy Cost');
  static String energyCostDesc(BuildContext c) => tr(c, 'عملات لكل قلب', 'Coins per heart');
  static String energySystem(BuildContext c) => tr(c, 'نظام الطاقة', 'Energy System');
  static String maxHearts(BuildContext c) => tr(c, 'أقصى عدد قلوب', 'Max Hearts');
  static String maxHeartsDesc(BuildContext c) => tr(c, 'الحد الأقصى للقلوب', 'Maximum hearts');
  static String refillTime(BuildContext c) => tr(c, 'وقت التعبئة (دقائق)', 'Refill Time (minutes)');
  static String refillTimeDesc(BuildContext c) => tr(c, 'دقائق لتعبئة قلب واحد', 'Minutes to refill one heart');
  static String saveChanges(BuildContext c) => tr(c, 'حفظ التغييرات', 'Save Changes');
  
  // Common Dialogs
  static String dataUpdated(BuildContext c) => tr(c, 'تم تحديث البيانات', 'Data updated');
  static String searchPlayer(BuildContext c) => tr(c, 'بحث عن لاعب...', 'Search for player...');
  static String noPlayers(BuildContext c) => tr(c, 'لا يوجد لاعبين', 'No players');
  static String hearts(BuildContext c) => tr(c, 'القلوب', 'Hearts');
  static String puzzlesSolved(BuildContext c) => tr(c, 'الألغاز المحلولة', 'Puzzles Solved');
  static String actions(BuildContext c) => tr(c, 'الإجراءات', 'Actions');
  static String copyUid(BuildContext c) => tr(c, 'نسخ UID', 'Copy UID');
  static String uidCopied(BuildContext c) => tr(c, 'تم نسخ UID', 'UID copied');
  
  // Stats
  static String totalUsers(BuildContext c) => tr(c, 'إجمالي المستخدمين', 'Total Users');
  static String total(BuildContext c) => tr(c, 'إجمالي', 'Total');
  static String activity(BuildContext c) => tr(c, 'النشاط', 'Activity');
  static String activityRate(BuildContext c) => tr(c, 'معدل النشاط', 'Activity Rate');
  static String newThisWeek(BuildContext c) => tr(c, 'جديد هذا الأسبوع', 'New this week');
  static String solved(BuildContext c) => tr(c, 'تم حلها', 'Solved');
  static String solutionRate(BuildContext c) => tr(c, 'نسبة الحل', 'Solution Rate');
  static String solutions(BuildContext c) => tr(c, 'الحلول', 'Solutions');
  static String totalActivePuzzles(BuildContext c) => tr(c, 'إجمالي الألغاز النشطة', 'Total Active Puzzles');
  static String ofTotal(BuildContext c) => tr(c, 'من الإجمالي', 'of total');
  static String puzzleCount(BuildContext c, int count) => tr(c, '$count لغز', '$count puzzles');
}

// ═══════════════════════════════════════════════════════════════
// 🎨 ADMIN THEME COLORS
// ═══════════════════════════════════════════════════════════════

class AdminColors {
  // 💎 MODERN DIMMED PALETTE (Slate & Indigo)
  static const Color background = Color(0xFF1B1B22); // Rich Dark Slate
  static const Color surface = Color(0xFF252530);    // Deep Slate Panel
  static const Color surfaceLight = Color(0xFF323240); // Hover / Input State
  static const Color primary = Color(0xFF5C6BC0);    // Indigo Primary
  static const Color secondary = Color(0xFF3F51B5);  // Deep Indigo
  static const Color accent = Color(0xFF7986CB);     // Light Indigo
  
  static const Color success = Color(0xFF43A047);    // Refined Emerald
  static const Color warning = Color(0xFFFFA000);    // Refined Amber
  static const Color error = Color(0xFFE53935);      // Refined Red
  static const Color info = Color(0xFF1E88E5);       // Refined Blue
  
  static const Color textPrimary = Color(0xFFF1F1F5);  // High Contrast Off-white
  static const Color textSecondary = Color(0xFF9EA3AE); // Slate Silver
  static const Color divider = Color(0xFF323240);     // Subtle Slate Divider
  
  static const Color onSurface = Color(0xFFF1F1F5);   // Light text on dark surfaces
  static const Color onPrimary = Colors.white;        // White text on primary

  // 🌈 Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF5C6BC0), Color(0xFF3F51B5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [primary, Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF69F0AE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient errorGradient = LinearGradient(
    colors: [error, Color(0xFFFF5252)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warningGradient = LinearGradient(
    colors: [warning, Color(0xFFFFD740)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ═══════════════════════════════════════════════════════════════
// 📊 ANIMATED STAT CARD
// ═══════════════════════════════════════════════════════════════

class AnimatedStatCard extends StatefulWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final String? trend;
  final bool isPositiveTrend;
  final VoidCallback? onTap;

  const AnimatedStatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.trend,
    this.isPositiveTrend = true,
    this.onTap,
  });

  @override
  State<AnimatedStatCard> createState() => _AnimatedStatCardState();
}

class _AnimatedStatCardState extends State<AnimatedStatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AdminColors.surface;
    final textColor = AdminColors.textPrimary;
    final subtitleColor = AdminColors.textSecondary;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? null : bgColor,
            gradient: isDark ? LinearGradient(
              colors: [
                widget.color.withOpacity(_isHovered ? 0.25 : 0.15),
                widget.color.withOpacity(_isHovered ? 0.15 : 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ) : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.color.withOpacity(_isHovered ? 0.5 : 0.3),
              width: _isHovered ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDark ? widget.color : Colors.black).withOpacity(_isHovered ? 0.3 : 0.1),
                blurRadius: _isHovered ? 15 : 5,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 20),
                  ),
                  if (widget.trend != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isPositiveTrend
                            ? AdminColors.success.withOpacity(0.2)
                            : AdminColors.error.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.isPositiveTrend
                                ? Icons.trending_up
                                : Icons.trending_down,
                            color: widget.isPositiveTrend
                                ? AdminColors.success
                                : AdminColors.error,
                            size: 12,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            widget.trend!,
                            style: TextStyle(
                              color: widget.isPositiveTrend
                                  ? AdminColors.success
                                  : AdminColors.error,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.value,
                style: GoogleFonts.cairo(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Text(
                widget.title,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  color: subtitleColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (widget.subtitle != null)
                Text(
                  widget.subtitle!,
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: subtitleColor.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📈 MINI CHART (Bar Chart)
// ═══════════════════════════════════════════════════════════════

class MiniBarChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;
  final List<String>? labels;

  const MiniBarChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 100,
    this.labels,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();

    final maxValue = data.reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(data.length, (index) {
          final value = data[index];
          final barHeight = maxValue > 0 ? (value / maxValue) * height : 0.0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Tooltip(
                    message: '${value.toInt()}',
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 500 + (index * 100)),
                      height: barHeight,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withOpacity(0.8),
                            color,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  if (labels != null && index < labels!.length)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        labels![index],
                        style: const TextStyle(
                          color: AdminColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 DONUT CHART
// ═══════════════════════════════════════════════════════════════

class DonutChart extends StatelessWidget {
  final List<DonutChartData> data;
  final double size;
  final double strokeWidth;
  final Widget? centerWidget;

  const DonutChart({
    super.key,
    required this.data,
    this.size = 150,
    this.strokeWidth = 20,
    this.centerWidget,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(0, (sum, item) => sum + item.value);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: DonutChartPainter(
              data: data,
              total: total,
              strokeWidth: strokeWidth,
            ),
          ),
          if (centerWidget != null) centerWidget!,
        ],
      ),
    );
  }
}

class DonutChartData {
  final String label;
  final double value;
  final Color color;

  DonutChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

class DonutChartPainter extends CustomPainter {
  final List<DonutChartData> data;
  final double total;
  final double strokeWidth;

  DonutChartPainter({
    required this.data,
    required this.total,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    double startAngle = -math.pi / 2;

    for (var item in data) {
      final sweepAngle = total > 0 ? (item.value / total) * 2 * math.pi : 0.0;

      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════
// 📉 LINE CHART
// ═══════════════════════════════════════════════════════════════

class MiniLineChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;
  final bool showDots;
  final bool showArea;

  const MiniLineChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 80,
    this.showDots = true,
    this.showArea = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();

    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: LineChartPainter(
          data: data,
          color: color,
          showDots: showDots,
          showArea: showArea,
        ),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool showDots;
  final bool showArea;

  LineChartPainter({
    required this.data,
    required this.color,
    required this.showDots,
    required this.showArea,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;

    final points = <Offset>[];
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = range > 0
          ? size.height - ((data[i] - minValue) / range) * size.height
          : size.height / 2;
      points.add(Offset(x, y));
    }

    // Draw area
    if (showArea) {
      final areaPath = Path();
      areaPath.moveTo(0, size.height);
      for (var point in points) {
        areaPath.lineTo(point.dx, point.dy);
      }
      areaPath.lineTo(size.width, size.height);
      areaPath.close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            color.withOpacity(0.3),
            color.withOpacity(0.0),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(areaPath, areaPaint);
    }

    // Draw line
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);

    for (int i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      linePath.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p1.dx,
        p1.dy,
      );
    }

    canvas.drawPath(linePath, linePaint);

    // Draw dots
    if (showDots) {
      final dotPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final dotBorderPaint = Paint()
        ..color = AdminColors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      for (var point in points) {
        canvas.drawCircle(point, 5, dotPaint);
        canvas.drawCircle(point, 5, dotBorderPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════
// 🎯 PROGRESS RING
// ═══════════════════════════════════════════════════════════════

class ProgressRing extends StatelessWidget {
  final double progress;
  final Color color;
  final double size;
  final double strokeWidth;
  final Widget? centerWidget;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.size = 100,
    this.strokeWidth = 10,
    this.centerWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: ProgressRingPainter(
              progress: progress,
              color: color,
              strokeWidth: strokeWidth,
            ),
          ),
          if (centerWidget != null) centerWidget!,
        ],
      ),
    );
  }
}

class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress.clamp(0, 1);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ═══════════════════════════════════════════════════════════════
// 📋 DATA TABLE CARD
// ═══════════════════════════════════════════════════════════════

class AdminDataTable extends StatelessWidget {
  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final List<Color>? rowColors;
  final VoidCallback? onViewAll;

  const AdminDataTable({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    this.rowColors,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.textPrimary,
                  ),
                ),
                if (onViewAll != null)
                  TextButton(
                    onPressed: onViewAll,
                    child: Text(
                      'عرض الكل',
                      style: GoogleFonts.cairo(color: AdminColors.accent),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AdminColors.divider),
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AdminColors.surfaceLight,
            child: Row(
              children: columns.map((col) {
                return Expanded(
                  child: Text(
                    col,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Rows
          ...List.generate(rows.length, (index) {
            final row = rows[index];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AdminColors.divider.withOpacity(0.5),
                  ),
                ),
              ),
              child: Row(
                children: List.generate(row.length, (colIndex) {
                  return Expanded(
                    child: Text(
                      row[colIndex],
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: colIndex == 0
                            ? AdminColors.textPrimary
                            : AdminColors.textSecondary,
                        fontWeight:
                            colIndex == 0 ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔔 ACTIVITY ITEM
// ═══════════════════════════════════════════════════════════════

class ActivityItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  const ActivityItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AdminColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: GoogleFonts.cairo(
              fontSize: 11,
              color: AdminColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎨 GRADIENT BUTTON
// ═══════════════════════════════════════════════════════════════

class GradientButton extends StatefulWidget {
  final String text;
  final IconData? icon;
  final LinearGradient gradient;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;

  const GradientButton({
    super.key,
    required this.text,
    this.icon,
    required this.gradient,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 50,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.gradient.colors.first.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.text,
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔍 ADMIN SEARCH BAR
// ═══════════════════════════════════════════════════════════════

class AdminSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final List<Widget>? actions;

  const AdminSearchBar({
    super.key,
    required this.controller,
    this.hint = 'بحث...',
    this.onChanged,
    this.onClear,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AdminColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.divider),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AdminColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              style: GoogleFonts.cairo(color: AdminColors.textPrimary),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                border: InputBorder.none,
              ),
              onChanged: onChanged,
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close, color: AdminColors.textSecondary),
              onPressed: () {
                controller.clear();
                onClear?.call();
              },
            ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏷️ STATUS BADGE
// ═══════════════════════════════════════════════════════════════

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.text,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: GoogleFonts.cairo(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📦 FILTER CHIP
// ═══════════════════════════════════════════════════════════════

class AdminFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? selectedColor;

  const AdminFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = selectedColor ?? AdminColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : AdminColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AdminColors.divider,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: isSelected ? Colors.white : AdminColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎴 INFO CARD
// ═══════════════════════════════════════════════════════════════

class AdminInfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final EdgeInsets? padding;

  const AdminInfoCard({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = AdminColors.surface;
    final textColor = AdminColors.textPrimary;
    final dividerColor = AdminColors.divider;
    
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                if (actions != null) Row(children: actions!),
              ],
            ),
          ),
          Divider(height: 1, color: dividerColor),
          Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// ⚡ QUICK ACTION BUTTON
// ═══════════════════════════════════════════════════════════════

class QuickActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<QuickActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withOpacity(0.15)
                : AdminColors.surfaceLight.withOpacity(0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isHovered ? widget.color : AdminColors.divider,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: widget.color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                widget.label,
                style: GoogleFonts.cairo(
                  color: _isHovered ? widget.color : AdminColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🔄 LOADING SKELETON
// ═══════════════════════════════════════════════════════════════

class AdminSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const AdminSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 8,
  });

  @override
  State<AdminSkeleton> createState() => _AdminSkeletonState();
}

class _AdminSkeletonState extends State<AdminSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [
                AdminColors.surfaceLight,
                AdminColors.surface,
                AdminColors.surfaceLight,
              ],
              stops: [
                0.0,
                _controller.value,
                1.0,
              ],
            ),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 CHART LEGEND
// ═══════════════════════════════════════════════════════════════

class ChartLegend extends StatelessWidget {
  final List<ChartLegendItem> items;

  const ChartLegend({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: items.map((item) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              item.label,
              style: GoogleFonts.cairo(
                color: AdminColors.textSecondary,
                fontSize: 12,
              ),
            ),
            if (item.value != null) ...[
              const SizedBox(width: 4),
              Text(
                '(${item.value})',
                style: GoogleFonts.cairo(
                  color: AdminColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        );
      }).toList(),
    );
  }
}

class ChartLegendItem {
  final String label;
  final Color color;
  final String? value;

  ChartLegendItem({
    required this.label,
    required this.color,
    this.value,
  });
}

// ═══════════════════════════════════════════════════════════════
// ⚠️ CONFIRMATION DIALOG
// ═══════════════════════════════════════════════════════════════

class AdminConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;
  final IconData? icon;

  const AdminConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'تأكيد',
    this.cancelText = 'إلغاء',
    this.confirmColor = AdminColors.primary,
    this.icon,
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    Color confirmColor = AdminColors.primary,
    IconData? icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AdminConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
        icon: icon,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AdminColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: confirmColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: confirmColor, size: 24),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.cairo(
                color: AdminColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: GoogleFonts.cairo(color: AdminColors.textSecondary),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            cancelText,
            style: GoogleFonts.cairo(color: AdminColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            confirmText,
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 SHARED PUZZLE EDIT DIALOG
// ═══════════════════════════════════════════════════════════════

class AdminPuzzleEditDialog extends StatefulWidget {
  final Map<String, dynamic> puzzle;
  final VoidCallback onSaved;

  const AdminPuzzleEditDialog({
    super.key,
    required this.puzzle,
    required this.onSaved,
  });

  static Future<void> show(BuildContext context, Map<String, dynamic> puzzle, VoidCallback onSaved) async {
    await showDialog(
      context: context,
      builder: (context) => AdminPuzzleEditDialog(puzzle: puzzle, onSaved: onSaved),
    );
  }

  @override
  State<AdminPuzzleEditDialog> createState() => _AdminPuzzleEditDialogState();
}

class _AdminPuzzleEditDialogState extends State<AdminPuzzleEditDialog> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  late TextEditingController _wordController;
  late TextEditingController _scrambledController;
  late TextEditingController _hintController;
  late TextEditingController _pointsController;
  late String _selectedLanguage;
  late String _selectedType;
  late String _selectedDifficulty;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _wordController = TextEditingController(text: widget.puzzle['word'] ?? '');
    _scrambledController = TextEditingController(text: widget.puzzle['scrambled'] ?? widget.puzzle['scramled'] ?? '');
    _hintController = TextEditingController(text: widget.puzzle['hint'] ?? '');
    _pointsController = TextEditingController(text: '${widget.puzzle['points'] ?? 10}');
    _selectedLanguage = widget.puzzle['language'] ?? 'ar';
    _selectedType = widget.puzzle['type'] ?? 'anagram';
    _selectedDifficulty = widget.puzzle['difficulty'] ?? 'easy';
    _isActive = widget.puzzle['is_active'] ?? true;
  }

  @override
  void dispose() {
    _wordController.dispose();
    _scrambledController.dispose();
    _hintController.dispose();
    _pointsController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_wordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال الكلمة'), backgroundColor: AdminColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final puzzleId = widget.puzzle['id'] as String;
      final updates = {
        'word': _wordController.text.trim(),
        'hint': _hintController.text.trim(),
        'language': _selectedLanguage,
        'type': _selectedType,
        'difficulty': _selectedDifficulty,
        'points': int.tryParse(_pointsController.text) ?? 10,
        'is_active': _isActive,
        'updated_at': Timestamp.now(),
      };

      // Only include scrambled if it's an anagram
      if (_selectedType == 'anagram') {
        updates['scrambled'] = _scrambledController.text.trim();
      }

      final collectionName = (widget.puzzle['difficulty'] == 'hard' || widget.puzzle['difficulty'] == 'expert') 
          ? 'expert_puzzles' 
          : 'puzzles';

      final success = await _adminService.updatePuzzleWithLog(
        puzzleId,
        updates,
        AuditAction.puzzleUpdated,
        'تعديل اللغز ID: $puzzleId من واجهة الإدارة',
        collection: collectionName,
      );

      if (success && mounted) {
        widget.onSaved();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ التغييرات بنجاح ✨'), backgroundColor: AdminColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ أثناء الحفظ: $e'), backgroundColor: AdminColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AdminColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AdminColors.warning.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.edit_rounded, color: AdminColors.warning, size: 20),
          ),
          const SizedBox(width: 12),
          Text('تعديل اللغز', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AdminDialogDropdown(
                      label: 'اللغة',
                      value: _selectedLanguage,
                      items: const [
                        DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (v) => setState(() => _selectedLanguage = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminDialogDropdown(
                      label: 'النوع',
                      value: _selectedType,
                      items: const [
                        DropdownMenuItem(value: 'anagram', child: Text('Anagram')),
                        DropdownMenuItem(value: 'word_builder', child: Text('Word Builder')),
                      ],
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AdminDialogDropdown(
                      label: 'الصعوبة',
                      value: _selectedDifficulty,
                      items: const [
                        DropdownMenuItem(value: 'easy', child: Text('سهل')),
                        DropdownMenuItem(value: 'medium', child: Text('متوسط')),
                        DropdownMenuItem(value: 'hard', child: Text('صعب')),
                        DropdownMenuItem(value: 'expert', child: Text('خبير')),
                      ],
                      onChanged: (v) => setState(() => _selectedDifficulty = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AdminDialogTextField(
                      controller: _pointsController,
                      label: 'النقاط',
                      hint: '10',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AdminDialogTextField(controller: _wordController, label: 'الكلمة الهدف', hint: 'أدخل الكلمة...'),
              if (_selectedType == 'anagram') ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AdminDialogTextField(
                        controller: _scrambledController, 
                        label: 'الأحرف المبعثرة', 
                        hint: 'مثال: أ ح م د -> م ح أ د'
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: IconButton(
                        icon: const Icon(Icons.shuffle_rounded, color: AdminColors.primary),
                        tooltip: 'توليد تلقائي',
                        onPressed: () {
                          final word = _wordController.text.trim();
                          if (word.isNotEmpty) {
                            final chars = word.split('')..shuffle();
                            setState(() => _scrambledController.text = chars.join(' '));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              AdminDialogTextField(controller: _hintController, label: 'التلميح/الوصف', hint: 'أدخل تلميحاً اختيارياً...', maxLines: 2),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: AdminColors.surfaceLight, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('اللغز نشط ومتاح', style: GoogleFonts.cairo(color: AdminColors.textPrimary)),
                    Switch(
                      value: _isActive,
                      activeColor: AdminColors.success,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('إلغاء', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text('حفظ التعديلات', style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ],
    );
  }
}

class AdminDialogTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const AdminDialogTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: GoogleFonts.cairo(color: AdminColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary, fontSize: 13),
            filled: true,
            fillColor: AdminColors.surfaceLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}

class AdminDialogDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;

  const AdminDialogDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.textSecondary)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: AdminColors.surfaceLight, borderRadius: BorderRadius.circular(12)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              items: items,
              onChanged: onChanged,
              isExpanded: true,
              dropdownColor: AdminColors.surface,
              style: GoogleFonts.cairo(color: AdminColors.textPrimary),
              icon: const Icon(Icons.arrow_drop_down, color: AdminColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
