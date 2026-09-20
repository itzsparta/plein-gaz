import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/app_logger.dart';
import 'auth_provider.dart';
import 'pro_status_provider.dart';

const _authTimeout = Duration(seconds: 10);
const _purchasesTimeout = Duration(seconds: 8);

/// Initialisations réseau différées : elles tournaient auparavant dans `main()`
/// avant `runApp`, ce qui pouvait retenir la première frame une vingtaine de
/// secondes sur un réseau dégradé.
///
/// Ne relance jamais : un échec laisse l'app utilisable, sans compte et sans
/// statut Pro.
final appBootstrapProvider = FutureProvider<void>((ref) async {
  final authService = ref.watch(authServiceProvider);
  try {
    await authService.signInAnonymously().timeout(_authTimeout);
  } catch (e, st) {
    appLog.warning('Connexion anonyme indisponible', e, st);
  }

  try {
    await ref
        .watch(purchaseServiceProvider)
        .configure(authService.currentUser?.uid)
        .timeout(_purchasesTimeout);
  } catch (e, st) {
    appLog.warning('Configuration RevenueCat indisponible', e, st);
  }

  try {
    await MobileAds.instance.initialize();
  } catch (e, st) {
    appLog.warning('Initialisation AdMob indisponible', e, st);
  }
});
