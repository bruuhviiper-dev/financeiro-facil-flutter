import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/constants/ad_constants.dart';
import '../../core/utils/platform_utils.dart';

class AppOpenAdService with WidgetsBindingObserver {
  AppOpenAd? _ad;
  bool _isShowingAd = false;
  DateTime? _loadTime;
  static const _adExpiryHours = 4;

  void init() {
    if (!isAdSupported) return;
    WidgetsBinding.instance.addObserver(this);
    _loadAd();
  }

  void dispose() {
    if (!isAdSupported) return;
    WidgetsBinding.instance.removeObserver(this);
    _ad?.dispose();
  }

  void _loadAd() {
    AppOpenAd.load(
      adUnitId: AdConstants.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) { _ad = ad; _loadTime = DateTime.now(); },
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  bool get _isAdAvailable =>
      _ad != null &&
      _loadTime != null &&
      DateTime.now().difference(_loadTime!).inHours < _adExpiryHours;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_isShowingAd || !_isAdAvailable) { _loadAd(); return; }
    _ad!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _isShowingAd = true,
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false; ad.dispose(); _ad = null; _loadAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        _isShowingAd = false; ad.dispose(); _ad = null; _loadAd();
      },
    );
    _ad!.show();
  }
}
