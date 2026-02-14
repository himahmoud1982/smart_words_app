// lib/screens/shop_screen.dart
import '../services/ad_service.dart';
import '../services/iap_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider.dart';
import '../providers/config_provider.dart';
import '../utils/constants.dart';
import '../services/audio_service.dart';
import '../widgets/progress_indicators.dart';

// ═══════════════════════════════════════════════════════════════
// 🛍️ SHOP SCREEN
// ═══════════════════════════════════════════════════════════════

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final IAPService _iapService = IAPService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _iapService.addListener(_onIAPUpdate);
  }

  @override
  void dispose() {
    _iapService.removeListener(_onIAPUpdate);
    super.dispose();
  }

  void _onIAPUpdate() {
    if (mounted) {
      setState(() {});
      
      // إذا تم شراء ماس، أضفها إلى UserProvider
      if (_iapService.purchasedDiamonds > 0) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.addDiamonds(_iapService.purchasedDiamonds);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final configProvider = Provider.of<ConfigProvider>(context);
    final isRTL = languageProvider.isRTL;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.t('shop')),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            // Restore Purchases Button
            IconButton(
              icon: const Icon(Icons.restore),
              tooltip: isRTL ? 'استعادة المشتريات' : 'Restore Purchases',
              onPressed: _restorePurchases,
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.coin.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.coin, width: 2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: AppColors.coin, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '${userProvider.currency?.coins ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.diamond.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.diamond, width: 2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.diamond, color: AppColors.diamond, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '${userProvider.currency?.diamonds ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
          body: SafeArea(
            child: Stack(
              children: [
                GridView.count(
                  padding: EdgeInsets.only(
                    left: AppSizes.paddingL,
                    right: AppSizes.paddingL,
                    top: AppSizes.paddingL,
                    bottom: AppSizes.paddingL + MediaQuery.of(context).padding.bottom + 80,
                  ),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                  children: [
                    // Watch Ad - FREE
                    _ShopCard(
                      icon: Icons.play_circle_filled,
                      title: languageProvider.isRTL ? 'شاهد إعلان' : 'Watch Ad',
                      subtitle: languageProvider.isRTL ? 'احصل على عملات' : 'Get free coins',
                      price: languageProvider.isRTL ? 'مجاناً!' : 'FREE!',
                      color: AppColors.success,
                      isFree: true,
                      onTap: () => _watchAdForCoins(context),
                    ),
                    // Hints - Coins
                    _ShopCard(
                      icon: Icons.lightbulb,
                      title: languageProvider.isRTL ? 'تلميحات' : 'Hints',
                      subtitle: '5 Hints',
                      price: '50',
                      color: AppColors.warning,
                      onTap: () => _purchaseHints(context, 5, 50),
                    ),
                    // Energy - Coins
                    _ShopCard(
                      icon: Icons.favorite,
                      title: languageProvider.isRTL ? 'طاقة' : 'Energy',
                      subtitle: '+1 Heart',
                      price: '${configProvider.energyCost}',
                      color: AppColors.energy,
                      onTap: () => _purchaseEnergy(context),
                    ),
                    // 50 Diamonds - IAP
                    _ShopCard(
                      icon: Icons.diamond,
                      title: languageProvider.isRTL ? '50 ماسة' : '50 Diamonds',
                      subtitle: languageProvider.isRTL ? 'حزمة صغيرة' : 'Small Pack',
                      price: _iapService.getProductPrice(IAPService.productDiamonds50),
                      color: AppColors.diamond,
                      isPremium: true,
                      onTap: () => _purchaseDiamonds(IAPService.productDiamonds50),
                    ),
                    // 200 Diamonds - IAP
                    _ShopCard(
                      icon: Icons.diamond,
                      title: languageProvider.isRTL ? '200 ماسة' : '200 Diamonds',
                      subtitle: languageProvider.isRTL ? 'حزمة متوسطة' : 'Medium Pack',
                      price: _iapService.getProductPrice(IAPService.productDiamonds200),
                      color: AppColors.diamond,
                      isPremium: true,
                      onTap: () => _purchaseDiamonds(IAPService.productDiamonds200),
                    ),
                    // Remove Ads - IAP
                    _ShopCard(
                      icon: Icons.block,
                      title: languageProvider.isRTL ? 'إزالة الإعلانات' : 'Remove Ads',
                      subtitle: languageProvider.isRTL ? 'للأبد' : 'Forever',
                      price: _iapService.getProductPrice(IAPService.productRemoveAds),
                      color: AppColors.error,
                      isPremium: true,
                      isDisabled: _iapService.hasRemovedAds,
                      onTap: _iapService.hasRemovedAds ? null : () => _purchaseRemoveAds(),
                    ),
                    // 🔥 Premium Battle Pass - Foundation
                    _ShopCard(
                      icon: Icons.auto_awesome,
                      title: languageProvider.isRTL ? 'الباقة المميزة' : 'Premium Pass',
                      subtitle: languageProvider.isRTL ? 'مكافآت حصرية' : 'Exclusive Rewards',
                      price: '\$4.99',
                      color: Colors.purple,
                      isPremium: true,
                      isDisabled: userProvider.purchases?.isPremium ?? false,
                      onTap: () => _purchasePremiumPass(context),
                    ),
                    // 🚀 Starter Pack
                    _ShopCard(
                      icon: Icons.rocket_launch,
                      title: languageProvider.isRTL ? 'باقة البداية' : 'Starter Pack',
                      subtitle: languageProvider.isRTL ? 'عملات + ماس' : 'Coins + Gems',
                      price: '\$2.99',
                      color: Colors.deepOrange,
                      isPremium: true,
                      isDisabled: !userProvider.isStarterPackAvailable,
                      onTap: () => _purchaseStarterPack(context),
                    ),
                  ],
                ),
                // Loading overlay
                if (_isLoading || _iapService.isPurchasing)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          LoadingDots(color: Colors.white, size: 16),
                          SizedBox(height: 16),
                          Text(
                            'Processing...',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          )
      ),
    );
  }

  void _purchaseHints(BuildContext context, int amount, int cost) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    if (userProvider.canAfford(coins: cost)) {
      userProvider.spendCoins(cost);

      // 🎵 صوت الشراء
      AudioService().playButton();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'تم شراء $amount تلميحات!' 
            : 'Purchased $amount hints!'
        )),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(languageProvider.t('not_enough_coins'))),
      );
    }
  }

  void _purchaseEnergy(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final configProvider = Provider.of<ConfigProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    if (userProvider.canAfford(coins: configProvider.energyCost)) {
      userProvider.spendCoins(configProvider.energyCost);
      userProvider.addHearts(1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL ? 'تم ملء الطاقة!' : 'Energy refilled!'
        )),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(languageProvider.t('not_enough_coins'))),
      );
    }
  }

  Future<void> _purchaseDiamonds(String productId) async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    if (!_iapService.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'المتجر غير متاح حالياً' 
            : 'Store not available'
        )),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    final success = await _iapService.purchaseDiamonds(productId);
    
    if (!success && mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'فشل في بدء عملية الشراء' 
            : 'Failed to initiate purchase'
        )),
      );
    }
  }

  Future<void> _purchaseRemoveAds() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    if (!_iapService.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'المتجر غير متاح حالياً' 
            : 'Store not available'
        )),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    final success = await _iapService.purchaseProduct(IAPService.productRemoveAds);
    
    if (!success && mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _restorePurchases() async {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    setState(() => _isLoading = true);
    
    final success = await _iapService.restorePurchases();
    
    setState(() => _isLoading = false);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          success 
            ? (languageProvider.isRTL ? 'تم استعادة المشتريات' : 'Purchases restored') 
            : (languageProvider.isRTL ? 'فشل في الاستعادة' : 'Restore failed')
        )),
      );
    }
  }

  void _watchAdForCoins(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final adService = AdService();

    // Check if ad is ready
    if (!adService.isRewardedAdReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isRTL
                ? 'الإعلان غير جاهز، حاول مرة أخرى'
                : 'Ad not ready, try again',
          ),
        ),
      );
      return;
    }

    // Show loading with animation
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ⏳ Loading Animation
            LoadingDots(
              color: AppColors.primary,
              size: 16,
            ),

            SizedBox(height: AppSizes.paddingM),

            Text('Loading ad...'),
          ],
        ),
      ),
    );

    // Show ad
    final success = await adService.showRewardedAd(
      onRewarded: (coins) {
        // Add coins to user
        userProvider.addCoins(100); // 100 coins per ad

        // 💰 صوت العملات
        AudioService().playCoin();

        if (context.mounted) {
          Navigator.pop(context); // Close loading

          // Show success
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('🎉'),
              content: Text(
                languageProvider.isRTL
                    ? 'حصلت على 100 عملة!'
                    : 'You earned 100 coins!',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(languageProvider.t('ok')),
                ),
              ],
            ),
          );
        }
      },
      onAdClosed: () {
        if (context.mounted) {
          Navigator.pop(context); // Close loading if still open
        }
      },
    );

    if (!success && context.mounted) {
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.isRTL
                ? 'فشل في تحميل الإعلان'
                : 'Failed to load ad',
          ),
        ),
      );
    }
  }

  /// شراء الباقة المميزة (Premium Pass)
  Future<void> _purchasePremiumPass(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // Check if already premium
    if (userProvider.purchases?.isPremium ?? false) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'لقد اشتريت الباقة المميزة بالفعل!' 
            : 'You already have Premium Pass!'
        )),
      );
      return;
    }

    // Show loading
    setState(() => _isLoading = true);

    try {
      // Simulate IAP purchase
      final result = await userProvider.purchasePremiumPass(
        productId: 'premium_pass',
        amountUsd: 4.99,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        // 🎵 Success sound
        AudioService().playCoin();

        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.purple),
                const SizedBox(width: 8),
                Text(languageProvider.isRTL ? 'تم الشراء!' : 'Purchase Successful!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(languageProvider.isRTL 
                  ? '🎉 مبروك! حصلت على الباقة المميزة' 
                  : '🎉 Congratulations! You now have Premium Pass'),
                const SizedBox(height: 16),
                _buildRewardItem(
                  languageProvider.isRTL ? '2000 عملة' : '2000 Coins',
                  Icons.monetization_on,
                  AppColors.coin,
                ),
                _buildRewardItem(
                  languageProvider.isRTL ? '100 ماسة' : '100 Diamonds',
                  Icons.diamond,
                  AppColors.diamond,
                ),
                _buildRewardItem(
                  languageProvider.isRTL ? '10 تذكرة ساحة' : '10 Arena Tickets',
                  Icons.emoji_events,
                  Colors.orange,
                ),
                _buildRewardItem(
                  languageProvider.isRTL ? 'إزالة الإعلانات' : 'Ads Removed',
                  Icons.block,
                  AppColors.error,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(languageProvider.t('ok')),
              ),
            ],
          ),
        );
      } else {
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ?? (languageProvider.isRTL 
                ? 'فشل في الشراء' 
                : 'Purchase failed'
              ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isRTL 
                ? 'حدث خطأ: $e' 
                : 'Error occurred: $e'
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// شراء حزمة البداية (Starter Pack)
  Future<void> _purchaseStarterPack(BuildContext context) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    // Check if starter pack is available
    if (!userProvider.isStarterPackAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          languageProvider.isRTL 
            ? 'حزمة البداية غير متاحة' 
            : 'Starter Pack not available'
        )),
      );
      return;
    }

    // Show loading
    setState(() => _isLoading = true);

    try {
      // Simulate IAP purchase
      final result = await userProvider.purchaseStarterPack(
        productId: 'starter_pack',
        amountUsd: 2.99,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        // 🎵 Success sound
        AudioService().playCoin();

        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.rocket_launch, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(languageProvider.isRTL ? 'تم الشراء!' : 'Purchase Successful!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(languageProvider.isRTL 
                  ? '🎉 مبروك! حصلت على حزمة البداية' 
                  : '🎉 Congratulations! You got Starter Pack'),
                const SizedBox(height: 16),
                _buildRewardItem(
                  languageProvider.isRTL ? '1000 عملة' : '1000 Coins',
                  Icons.monetization_on,
                  AppColors.coin,
                ),
                _buildRewardItem(
                  languageProvider.isRTL ? '50 ماسة' : '50 Diamonds',
                  Icons.diamond,
                  AppColors.diamond,
                ),
                _buildRewardItem(
                  languageProvider.isRTL ? '5 تذكرة ساحة' : '5 Arena Tickets',
                  Icons.emoji_events,
                  Colors.orange,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(languageProvider.t('ok')),
              ),
            ],
          ),
        );
      } else {
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['error'] ?? (languageProvider.isRTL 
                ? 'فشل في الشراء' 
                : 'Purchase failed'
              ),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              languageProvider.isRTL 
                ? 'حدث خطأ: $e' 
                : 'Error occurred: $e'
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  /// Helper widget to display reward items
  Widget _buildRewardItem(String text, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

}

class _ShopCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String price;
  final Color color;
  final bool isPremium;
  final bool isFree;
  final bool isDisabled;
  final VoidCallback? onTap;

  const _ShopCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.color,
    this.isPremium = false,
    this.isFree = false,
    this.isDisabled = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isFree
              ? Border.all(color: AppColors.success, width: 3) // ← Free border
              : isPremium
              ? Border.all(color: Colors.amber, width: 3)
              : null,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Main Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 35, color: color),
                    ),

                    const SizedBox(height: 16),

                    // Title
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Subtitle
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    // Price Button
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color.withOpacity(0.8), color],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              // Free Badge
              if (isFree)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.success, Colors.green],
                      ),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(17),
                        bottomLeft: Radius.circular(20),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '📺',
                          style: TextStyle(fontSize: 10),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'FREE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Premium Badge
              if (isPremium)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.amber, Colors.orange],
                      ),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(17),
                        bottomLeft: Radius.circular(20),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '⭐',
                          style: TextStyle(fontSize: 10),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Premium',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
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