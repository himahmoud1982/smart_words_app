import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/modern_widgets.dart';
import '../providers/user_provider.dart';
import '../providers/language_provider.dart';
import '../screens/shop_screen.dart';

class GameUtils {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// 📳 Centralized Haptic Feedback
  static Future<void> triggerHaptic({bool heavy = false, bool light = false}) async {
    if (heavy) {
      await HapticFeedback.heavyImpact();
    } else if (light) {
      await HapticFeedback.lightImpact();
    } else {
      await HapticFeedback.mediumImpact();
    }
  }

  /// Shows an [InsufficientResourcesDialog] with "Smart Resume" logic.
  static Future<bool> showResourceDialog({
    required BuildContext context,
    required bool isHearts,
    required UserProvider userProvider,
    required LanguageProvider lang,
    GlobalKey? walletKey,
    int? cost,
    String? screenName,
  }) async {
    // 📊 ANALYTICS: Track resource shortage
    _analytics.logEvent(
      name: isHearts ? 'resource_missing_heart' : 'resource_missing_coin',
      parameters: {
        'type': isHearts ? 'heart' : 'coin',
        'screen': screenName ?? 'unknown',
      },
    );

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => InsufficientResourcesDialog(
        isHearts: isHearts,
        title: isHearts 
            ? (lang.isRTL ? 'نفدت القلوب!' : 'Out of Hearts!')
            : (lang.isRTL ? 'عملات غير كافية!' : 'Insufficient Coins!'),
        message: isHearts
            ? (lang.isRTL 
                ? 'ليس لديك قلوب كافية للعب. يمكنك الحصول على المزيد من المتجر.' 
                : 'You don\'t have enough hearts to play. You can get more from the shop.')
            : (lang.isRTL 
                ? 'ليس لديك عملات كافية لهذه العملية. يمكنك الحصول على المزيد من المتجر.' 
                : 'You don\'t have enough coins for this action. You can get more from the shop.'),
        shopButtonLabel: lang.isRTL ? 'ذهاب للمتجر' : 'Go to Shop',
        cancelButtonLabel: lang.isRTL ? 'إغلاق' : 'Close',
        onShopTap: () async {
          _analytics.logEvent(name: 'dialog_shop_clicked', parameters: {'type': isHearts ? 'heart' : 'coin'});
          
          // 1. Wait for user to return from shop
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ShopScreen()),
          );

          // 2. Check if still mounted after returning
          if (!context.mounted) return;

          // ⏳ Small stabilization delay for state sync
          await Future.delayed(const Duration(milliseconds: 500));
          
          // 🔄 Force refresh user data from Firestore to be 100% sure
          await userProvider.loadUser();

          // 3. Re-check resources (Smart Resume)
          bool hasEnough = false;
          if (isHearts) {
            hasEnough = userProvider.energy?.currentHearts != null && userProvider.energy!.currentHearts > 0;
            print('🔍 Smart Resume Heart Check: hasEnough=$hasEnough, count=${userProvider.energy?.currentHearts}');
          } else if (cost != null) {
            hasEnough = userProvider.canAfford(coins: cost);
            print('🔍 Smart Resume Coin Check: hasEnough=$hasEnough, cost=$cost, balance=${userProvider.currency?.coins}');
          }

          if (hasEnough) {
            // 📊 ANALYTICS: Smart Resume Success
            _analytics.logEvent(name: 'smart_resume_success', parameters: {'type': isHearts ? 'heart' : 'coin'});

            // Close the dialog automatically with SUCCESS result
            Navigator.pop(dialogContext, true);
            
            // ✨ JUICY: Flying Coins Animation
            if (!isHearts && walletKey != null) {
              animateFlyingCoins(context: context, targetKey: walletKey);
            }

            // Show success feedback
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  lang.isRTL 
                      ? 'تم الحصول على الموارد! حاول مرة أخرى.' 
                      : 'Resources acquired! Try again.'
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
      ),
    );

    return result ?? false;
  }

  /// 🧃 Flying Coins Animation logic
  static void animateFlyingCoins({required BuildContext context, required GlobalKey targetKey}) {
    final overlay = Overlay.of(context);
    final renderBox = targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final Offset targetPos = renderBox.localToGlobal(Offset.zero) + Offset(renderBox.size.width / 2, renderBox.size.height / 2);
    final Offset startPos = Offset(MediaQuery.of(context).size.width / 2, MediaQuery.of(context).size.height / 2);

    for (int i = 0; i < 8; i++) {
       late OverlayEntry entry;
       entry = OverlayEntry(
         builder: (context) => _FlyingCoin(
           start: startPos,
           end: targetPos,
           delay: (i * 100).ms,
           onComplete: () => entry.remove(),
         ),
       );
       overlay.insert(entry);
    }
  }
}

class _FlyingCoin extends StatelessWidget {
  final Offset start;
  final Offset end;
  final Duration delay;
  final VoidCallback onComplete;

  const _FlyingCoin({
    required this.start,
    required this.end,
    required this.delay,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: start.dx - 15,
      top: start.dy - 15,
      child: Icon(Icons.circle, color: Colors.amber, size: 30)
          .animate(delay: delay, onComplete: (_) => onComplete())
          .move(begin: Offset.zero, end: end - start, duration: 800.ms, curve: Curves.easeInOutBack)
          .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 200.ms)
          .fadeOut(delay: 600.ms, duration: 200.ms),
    );
  }
}
