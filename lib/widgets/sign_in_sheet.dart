import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class SignInSheet extends ConsumerStatefulWidget {
  const SignInSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => const SignInSheet(),
      );

  @override
  ConsumerState<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends ConsumerState<SignInSheet> {
  bool _loading = false;
  String? _error;

  Future<void> _signIn(Future<void> Function() action) async {
    setState(() { _loading = true; _error = null; });
    try {
      await action();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final isAnonymous = user == null || user.isAnonymous;
    final platform = Theme.of(context).platform;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isAnonymous ? 'Se connecter' : 'Compte connecté',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          if (!isAnonymous) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: Text(user.displayName ?? user.email ?? 'Compte lié'),
              subtitle: const Text('Tes données sont synchronisées'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _loading
                  ? null
                  : () => _signIn(
                      () => ref.read(authServiceProvider).signOut()),
              child: const Text('Se déconnecter'),
            ),
          ] else ...[
            Text(
              'Lie ton compte pour récupérer tes données sur un autre appareil.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton.icon(
                onPressed: () => _signIn(
                    () => ref.read(authServiceProvider).signInWithGoogle()),
                icon: const Icon(Icons.account_circle_outlined),
                label: const Text('Continuer avec Google'),
              ),
              if (platform == TargetPlatform.iOS ||
                  platform == TargetPlatform.macOS) ...[
                const SizedBox(height: 10),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.black),
                  onPressed: () => _signIn(
                      () => ref.read(authServiceProvider).signInWithApple()),
                  icon: const Icon(Icons.apple),
                  label: const Text('Continuer avec Apple'),
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
