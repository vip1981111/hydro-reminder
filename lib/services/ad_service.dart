import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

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

  // Set to false for production
  static const bool _useTestAds = false;

  bool get isPremium => _isPremium;
  bool get isBannerAdLoaded => _isBannerAdLoaded;
  bool get isInterstitialAdLoaded => _isInterstitialAdLoaded;
  BannerAd? get bannerAd => _bannerAd;

  String get _bannerAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testBannerIdIOS : _testBannerIdAndroid;
    }
    return Platform.isIOS ? _prodBannerIdIOS : _prodBannerIdAndroid;
  }

  String get _interstitialAdUnitId {
    if (_useTestAds) {
      return Platform.isIOS ? _testInterstitialIdIOS : _testInterstitialIdAndroid;
    }
    return Platform.isIOS ? _prodInterstitialIdIOS : _prodInterstitialIdAndroid;
  }

  Future<void> init() async {
    if (_isInitialized) return;

    await MobileAds.instance.initialize();
    _isInitialized = true;

    if (!_isPremium) {
      await loadBannerAd();
      await loadInterstitialAd();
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
    if (_isPremium) return null;

    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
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
    if (_isPremium) return;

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
    if (_isPremium) return;

    _waterAddCount++;
    if (_waterAddCount >= _interstitialInterval) {
      showInterstitialAd();
      _waterAddCount = 0;
    }
  }

  Future<void> showInterstitialAd() async {
    if (_isPremium) return;
    if (!_isInterstitialAdLoaded || _interstitialAd == null) {
      await loadInterstitialAd();
      return;
    }

    await _interstitialAd?.show();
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

  void dispose() {
    disposeBannerAd();
    disposeInterstitialAd();
  }
}
