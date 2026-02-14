// lib/screens/admin/tabs/admin_audit_tab.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../services/admin_service_enhanced.dart';
import '../../../widgets/admin_widgets.dart';
import '../../../l10n/l10n_extension.dart';

// ═══════════════════════════════════════════════════════════════
// 📋 ADMIN AUDIT TAB - سجل التدقيق
// ═══════════════════════════════════════════════════════════════

class AdminAuditTab extends StatefulWidget {
  const AdminAuditTab({super.key});

  @override
  State<AdminAuditTab> createState() => _AdminAuditTabState();
}

class _AdminAuditTabState extends State<AdminAuditTab> {
  final EnhancedAdminService _adminService = EnhancedAdminService();
  final ScrollController _scrollController = ScrollController();

  List<AuditLog> _logs = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  AuditAction? _filterAction;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  @override
  void initState() {
    super.initState();
    _loadLogs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreLogs();
    }
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);

    final logs = await _adminService.getAuditLogs(
      limit: 50,
      filterAction: _filterAction,
      startDate: _filterStartDate,
      endDate: _filterEndDate,
    );

    if (mounted) {
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreLogs() async {
    if (_isLoadingMore || _logs.isEmpty) return;

    setState(() => _isLoadingMore = true);

    final moreLogs = await _adminService.getAuditLogs(
      limit: 50,
      filterAction: _filterAction,
      startDate: _filterStartDate,
      endDate: _filterEndDate,
    );

    if (mounted) {
      setState(() {
        // In a real app, you'd use pagination with startAfter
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
              : _logs.isEmpty
                  ? _buildEmptyState()
                  : _buildLogsList(isDesktop),
        ),
      ],
    );
  }

  Widget _buildToolbar(bool isDesktop) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AdminColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AdminColors.accentGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AdminColors.accent.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.activityLog,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'تتبع جميع العمليات والإجراءات',
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              
              // Date Range Picker
              _DateRangeButton(
                startDate: _filterStartDate,
                endDate: _filterEndDate,
                onTap: () => _showDateRangePicker(),
              ),
              
              const SizedBox(width: 12),
              
              // Refresh Button
              Container(
                decoration: BoxDecoration(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AdminColors.divider),
                ),
                child: IconButton(
                  onPressed: () {
                    setState(() {
                      _filterAction = null;
                      _filterStartDate = null;
                      _filterEndDate = null;
                    });
                    _loadLogs();
                  },
                  icon: const Icon(Icons.refresh_rounded, color: AdminColors.textSecondary),
                  tooltip: 'تحديث',
                ),
              ),
            ],
          ).animate().fadeIn().slideY(begin: -0.2, end: 0),

          const SizedBox(height: 24),

          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _SaaSFilterChip(
                  label: 'الكل',
                  isSelected: _filterAction == null,
                  icon: Icons.apps_rounded,
                  onTap: () {
                    setState(() => _filterAction = null);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'المستخدمون',
                  isSelected: _filterAction == AuditAction.userUpdated,
                  icon: Icons.person_outline_rounded,
                  color: AdminColors.info,
                  onTap: () {
                    setState(() => _filterAction = AuditAction.userUpdated);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'الألغاز',
                  isSelected: _filterAction == AuditAction.puzzleCreated,
                  icon: Icons.extension_rounded,
                  color: AdminColors.warning,
                  onTap: () {
                    setState(() => _filterAction = AuditAction.puzzleCreated);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'الإعدادات',
                  isSelected: _filterAction == AuditAction.configUpdated,
                  icon: Icons.settings_rounded,
                  color: AdminColors.accent,
                  onTap: () {
                    setState(() => _filterAction = AuditAction.configUpdated);
                    _loadLogs();
                  },
                ),
                const SizedBox(width: 12),
                _SaaSFilterChip(
                  label: 'الأدمن',
                  isSelected: _filterAction == AuditAction.adminLogin,
                  icon: Icons.security_rounded,
                  color: AdminColors.success,
                  onTap: () {
                    setState(() => _filterAction = AuditAction.adminLogin);
                    _loadLogs();
                  },
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.05, end: 0),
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
            Icons.history_outlined,
            size: 80,
            color: AdminColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'لا يوجد سجلات',
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ستظهر هنا جميع الأنشطة المسجلة',
            style: GoogleFonts.cairo(
              color: AdminColors.textSecondary.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogsList(bool isDesktop) {
    return RefreshIndicator(
      onRefresh: _loadLogs,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(isDesktop ? 20 : 16),
        itemCount: _logs.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _logs.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: AdminColors.primary),
              ),
            );
          }

          final log = _logs[index];
          final showDateHeader = index == 0 ||
              !_isSameDay(_logs[index - 1].timestamp, log.timestamp);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showDateHeader)
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(
                    _formatDateHeader(log.timestamp),
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              _AuditLogCard(
                log: log,
                onTap: () => _showLogDetails(log),
              ).animate().fadeIn(delay: Duration(milliseconds: 30 * (index % 20))),
            ],
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'اليوم';
    } else if (dateOnly == yesterday) {
      return 'أمس';
    } else {
      return DateFormat('EEEE، d MMMM yyyy', 'ar').format(date);
    }
  }

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _filterStartDate != null && _filterEndDate != null
          ? DateTimeRange(start: _filterStartDate!, end: _filterEndDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AdminColors.primary,
              surface: AdminColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _filterStartDate = picked.start;
        _filterEndDate = picked.end;
      });
      _loadLogs();
    }
  }

  void _showLogDetails(AuditLog log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(log.actionColor).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(log.actionIcon, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.actionName,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat('dd/MM/yyyy HH:mm:ss').format(log.timestamp),
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _DetailRow('المشرف', log.adminEmail),
                _DetailRow('الوصف', log.description),
                if (log.targetId != null)
                  _DetailRow('الهدف', '${log.targetType}: ${log.targetId}'),
                if (log.oldData != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'البيانات القديمة:',
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.oldData.toString(),
                      style: GoogleFonts.courierPrime(
                        color: AdminColors.error,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
                if (log.newData != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'البيانات الجديدة:',
                    style: GoogleFonts.cairo(
                      color: AdminColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.newData.toString(),
                      style: GoogleFonts.courierPrime(
                        color: AdminColors.success,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إغلاق',
              style: GoogleFonts.cairo(color: AdminColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🧩 MODERN SAAS COMPONENTS
// ═══════════════════════════════════════════════════════════════

class _SaaSFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IconData? icon;
  final Color? color;
  final VoidCallback onTap;

  const _SaaSFilterChip({
    required this.label,
    required this.isSelected,
    this.icon,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AdminColors.primary;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.15) : AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor : AdminColors.divider,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: isSelected ? activeColor : AdminColors.textSecondary,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: GoogleFonts.cairo(
                color: isSelected ? Colors.white : AdminColors.textSecondary,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuditLogCard extends StatelessWidget {
  final AuditLog log;
  final VoidCallback onTap;

  const _AuditLogCard({
    required this.log,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final actionColor = Color(log.actionColor);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: actionColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: actionColor.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text(
                      log.actionIcon,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            log.actionName,
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('HH:mm').format(log.timestamp),
                            style: GoogleFonts.plusJakartaSans(
                              color: AdminColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        log.description,
                        style: GoogleFonts.cairo(
                          color: AdminColors.textSecondary,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AdminColors.divider,
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateRangeButton extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final VoidCallback onTap;

  const _DateRangeButton({
    this.startDate,
    this.endDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasRange = startDate != null && endDate != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: hasRange ? AdminColors.primary.withOpacity(0.1) : AdminColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasRange ? AdminColors.primary : AdminColors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: hasRange ? AdminColors.primary : AdminColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              hasRange
                  ? '${DateFormat('dd/MM').format(startDate!)} - ${DateFormat('dd/MM').format(endDate!)}'
                  : 'التاريخ',
              style: GoogleFonts.plusJakartaSans(
                color: hasRange ? AdminColors.primary : AdminColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
