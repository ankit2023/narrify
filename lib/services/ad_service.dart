import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._internal();
  static final AdService instance = AdService._internal();
  factory AdService() => instance;

  bool isDebug = kDebugMode;

  static const String appId = 'ca-app-pub-6431086869827222~5265076210';

  // Production Ad Unit IDs
  static const String _prodBannerAdUnitId =
      'ca-app-pub-6431086869827222/9495514891';
  static const String _prodInterstitialAdUnitId =
      'ca-app-pub-6431086869827222/3882623380';

  // Google Test Ad Unit IDs
  static const String _testAndroidBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testIosBannerAdUnitId =
      'ca-app-pub-3940256099942544/2934735716';
  static const String _testAndroidInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testIosInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/4411468910';

  String get bannerAdUnitId {
    if (isDebug) {
      if (Platform.isIOS) {
        return _testIosBannerAdUnitId;
      }
      return _testAndroidBannerAdUnitId;
    }
    return _prodBannerAdUnitId;
  }

  String get interstitialAdUnitId {
    if (isDebug) {
      if (Platform.isIOS) {
        return _testIosInterstitialAdUnitId;
      }
      return _testAndroidInterstitialAdUnitId;
    }
    return _prodInterstitialAdUnitId;
  }

  bool _hasShownOpenAd = false;
  bool _isLoadingOpenAd = false;

  bool get hasShownOpenAd => _hasShownOpenAd;

  void resetOpenAdStatus() {
    _hasShownOpenAd = false;
  }

  Future<void> loadAndShowAppOpenAd() async {
    if (_hasShownOpenAd || _isLoadingOpenAd) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    _isLoadingOpenAd = true;
    final adUnitId = interstitialAdUnitId;

    debugPrint(
      '[AdService] Loading open interstitial ad with ID: $adUnitId (isDebug: $isDebug)',
    );

    await InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (InterstitialAd ad) {
          _isLoadingOpenAd = false;
          _hasShownOpenAd = true;
          debugPrint('[AdService] Full-screen open ad loaded successfully.');

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              debugPrint('[AdService] Full-screen open ad shown.');
            },
            onAdDismissedFullScreenContent: (ad) {
              debugPrint('[AdService] Full-screen open ad dismissed.');
              ad.dispose();
            },
            onAdFailedToShowFullScreenContent: (ad, AdError error) {
              debugPrint(
                '[AdService] Full-screen open ad failed to show: $error',
              );
              ad.dispose();
            },
          );

          ad.show();
        },
        onAdFailedToLoad: (LoadAdError error) {
          _isLoadingOpenAd = false;
          debugPrint('[AdService] Full-screen open ad failed to load: $error');
        },
      ),
    );
  }
}

typedef AdManager = AdService;
