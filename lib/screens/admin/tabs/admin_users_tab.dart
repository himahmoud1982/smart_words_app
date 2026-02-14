// lib/screens/admin/tabs/admin_users_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/audit_log_model.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

// ═══════════════════════════════════════════════════════════════
// 👥 ADMIN USERS TAB
// ═══════════════════════════════════════════════════════════════

class AdminUsersTab extends StatefulWidget {
  const AdminUsersTab({super.key});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _selectedFilter = 'all';
  String _sortBy = 'profile.created_at';
  bool _sortDescending = true;

  List<_FilterOption> _getFilterOptions(BuildContext context) {
    final isArabic = context.isArabic;
    return [
      _FilterOption('all', isArabic ? 'الكل' : 'All', Icons.people),
      _FilterOption('active', isArabic ? 'نشط' : 'Active', Icons.check_circle),
      _FilterOption('banned', isArabic ? 'محظور' : 'Banned', Icons.block),
      _FilterOption('new', isArabic ? 'جديد' : 'New', Icons.fiber_new),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreUsers();
    }
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);

    final users = await _adminService.getUsersWithFilters(
      limit: 30,
      searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
      isBanned: _selectedFilter == 'banned' ? true : null,
      sortBy: _sortBy,
      descending: _sortDescending,
    );

    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreUsers() async {
    if (_isLoadingMore || _users.isEmpty) return;

    setState(() => _isLoadingMore = true);

    final lastDoc = _users.last['_doc'];
    final moreUsers = await _adminService.getUsersWithFilters(
      limit: 30,
      startAfter: lastDoc,
      searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
      isBanned: _selectedFilter == 'banned' ? true : null,
      sortBy: _sortBy,
      descending: _sortDescending,
    );

    if (mounted) {
      setState(() {
        _users.addAll(moreUsers);
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Column(
      children: [
        // Toolbar
        _buildToolbar(isDesktop),

        // Content
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AdminColors.primary),
                )
              : _users.isEmpty
                  ? _buildEmptyState()
                  : _buildUsersList(isDesktop),
        ),
      ],
    );
  }

