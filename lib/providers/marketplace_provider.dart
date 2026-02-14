import 'package:flutter/foundation.dart';
import 'package:smart_words/models/marketplace_model.dart';
import 'package:smart_words/models/user_model.dart';
import 'package:smart_words/providers/user_provider.dart';

/// Provider for marketplace functionality
class MarketplaceProvider extends ChangeNotifier {
  final UserProvider _userProvider;

  List<MarketplaceItem> _items = [];
  List<MarketplaceBundle> _bundles = [];
  DailyDeal? _dailyDeal;
  List<MarketplaceCategory> _categories = [];
  String _selectedCategoryId = 'all';
  bool _isLoading = false;
  String? _errorMessage;

  MarketplaceProvider(this._userProvider) {
    _initializeMarketplace();
  }

  // Getters
  List<MarketplaceItem> get items => _items;
  List<MarketplaceBundle> get bundles => _bundles;
  DailyDeal? get dailyDeal => _dailyDeal;
  List<MarketplaceCategory> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get filtered items based on selected category
  List<MarketplaceItem> get filteredItems {
    if (_selectedCategoryId == 'all') {
      return _items.where((item) => item.isAvailable).toList();
    }
    final category = _categories.firstWhere(
      (c) => c.id == _selectedCategoryId,
      orElse: () => _categories.first,
    );
    return _items
        .where((item) =>
            item.isAvailable && category.itemTypes.contains(item.type))
        .toList();
  }

  /// Get purchased items
  List<MarketplaceItem> get purchasedItems =>
      _items.where((item) => item.isPurchased).toList();

  /// Get equipped items
  List<MarketplaceItem> get equippedItems =>
      _items.where((item) => item.isEquipped).toList();

  /// Initialize marketplace with default data
  Future<void> _initializeMarketplace() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _categories = _getDefaultCategories();
      _items = _getDefaultItems();
      _bundles = _getDefaultBundles();
      _dailyDeal = _generateDailyDeal();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get default categories
  List<MarketplaceCategory> _getDefaultCategories() {
    return [
      MarketplaceCategory(
        id: 'all',
        name: 'All',
        nameAr: 'الكل',
        icon: Icons.apps,
        itemTypes: MarketplaceItemType.values,
        color: Colors.blue,
      ),
      MarketplaceCategory(
        id: 'powerups',
        name: 'Power-ups',
        nameAr: 'المعززات',
        icon: Icons.bolt,
        itemTypes: [MarketplaceItemType.powerUp],
        color: Colors.amber,
      ),
      MarketplaceCategory(
        id: 'avatars',
        name: 'Avatars',
        nameAr: 'الصور الرمزية',
        icon: Icons.person,
        itemTypes: [MarketplaceItemType.avatar],
        color: Colors.purple,
      ),
      MarketplaceCategory(
        id: 'themes',
        name: 'Themes',
        nameAr: 'الثيمات',
        icon: Icons.palette,
        itemTypes: [MarketplaceItemType.theme],
        color: Colors.green,
      ),
      MarketplaceCategory(
        id: 'boosters',
        name: 'Boosters',
        nameAr: 'المحفزات',
        icon: Icons.rocket_launch,
        itemTypes: [MarketplaceItemType.booster],
        color: Colors.red,
      ),
      MarketplaceCategory(
        id: 'special',
        name: 'Special',
        nameAr: 'خاص',
        icon: Icons.star,
        itemTypes: [MarketplaceItemType.special],
        color: Colors.orange,
      ),
    ];
  }

