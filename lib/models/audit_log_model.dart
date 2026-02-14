// lib/models/audit_log_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

// ═══════════════════════════════════════════════════════════════
// 📋 AUDIT LOG MODEL - سجل نشاط الأدمن
// ═══════════════════════════════════════════════════════════════

enum AuditAction {
  // User actions
  userCreated,
  userUpdated,
  userDeleted,
  userBanned,
  userUnbanned,
  userCoinsUpdated,
  userDiamondsUpdated,
  userHeartsUpdated,
  userLevelUpdated,
  userRoleChanged,

  // Puzzle actions
  puzzleCreated,
  puzzleUpdated,
  puzzleDeleted,
  puzzleActivated,
  puzzleDeactivated,
  puzzlesBulkImported,

  // Config actions
  configUpdated,
  energyConfigUpdated,
  shopConfigUpdated,
  gameRulesUpdated,

  // Admin actions
  adminLogin,
  adminLogout,
  adminAdded,
  adminRemoved,

  // Shop actions
  offerCreated,
  offerUpdated,
  offerDeleted,

  // Notification actions
  notificationSent,
  bulkNotificationSent,
  settingsUpdated,
  systemMaintenance,
  contentStructureUpdated,
}

class AuditLog {
  final String id;
  final String adminUid;
  final String adminEmail;
  final AuditAction action;
  final String description;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final String? targetId;
  final String? targetType;
  final DateTime timestamp;
  final String? ipAddress;

  AuditLog({
    required this.id,
    required this.adminUid,
    required this.adminEmail,
    required this.action,
    required this.description,
    this.oldData,
    this.newData,
    this.targetId,
    this.targetType,
    required this.timestamp,
    this.ipAddress,
  });

  factory AuditLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuditLog(
      id: doc.id,
      adminUid: data['admin_uid'] ?? '',
      adminEmail: data['admin_email'] ?? '',
      action: AuditAction.values.firstWhere(
        (e) => e.name == data['action'],
        orElse: () => AuditAction.configUpdated,
      ),
      description: data['description'] ?? '',
      oldData: data['old_data'] as Map<String, dynamic>?,
      newData: data['new_data'] as Map<String, dynamic>?,
      targetId: data['target_id'],
      targetType: data['target_type'],
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      ipAddress: data['ip_address'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'admin_uid': adminUid,
      'admin_email': adminEmail,
      'action': action.name,
      'description': description,
      'old_data': oldData,
      'new_data': newData,
      'target_id': targetId,
      'target_type': targetType,
      'timestamp': Timestamp.fromDate(timestamp),
      'ip_address': ipAddress,
    };
  }

  // Get action icon
  String get actionIcon {
    switch (action) {
      case AuditAction.userCreated:
      case AuditAction.adminAdded:
        return '👤➕';
      case AuditAction.userUpdated:
        return '👤✏️';
      case AuditAction.userDeleted:
      case AuditAction.adminRemoved:
        return '👤❌';
      case AuditAction.userBanned:
        return '🚫';
      case AuditAction.userUnbanned:
        return '✅';
      case AuditAction.userCoinsUpdated:
        return '💰';
      case AuditAction.userDiamondsUpdated:
        return '💎';
      case AuditAction.userHeartsUpdated:
        return '❤️';
      case AuditAction.userLevelUpdated:
        return '🏆';
      case AuditAction.userRoleChanged:
        return '🔑';
      case AuditAction.puzzleCreated:
        return '🧩➕';
      case AuditAction.puzzleUpdated:
        return '🧩✏️';
      case AuditAction.puzzleDeleted:
        return '🧩❌';
      case AuditAction.puzzleActivated:
        return '🧩✅';
      case AuditAction.puzzleDeactivated:
        return '🧩⏸️';
      case AuditAction.puzzlesBulkImported:
        return '📥';
      case AuditAction.configUpdated:
      case AuditAction.energyConfigUpdated:
      case AuditAction.shopConfigUpdated:
      case AuditAction.gameRulesUpdated:
        return '⚙️';
      case AuditAction.adminLogin:
        return '🔓';
      case AuditAction.adminLogout:
        return '🔒';
      case AuditAction.offerCreated:
        return '🏷️➕';
      case AuditAction.offerUpdated:
        return '🏷️✏️';
      case AuditAction.offerDeleted:
        return '🏷️❌';
      case AuditAction.notificationSent:
      case AuditAction.bulkNotificationSent:
        return '🔔';
      case AuditAction.settingsUpdated:
      case AuditAction.systemMaintenance:
        return '⚙️';
      case AuditAction.contentStructureUpdated:
        return '🗺️';
    }
  }

