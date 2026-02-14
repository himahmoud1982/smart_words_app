// lib/screens/admin/admin_dashboard_enhanced.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/admin_service_enhanced.dart';
import '../../models/audit_log_model.dart';
import '../../widgets/admin_widgets.dart';
import '../../l10n/l10n_extension.dart';
import 'tabs/admin_overview_tab.dart';
import 'tabs/admin_users_tab.dart';
import 'tabs/admin_puzzles_tab.dart';
import 'tabs/admin_shop_tab.dart';
import 'tabs/admin_settings_tab.dart';
import 'tabs/admin_chapters_tab.dart';
import 'tabs/admin_audit_tab.dart';

// ═══════════════════════════════════════════════════════════════
// 🎛️ ENHANCED ADMIN DASHBOARD
// ═══════════════════════════════════════════════════════════════

class EnhancedAdminDashboard extends StatefulWidget {
  const EnhancedAdminDashboard({super.key});

  @override
  State<EnhancedAdminDashboard> createState() => _EnhancedAdminDashboardState();
}

class _EnhancedAdminDashboardState extends State<EnhancedAdminDashboard>
    with SingleTickerProviderStateMixin {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;
  bool _isDrawerCollapsed = false;
  AdminStats? _stats;
  bool _isLoadingStats = true;

  final List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.dashboard_rounded,
      label: 'نظرة عامة',
      labelEn: 'Overview',
    ),
    _NavItem(
      icon: Icons.people_rounded,
      label: 'المستخدمون',
      labelEn: 'Users',
    ),
    _NavItem(
      icon: Icons.extension_rounded,
      label: 'الألغاز',
      labelEn: 'Puzzles',
    ),
    _NavItem(
      icon: Icons.map_rounded,
      label: 'الخريطة',
      labelEn: 'Map',
    ),
    _NavItem(
      icon: Icons.store_rounded,
      label: 'المتجر',
      labelEn: 'Shop',
    ),
    _NavItem(
      icon: Icons.settings_rounded,
      label: 'الإعدادات',
      labelEn: 'Settings',
    ),
    _NavItem(
      icon: Icons.history_rounded,
      label: 'سجل النشاط',
      labelEn: 'Audit Log',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadStats();
    _adminService.recordAdminLogin();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoadingStats = true);
    final stats = await _adminService.getAdvancedStats();
    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoadingStats = false;
      });
    }
  }

  Future<bool> _onWillPop() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AdminColors.surface : Colors.white,
          title: Row(
            children: [
              Icon(Icons.exit_to_app, color: AdminColors.warning),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  ctx.l10n.exitDashboard,
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            ctx.l10n.exitConfirm,
            style: GoogleFonts.cairo(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.no, style: GoogleFonts.cairo()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(ctx.l10n.yes, style: GoogleFonts.cairo()),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AdminColors.background : const Color(0xFFF5F5F7);
    final surfaceColor = isDark ? AdminColors.surface : Colors.white;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return WillPopScope(
      onWillPop: () async {
        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
          return false;
        }
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) {
          await _adminService.recordAdminLogout();
          Navigator.of(context).pop();
        }
        return shouldPop;
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Theme(
          data: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: bgColor,
            textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
            primaryColor: AdminColors.primary,
          ),
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: bgColor,
            drawer: !isDesktop ? Drawer(child: _buildSidebar(isDark, surfaceColor)) : null,
            extendBody: true,
            body: Row(
              children: [
                // Desktop Sidebar
                if (isDesktop) 
                  _buildSidebar(isDark, surfaceColor),

                // Main Content Area
                Expanded(
                  child: Stack(
                    children: [
                      // Background
                      Positioned.fill(child: Container(color: bgColor)),

                      Column(
                        children: [
                          // Top Bar
                          _buildTopBar(isDesktop, isDark, surfaceColor),

                          // Content
                          Expanded(
                            child: _buildContent(),
                          ),
                          
                          // Spacer for Mobile Floating Nav
                          if (!isDesktop) SizedBox(height: 80 + MediaQuery.of(context).padding.bottom),
                        ],
                      ),
                      
                      // Floating Bottom Navigation (Mobile Only)
                      if (!isDesktop) _buildFloatingNav(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(bool isDark, Color surfaceColor) {
    final textColor = isDark ? Colors.white : Colors.black;
    final subtitleColor = isDark ? Colors.white70 : Colors.black54;
    final topPadding = MediaQuery.of(context).padding.top;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: _isDrawerCollapsed ? 70 : 250,
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          left: BorderSide(
            color: isDark ? AdminColors.divider : Colors.grey[300]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: topPadding),
          // Header / Logo
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment:
                  _isDrawerCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AdminColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                if (!_isDrawerCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لوحة التحكم',
                          style: GoogleFonts.cairo(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Smart Words',
                          style: GoogleFonts.cairo(
                            color: subtitleColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          Divider(color: isDark ? AdminColors.divider : Colors.grey[300]!, height: 1),

          // Navigation Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _navItems.length,
              itemBuilder: (context, index) {
                final item = _navItems[index];
                final isSelected = _selectedIndex == index;

                return Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _isDrawerCollapsed ? 12 : 16,
                    vertical: 4,
                  ),
                  child: Tooltip(
                    message: _isDrawerCollapsed ? (context.isArabic ? item.label : item.labelEn) : '',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() => _selectedIndex = index);
                          if (Scaffold.of(context).hasDrawer && Scaffold.of(context).isDrawerOpen) {
                            Navigator.pop(context); // Close mobile drawer
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: _isDrawerCollapsed ? 12 : 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AdminColors.primary.withValues(alpha: 0.2)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AdminColors.primary.withValues(alpha: 0.2)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: _isDrawerCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
                            children: [
                              Icon(
                                item.icon,
                                color: isSelected
                                    ? AdminColors.primary
                                    : subtitleColor,
                                size: 22,
                              ),
                              if (!_isDrawerCollapsed) ...[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    context.isArabic ? item.label : item.labelEn,
                                    style: GoogleFonts.cairo(
                                      color: isSelected
                                          ? AdminColors.primary
                                          : subtitleColor,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Collapse Button
          Divider(color: isDark ? AdminColors.divider : Colors.grey[300]!, height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: IconButton(
              onPressed: () {
                setState(() => _isDrawerCollapsed = !_isDrawerCollapsed);
              },
              icon: Icon(
                _isDrawerCollapsed
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: subtitleColor,
              ),
              tooltip: _isDrawerCollapsed ? 'توسيع' : 'تصغير',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop, bool isDark, Color surfaceColor) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final iconColor = isDark ? Colors.white : Colors.black54;
    final dividerColor = isDark ? AdminColors.divider : Colors.grey[300]!;
    final topPadding = MediaQuery.of(context).padding.top;
    
    return Container(
      height: 56 + topPadding,
      padding: EdgeInsets.fromLTRB(16, topPadding, 16, 0),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          bottom: BorderSide(color: dividerColor),
        ),
      ),
      child: Row(
        children: [
          // Menu Button (Mobile)
          if (!isDesktop)
            IconButton(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              icon: Icon(Icons.menu, color: iconColor),
            ),

          // Title
          if (!isDesktop) const SizedBox(width: 8),
          Text(
            context.isArabic
                ? _navItems[_selectedIndex].label 
                : _navItems[_selectedIndex].labelEn,
            style: GoogleFonts.cairo(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Spacer(),

          // Stats Summary
          if (isDesktop && _stats != null) ...[
            _buildMiniStat(Icons.people, '${_stats!.totalUsers}', 
                context.tr('مستخدم', 'users'), isDark),
            const SizedBox(width: 20),
            _buildMiniStat(Icons.extension, '${_stats!.totalPuzzles}', 
                context.tr('لغز', 'puzzles'), isDark),
            const SizedBox(width: 20),
          ],

          // Refresh Button
          IconButton(
            onPressed: _loadStats,
            icon: Icon(
              Icons.refresh,
              color: _isLoadingStats ? AdminColors.primary : iconColor,
            ),
            tooltip: context.l10n.refresh,
          ),

          const SizedBox(width: 4),

          // Notifications
          IconButton(
            onPressed: () => _showNotificationsPanel(context),
            icon: Badge(
              smallSize: 8,
              child: Icon(Icons.notifications_outlined, color: iconColor),
            ),
            tooltip: 'الإشعارات',
          ),

          const SizedBox(width: 4),

          // Back to Overview or Logout (context-aware)
          if (_selectedIndex != 0)
            IconButton(
              onPressed: () => setState(() => _selectedIndex = 0),
              icon: Icon(Icons.arrow_back, color: iconColor),
              tooltip: 'العودة للرئيسية',
            )
          else
            IconButton(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: AdminColors.error),
              tooltip: 'تسجيل الخروج',
            ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, String label, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? AdminColors.textSecondary : Colors.grey[600]!;
    
    return Row(
      children: [
        Icon(icon, color: AdminColors.accent, size: 18),
        const SizedBox(width: 6),
        Text(
          value,
          style: GoogleFonts.cairo(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.cairo(
            color: subtitleColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return IndexedStack(
      index: _selectedIndex,
      children: [
        AdminOverviewTab(
          stats: _stats,
          isLoading: _isLoadingStats,
          onRefresh: _loadStats,
          onViewAllActivity: () => setState(() => _selectedIndex = 5), // Go to Audit tab
        ),
        const AdminUsersTab(),
        const AdminPuzzlesTab(),
        const AdminChaptersTab(),
        const AdminShopTab(),
        const AdminSettingsTab(),
        const AdminAuditTab(),
      ],
    );
  }

  void _showNotificationsPanel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Container(
            decoration: BoxDecoration(
              color: isDark ? AdminColors.surface : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Handle
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AdminColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications, color: AdminColors.primary),
                      const SizedBox(width: 12),
                      Text(
                        'الإشعارات المرسلة',
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showNewNotificationDialog();
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: Text('إشعار جديد', style: GoogleFonts.cairo()),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // List
                Expanded(
                  child: FutureBuilder<List<AdminNotification>>(
                    future: _adminService.getNotifications(limit: 20),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: AdminColors.primary),
                        );
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.notifications_off_outlined,
                                size: 60,
                                color: AdminColors.textSecondary.withValues(alpha: 0.2),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد إشعارات',
                                style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: snapshot.data!.length,
                        itemBuilder: (context, index) {
                          final notif = snapshot.data![index];
                          return Dismissible(
                            key: Key(notif.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AdminColors.error,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (direction) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: isDark ? AdminColors.surface : Colors.white,
                                  title: Row(
                                    children: [
                                      const Icon(Icons.delete, color: AdminColors.error),
                                      const SizedBox(width: 8),
                                      Text('حذف الإشعار', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                  content: Text(
                                    'هل أنت متأكد من حذف هذا الإشعار؟',
                                    style: GoogleFonts.cairo(),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: Text('إلغاء', style: GoogleFonts.cairo()),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
                                      child: Text('حذف', style: GoogleFonts.cairo()),
                                    ),
                                  ],
                                ),
                              ) ?? false;
                            },
                            onDismissed: (direction) async {
                              await _adminService.deleteNotification(notif.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم حذف الإشعار', style: GoogleFonts.cairo()),
                                    backgroundColor: AdminColors.success,
                                  ),
                                );
                              }
                            },
                            child: Card(
                              color: isDark ? AdminColors.surfaceLight : Colors.grey[100],
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: notif.isSent
                                        ? AdminColors.success.withValues(alpha: 0.2)
                                        : AdminColors.warning.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    notif.isSent ? Icons.check_circle : Icons.schedule,
                                    color: notif.isSent ? AdminColors.success : AdminColors.warning,
                                  ),
                                ),
                                title: Text(
                                  notif.titleAr.isNotEmpty ? notif.titleAr : notif.title,
                                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      notif.bodyAr.isNotEmpty ? notif.bodyAr : notif.body,
                                      style: GoogleFonts.cairo(fontSize: 12),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          _formatNotificationTime(notif.createdAt),
                                          style: GoogleFonts.cairo(
                                            fontSize: 10,
                                            color: AdminColors.textSecondary,
                                          ),
                                        ),
                                        if (notif.sentCount > 0) ...[
                                          const SizedBox(width: 8),
                                          Icon(Icons.people, size: 12, color: AdminColors.textSecondary),
                                          const SizedBox(width: 2),
                                          Text(
                                            '${notif.sentCount}',
                                            style: GoogleFonts.cairo(
                                              fontSize: 10,
                                              color: AdminColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge(
                                      text: notif.isSent ? 'تم الإرسال' : 'قيد الانتظار',
                                      color: notif.isSent ? AdminColors.success : AdminColors.warning,
                                    ),
                                    const SizedBox(width: 8),
                                    PopupMenuButton<String>(
                                      icon: Icon(Icons.more_vert, color: isDark ? Colors.white70 : Colors.black54),
                                      color: isDark ? AdminColors.surfaceLight : Colors.white,
                                      onSelected: (value) async {
                                        if (value == 'delete') {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              backgroundColor: isDark ? AdminColors.surface : Colors.white,
                                              title: Row(
                                                children: [
                                                  const Icon(Icons.delete, color: AdminColors.error),
                                                  const SizedBox(width: 8),
                                                  Text('حذف الإشعار', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                              content: Text('هل أنت متأكد من حذف هذا الإشعار؟', style: GoogleFonts.cairo()),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(ctx, false),
                                                  child: Text('إلغاء', style: GoogleFonts.cairo()),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () => Navigator.pop(ctx, true),
                                                  style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error),
                                                  child: Text('حذف', style: GoogleFonts.cairo()),
                                                ),
                                              ],
                                            ),
                                          ) ?? false;
                                          
                                          if (confirm) {
                                            await _adminService.deleteNotification(notif.id);
                                            if (context.mounted) {
                                              Navigator.pop(context);
                                              _showNotificationsPanel(context);
                                              ScaffoldMessenger.of(this.context).showSnackBar(
                                                SnackBar(
                                                  content: Text('تم حذف الإشعار', style: GoogleFonts.cairo()),
                                                  backgroundColor: AdminColors.success,
                                                ),
                                              );
                                            }
                                          }
                                        } else if (value == 'resend' && !notif.isSent) {
                                          // Resend the notification
                                          final success = await _adminService.resendNotification(notif.id);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(this.context).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  success ? 'تم إعادة إرسال الإشعار' : 'فشل إعادة الإرسال',
                                                  style: GoogleFonts.cairo(),
                                                ),
                                                backgroundColor: success ? AdminColors.success : AdminColors.error,
                                              ),
                                            );
                                            if (success) {
                                              Navigator.pop(context);
                                              _showNotificationsPanel(context);
                                            }
                                          }
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        if (!notif.isSent)
                                          PopupMenuItem(
                                            value: 'resend',
                                            child: Row(
                                              children: [
                                                const Icon(Icons.send, color: AdminColors.primary, size: 18),
                                                const SizedBox(width: 8),
                                                Text('إعادة الإرسال', style: GoogleFonts.cairo()),
                                              ],
                                            ),
                                          ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              const Icon(Icons.delete, color: AdminColors.error, size: 18),
                                              const SizedBox(width: 8),
                                              Text('حذف', style: GoogleFonts.cairo(color: AdminColors.error)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _formatNotificationTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return '${time.day}/${time.month}/${time.year}';
  }

  void _showNewNotificationDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: AdminColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.notifications_active, color: AdminColors.primary),
                const SizedBox(width: 12),
                Text(
                  'إرسال إشعار جديد',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    style: GoogleFonts.cairo(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'عنوان الإشعار',
                      labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                      hintText: 'مثال: عرض خاص!',
                      hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary.withValues(alpha: 0.2)),
                      filled: true,
                      fillColor: AdminColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.title, color: AdminColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: bodyController,
                    maxLines: 3,
                    style: GoogleFonts.cairo(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'نص الإشعار',
                      labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                      hintText: 'أدخل نص الإشعار هنا...',
                      hintStyle: GoogleFonts.cairo(color: AdminColors.textSecondary.withValues(alpha: 0.2)),
                      filled: true,
                      fillColor: AdminColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.message, color: AdminColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.info.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: AdminColors.info, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'سيتم إرسال الإشعار لجميع المستخدمين',
                            style: GoogleFonts.cairo(fontSize: 12, color: AdminColors.info),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('إلغاء', style: GoogleFonts.cairo(color: AdminColors.textSecondary)),
              ),
              ElevatedButton.icon(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (titleController.text.isEmpty || bodyController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('يرجى ملء جميع الحقول'),
                              backgroundColor: AdminColors.error,
                            ),
                          );
                          return;
                        }

                        setDialogState(() => isLoading = true);

                        final notification = AdminNotification(
                          id: '',
                          title: titleController.text,
                          titleAr: titleController.text,
                          body: bodyController.text,
                          bodyAr: bodyController.text,
                          type: 'general',
                          scheduledAt: DateTime.now(),
                          isSent: false,
                          sentCount: 0,
                          createdAt: DateTime.now(),
                          createdBy: 'admin',
                        );

                        final success = await _adminService.createNotification(notification);

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success ? '✅ تم إرسال الإشعار بنجاح' : '❌ فشل إرسال الإشعار',
                                style: GoogleFonts.cairo(),
                              ),
                              backgroundColor: success ? AdminColors.success : AdminColors.error,
                            ),
                          );
                        }
                      },
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send, size: 18),
                label: Text(isLoading ? 'جاري الإرسال...' : 'إرسال', style: GoogleFonts.cairo()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleLogout() async {
    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من تسجيل الخروج من لوحة التحكم؟',
      confirmText: 'خروج',
      confirmColor: AdminColors.error,
      icon: Icons.logout,
    );

    if (confirmed && mounted) {
      try {
        await _adminService.recordAdminLogout();
        if (mounted) {
          // Pop all routes and go back to login/home
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } catch (e) {
        print('❌ Logout error: $e');
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }
    }
  }
  Widget _buildFloatingNav() {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    if (isDesktop) return const SizedBox();
  
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomPadding),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AdminColors.surface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AdminColors.primary.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: AdminColors.primary.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FloatingNavItem(
              icon: Icons.dashboard_rounded,
              label: 'نظرة عامة',
              isSelected: _selectedIndex == 0,
              onTap: () => setState(() => _selectedIndex = 0),
            ),
            const SizedBox(width: 8),
            _FloatingNavItem(
            icon: Icons.people_rounded,
            label: 'المستخدمين',
            isSelected: _selectedIndex == 1, // Users Tab index
            onTap: () => setState(() => _selectedIndex = 1),
          ),
          const SizedBox(width: 8),
          _FloatingNavItem(
            icon: Icons.extension_rounded,
            label: 'الألغاز',
            isSelected: _selectedIndex == 2, // Puzzles Tab index
            onTap: () => setState(() => _selectedIndex = 2),
          ),
          const SizedBox(width: 8),
          _FloatingNavItem(
            icon: Icons.settings_rounded,
            label: 'الإعدادات',
            isSelected: _selectedIndex == 4, // Settings Tab index
            onTap: () => setState(() => _selectedIndex = 4),
          ),
          ],
        ),
      ).animate().slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
    );
  }
}

class _FloatingNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FloatingNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AdminColors.textSecondary,
              size: 20,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String labelEn;

  _NavItem({
    required this.icon,
    required this.label,
    required this.labelEn,
  });
}


