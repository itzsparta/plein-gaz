import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stream les changements d'état réseau. `true` = online.
final connectivityProvider = StreamProvider<bool>((ref) {
  final conn = Connectivity();
  return conn.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );
});

/// Snapshot synchrone (true par défaut le temps du premier événement).
final isOnlineProvider = Provider<bool>((ref) {
  final state = ref.watch(connectivityProvider);
  return state.maybeWhen(data: (v) => v, orElse: () => true);
});