  // Get action color
  int get actionColor {
    switch (action) {
      case AuditAction.userCreated:
      case AuditAction.puzzleCreated:
      case AuditAction.adminAdded:
      case AuditAction.offerCreated:
      case AuditAction.userUnbanned:
      case AuditAction.puzzleActivated:
        return 0xFF00E676; // Green
      case AuditAction.userDeleted:
      case AuditAction.puzzleDeleted:
      case AuditAction.adminRemoved:
      case AuditAction.offerDeleted:
      case AuditAction.userBanned:
      case AuditAction.puzzleDeactivated:
        return 0xFFFF5252; // Red
      case AuditAction.userUpdated:
      case AuditAction.puzzleUpdated:
      case AuditAction.configUpdated:
      case AuditAction.energyConfigUpdated:
      case AuditAction.shopConfigUpdated:
      case AuditAction.gameRulesUpdated:
      case AuditAction.offerUpdated:
        return 0xFFFFAB00; // Orange
      case AuditAction.userCoinsUpdated:
        return 0xFFFFD700; // Gold
      case AuditAction.userDiamondsUpdated:
        return 0xFF00D9FF; // Cyan
      case AuditAction.userHeartsUpdated:
        return 0xFFE94560; // Pink
      case AuditAction.userLevelUpdated:
      case AuditAction.userRoleChanged:
        return 0xFF9C27B0; // Purple
      case AuditAction.adminLogin:
      case AuditAction.adminLogout:
        return 0xFF448AFF; // Blue
      case AuditAction.puzzlesBulkImported:
        return 0xFF26A69A; // Teal
      case AuditAction.notificationSent:
      case AuditAction.bulkNotificationSent:
        return 0xFFFF9800; // Orange
      case AuditAction.settingsUpdated:
      case AuditAction.systemMaintenance:
        return 0xFFFFAB00; // Orange
      case AuditAction.contentStructureUpdated:
        return 0xFF4CAF50; // Green
    }
  }

