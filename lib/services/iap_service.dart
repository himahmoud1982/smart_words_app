// lib/services/iap_service.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ═══════════════════════════════════════════════════════════════
// 💳 IAP SERVICE - خدمة الشراء داخل التطبيق
// ═══════════════════════════════════════════════════════════════

class IAPService extends ChangeNotifier {
  // Singleton
  static final IAPService _instance = IAPService._internal();
  factory IAPService() => _instance;
  IAPService._internal();

  // IAP Instance
  final InAppPurchase _iap = InAppPurchase.instance;
  
  // Stream subscription
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  
  // Products
  List<ProductDetails> _products = [];
  List<ProductDetails> get products => _products;
  
  // Purchase state
  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;
  
  bool _isPurchasing = false;
  bool get isPurchasing => _isPurchasing;
  
  // User purchases state
  bool _hasRemovedAds = false;
  bool get hasRemovedAds => _hasRemovedAds;
  
  int _purchasedDiamonds = 0;
  int get purchasedDiamonds => _purchasedDiamonds;

  // ═══════════════════════════════════════════════════════════
  // 📦 PRODUCT IDs
  // ═══════════════════════════════════════════════════════════
  
  // 🔴 استبدل هذي بالـ IDs الحقيقية من Google Play / App Store
  static const String productDiamonds50 = 'diamonds_50';
  static const String productDiamonds200 = 'diamonds_200';
  static const String productDiamonds500 = 'diamonds_500';
  static const String productRemoveAds = 'remove_ads';
  static const String productVipBundle = 'vip_bundle';
  
  static const Set<String> _productIds = {
    productDiamonds50,
    productDiamonds200,
    productDiamonds500,
    productRemoveAds,
    productVipBundle,
  };

  // Product prices (للعرض في حالة عدم توفر المتجر)
  static const Map<String, Map<String, dynamic>> productInfo = {
    productDiamonds50: {
      'title_ar': '50 ماسة',
      'title_en': '50 Diamonds',
      'price': '\$0.99',
      'diamonds': 50,
    },
    productDiamonds200: {
      'title_ar': '200 ماسة',
      'title_en': '200 Diamonds',
      'price': '\$2.99',
      'diamonds': 200,
    },
    productDiamonds500: {
      'title_ar': '500 ماسة',
      'title_en': '500 Diamonds',
      'price': '\$4.99',
      'diamonds': 500,
    },
    productRemoveAds: {
      'title_ar': 'إزالة الإعلانات',
      'title_en': 'Remove Ads',
      'price': '\$2.99',
      'isRemoveAds': true,
    },
    productVipBundle: {
      'title_ar': 'حزمة VIP',
      'title_en': 'VIP Bundle',
      'price': '\$9.99',
      'diamonds': 1000,
      'isVip': true,
    },
  };

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  Future<void> initialize() async {
    try {
      print('💳 Initializing IAP Service...');
      
      // Check if store is available
      _isAvailable = await _iap.isAvailable();
      
      if (!_isAvailable) {
        print('⚠️ IAP not available on this device');
        return;
      }
      
      // Load saved purchases
      await _loadSavedPurchases();
      
      // Setup purchase stream listener
      _subscription = _iap.purchaseStream.listen(
        _handlePurchaseUpdates,
        onDone: () => _subscription?.cancel(),
        onError: (error) => print('❌ Purchase stream error: $error'),
      );
      
      // Load products
      await loadProducts();
      
      print('✅ IAP Service initialized successfully');
    } catch (e) {
      print('❌ IAP initialization error: $e');
    }
  }

