import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/ad_constants.dart';
import '../../core/utils/platform_utils.dart';

class InterstitialAdService {
  InterstitialAdService._();
  static final InterstitialAdService instance = InterstitialAdService._();

  static const _keyCount = 'interstitial_save_count';
  static const _keyLastShown = 'interstitial_last_shown_ts';
  static const _showEvery = 3;
  static const _minIntervalSecs = 300;

  InterstitialAd? _ad;

  void preload() {
    if (!isAdSupported) return;
    InterstitialAd.load(
      adUnitId: AdConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _ad!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _ad = null;
              preload();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              ad.dispose();
              _ad = null;
              preload();
            },
          );
        },
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  Future<void> onLancamentoSaved() async {
    if (!isAdSupported) return;
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_keyCount) ?? 0) + 1;
    await prefs.setInt(_keyCount, count);

    if (count % _showEvery != 0) return;

    final lastShown = prefs.getInt(_keyLastShown) ?? 0;
    final nowSecs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (nowSecs - lastShown < _minIntervalSecs) return;

    await prefs.setInt(_keyLastShown, nowSecs);
    _show();
  }

  void _show() {
    if (_ad == null) { preload(); return; }
    _ad!.show();
  }
}