  /// Get default marketplace items
  List<MarketplaceItem> _getDefaultItems() {
    return [
      // Power-ups
      MarketplaceItem(
        id: 'hint_powerup',
        name: 'Hint Power-up',
        nameAr: 'معزز التلميح',
        description: 'Get 5 hints to use in levels',
        descriptionAr: 'احصل على 5 تلميحات لاستخدامها في المستويات',
        type: MarketplaceItemType.powerUp,
        price: 100,
        iconPath: 'assets/icons/hint.png',
        effects: {'hints': 5},
      ),
      MarketplaceItem(
        id: 'skip_powerup',
        name: 'Skip Power-up',
        nameAr: 'معزز التخطي',
        description: 'Skip 1 difficult level',
        descriptionAr: 'تخطي مستوى صعب واحد',
        type: MarketplaceItemType.powerUp,
        price: 150,
        iconPath: 'assets/icons/skip.png',
        effects: {'skips': 1},
      ),
      MarketplaceItem(
        id: 'time_freeze',
        name: 'Time Freeze',
        nameAr: 'تجميد الوقت',
        description: 'Freeze timer for 10 seconds',
        descriptionAr: 'تجميد المؤقت لمدة 10 ثواني',
        type: MarketplaceItemType.powerUp,
        price: 200,
        iconPath: 'assets/icons/time_freeze.png',
        effects: {'freezeSeconds': 10},
      ),

      // Avatars
      MarketplaceItem(
        id: 'avatar_ninja',
        name: 'Ninja Avatar',
        nameAr: 'صورة رمزية نينجا',
        description: 'Unlock the ninja avatar',
        descriptionAr: 'افتح صورة النينجا الرمزية',
        type: MarketplaceItemType.avatar,
        price: 500,
        iconPath: 'assets/avatars/ninja.png',
      ),
      MarketplaceItem(
        id: 'avatar_wizard',
        name: 'Wizard Avatar',
        nameAr: 'صورة رمزية ساحر',
        description: 'Unlock the wizard avatar',
        descriptionAr: 'افتح صورة الساحر الرمزية',
        type: MarketplaceItemType.avatar,
        price: 600,
        iconPath: 'assets/avatars/wizard.png',
      ),
      MarketplaceItem(
        id: 'avatar_dragon',
        name: 'Dragon Avatar',
        nameAr: 'صورة رمزية تنين',
        description: 'Unlock the dragon avatar',
        descriptionAr: 'افتح صورة التنين الرمزية',
        type: MarketplaceItemType.avatar,
        price: 800,
        iconPath: 'assets/avatars/dragon.png',
        isLimited: true,
        limitedUntil: DateTime.now().add(const Duration(days: 7)),
      ),

      // Themes
      MarketplaceItem(
        id: 'theme_neon',
        name: 'Neon Theme',
        nameAr: 'ثيم نيون',
        description: 'Unlock the neon theme',
        descriptionAr: 'افتح ثيم النيون',
        type: MarketplaceItemType.theme,
        price: 1000,
        iconPath: 'assets/themes/neon.png',
      ),
      MarketplaceItem(
        id: 'theme_retro',
        name: 'Retro Theme',
        nameAr: 'ثيم ريترو',
        description: 'Unlock the retro theme',
        descriptionAr: 'افتح ثيم الريترو',
        type: MarketplaceItemType.theme,
        price: 1200,
        iconPath: 'assets/themes/retro.png',
      ),

      // Boosters
      MarketplaceItem(
        id: 'booster_xp',
        name: 'XP Booster',
        nameAr: 'محفز الخبرة',
        description: 'Double XP for 1 hour',
        descriptionAr: 'مضاعفة الخبرة لمدة ساعة واحدة',
        type: MarketplaceItemType.booster,
        price: 300,
        iconPath: 'assets/icons/xp_booster.png',
        effects: {'xpMultiplier': 2, 'duration': 3600},
      ),
      MarketplaceItem(
        id: 'booster_coins',
        name: 'Coin Booster',
        nameAr: 'محفز العملات',
        description: 'Double coins for 1 hour',
        descriptionAr: 'مضاعفة العملات لمدة ساعة واحدة',
        type: MarketplaceItemType.booster,
        price: 350,
        iconPath: 'assets/icons/coin_booster.png',
        effects: {'coinMultiplier': 2, 'duration': 3600},
      ),

      // Special items
      MarketplaceItem(
        id: 'special_mystery_box',
        name: 'Mystery Box',
        nameAr: 'صندوق الغموض',
        description: 'Contains random rewards',
        descriptionAr: 'يحتوي على مكافآت عشوائية',
        type: MarketplaceItemType.special,
        price: 250,
        iconPath: 'assets/icons/mystery_box.png',
        isLimited: true,
        limitedUntil: DateTime.now().add(const Duration(days: 3)),
      ),
    ];
  }