  Future<void> _loadSavedPurchases() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasRemovedAds = prefs.getBool('has_removed_ads') ?? false;
      _purchasedDiamonds = prefs.getInt('purchased_diamonds') ?? 0;
      notifyListeners();
    } catch (e) {
      print('❌ Error loading saved purchases: $e');
    }
  }

  Future<void> _savePurchases() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_removed_ads', _hasRemovedAds);
      await prefs.setInt('purchased_diamonds', _purchasedDiamonds);
    } catch (e) {
      print('❌ Error saving purchases: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📦 LOAD PRODUCTS
  // ═══════════════════════════════════════════════════════════

  Future<void> loadProducts() async {
    if (!_isAvailable) return;
    
    try {
      print('📦 Loading products...');
      
      final ProductDetailsResponse response = 
          await _iap.queryProductDetails(_productIds);
      
      if (response.error != null) {
        print('❌ Error loading products: ${response.error}');
        return;
      }
      
      if (response.notFoundIDs.isNotEmpty) {
        print('⚠️ Products not found: ${response.notFoundIDs}');
      }
      
      _products = response.productDetails;
      print('✅ Loaded ${_products.length} products');
      
      notifyListeners();
    } catch (e) {
      print('❌ Error loading products: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 💰 PURCHASE FLOW
  // ═══════════════════════════════════════════════════════════

  /// شراء منتج
  Future<bool> purchaseProduct(String productId) async {
    if (!_isAvailable) {
      print('⚠️ IAP not available');
      return false;
    }
    
    if (_isPurchasing) {
      print('⚠️ Already processing a purchase');
      return false;
    }
    
    try {
      _isPurchasing = true;
      notifyListeners();
      
      // Find product
      final product = _products.firstWhere(
        (p) => p.id == productId,
        orElse: () => throw Exception('Product not found: $productId'),
      );
      
      print('💳 Starting purchase for: ${product.title}');
      
      // Create purchase param
      late PurchaseParam purchaseParam;
      
      if (Platform.isAndroid) {
        purchaseParam = GooglePlayPurchaseParam(productDetails: product);
      } else {
        purchaseParam = PurchaseParam(productDetails: product);
      }
      
      // Determine if consumable
      final isConsumable = productId.contains('diamonds');
      
      // Start purchase
      final success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      
      if (!success) {
        _isPurchasing = false;
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      print('❌ Purchase error: $e');
      _isPurchasing = false;
      notifyListeners();
      return false;
    }
  }

  /// شراء ماس (قابل للاستهلاك)
  Future<bool> purchaseDiamonds(String productId) async {
    if (!_isAvailable) return false;
    
    try {
      final product = _products.firstWhere(
        (p) => p.id == productId,
        orElse: () => throw Exception('Product not found'),
      );
      
      late PurchaseParam purchaseParam;
      
      if (Platform.isAndroid) {
        purchaseParam = GooglePlayPurchaseParam(productDetails: product);
      } else {
        purchaseParam = PurchaseParam(productDetails: product);
      }
      
      return await _iap.buyConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      print('❌ Diamonds purchase error: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 HANDLE PURCHASE UPDATES
  // ═══════════════════════════════════════════════════════════

  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    for (final purchase in purchaseDetailsList) {
      _handlePurchase(purchase);
    }
  }

  Future<void> _handlePurchase(PurchaseDetails purchase) async {
    print('📦 Processing purchase: ${purchase.productID} - ${purchase.status}');
    
    switch (purchase.status) {
      case PurchaseStatus.pending:
        print('⏳ Purchase pending...');
        break;
        
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        // Verify purchase (في الإنتاج، تحقق من الإيصال على السيرفر)
        final valid = await _verifyPurchase(purchase);
        
        if (valid) {
          await _deliverProduct(purchase);
        }
        
        // Complete the purchase
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        break;
        
      case PurchaseStatus.error:
        print('❌ Purchase error: ${purchase.error}');
        _isPurchasing = false;
        notifyListeners();
        break;
        
      case PurchaseStatus.canceled:
        print('🚫 Purchase canceled');
        _isPurchasing = false;
        notifyListeners();
        break;
    }
  }

  /// التحقق من صحة الشراء
  Future<bool> _verifyPurchase(PurchaseDetails purchase) async {
    // 🔴 في الإنتاج: أرسل purchase.verificationData إلى سيرفرك للتحقق
    // هذا مهم جداً لمنع الاحتيال!
    
    print('🔍 Verifying purchase: ${purchase.productID}');
    
    // For now, we'll trust the purchase (NOT recommended for production!)
    // TODO: Implement server-side verification
    
    return true;
  }

  /// تسليم المنتج للمستخدم
  Future<void> _deliverProduct(PurchaseDetails purchase) async {
    print('🎁 Delivering product: ${purchase.productID}');
    
    final info = productInfo[purchase.productID];
    if (info == null) {
      print('⚠️ Unknown product: ${purchase.productID}');
      return;
    }
    
    // Handle different product types
    if (purchase.productID == productRemoveAds) {
      _hasRemovedAds = true;
      print('✅ Ads removed!');
    } else if (info.containsKey('diamonds')) {
      final diamonds = info['diamonds'] as int;
      _purchasedDiamonds += diamonds;
      print('✅ Added $diamonds diamonds');
    }
    
    if (info['isVip'] == true) {
      _hasRemovedAds = true;
      print('✅ VIP bundle delivered - ads removed + diamonds added');
    }
    
    await _savePurchases();
    _isPurchasing = false;
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════
  // 🔄 RESTORE PURCHASES
  // ═══════════════════════════════════════════════════════════

  /// استعادة المشتريات السابقة
  Future<bool> restorePurchases() async {
    if (!_isAvailable) {
      print('⚠️ IAP not available');
      return false;
    }
    
    try {
      print('🔄 Restoring purchases...');
      
      await _iap.restorePurchases();
      
      print('✅ Restore initiated');
      return true;
    } catch (e) {
      print('❌ Restore error: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎯 HELPER METHODS
  // ═══════════════════════════════════════════════════════════

  /// الحصول على سعر المنتج
  String getProductPrice(String productId) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      return product.price;
    } catch (e) {
      // Return default price if product not loaded
      return productInfo[productId]?['price'] ?? '\$?.??';
    }
  }

  /// الحصول على عنوان المنتج
  String getProductTitle(String productId, bool isArabic) {
    try {
      final product = _products.firstWhere((p) => p.id == productId);
      return product.title;
    } catch (e) {
      final key = isArabic ? 'title_ar' : 'title_en';
      return productInfo[productId]?[key] ?? productId;
    }
  }

  /// فحص إذا المنتج متاح
  bool isProductAvailable(String productId) {
    return _products.any((p) => p.id == productId);
  }

  /// الحصول على كمية الماس للمنتج
  int getDiamondsForProduct(String productId) {
    return productInfo[productId]?['diamonds'] ?? 0;
  }

  // ═══════════════════════════════════════════════════════════
  // 🧹 CLEANUP
  // ═══════════════════════════════════════════════════════════

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

// ═══════════════════════════════════════════════════════════════
// 📱 IAP PURCHASE RESULT
// ═══════════════════════════════════════════════════════════════

enum IAPPurchaseResult {
  success,
  canceled,
  error,
  pending,
  notAvailable,
}
