import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../providers/auth_provider.dart';
import '../providers/pro_status_provider.dart';

class PaywallSheet extends ConsumerStatefulWidget {
  const PaywallSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const PaywallSheet(),
    );
  }

  @override
  ConsumerState<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends ConsumerState<PaywallSheet> {
  Offerings? _offerings;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    if (mounted) setState(() => _loading = true);
    try {
      final offerings = await ref.read(purchaseServiceProvider).getOfferings();
      if (mounted) setState(() => _offerings = offerings);
    } catch (e) {
      if (mounted) setState(() => _error = 'Impossible de charger les offres : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _subscribe(Package package) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final authService = ref.read(authServiceProvider);
      if (authService.currentUser?.isAnonymous == true) {
        final platform = Theme.of(context).platform;
        if (platform == TargetPlatform.iOS ||
            platform == TargetPlatform.macOS) {
          await authService.signInWithApple();
        } else {
          await authService.signInWithGoogle();
        }
        final uid = authService.currentUser!.uid;
        await ref.read(purchaseServiceProvider).logIn(uid);
        await ref.read(syncServiceProvider).syncAll(uid);
      }
      await ref.read(purchaseServiceProvider).purchase(package);
      if (mounted) Navigator.of(context).pop();
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      // L'utilisateur a fermé la feuille de paiement : pas une erreur.
      if (code == PurchasesErrorCode.purchaseCancelledError) return;
      if (mounted) setState(() => _error = _messageFor(code));
    } catch (e) {
      if (mounted) setState(() => _error = 'Achat échoué : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _messageFor(PurchasesErrorCode code) {
    switch (code) {
      case PurchasesErrorCode.networkError:
        return 'Pas de connexion. Réessaie plus tard.';
      case PurchasesErrorCode.paymentPendingError:
        return 'Paiement en attente de validation.';
      case PurchasesErrorCode.productAlreadyPurchasedError:
        return 'Déjà abonné. Utilise « Restaurer mes achats ».';
      case PurchasesErrorCode.purchaseNotAllowedError:
        return 'Achats non autorisés sur cet appareil.';
      case PurchasesErrorCode.storeProblemError:
        return 'Problème avec le store. Réessaie plus tard.';
      default:
        return 'Achat impossible. Réessaie plus tard.';
    }
  }

  Future<void> _restore() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final info = await ref.read(purchaseServiceProvider).restorePurchases();
      final restored = info.entitlements.active.containsKey('pro');
      if (!mounted) return;
      if (restored) {
        Navigator.of(context).pop();
      } else {
        setState(() => _error = 'Aucun achat à restaurer.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Restauration échouée : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _offerings?.current;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Plein Gaz Pro',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          ...[
            (Icons.directions_car, 'Multi-véhicules illimité'),
            (Icons.file_download, 'Export CSV & PDF des trajets'),
            (Icons.cloud, 'Sync multi-appareils'),
            (Icons.route, 'Trip Planner'),
            (Icons.block, 'Sans publicité'),
          ].map(
            (f) => ListTile(
              leading: Icon(f.$1),
              title: Text(f.$2),
              dense: true,
            ),
          ),
          const SizedBox(height: 8),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            )
          else if (current != null) ...[
            if (current.monthly != null)
              _SubscribeButton(
                label:
                    '${current.monthly!.storeProduct.priceString} / mois',
                onTap: () => _subscribe(current.monthly!),
              ),
            const SizedBox(height: 8),
            if (current.annual != null)
              _SubscribeButton(
                label: '${current.annual!.storeProduct.priceString} / an',
                onTap: () => _subscribe(current.annual!),
              ),
          ] else
            const Text('Offres temporairement indisponibles'),
          TextButton(
            onPressed: _loading ? null : _restore,
            child: const Text('Restaurer mes achats'),
          ),
        ],
      ),
    );
  }
}

class _SubscribeButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SubscribeButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: onTap, child: Text(label)),
      );
}
