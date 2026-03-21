import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  bool _isInitialized = false;
  bool _isPremium = false;
  int _waterAddCount = 0;
  static const int _interstitialInterval = 5;

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isBannerAdLoaded = false;
  bool _isInterstitialAdLoaded = false;

  // Test Ad IDs
  static const String _testBannerIdIOS = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testBannerIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialIdIOS = 'ca-app-pub-3940256099942544/4411468910';
  static const String _testInterstitialIdAndroid = 'ca-app-pub-3940256099942544/1033173712';

  // Production Ad IDs
  static const String _prodBannerIdIOS = 'ca-app-pub-2246849300811913/2388394490';
  static const String _prodBannerIdAndroid = 'ca-app-pub-2246849300811913/8518688572';
  static const String _prodInterstitialIdIOS = 'ca-app-pub-2246849300811913/8434928091';
  static const String _prodInterstitialIdAndroid = 'ca-app-pub-2246849300811913/6981589084';
  static const String _prodRewardedIdIOS = 'ca-app-pub-2246849300811913/2392989610';
  static const String _prodRewardedIdAndroid = 'ca-app-pub-2246849300811913/1842325270';

  // Test Rewarded IDs
  static const String _testRewardedIdIOS = 'ca-app-pub-3940256099942544/1712485313';
  static const String _testRewardedIdAndroid = 'ca-app-pub-3940256099942544/5224354917';

  // Set to false for production, true for testing
  static const bool _useTestAds = false;

  // Set to true to disable all ads (for screenshots/recording)
  static const bool _disableAds = false;

  RewardedAd? _rewardedAd;
  bool _isRewardedAdLoaded = false;

  bool get isPremium => _isPremium;
  bool get adsDisabled => _disableAds;
  bool get isBannerAdLoaded => _isBannerAdLoaded;
  bool get isInterstitialAdLoaded => _isInterstitialAdLoaded;
  bool get isRewardedAdLoaded => _isRewardedAdLoaded;
  BannerAd? get bannerAd => _bannerAd;

  String get bannerAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testBannerIdIOS : _testBannerIdAndroid;
    }
    return Platform.isIOS ? _prodBannerIdIOS : _prodBannerIdAndroid;
  }

  String get _rewardedAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testRewardedIdIOS : _testRewardedIdAndroid;
    }
    return Platform.isIOS ? _prodRewardedIdIOS : _prodRewardedIdAndroid;
  }

  String get _interstitialAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testInterstitialIdIOS : _testInterstitialIdAndroid;
    }
    return Platform.isIOS ? _prodInterstitialIdIOS : _prodInterstitialIdAndroid;
  }

  bool _attRequested = false;

  /// Initialize AdMob SDK only (call this early in main())
  Future<void> initSdk() async {
    if (_isInitialized) return;

    if (_disableAds) {
      _isInitialized = true;
      return;
    }

    await MobileAds.instance.initialize();
    _isInitialized = true;
  }

  /// Request ATT and load ads (call this AFTER app UI is visible)
  Future<void> requestAttAndLoadAds() async {
    if (_disableAds || _attRequested) return;
    _attRequested = true;

    // Request ATT permission on iOS
    if (Platform.isIOS) {
      await _requestTrackingAuthorization();
    }

    // Now load ads after ATT response
    if (!_isPremium && _isInitialized) {
      await loadBannerAd();
      await loadInterstitialAd();
      loadRewardedAd();
    }
  }

  /// Legacy init method for compatibility
  Future<void> init() async {
    await initSdk();
  }

  Future<void> _requestTrackingAuthorization() async {
    // Check current status first
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;

    // Only request if not determined yet (first launch)
    if (status == TrackingStatus.notDetermined) {
      // Apple requires ATT dialog to appear AFTER app UI is visible
      // Wait 1.5 seconds to ensure the UI is fully rendered
      await Future.delayed(const Duration(milliseconds: 1500));
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  }

  void setPremiumStatus(bool isPremium) {
    _isPremium = isPremium;
    if (_isPremium) {
      disposeBannerAd();
      disposeInterstitialAd();
    }
  }

  Future<BannerAd?> loadBannerAd() async {
    if (_isPremium || _disableAds) return null;

    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isBannerAdLoaded = true;
        },
        onAdFailedToLoad: (ad, error) {
          _isBannerAdLoaded = false;
          ad.dispose();
          _bannerAd = null;
          // Retry loading after a delay
          Future.delayed(const Duration(minutes: 1), () {
            loadBannerAd();
          });
        },
        onAdOpened: (ad) {},
        onAdClosed: (ad) {},
      ),
    );

    await _bannerAd?.load();
    return _bannerAd;
  }

  Future<void> loadInterstitialAd() async {
    if (_isPremium || _disableAds) return;

    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdLoaded = true;

          _interstitialAd?.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              _isInterstitialAdLoaded = false;
              loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _interstitialAd = null;
              _isInterstitialAdLoaded = false;
              loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _isInterstitialAdLoaded = false;
          // Retry loading after a delay
          Future.delayed(const Duration(minutes: 1), () {
            loadInterstitialAd();
          });
        },
      ),
    );
  }

  void onWaterAdded() {
    if (_isPremium || _disableAds) return;

    _waterAddCount++;
    if (_waterAddCount >= _interstitialInterval) {
      showInterstitialAd();
      _waterAddCount = 0;
    }
  }

  Future<void> showInterstitialAd() async {
    if (_isPremium || _disableAds) return;
    if (!_isInterstitialAdLoaded || _interstitialAd == null) {
      await loadInterstitialAd();
      return;
    }

    await _interstitialAd?.show();
  }

  // Rewarded Ad
  void loadRewardedAd() {
    if (_isPremium || _disableAds || !_isInitialized) return;

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdLoaded = true;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewardedAd = null;
              _isRewardedAdLoaded = false;
              loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _rewardedAd = null;
              _isRewardedAdLoaded = false;
              loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _isRewardedAdLoaded = false;
          Future.delayed(const Duration(minutes: 1), loadRewardedAd);
        },
      ),
    );
  }

  Future<bool> showRewardedAd() async {
    if (!_isRewardedAdLoaded || _rewardedAd == null) {
      loadRewardedAd();
      return false;
    }

    bool rewarded = false;
    await _rewardedAd!.show(
      onUserEarnedReward: (_, reward) {
        rewarded = true;
      },
    );
    _rewardedAd = null;
    _isRewardedAdLoaded = false;
    return rewarded;
  }

  void disposeBannerAd() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isBannerAdLoaded = false;
  }

  void disposeInterstitialAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isInterstitialAdLoaded = false;
  }

  void disposeRewardedAd() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isRewardedAdLoaded = false;
  }

  void dispose() {
    disposeBannerAd();
    disposeInterstitialAd();
    disposeRewardedAd();
  }
}
