// lib/services/ad_service.dart
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// ═══════════════════════════════════════════════════════════════
// 📺 AD SERVICE - إدارة الإعلانات
// ═══════════════════════════════════════════════════════════════

class AdService {
  // Singleton
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Ad Units
  RewardedAd? _rewardedAd;
  InterstitialAd? _interstitialAd;
  AppOpenAd? _appOpenAd;
  bool _isRewardedAdReady = false;
  bool _isInterstitialAdReady = false;
  bool _isShowingAd = false;

  // Counters for frequency control
  int _gamesPlayedCount = 0;
  int _rewardedAdsWatchedCount = 0;

  // Ad Unit IDs
  // 🔴 استبدل هذي بالـ IDs الحقيقية من AdMob Console
  // TODO: REPLACE WITH YOUR REAL ADMOB IDS BEFORE UPLOAD
  static String get rewardedAdUnitId {
    if (kReleaseMode) {
      // Production IDs - REPLACE WITH YOUR REAL ADMOB IDS BEFORE UPLOAD
      if (Platform.isAndroid) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      }
    } else {
      // Test IDs
      if (Platform.isAndroid) {
        return 'ca-app-pub-1396524021696834/4856143687'; // TEST ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/1712485313'; // TEST ID
      }
    }
    return '';
  }

  static String get interstitialAdUnitId {
    if (kReleaseMode) {
      // Production IDs - REPLACE WITH YOUR REAL ADMOB IDS BEFORE UPLOAD
      if (Platform.isAndroid) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      }
    } else {
      // Test IDs
      if (Platform.isAndroid) {
        return 'ca-app-pub-1396524021696834/3267729843'; // TEST ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/4411468910'; // TEST ID
      }
    }
    return '';
  }

  static String get appOpenAdUnitId {
    if (kReleaseMode) {
      // Production IDs - REPLACE WITH YOUR REAL ADMOB IDS BEFORE UPLOAD
      if (Platform.isAndroid) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-YOUR_REAL_ID'; // TODO: REPLACE WITH YOUR REAL ADMOB ID
      }
    } else {
      // Test IDs
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/3419835294'; // TEST ID
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/5662855259'; // TEST ID
      }
    }
    return '';
  }

  // ═══════════════════════════════════════════════════════════
  // 🚀 INITIALIZATION
  // ═══════════════════════════════════════════════════════════

  /// Initialize AdMob
  Future<void> initialize() async {
    try {
      print('📺 Initializing AdMob...');
      await MobileAds.instance.initialize();

      // Load first ads
      await loadRewardedAd();
      await loadInterstitialAd();
      await loadAppOpenAd();

      print('✅ AdMob initialized successfully');
    } catch (e) {
      print('❌ AdMob initialization error: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 🎁 REWARDED ADS
  // ═══════════════════════════════════════════════════════════

  /// Load Rewarded Ad
  Future<void> loadRewardedAd() async {
    try {
      await RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            print('✅ Rewarded Ad loaded');
            _rewardedAd = ad;
            _isRewardedAdReady = true;
            _setupRewardedAdCallbacks();
          },
          onAdFailedToLoad: (error) {
            print('❌ Rewarded Ad failed to load: $error');
            _isRewardedAdReady = false;
            _rewardedAd = null;

            // Retry after 30 seconds
            Future.delayed(const Duration(seconds: 30), () {
              loadRewardedAd();
            });
          },
        ),
      );
    } catch (e) {
      print('❌ Error loading rewarded ad: $e');
    }
  }

  /// Setup Rewarded Ad Callbacks
  void _setupRewardedAdCallbacks() {
    _rewardedAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📺 Rewarded Ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('📺 Rewarded Ad dismissed');
        ad.dispose();
        _isRewardedAdReady = false;
        _rewardedAd = null;

        // Load next ad
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ Rewarded Ad failed to show: $error');
        ad.dispose();
        _isRewardedAdReady = false;
        _rewardedAd = null;

        // Load next ad
        loadRewardedAd();
      },
    );
  }

  /// Show Rewarded Ad
  Future<bool> showRewardedAd({
    required Function(int coins) onRewarded,
    required Function() onAdClosed,
  }) async {
    if (!_isRewardedAdReady || _rewardedAd == null) {
      print('⚠️ Rewarded Ad not ready');
      return false;
    }

    final completer = Completer<bool>();

    // Update callbacks to handle the specific show instance
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📺 Rewarded Ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('📺 Rewarded Ad dismissed');
        ad.dispose();
        _isRewardedAdReady = false;
        _rewardedAd = null;
        
        // Execute logic
        onAdClosed();
        if (!completer.isCompleted) completer.complete(true);

        // Load next ad
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ Rewarded Ad failed to show: $error');
        ad.dispose();
        _isRewardedAdReady = false;
        _rewardedAd = null;
        
        if (!completer.isCompleted) completer.complete(false);

        // Load next ad
        loadRewardedAd();
      },
    );

    try {
      await _rewardedAd!.show(
        onUserEarnedReward: (ad, reward) {
          print('🎁 User earned reward: ${reward.amount} ${reward.type}');
          _rewardedAdsWatchedCount++;
          onRewarded(reward.amount.toInt());
          // Note: don't complete here, wait for dismiss
        },
      );
      
      return completer.future;
    } catch (e) {
      print('❌ Error showing rewarded ad: $e');
      return false;
    }
  }

  /// Helper for Saga System (Simplified call)
  Future<bool> showRewardAd() async {
    return await showRewardedAd(
      onRewarded: (_) {}, 
      onAdClosed: () {},
    );
  }

  /// Check if Rewarded Ad is ready
  bool get isRewardedAdReady => _isRewardedAdReady;

  // ═══════════════════════════════════════════════════════════
  // 🎬 INTERSTITIAL ADS
  // ═══════════════════════════════════════════════════════════

  /// Load Interstitial Ad
  Future<void> loadInterstitialAd() async {
    try {
      await InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            print('✅ Interstitial Ad loaded');
            _interstitialAd = ad;
            _isInterstitialAdReady = true;
            _setupInterstitialAdCallbacks();
          },
          onAdFailedToLoad: (error) {
            print('❌ Interstitial Ad failed to load: $error');
            _isInterstitialAdReady = false;
            _interstitialAd = null;

            // Retry after 30 seconds
            Future.delayed(const Duration(seconds: 30), () {
              loadInterstitialAd();
            });
          },
        ),
      );
    } catch (e) {
      print('❌ Error loading interstitial ad: $e');
    }
  }

  /// Setup Interstitial Ad Callbacks
  void _setupInterstitialAdCallbacks() {
    _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📺 Interstitial Ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('📺 Interstitial Ad dismissed');
        ad.dispose();
        _isInterstitialAdReady = false;
        _interstitialAd = null;

        // Load next ad
        loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ Interstitial Ad failed to show: $error');
        ad.dispose();
        _isInterstitialAdReady = false;
        _interstitialAd = null;

        // Load next ad
        loadInterstitialAd();
      },
    );
  }

  /// Show Interstitial Ad
  Future<bool> showInterstitialAd() async {
    if (!_isInterstitialAdReady || _interstitialAd == null) {
      print('⚠️ Interstitial Ad not ready');
      return false;
    }

    try {
      await _interstitialAd!.show();
      return true;
    } catch (e) {
      print('❌ Error showing interstitial ad: $e');
      return false;
    }
  }

  /// Check if should show Interstitial Ad (every 5 games)
  bool shouldShowInterstitialAd() {
    _gamesPlayedCount++;
    return _gamesPlayedCount % 5 == 0;
  }

  /// Check if Interstitial Ad is ready
  bool get isInterstitialAdReady => _isInterstitialAdReady;

  // ═══════════════════════════════════════════════════════════
  // 🚀 APP OPEN ADS
  // ═══════════════════════════════════════════════════════════

  /// Load App Open Ad
  /// Returns true if loaded successfully, false if failed or timeout
  /// Uses Future.any pattern to ensure strict timeout enforcement
  Future<bool> loadAppOpenAd({Duration timeout = const Duration(seconds: 3)}) async {
    // Check if an ad is already available
    if (_appOpenAd != null) {
      print('⚠️ App Open Ad already loaded');
      return true;
    }

    final completer = Completer<bool>();
    bool isCompleted = false;

    try {
      await AppOpenAd.load(
        adUnitId: appOpenAdUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            print('✅ App Open Ad loaded');
            _appOpenAd = ad;
            if (!isCompleted) {
              isCompleted = true;
              completer.complete(true);
            }
          },
          onAdFailedToLoad: (error) {
            print('❌ App Open Ad failed to load: $error');
            _appOpenAd = null;
            if (!isCompleted) {
              isCompleted = true;
              completer.complete(false);
            }

            // Retry after 30 seconds (only if not in timeout scenario)
            if (!isCompleted) {
              Future.delayed(const Duration(seconds: 30), () {
                loadAppOpenAd();
              });
            }
          },
        ),
      );
    } catch (e) {
      print('❌ Error loading app open ad: $e');
      if (!isCompleted) {
        isCompleted = true;
        completer.complete(false);
      }
    }

    // Use Future.any with timeout to ensure strict timeout enforcement
    // This prevents indefinite hanging even if AdMob callbacks don't fire
    try {
      return await completer.future.timeout(
        timeout,
        onTimeout: () {
          print('⏱️ App Open Ad loading timed out after ${timeout.inSeconds} seconds');
          if (!isCompleted) {
            isCompleted = true;
            completer.complete(false);
          }
          return false;
        },
      );
    } catch (e) {
      print('❌ Timeout error: $e');
      return false;
    }
  }

  /// Show App Open Ad if available
  Future<void> showAppOpenAdIfAvailable() async {
    // Check if ad is available and not already showing
    if (_appOpenAd == null || _isShowingAd) {
      print('⚠️ App Open Ad not available or already showing');
      return;
    }

    _isShowingAd = true;

    // Setup callbacks before showing
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        print('📺 App Open Ad showed');
      },
      onAdDismissedFullScreenContent: (ad) {
        print('📺 App Open Ad dismissed');
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;

        // Load a new ad for next time
        loadAppOpenAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('❌ App Open Ad failed to show: $error');
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;

        // Load a new ad for next time
        loadAppOpenAd();
      },
    );

    try {
      await _appOpenAd!.show();
    } catch (e) {
      print('❌ Error showing app open ad: $e');
      _isShowingAd = false;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // 📊 STATISTICS
  // ═══════════════════════════════════════════════════════════

  int get gamesPlayedCount => _gamesPlayedCount;
  int get rewardedAdsWatchedCount => _rewardedAdsWatchedCount;

  void resetGamesCount() => _gamesPlayedCount = 0;

  // ═══════════════════════════════════════════════════════════
  // 🧹 CLEANUP
  // ═══════════════════════════════════════════════════════════

  void dispose() {
    _rewardedAd?.dispose();
    _interstitialAd?.dispose();
    _appOpenAd?.dispose();
    _rewardedAd = null;
    _interstitialAd = null;
    _appOpenAd = null;
    _isRewardedAdReady = false;
    _isInterstitialAdReady = false;
    _isShowingAd = false;
  }
}