  /// Get default bundles
  List<MarketplaceBundle> _getDefaultBundles() {
    return [
      MarketplaceBundle(
        id: 'starter_bundle',
        name: 'Starter Bundle',
        nameAr: 'حزمة البداية',
        description: 'Perfect for new players',
        descriptionAr: 'مثالية للاعبين الجدد',
        items: [
          _items.firstWhere((i) => i.id == 'hint_powerup'),
          _items.firstWhere((i) => i.id == 'skip_powerup'),
          _items.firstWhere((i) => i.id == 'booster_xp'),
        ],
        originalPrice: 600,
        bundlePrice: 400,
        iconPath: 'assets/bundles/starter.png',
      ),
      MarketplaceBundle(
        id: 'power_player_bundle',
        name: 'Power Player Bundle',
        nameAr: 'حزمة اللاعب القوي',
        description: 'For serious players',
        descriptionAr: 'للاعبين الجادين',
        items: [
          _items.firstWhere((i) => i.id == 'hint_powerup'),
          _items.firstWhere((i) => i.id == 'time_freeze'),
          _items.firstWhere((i) => i.id == 'booster_coins'),
          _items.firstWhere((i) => i.id == 'avatar_ninja'),
        ],
        originalPrice: 1150,
        bundlePrice: 750,
        iconPath: 'assets/bundles/power_player.png',
        isLimited: true,
        availableUntil: DateTime.now().add(const Duration(days: 5)),
      ),
    ];
  }

  /// Generate daily deal
  DailyDeal _generateDailyDeal() {
    final randomItem = _items.where((i) => !i.isLimited).toList()[
        DateTime.now().millisecondsSinceEpoch % _items.length];
    return DailyDeal(
      item: randomItem,
      date: DateTime.now(),
      discountPercent: 30,
    );
  }

  /// Select category
  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  /// Purchase item
  Future<bool> purchaseItem(String itemId) async {
    final itemIndex = _items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return false;

    final item = _items[itemIndex];
    if (item.isPurchased) return false;

    final user = _userProvider.user;
    if (user.coins < item.discountedPrice) {
      _errorMessage = 'Not enough coins';
      notifyListeners();
      return false;
    }

    // Deduct coins
    await _userProvider.updateCoins(-item.discountedPrice);

    // Mark as purchased
    _items[itemIndex] = item.copyWith(isPurchased: true);
    notifyListeners();

    return true;
  }

  /// Purchase bundle
  Future<bool> purchaseBundle(String bundleId) async {
    final bundleIndex = _bundles.indexWhere((b) => b.id == bundleId);
    if (bundleIndex == -1) return false;

    final bundle = _bundles[bundleIndex];

    final user = _userProvider.user;
    if (user.coins < bundle.bundlePrice) {
      _errorMessage = 'Not enough coins';
      notifyListeners();
      return false;
    }

    // Deduct coins
    await _userProvider.updateCoins(-bundle.bundlePrice);

    // Mark all items as purchased
    for (var item in bundle.items) {
      final itemIndex = _items.indexWhere((i) => i.id == item.id);
      if (itemIndex != -1) {
        _items[itemIndex] = _items[itemIndex].copyWith(isPurchased: true);
      }
    }

    notifyListeners();
    return true;
  }

  /// Equip item (for avatars and themes)
  Future<bool> equipItem(String itemId) async {
    final itemIndex = _items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return false;

    final item = _items[itemIndex];
    if (!item.isPurchased) return false;

    // Unequip other items of same type
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].type == item.type && _items[i].isEquipped) {
        _items[i] = _items[i].copyWith(isEquipped: false);
      }
    }

    // Equip selected item
    _items[itemIndex] = item.copyWith(isEquipped: true);
    notifyListeners();

    return true;
  }

  /// Use power-up
  Future<bool> usePowerUp(String itemId) async {
    final itemIndex = _items.indexWhere((i) => i.id == itemId);
    if (itemIndex == -1) return false;

    final item = _items[itemIndex];
    if (!item.isPurchased || item.type != MarketplaceItemType.powerUp) {
      return false;
    }

    // Apply power-up effects
    final effects = item.effects;
    if (effects.containsKey('hints')) {
      await _userProvider.addHints(effects['hints'] as int);
    } else if (effects.containsKey('skips')) {
      await _userProvider.addSkips(effects['skips'] as int);
    }

    // Remove power-up from inventory (consumable)
    _items[itemIndex] = item.copyWith(isPurchased: false);
    notifyListeners();

    return true;
  }

  /// Refresh marketplace data
  Future<void> refresh() async {
    await _initializeMarketplace();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
