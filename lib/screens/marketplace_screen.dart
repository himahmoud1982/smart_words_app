import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:smart_words/models/marketplace_model.dart';
import 'package:smart_words/providers/marketplace_provider.dart';
import 'package:smart_words/providers/user_provider.dart';
import 'package:smart_words/widgets/marketplace/marketplace_item_card.dart';
import 'package:smart_words/widgets/modern_widgets.dart';

/// Main marketplace screen
class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showBundles = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.shade900,
              Colors.blue.shade900,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildTabs(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildItemsTab(),
                    _buildBundlesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return GlassCard(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Back button
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(width: 16),

              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'المتجر',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'اشترِ المعززات والثيمات',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Coins display
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.amber.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${userProvider.user.coins}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn().slideY();
      },
    );
  }

  Widget _buildTabs() {
    return GlassCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.amber,
        labelColor: Colors.amber,
        unselectedLabelColor: Colors.white.withOpacity(0.5),
        tabs: const [
          Tab(
            icon: Icon(Icons.shopping_bag),
            text: 'العناصر',
          ),
          Tab(
            icon: Icon(Icons.inventory_2),
            text: 'الحزم',
          ),
        ],
      ),
    );
  }

  Widget _buildItemsTab() {
    return Consumer<MarketplaceProvider>(
      builder: (context, marketplaceProvider, child) {
        if (marketplaceProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        return Column(
          children: [
            // Daily deal banner
            const DailyDealBanner(),

            // Category selector
            _buildCategorySelector(marketplaceProvider),

            // Items grid
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: marketplaceProvider.filteredItems.length,
                itemBuilder: (context, index) {
                  final item = marketplaceProvider.filteredItems[index];
                  return MarketplaceItemCard(
                    item: item,
                    onTap: () => _showItemDetails(item),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategorySelector(MarketplaceProvider provider) {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.categories.length,
        itemBuilder: (context, index) {
          final category = provider.categories[index];
          final isSelected = provider.selectedCategoryId == category.id;

          return GestureDetector(
            onTap: () => provider.selectCategory(category.id),
            child: Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? category.color.withOpacity(0.3)
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? category.color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    category.icon,
                    color: isSelected ? category.color : Colors.white70,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category.nameAr,
                    style: TextStyle(
                      color: isSelected ? category.color : Colors.white70,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBundlesTab() {
    return Consumer<MarketplaceProvider>(
      builder: (context, marketplaceProvider, child) {
        if (marketplaceProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amber),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: marketplaceProvider.bundles.length,
          itemBuilder: (context, index) {
            final bundle = marketplaceProvider.bundles[index];
            return BundleCard(
              bundle: bundle,
              onTap: () => _showBundleDetails(bundle),
            );
          },
        );
      },
    );
  }

  void _showItemDetails(MarketplaceItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ItemDetailsSheet(item: item),
    );
  }

  void _showBundleDetails(MarketplaceBundle bundle) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _BundleDetailsSheet(bundle: bundle),
    );
  }
}

/// Item details bottom sheet
class _ItemDetailsSheet extends StatelessWidget {
  final MarketplaceItem item;

  const _ItemDetailsSheet({required this.item});

  @override
  Widget build(BuildContext context) {
    final marketplaceProvider = context.watch<MarketplaceProvider>();
    final userProvider = context.watch<UserProvider>();
    final userCoins = userProvider.user.coins;
    final canAfford = userCoins >= item.discountedPrice;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple.shade900,
                Colors.blue.shade900,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Item icon
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: _getTypeColor(item.type).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: _getTypeColor(item.type),
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    _getTypeIcon(item.type),
                    size: 60,
                    color: _getTypeColor(item.type),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Item name
              Text(
                item.nameAr,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Item description
              Text(
                item.descriptionAr,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Price section
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.isOnSale) ...[
                          Text(
                            '${item.price} عملة',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.5),
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                        Text(
                          '${item.discountedPrice} عملة',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: canAfford ? Colors.amber : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    if (!item.isPurchased)
                      Icon(
                        canAfford ? Icons.check_circle : Icons.cancel,
                        color: canAfford ? Colors.green : Colors.red,
                        size: 32,
                      )
                    else
                      const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 32,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action button
              if (!item.isPurchased)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: canAfford
                        ? () async {
                            final success =
                                await marketplaceProvider.purchaseItem(item.id);
                            if (success && context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم شراء ${item.nameAr}!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAfford
                          ? Colors.amber
                          : Colors.grey.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'شراء',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: canAfford ? Colors.black : Colors.white70,
                      ),
                    ),
                  ),
                )
              else if (item.type == MarketplaceItemType.avatar ||
                  item.type == MarketplaceItemType.theme)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: item.isEquipped
                        ? null
                        : () async {
                            final success =
                                await marketplaceProvider.equipItem(item.id);
                            if (success && context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('تم تفعيل ${item.nameAr}!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: item.isEquipped
                          ? Colors.grey.withOpacity(0.3)
                          : Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      item.isEquipped ? 'مفعل' : 'تفعيل',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () async {
                      final success =
                          await marketplaceProvider.usePowerUp(item.id);
                      if (success && context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('تم استخدام ${item.nameAr}!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'استخدام',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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

/// Bundle details bottom sheet
class _BundleDetailsSheet extends StatelessWidget {
  final MarketplaceBundle bundle;

  const _BundleDetailsSheet({required this.bundle});

  @override
  Widget build(BuildContext context) {
    final marketplaceProvider = context.watch<MarketplaceProvider>();
    final userProvider = context.watch<UserProvider>();
    final userCoins = userProvider.user.coins;
    final canAfford = userCoins >= bundle.bundlePrice;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.deepPurple.shade900,
                Colors.blue.shade900,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Bundle icon
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple.withOpacity(0.3),
                        Colors.blue.withOpacity(0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.purple,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.inventory_2,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Bundle name
              Text(
                bundle.nameAr,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Bundle description
              Text(
                bundle.descriptionAr,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.8),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Savings badge
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.green,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    'توفير ${bundle.savingsPercent.toStringAsFixed(0)}% (${bundle.savings} عملة)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Items list
              const Text(
                'العناصر المضمنة:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ...bundle.items.map((item) {
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _getTypeColor(item.type).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getTypeIcon(item.type),
                          color: _getTypeColor(item.type),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nameAr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${item.price} عملة',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),

              // Price section
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${bundle.originalPrice} عملة',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.5),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        Text(
                          '${bundle.bundlePrice} عملة',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: canAfford ? Colors.amber : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      canAfford ? Icons.check_circle : Icons.cancel,
                      color: canAfford ? Colors.green : Colors.red,
                      size: 32,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Purchase button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: canAfford
                      ? () async {
                          final success =
                              await marketplaceProvider.purchaseBundle(bundle.id);
                          if (success && context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('تم شراء ${bundle.nameAr}!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAfford
                        ? Colors.amber
                        : Colors.grey.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'شراء الحزمة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: canAfford ? Colors.black : Colors.white70,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
