import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/models/marketplace_model.dart';
import 'package:smart_words/providers/marketplace_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/widgets/modern_widgets.dart';

/// Card widget for marketplace items
class MarketplaceItemCard extends StatelessWidget {
  final MarketplaceItem item;
  final VoidCallback? onTap;

  const MarketplaceItemCard({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final marketplaceProvider = context.watch<MarketplaceProvider>();
    final userProvider = context.watch<UserProvider>();
    final userCoins = userProvider.user?.currency.coins ?? 0;
    final canAfford = userCoins >= item.discountedPrice;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getTypeColor(item.type).withOpacity(0.2),
              _getTypeColor(item.type).withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: item.isPurchased
                ? Colors.green.withOpacity(0.5)
                : _getTypeColor(item.type).withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _getTypeColor(item.type).withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Main content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _getTypeColor(item.type).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _getTypeIcon(item.type),
                        size: 40,
                        color: _getTypeColor(item.type),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Name
                  Text(
                    item.nameAr,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    item.descriptionAr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Price section
                  _buildPriceSection(item, canAfford),
                ],
              ),
            ),

            // Discount badge
            if (item.isOnSale)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '-${item.discountPercent}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Limited badge
            if (item.isLimited)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'محدود',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Purchased badge
            if (item.isPurchased)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'تم الشراء',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Equipped badge
            if (item.isEquipped)
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'مفعل',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildPriceSection(MarketplaceItem item, bool canAfford) {
    return Column(
      children: [
        if (item.isOnSale) ...[
          Text(
            '${item.price} عملة',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.5),
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${item.discountedPrice} عملة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: canAfford ? Colors.amber : Colors.red,
              ),
            ),
            if (!item.isPurchased)
              Icon(
                canAfford ? Icons.shopping_cart : Icons.lock,
                color: canAfford ? Colors.amber : Colors.red,
                size: 20,
              )
            else if (item.type == MarketplaceItemType.avatar ||
                item.type == MarketplaceItemType.theme)
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              )
            else
              const Icon(
                Icons.play_arrow,
                color: Colors.green,
                size: 20,
              ),
          ],
        ),
      ],
    );
  }

  Color _getTypeColor(MarketplaceItemType type) {
    switch (type) {
      case MarketplaceItemType.powerUp:
        return Colors.amber;
      case MarketplaceItemType.avatar:
        return Colors.purple;
      case MarketplaceItemType.theme:
        return Colors.green;
      case MarketplaceItemType.booster:
        return Colors.red;
      case MarketplaceItemType.special:
        return Colors.orange;
    }
  }

  IconData _getTypeIcon(MarketplaceItemType type) {
    switch (type) {
      case MarketplaceItemType.powerUp:
        return Icons.bolt;
      case MarketplaceItemType.avatar:
        return Icons.person;
      case MarketplaceItemType.theme:
        return Icons.palette;
      case MarketplaceItemType.booster:
        return Icons.rocket_launch;
      case MarketplaceItemType.special:
        return Icons.star;
    }
  }
}

/// Daily deal banner widget
class DailyDealBanner extends StatelessWidget {
  const DailyDealBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final marketplaceProvider = context.watch<MarketplaceProvider>();
    final dailyDeal = marketplaceProvider.dailyDeal;

    if (dailyDeal == null || !dailyDeal.isToday) {
      return const SizedBox.shrink();
    }

    return GlassCard(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_offer,
              size: 30,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'عرض اليوم',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-${dailyDeal.discountPercent}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  dailyDeal.item.nameAr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: Colors.white.withOpacity(0.5),
          ),
        ],
      ),
    ).animate().fadeIn().slideX();
  }
}

/// Bundle card widget
class BundleCard extends StatelessWidget {
  final MarketplaceBundle bundle;
  final VoidCallback? onTap;

  const BundleCard({
    super.key,
    required this.bundle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final userCoins = userProvider.user?.currency.coins ?? 0;
    final canAfford = userCoins >= bundle.bundlePrice;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.purple.withOpacity(0.3),
              Colors.blue.withOpacity(0.2),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.purple.withOpacity(0.5),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bundle icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.purple.withOpacity(0.3),
                            Colors.blue.withOpacity(0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.inventory_2,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Bundle name
                  Text(
                    bundle.nameAr,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  // Description
                  Text(
                    bundle.descriptionAr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Items preview
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: bundle.items.take(4).map((item) {
                      return Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getItemIcon(item.type),
                          size: 20,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // Savings badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'توفير ${bundle.savingsPercent.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Price section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${bundle.originalPrice} عملة',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.5),
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Text(
                            '${bundle.bundlePrice} عملة',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: canAfford ? Colors.amber : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        canAfford ? Icons.shopping_bag : Icons.lock,
                        color: canAfford ? Colors.amber : Colors.red,
                        size: 28,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Limited badge
            if (bundle.isLimited)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'محدود',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  IconData _getItemIcon(MarketplaceItemType type) {
    switch (type) {
      case MarketplaceItemType.powerUp:
        return Icons.bolt;
      case MarketplaceItemType.avatar:
        return Icons.person;
      case MarketplaceItemType.theme:
        return Icons.palette;
      case MarketplaceItemType.booster:
        return Icons.rocket_launch;
      case MarketplaceItemType.special:
        return Icons.star;
    }
  }
}
