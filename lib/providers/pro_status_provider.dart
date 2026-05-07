import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/purchase_service.dart';
import '../services/sync_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>(
  (_) => PurchaseService(),
);

final proStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(purchaseServiceProvider).proStatusStream;
});

final syncServiceProvider = Provider<SyncService>(
  (_) => SyncService(),
);