  Widget _buildToolbar(bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 20 : 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        border: Border(
          bottom: BorderSide(color: AdminColors.divider),
        ),
      ),
      child: Column(
        children: [
          // Search & Actions Row
          Row(
            children: [
              // Search
              Expanded(
                child: AdminSearchBar(
                  controller: _searchController,
                  hint: context.l10n.searchUsers,
                  onChanged: (value) {
                    if (value.isEmpty || value.length > 2) {
                      _loadUsers();
                    }
                  },
                  onClear: () => _loadUsers(),
                ),
              ),

              const SizedBox(width: 16),

              // Sort Button
              PopupMenuButton<String>(
                icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AdminColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminColors.divider),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sort, color: AdminColors.textSecondary),
                      if (isDesktop) ...[
                        const SizedBox(width: 8),
                        Text(
                          'ترتيب',
                          style: GoogleFonts.cairo(color: AdminColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                itemBuilder: (context) {
                  final isAr = context.isArabic;
                  return [
                    _buildSortMenuItem('profile.created_at', isAr ? 'تاريخ التسجيل' : 'Registration Date'),
                    _buildSortMenuItem('profile.username', isAr ? 'الاسم' : 'Name'),
                    _buildSortMenuItem('progress.current_level', isAr ? 'المستوى' : 'Level'),
                    _buildSortMenuItem('currency.coins', isAr ? 'العملات' : 'Coins'),
                  ];
                },
                onSelected: (value) {
                  setState(() {
                    if (_sortBy == value) {
                      _sortDescending = !_sortDescending;
                    } else {
                      _sortBy = value;
                      _sortDescending = true;
                    }
                    _loadUsers();
                  });
                },
              ),
            ],
          ).animate().fadeIn().slideY(begin: 0.1, end: 0),
          
          const SizedBox(height: 20),
          
          // 🏷️ Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: _getFilterOptions(context).map((option) {
                final isSelected = _selectedFilter == option.id;
                return Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedFilter = option.id);
                      _loadUsers();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AdminColors.primary.withOpacity(0.1) : AdminColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AdminColors.primary : AdminColors.divider,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            option.icon,
                            size: 16,
                            color: isSelected ? AdminColors.primary : AdminColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            option.label,
                            style: GoogleFonts.cairo(
                              color: isSelected ? Colors.white : AdminColors.textSecondary,
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ).animate().fadeIn(delay: 200.ms),
        ],
      ),
    );
  }

  void _showSortMenu(BuildContext context) {
    // Deprecated in favor of PopupMenuButton, but kept if needed
  }

  PopupMenuItem<String> _buildSortMenuItem(String value, String label) {
    final isSelected = _sortBy == value;
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(
            isSelected
                ? (_sortDescending ? Icons.arrow_downward : Icons.arrow_upward)
                : Icons.sort,
            color: isSelected ? AdminColors.primary : AdminColors.textSecondary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.cairo(
              color: isSelected ? AdminColors.primary : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: AdminColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.noUsers,
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('جرب تغيير معايير البحث', 'Try changing search criteria'),
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersList(bool isDesktop) {
    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(isDesktop ? 20 : 16),
        itemCount: _users.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _users.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AdminColors.primary),
              ),
            );
          }

          final user = _users[index];
          return _UserCard(
            user: user,
            onTap: () => _showUserDetails(user),
            onBan: () => _banUser(user),
            onEdit: () => _editUser(user),
          ).animate().fadeIn(delay: Duration(milliseconds: 50 * index));
        },
      ),
    );
  }

  void _showUserDetails(Map<String, dynamic> user) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final currency = user['currency'] as Map<String, dynamic>? ?? {};
    final energy = user['energy'] as Map<String, dynamic>? ?? {};
    final progress = user['progress'] as Map<String, dynamic>? ?? {};
    final isBanned = user['is_banned'] ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: AdminColors.divider),
        ),
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: AdminColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // User Info Header
                  Center(
                    child: Column(
                      children: [
                        _LargeAvatar(
                          username: profile['username'] ?? 'User',
                          isBanned: isBanned,
                          size: 80,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profile['username'] ?? 'User',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _LevelBadgeLarge(
                          level: progress['current_level'] ?? 1,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.2,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _GlassStatCard(
                        icon: Icons.monetization_on_rounded,
                        color: const Color(0xFFFFD700),
                        label: 'العملات',
                        value: '${currency['coins'] ?? 0}',
                      ),
                      _GlassStatCard(
                        icon: Icons.diamond_rounded,
                        color: const Color(0xFF00BFFF),
                        label: 'الماس',
                        value: '${currency['diamonds'] ?? 0}',
                      ),
                      _GlassStatCard(
                        icon: Icons.favorite_rounded,
                        color: const Color(0xFFFF4D4D),
                        label: 'القلوب',
                        value: '${energy['current_hearts'] ?? 0}/${energy['max_hearts'] ?? 5}',
                      ),
                      _GlassStatCard(
                        icon: Icons.emoji_events_rounded,
                        color: const Color(0xFF4CAF50),
                        label: 'تم الحل',
                        value: '${progress['total_puzzles_solved'] ?? 0}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Referral Info
                  Text(
                    'معلومات الإحالة',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AdminColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AdminColors.divider),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          label: 'كود الإحالة',
                          value: profile['referral_code'] ?? '------',
                          icon: Icons.qr_code_scanner,
                        ),
                        const Divider(height: 24, color: AdminColors.divider),
                        _DetailRow(
                          label: 'إجمالي الإحالات',
                          value: '${profile['referrals_count'] ?? 0}',
                          icon: Icons.group_add,
                        ),
                        const Divider(height: 24, color: AdminColors.divider),
                        _DetailRow(
                          label: 'تمت إحالته بواسطة',
                          value: profile['referred_by'] ?? 'لا يوجد',
                          icon: Icons.person_outline,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Actions
                  Text(
                    'الإجراءات',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _SaaSActionTile(
                        icon: Icons.edit_rounded,
                        label: 'تعديل البيانات',
                        color: AdminColors.info,
                        onTap: () {
                          Navigator.pop(context);
                          _editUser(user);
                        },
                      ),
                      _SaaSActionTile(
                        icon: isBanned ? Icons.check_circle_rounded : Icons.block_rounded,
                        label: isBanned ? 'إلغاء الحظر' : 'حظر المستخدم',
                        color: isBanned ? AdminColors.success : AdminColors.error,
                        onTap: () {
                          Navigator.pop(context);
                          if (isBanned) {
                            _unbanUser(user);
                          } else {
                            _banUser(user);
                          }
                        },
                      ),
                      _SaaSActionTile(
                        icon: Icons.notifications_active_rounded,
                        label: 'إرسال إشعار',
                        color: AdminColors.warning,
                        onTap: () {
                          Navigator.pop(context);
                          _sendNotification(user);
                        },
                      ),
                      _SaaSActionTile(
                        icon: Icons.copy_rounded,
                        label: 'نسخ المعرف (UID)',
                        color: AdminColors.primary,
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: user['uid']));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ UID بنجاح')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editUser(Map<String, dynamic> user) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final currency = user['currency'] as Map<String, dynamic>? ?? {};
    final energy = user['energy'] as Map<String, dynamic>? ?? {};
    final progress = user['progress'] as Map<String, dynamic>? ?? {};

    final coinsController = TextEditingController(
      text: '${currency['coins'] ?? 0}',
    );
    final diamondsController = TextEditingController(
      text: '${currency['diamonds'] ?? 0}',
    );
    final heartsController = TextEditingController(
      text: '${energy['current_hearts'] ?? 0}',
    );
    final levelController = TextEditingController(
      text: '${progress['current_level'] ?? 1}',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'تعديل: ${profile['username'] ?? 'المستخدم'}',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _EditField(
                label: '💰 العملات',
                controller: coinsController,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '💎 الماس',
                controller: diamondsController,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '❤️ القلوب',
                controller: heartsController,
              ),
              const SizedBox(height: 12),
              _EditField(
                label: '🏆 المستوى',
                controller: levelController,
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
              final uid = user['uid'] as String;

              // Update with logging
              await _adminService.updateUserWithLog(
                uid,
                {
                  'currency.coins': int.tryParse(coinsController.text) ?? 0,
                  'currency.diamonds': int.tryParse(diamondsController.text) ?? 0,
                  'energy.current_hearts': int.tryParse(heartsController.text) ?? 0,
                  'progress.current_level': int.tryParse(levelController.text) ?? 1,
                },
                AuditAction.userUpdated,
                'تحديث بيانات المستخدم: ${profile['username']}',
              );

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تحديث البيانات'),
                    backgroundColor: AdminColors.success,
                  ),
                );
                _loadUsers();
              }
            },
            child: Text(
              'حفظ',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _banUser(Map<String, dynamic> user) async {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.block, color: AdminColors.error),
            const SizedBox(width: 12),
            Text(
              'حظر المستخدم',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'هل أنت متأكد من حظر "${profile['username']}"؟',
              style: GoogleFonts.cairo(color: AdminColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              style: GoogleFonts.cairo(color: Colors.white),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'سبب الحظر',
                labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
                filled: true,
                fillColor: AdminColors.surfaceLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'إلغاء',
              style: GoogleFonts.cairo(color: AdminColors.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'حظر',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _adminService.banUser(
        user['uid'],
        reasonController.text.isEmpty ? 'لم يحدد سبب' : reasonController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حظر المستخدم'),
          backgroundColor: AdminColors.error,
        ),
      );
      _loadUsers();
    }
  }

  Future<void> _unbanUser(Map<String, dynamic> user) async {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};

    final confirmed = await AdminConfirmDialog.show(
      context,
      title: 'إلغاء الحظر',
      message: 'هل تريد إلغاء حظر "${profile['username']}"؟',
      confirmText: 'إلغاء الحظر',
      confirmColor: AdminColors.success,
      icon: Icons.check_circle,
    );

    if (confirmed && mounted) {
      await _adminService.unbanUser(user['uid']);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إلغاء الحظر'),
          backgroundColor: AdminColors.success,
        ),
      );
      _loadUsers();
    }
  }

  void _sendNotification(Map<String, dynamic> user) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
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
                const Icon(Icons.notifications_active, color: AdminColors.info),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'إرسال إشعار لـ ${profile['username'] ?? 'المستخدم'}',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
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
                      filled: true,
                      fillColor: AdminColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.message, color: AdminColors.textSecondary),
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
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AdminColors.info),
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
                          type: 'personal',
                          targetUserIds: [user['uid']],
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
                                success ? 'تم إرسال الإشعار بنجاح' : 'فشل إرسال الإشعار',
                                style: GoogleFonts.cairo(),
                              ),
                              backgroundColor: success ? AdminColors.success : AdminColors.error,
                            ),
                          );
                        }
                      },
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text('إرسال', style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportUsers() async {
    final json = await _adminService.exportUsersToJson();
    await Clipboard.setData(ClipboardData(text: json));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم نسخ البيانات إلى الحافظة'),
          backgroundColor: AdminColors.success,
        ),
      );
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎴 USER CARD
// ═══════════════════════════════════════════════════════════════

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onTap;
  final VoidCallback onBan;
  final VoidCallback onEdit;

  const _UserCard({
    required this.user,
    required this.onTap,
    required this.onBan,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final profile = user['profile'] as Map<String, dynamic>? ?? {};
    final progress = user['progress'] as Map<String, dynamic>? ?? {};
    final currency = user['currency'] as Map<String, dynamic>? ?? {};
    final isBanned = user['is_banned'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _LargeAvatar(username: profile['username'] ?? 'U', isBanned: isBanned, size: 55),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          profile['username'] ?? 'مستخدم جديد',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _LevelBadgeSmall(level: progress['current_level'] ?? 1),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _SaaSIconValue(
                          icon: Icons.monetization_on_rounded,
                          value: '${currency['coins'] ?? 0}',
                          color: AdminColors.warning,
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.diamond,
                          color: AdminColors.accent.withOpacity(0.7),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${currency['diamonds'] ?? 0}',
                          style: GoogleFonts.cairo(
                            color: AdminColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    color: AdminColors.info,
                    onPressed: onEdit,
                    tooltip: 'تعديل',
                  ),
                  IconButton(
                    icon: Icon(
                      isBanned ? Icons.check_circle : Icons.block,
                      size: 20,
                    ),
                    color: isBanned ? AdminColors.success : AdminColors.error,
                    onPressed: onBan,
                    tooltip: isBanned ? 'إلغاء الحظر' : 'حظر',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 MODERN SAAS COMPONENTS
// ═══════════════════════════════════════════════════════════════

class _LargeAvatar extends StatelessWidget {
  final String username;
  final bool isBanned;
  final double size;

  const _LargeAvatar({required this.username, required this.isBanned, this.size = 65});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: isBanned ? AdminColors.errorGradient : AdminColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: (isBanned ? AdminColors.error : AdminColors.primary).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          username.isEmpty ? 'U' : username[0].toUpperCase(),
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _LevelBadgeSmall extends StatelessWidget {
  final int level;
  const _LevelBadgeSmall({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AdminColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AdminColors.warning.withOpacity(0.3)),
      ),
      child: Text(
        'Lv.$level',
        style: GoogleFonts.plusJakartaSans(
          color: AdminColors.warning,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _LevelBadgeLarge extends StatelessWidget {
  final int level;
  const _LevelBadgeLarge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: AdminColors.warningGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AdminColors.warning.withOpacity(0.2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        'Lv.$level',
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SaaSIconValue extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _SaaSIconValue({required this.icon, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            color: AdminColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _GlassStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _GlassStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AdminColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AdminColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.cairo(
                color: AdminColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaaSActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SaaSActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AdminColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminColors.divider),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios_rounded, color: AdminColors.divider, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannedIndicator extends StatelessWidget {
  final bool isBanned;
  const _BannedIndicator({required this.isBanned});

  @override
  Widget build(BuildContext context) {
    if (!isBanned) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AdminColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'محظور',
        style: GoogleFonts.cairo(
          color: AdminColors.error,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _FilterOption {
  final String id;
  final String label;
  final IconData icon;

  _FilterOption(this.id, this.label, this.icon);
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _EditField({
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: GoogleFonts.cairo(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.cairo(color: AdminColors.textSecondary),
          filled: true,
          fillColor: AdminColors.surfaceLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AdminColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AdminColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AdminColors.textSecondary, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: GoogleFonts.cairo(
            color: AdminColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
