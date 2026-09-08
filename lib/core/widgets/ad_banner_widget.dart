import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../services/ad_service.dart';

class AdBannerWidget extends StatefulWidget {
  final String? customAdUnitId;
  final AdSize adSize;

  const AdBannerWidget({
    super.key,
    this.customAdUnitId,
    this.adSize = AdSize.fullBanner,
  });

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  String? get adUnitId {
    if (!Platform.isAndroid && !Platform.isIOS) return null;
    return widget.customAdUnitId ?? AdService.instance.bannerAdUnitId;
  }

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid || Platform.isIOS) {
      _loadAd();
    }
  }

  void _loadAd() {
    final id = adUnitId;
    if (id == null || id.isEmpty) return;

    _bannerAd = BannerAd(
      adUnitId: id,
      request: const AdRequest(),
      size: widget.adSize,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('[AdBannerWidget] Ad loaded with ID: $id');
          if (mounted) {
            setState(() {
              _isLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('[AdBannerWidget] Ad failed to load ($id): $err');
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
    if (!Platform.isAndroid && !Platform.isIOS) {
      return const SizedBox.shrink();
    }

    if (_isLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: widget.adSize.height.toDouble(),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox(
          width: widget.adSize.width.toDouble(),
          height: widget.adSize.height.toDouble(),
          child: AdWidget(ad: _bannerAd!),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
