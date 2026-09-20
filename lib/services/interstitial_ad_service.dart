import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _testIdAndroid = 'ca-app-pub-3940256099942544/1033173712';
const _testIdIos = 'ca-app-pub-3940256099942544/4411468910';
const _prodIdAndroid = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
const _prodIdIos = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
const _prefKey = 'app_open_count';
const _showEveryN = 3;

String get _adUnitId {
  if (kDebugMode) {
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _testIdIos
        : _testIdAndroid;
  }
  return defaultTargetPlatform == TargetPlatform.iOS
      ? _prodIdIos
      : _prodIdAndroid;
}

class InterstitialAdService {
  InterstitialAd? _ad;

  Future<void> _load() async {
    await InterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  /// Call once at app startup. Increments the open counter and shows an
  /// interstitial every [_showEveryN] opens, skipped entirely for Pro users.
  Future<void> showIfEligible({required bool isPro}) async {
    if (isPro) return;
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_prefKey) ?? 0) + 1;
    await prefs.setInt(_prefKey, count);
    if (count % _showEveryN != 0) return;
    await _load();
    _ad?.show();
    _ad = null;
  }
}
