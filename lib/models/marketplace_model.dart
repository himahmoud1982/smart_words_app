import 'package:flutter/material.dart';

/// Marketplace item types
enum MarketplaceItemType {
  powerUp,
  avatar,
  theme,
  booster,
  special,
}

/// Marketplace item model
class MarketplaceItem {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final MarketplaceItemType type;
  final int price; // In coins
  final String iconPath;
  final bool isPurchased;
  final bool isEquipped;
  final bool isLimited;
  final DateTime? limitedUntil;
  final int? discountPercent;
  final Map<String, dynamic> effects;

  MarketplaceItem({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.type,
    required this.price,
    required this.iconPath,
    this.isPurchased = false,
    this.isEquipped = false,
    this.isLimited = false,
    this.limitedUntil,
    this.discountPercent,
    this.effects = const {},
  });

  /// Get discounted price if applicable
  int get discountedPrice {
    if (discountPercent != null && discountPercent! > 0) {
      return (price * (100 - discountPercent!) ~/ 100);
    }
    return price;
  }

  /// Check if item is still available (for limited items)
  bool get isAvailable {
    if (!isLimited) return true;
    if (limitedUntil == null) return true;
    return DateTime.now().isBefore(limitedUntil!);
  }

  /// Check if item is on sale
  bool get isOnSale => discountPercent != null && discountPercent! > 0;

  MarketplaceItem copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? description,
    String? descriptionAr,
    MarketplaceItemType? type,
    int? price,
    String? iconPath,
    bool? isPurchased,
    bool? isEquipped,
    bool? isLimited,
    DateTime? limitedUntil,
    int? discountPercent,
    Map<String, dynamic>? effects,
  }) {
    return MarketplaceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      type: type ?? this.type,
      price: price ?? this.price,
      iconPath: iconPath ?? this.iconPath,
      isPurchased: isPurchased ?? this.isPurchased,
      isEquipped: isEquipped ?? this.isEquipped,
      isLimited: isLimited ?? this.isLimited,
      limitedUntil: limitedUntil ?? this.limitedUntil,
      discountPercent: discountPercent ?? this.discountPercent,
      effects: effects ?? this.effects,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'description': description,
      'descriptionAr': descriptionAr,
      'type': type.toString(),
      'price': price,
      'iconPath': iconPath,
      'isPurchased': isPurchased,
      'isEquipped': isEquipped,
      'isLimited': isLimited,
      'limitedUntil': limitedUntil?.toIso8601String(),
      'discountPercent': discountPercent,
      'effects': effects,
    };
  }

  factory MarketplaceItem.fromJson(Map<String, dynamic> json) {
    return MarketplaceItem(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      type: MarketplaceItemType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => MarketplaceItemType.powerUp,
      ),
      price: json['price'] as int,
      iconPath: json['iconPath'] as String,
      isPurchased: json['isPurchased'] as bool? ?? false,
      isEquipped: json['isEquipped'] as bool? ?? false,
      isLimited: json['isLimited'] as bool? ?? false,
      limitedUntil: json['limitedUntil'] != null
          ? DateTime.parse(json['limitedUntil'] as String)
          : null,
      discountPercent: json['discountPercent'] as int?,
      effects: json['effects'] as Map<String, dynamic>? ?? {},
    );
  }
}

/// Marketplace category
class MarketplaceCategory {
  final String id;
  final String name;
  final String nameAr;
  final IconData icon;
  final List<MarketplaceItemType> itemTypes;
  final Color color;

  MarketplaceCategory({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.icon,
    required this.itemTypes,
    required this.color,
  });
}

/// Daily deal model
class DailyDeal {
  final MarketplaceItem item;
  final DateTime date;
  final int discountPercent;

  DailyDeal({
    required this.item,
    required this.date,
    required this.discountPercent,
  });

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}

/// Bundle model (multiple items at discount)
class MarketplaceBundle {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final List<MarketplaceItem> items;
  final int originalPrice;
  final int bundlePrice;
  final String iconPath;
  final bool isLimited;
  final DateTime? availableUntil;

  MarketplaceBundle({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.items,
    required this.originalPrice,
    required this.bundlePrice,
    required this.iconPath,
    this.isLimited = false,
    this.availableUntil,
  });

  int get savings => originalPrice - bundlePrice;
  double get savingsPercent => (savings / originalPrice) * 100;

  bool get isAvailable {
    if (!isLimited) return true;
    if (availableUntil == null) return true;
    return DateTime.now().isBefore(availableUntil!);
  }
}
