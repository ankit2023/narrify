import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdBannerWidget extends StatefulWidget {
  final String? customAdUnitId;

  const AdBannerWidget({
    super.key,
    this.customAdUnitId,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  // Default Android ID (used if no custom ID is passed)
  static const String _defaultAndroidAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  String? get adUnitId {
    if (!Platform.isAndroid) return null;
    return widget.customAdUnitId ?? _defaultAndroidAdUnitId;
  }

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      _loadAd();
    }
  }

  void _loadAd() {
    final id = adUnitId;
    if (id == null) return;

    _bannerAd = BannerAd(
      adUnitId: id,
      request: const AdRequest(),
      size: AdSize.fullBanner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('$ad loaded with ID: $id');
          if (mounted) {
            setState(() {
              _isLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load ($id): $err');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Only show on Android
    if (!Platform.isAndroid) return const SizedBox.shrink();

    if (_isLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: AdSize.fullBanner.height.toDouble(),
        // Match the background color to the current theme's scaffold background
        color: Theme.of(context).scaffoldBackgroundColor,
        child: AdWidget(ad: _bannerAd!),
      );
    }
    
    return const SizedBox.shrink();
  }
}
