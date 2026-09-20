import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';
import '../services/sync_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>(
  (_) => PurchaseService(),
);

/// DEBUG-ONLY: force le statut Pro pour tester le premium sans achat réel.
/// Inactif en release (toggle masqué). Mettre à `true` simule un achat Pro.
class DebugProOverride extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final debugProOverrideProvider =
    NotifierProvider<DebugProOverride, bool>(DebugProOverride.new);

final proStatusProvider = StreamProvider<bool>((ref) {
  // En debug, si l'override est actif, court-circuite RevenueCat.
  if (kDebugMode && ref.watch(debugProOverrideProvider)) {
    return Stream<bool>.value(true);
  }
  return ref.watch(purchaseServiceProvider).proStatusStream;
});

final syncServiceProvider = Provider<SyncService>(
  (_) => SyncService(),
);
