import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'secrets.dart';

const _testIdAndroid = 'ca-app-pub-3940256099942544/1033173712';
const _testIdIos = 'ca-app-pub-3940256099942544/4411468910';
const _prefKey = 'app_open_count';
const _showEveryN = 3;
const _loadTimeout = Duration(seconds: 8);

/// Annonce affichable. Abstraction du type concret du plugin, qui n'est ni
/// instanciable ni simulable en test.
abstract class ShowableAd {
  Future<void> show();
  void dispose();
}

/// Charge une annonce pour [adUnitId]. Renvoie `null` si le chargement
/// échoue ou expire.
typedef AdLoader = Future<ShowableAd?> Function(String adUnitId);

class _RealAd implements ShowableAd {
  _RealAd(this._ad);
  final InterstitialAd _ad;

  @override
  Future<void> show() => _ad.show();

  @override
  void dispose() => _ad.dispose();
}

String get _defaultAdUnitId {
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  if (kDebugMode) return isIos ? _testIdIos : _testIdAndroid;
  return isIos
      ? Secrets.admobInterstitialIos
      : Secrets.admobInterstitialAndroid;
}

/// Orchestration du chargement, isolée de l'appel plugin pour être testable.
///
/// [register] branche les deux callbacks du SDK. L'orchestrateur garantit
/// qu'une annonce arrivée après l'expiration du délai est libérée plutôt
/// que laissée en fuite : `timeout` ne détache que l'appelant, le callback
/// du SDK continue de se déclencher.
@visibleForTesting
Future<ShowableAd?> awaitAdLoad(
  void Function(void Function(ShowableAd) onLoaded, void Function() onFailed)
  register, {
  Duration timeout = _loadTimeout,
}) {
  final completer = Completer<ShowableAd?>();
  var timedOut = false;
  register(
    (ad) {
      if (timedOut) {
        ad.dispose();
        return;
      }
      if (!completer.isCompleted) completer.complete(ad);
    },
    () {
      if (!completer.isCompleted) completer.complete(null);
    },
  );
  return completer.future.timeout(
    timeout,
    onTimeout: () {
      timedOut = true;
      return null;
    },
  );
}

Future<ShowableAd?> _defaultLoader(String adUnitId) =>
    awaitAdLoad((onLoaded, onFailed) {
      InterstitialAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => onLoaded(_RealAd(ad)),
          onAdFailedToLoad: (_) => onFailed(),
        ),
      );
    });

class InterstitialAdService {
  InterstitialAdService({AdLoader? loader, String? adUnitIdOverride})
    : _loader = loader ?? _defaultLoader,
      _adUnitIdOverride = adUnitIdOverride;

  final AdLoader _loader;
  final String? _adUnitIdOverride;

  String get _adUnitId => _adUnitIdOverride ?? _defaultAdUnitId;

  /// À appeler une fois au démarrage. Incrémente le compteur d'ouvertures et
  /// affiche un interstitiel toutes les [_showEveryN] ouvertures. Ignoré pour
  /// les utilisateurs Pro — leur compteur n'avance pas, pour qu'un passage en
  /// gratuit ne déclenche pas une pub immédiate.
  ///
  /// Renvoie `true` si une annonce a effectivement été affichée.
  Future<bool> showIfEligible({required bool isPro}) async {
    if (isPro) return false;

    final adUnitId = _adUnitId;
    if (adUnitId.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_prefKey) ?? 0) + 1;
    await prefs.setInt(_prefKey, count);
    if (count % _showEveryN != 0) return false;

    final ad = await _loader(adUnitId);
    if (ad == null) return false;

    try {
      await ad.show();
    } finally {
      ad.dispose();
    }
    return true;
  }
}