  // Get readable action name
  String get actionName {
    switch (action) {
      case AuditAction.userCreated:
        return 'إنشاء مستخدم';
      case AuditAction.userUpdated:
        return 'تحديث مستخدم';
      case AuditAction.userDeleted:
        return 'حذف مستخدم';
      case AuditAction.userBanned:
        return 'حظر مستخدم';
      case AuditAction.userUnbanned:
        return 'إلغاء حظر';
      case AuditAction.userCoinsUpdated:
        return 'تحديث العملات';
      case AuditAction.userDiamondsUpdated:
        return 'تحديث الماس';
      case AuditAction.userHeartsUpdated:
        return 'تحديث القلوب';
      case AuditAction.userLevelUpdated:
        return 'تحديث المستوى';
      case AuditAction.userRoleChanged:
        return 'تغيير الصلاحية';
      case AuditAction.puzzleCreated:
        return 'إنشاء لغز';
      case AuditAction.puzzleUpdated:
        return 'تحديث لغز';
      case AuditAction.puzzleDeleted:
        return 'حذف لغز';
      case AuditAction.puzzleActivated:
        return 'تفعيل لغز';
      case AuditAction.puzzleDeactivated:
        return 'تعطيل لغز';
      case AuditAction.puzzlesBulkImported:
        return 'استيراد ألغاز';
      case AuditAction.configUpdated:
        return 'تحديث الإعدادات';
      case AuditAction.energyConfigUpdated:
        return 'تحديث نظام الطاقة';
      case AuditAction.shopConfigUpdated:
        return 'تحديث المتجر';
      case AuditAction.gameRulesUpdated:
        return 'تحديث قواعد اللعبة';
      case AuditAction.adminLogin:
        return 'دخول أدمن';
      case AuditAction.adminLogout:
        return 'خروج أدمن';
      case AuditAction.adminAdded:
        return 'إضافة أدمن';
      case AuditAction.adminRemoved:
        return 'إزالة أدمن';
      case AuditAction.offerCreated:
        return 'إنشاء عرض';
      case AuditAction.offerUpdated:
        return 'تحديث عرض';
      case AuditAction.offerDeleted:
        return 'حذف عرض';
      case AuditAction.notificationSent:
        return 'إرسال إشعار';
      case AuditAction.bulkNotificationSent:
        return 'إرسال إشعار جماعي';
      case AuditAction.settingsUpdated:
        return 'تحديث الإعدادات العامة';
      case AuditAction.systemMaintenance:
        return 'صيانة النظام';
      case AuditAction.contentStructureUpdated:
        return 'تحديث هيكل المحتوى';
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// 🏷️ SHOP OFFER MODEL
// ═══════════════════════════════════════════════════════════════

class ShopOffer {
  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String type; // 'coins', 'diamonds', 'bundle', 'discount'
  final int? coinsAmount;
  final int? diamondsAmount;
  final int? heartsAmount;
  final double originalPrice;
  final double discountedPrice;
  final int discountPercent;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final int maxPurchases; // 0 = unlimited
  final int currentPurchases;
  final String? imageUrl;
  final DateTime createdAt;

  ShopOffer({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.type,
    this.coinsAmount,
    this.diamondsAmount,
    this.heartsAmount,
    required this.originalPrice,
    required this.discountedPrice,
    required this.discountPercent,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.maxPurchases = 0,
    this.currentPurchases = 0,
    this.imageUrl,
    required this.createdAt,
  });

  bool get isExpired => DateTime.now().isAfter(endDate);
  bool get isUpcoming => DateTime.now().isBefore(startDate);
  bool get isCurrentlyActive =>
      isActive && !isExpired && !isUpcoming && (maxPurchases == 0 || currentPurchases < maxPurchases);

  factory ShopOffer.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShopOffer(
      id: doc.id,
      title: data['title'] ?? '',
      titleAr: data['title_ar'] ?? '',
      description: data['description'] ?? '',
      descriptionAr: data['description_ar'] ?? '',
      type: data['type'] ?? 'coins',
      coinsAmount: data['coins_amount'],
      diamondsAmount: data['diamonds_amount'],
      heartsAmount: data['hearts_amount'],
      originalPrice: (data['original_price'] ?? 0).toDouble(),
      discountedPrice: (data['discounted_price'] ?? 0).toDouble(),
      discountPercent: data['discount_percent'] ?? 0,
      startDate: (data['start_date'] as Timestamp).toDate(),
      endDate: (data['end_date'] as Timestamp).toDate(),
      isActive: data['is_active'] ?? true,
      maxPurchases: data['max_purchases'] ?? 0,
      currentPurchases: data['current_purchases'] ?? 0,
      imageUrl: data['image_url'],
      createdAt: (data['created_at'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'title_ar': titleAr,
      'description': description,
      'description_ar': descriptionAr,
      'type': type,
      'coins_amount': coinsAmount,
      'diamonds_amount': diamondsAmount,
      'hearts_amount': heartsAmount,
      'original_price': originalPrice,
      'discounted_price': discountedPrice,
      'discount_percent': discountPercent,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': Timestamp.fromDate(endDate),
      'is_active': isActive,
      'max_purchases': maxPurchases,
      'current_purchases': currentPurchases,
      'image_url': imageUrl,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}

// ═══════════════════════════════════════════════════════════════
// 📊 ADMIN STATISTICS MODEL
// ═══════════════════════════════════════════════════════════════

class AdminStats {
  final int totalUsers;
  final int activeUsers;
  final int newUsersToday;
  final int newUsersThisWeek;
  final int totalPuzzles;
  final int activePuzzles;
  final int totalPuzzlesSolved; // إجمالي الألغاز المحلولة من كل المستخدمين
  final int puzzlesSolvedToday;
  final int totalReferrals; // إجمالي الإحالات في النظام
  final double totalRevenue;
  final double revenueToday;
  final int totalPurchases;
  final int adsWatchedToday;
  final Map<String, int> usersByLanguage;
  final Map<String, int> puzzlesByDifficulty;
  final Map<String, int> puzzlesByType;
  final List<DailyStats> last7Days;

  AdminStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.newUsersToday,
    required this.newUsersThisWeek,
    required this.totalPuzzles,
    required this.activePuzzles,
    required this.totalPuzzlesSolved,
    required this.puzzlesSolvedToday,
    required this.totalReferrals,
    required this.totalRevenue,
    required this.revenueToday,
    required this.totalPurchases,
    required this.adsWatchedToday,
    required this.usersByLanguage,
    required this.puzzlesByDifficulty,
    required this.puzzlesByType,
    required this.last7Days,
  });

  factory AdminStats.empty() {
    return AdminStats(
      totalUsers: 0,
      activeUsers: 0,
      newUsersToday: 0,
      newUsersThisWeek: 0,
      totalPuzzles: 0,
      activePuzzles: 0,
      totalPuzzlesSolved: 0,
      puzzlesSolvedToday: 0,
      totalReferrals: 0,
      totalRevenue: 0,
      revenueToday: 0,
      totalPurchases: 0,
      adsWatchedToday: 0,
      usersByLanguage: {},
      puzzlesByDifficulty: {},
      puzzlesByType: {},
      last7Days: [],
    );
  }
}

class DailyStats {
  final DateTime date;
  final int newUsers;
  final int puzzlesSolved;
  final double revenue;
  final int activeUsers;

  DailyStats({
    required this.date,
    required this.newUsers,
    required this.puzzlesSolved,
    required this.revenue,
    required this.activeUsers,
  });
}

// ═══════════════════════════════════════════════════════════════
// 🔔 ADMIN NOTIFICATION MODEL
// ═══════════════════════════════════════════════════════════════

class AdminNotification {
  final String id;
  final String title;
  final String titleAr;
  final String body;
  final String bodyAr;
  final String type; // 'info', 'promo', 'update', 'alert'
  final List<String>? targetUserIds; // null = all users
  final Map<String, dynamic>? data;
  final DateTime scheduledAt;
  final DateTime? sentAt;
  final bool isSent;
  final int sentCount;
  final DateTime createdAt;
  final String createdBy;

  AdminNotification({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.body,
    required this.bodyAr,
    required this.type,
    this.targetUserIds,
    this.data,
    required this.scheduledAt,
    this.sentAt,
    this.isSent = false,
    this.sentCount = 0,
    required this.createdAt,
    required this.createdBy,
  });

  factory AdminNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AdminNotification(
      id: doc.id,
      title: data['title'] ?? '',
      titleAr: data['title_ar'] ?? '',
      body: data['body'] ?? '',
      bodyAr: data['body_ar'] ?? '',
      type: data['type'] ?? 'info',
      targetUserIds: data['target_user_ids'] != null
          ? List<String>.from(data['target_user_ids'])
          : null,
      data: data['data'] as Map<String, dynamic>?,
      scheduledAt: (data['scheduled_at'] as Timestamp).toDate(),
      sentAt: data['sent_at'] != null
          ? (data['sent_at'] as Timestamp).toDate()
          : null,
      isSent: data['is_sent'] ?? false,
      sentCount: data['sent_count'] ?? 0,
      createdAt: (data['created_at'] as Timestamp).toDate(),
      createdBy: data['created_by'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'title_ar': titleAr,
      'body': body,
      'body_ar': bodyAr,
      'type': type,
      'target_user_ids': targetUserIds,
      'data': data,
      'scheduled_at': Timestamp.fromDate(scheduledAt),
      'sent_at': sentAt != null ? Timestamp.fromDate(sentAt!) : null,
      'is_sent': isSent,
      'sent_count': sentCount,
      'created_at': Timestamp.fromDate(createdAt),
      'created_by': createdBy,
    };
  }
}
