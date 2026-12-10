import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._internal();

  static final AdService instance = AdService._internal();

  static const String _androidInterstitialAdId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _iosInterstitialAdId =
      'ca-app-pub-3940256099942544/4411468910';

  InterstitialAd? _interstitialAd;

  Future<void> initialize() async {
    try {
      await MobileAds.instance.initialize();
      _preloadInterstitialAd();
      debugPrint('[AdService] initialized successfully');
    } catch (e) {
      debugPrint('[AdService] failed to initialize: $e');
    }
  }

  String getInterstitialAdId() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _androidInterstitialAdId;
    }
    return _iosInterstitialAdId;
  }

  void _preloadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: getInterstitialAdId(),
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          debugPrint('[AdService] interstitial ad loaded');
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          debugPrint('[AdService] failed to load interstitial ad: $error');
        },
      ),
    );
  }

  void onMatchOpend({required VoidCallback onContinue}) {
    final ad = _interstitialAd;
    if (ad == null) {
      onContinue();
      return;
    }
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitialAd();
        onContinue();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _preloadInterstitialAd();
        onContinue();
      },
    );
    ad.show();
  }
}
