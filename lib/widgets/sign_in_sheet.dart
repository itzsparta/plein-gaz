import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

enum _AuthMode { buttons, emailLogin, emailRegister, phone, phoneOtp }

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
  _AuthMode _mode = _AuthMode.buttons;
  bool _loading = false;
  String? _error;

  // Champs email/password
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _passwordVisible = false;

  // Champs phone
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  String? _verificationId;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('user-not-found') || msg.contains('wrong-password') ||
        msg.contains('invalid-credential')) {
      return 'Email ou mot de passe incorrect.';
    }
    if (msg.contains('email-already-in-use')) {
      return 'Cet email est déjà utilisé. Connecte-toi plutôt.';
    }
    if (msg.contains('weak-password')) return 'Mot de passe trop faible (min 6 caractères).';
    if (msg.contains('invalid-email')) return 'Adresse email invalide.';
    if (msg.contains('too-many-requests')) return 'Trop de tentatives. Réessaie plus tard.';
    if (msg.contains('network-request-failed')) return 'Pas de connexion réseau.';
    if (msg.contains('10:') || msg.contains('DEVELOPER_ERROR')) {
      return 'Connexion Google indisponible (configuration). Réessaie plus tard.';
    }
    if (msg.contains('sign_in_failed') || msg.contains('PlatformException')) {
      return 'Connexion Google échouée. Vérifie ta connexion internet.';
    }
    return msg;
  }

  void _reset({_AuthMode mode = _AuthMode.buttons}) {
    setState(() {
      _mode = mode;
      _error = null;
      _loading = false;
    });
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
          // Titre + bouton retour
          Row(
            children: [
              if (_mode != _AuthMode.buttons)
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _reset(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                const SizedBox(width: 0),
              Expanded(
                child: Text(
                  _modeTitle(isAnonymous),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Contenu selon le mode
          if (!isAnonymous)
            _buildConnectedState(user)
          else if (_mode == _AuthMode.buttons)
            _buildButtons(platform)
          else if (_mode == _AuthMode.emailLogin || _mode == _AuthMode.emailRegister)
            _buildEmailForm()
          else if (_mode == _AuthMode.phone)
            _buildPhoneForm()
          else if (_mode == _AuthMode.phoneOtp)
            _buildOtpForm(),
        ],
      ),
    );
  }

  String _modeTitle(bool isAnonymous) {
    if (!isAnonymous) return 'Compte connecté';
    return switch (_mode) {
      _AuthMode.emailLogin => 'Connexion par email',
      _AuthMode.emailRegister => 'Créer un compte',
      _AuthMode.phone => 'Connexion par SMS',
      _AuthMode.phoneOtp => 'Code de vérification',
      _ => 'Se connecter',
    };
  }

  Widget _buildConnectedState(dynamic user) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                : () => _run(() => ref.read(authServiceProvider).signOut()),
            child: const Text('Se déconnecter'),
          ),
        ],
      );

  Widget _buildButtons(TargetPlatform platform) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lie ton compte pour récupérer tes données sur un autre appareil.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          if (_error != null)
            _errorBanner(),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            // Google
            FilledButton.icon(
              onPressed: () => _run(
                  () => ref.read(authServiceProvider).signInWithGoogle()),
              icon: const Icon(Icons.account_circle_outlined),
              label: const Text('Continuer avec Google'),
            ),
            // Apple (iOS/macOS uniquement)
            if (platform == TargetPlatform.iOS ||
                platform == TargetPlatform.macOS) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.black),
                onPressed: () => _run(
                    () => ref.read(authServiceProvider).signInWithApple()),
                icon: const Icon(Icons.apple),
                label: const Text('Continuer avec Apple'),
              ),
            ],
            const SizedBox(height: 10),
            // Email
            OutlinedButton.icon(
              onPressed: () => _reset(mode: _AuthMode.emailLogin),
              icon: const Icon(Icons.email_outlined),
              label: const Text('Continuer avec Email'),
            ),
            const SizedBox(height: 10),
            // Téléphone
            OutlinedButton.icon(
              onPressed: () => _reset(mode: _AuthMode.phone),
              icon: const Icon(Icons.phone_outlined),
              label: const Text('Continuer avec Téléphone'),
            ),
          ],
        ],
      );

  Widget _buildEmailForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) _errorBanner(),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordCtrl,
            obscureText: !_passwordVisible,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitEmail(),
            decoration: InputDecoration(
              labelText: 'Mot de passe',
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_passwordVisible
                    ? Icons.visibility_off
                    : Icons.visibility),
                onPressed: () =>
                    setState(() => _passwordVisible = !_passwordVisible),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton(
              onPressed: _submitEmail,
              child: Text(_mode == _AuthMode.emailLogin
                  ? 'Se connecter'
                  : 'Créer le compte'),
            ),
            const SizedBox(height: 8),
            if (_mode == _AuthMode.emailLogin) ...[
              TextButton(
                onPressed: _sendResetEmail,
                child: const Text('Mot de passe oublié ?'),
              ),
              TextButton(
                onPressed: () => _reset(mode: _AuthMode.emailRegister),
                child: const Text('Pas encore de compte ? S\'inscrire'),
              ),
            ] else
              TextButton(
                onPressed: () => _reset(mode: _AuthMode.emailLogin),
                child: const Text('Déjà un compte ? Se connecter'),
              ),
          ],
        ],
      );

  void _submitEmail() {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) return;
    final svc = ref.read(authServiceProvider);
    _run(() => _mode == _AuthMode.emailLogin
        ? svc.signInWithEmail(email, password)
        : svc.registerWithEmail(email, password));
  }

  Future<void> _sendResetEmail() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Saisis ton email pour réinitialiser.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ref.read(authServiceProvider).resetPassword(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email de réinitialisation envoyé !')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildPhoneForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Format international : +33 6 12 34 56 78',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (_error != null) _errorBanner(),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _sendSms(),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d\+\s\-]'))],
            decoration: const InputDecoration(
              labelText: 'Numéro de téléphone',
              prefixIcon: Icon(Icons.phone_outlined),
              hintText: '+33 6 12 34 56 78',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton(
              onPressed: _sendSms,
              child: const Text('Envoyer le code SMS'),
            ),
        ],
      );

  Future<void> _sendSms() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) return;
    setState(() { _loading = true; _error = null; });
    await ref.read(authServiceProvider).sendPhoneOtp(
      phoneNumber: phone,
      onCodeSent: (verificationId) {
        if (mounted) {
          setState(() {
            _verificationId = verificationId;
            _mode = _AuthMode.phoneOtp;
            _loading = false;
          });
        }
      },
      onError: (err) {
        if (mounted) setState(() { _error = err; _loading = false; });
      },
      onAutoVerified: (credential) async {
        // Android : code détecté automatiquement
        try {
          await ref.read(authServiceProvider).verifyPhoneOtp(
            credential.verificationId!,
            credential.smsCode!,
          );
          if (mounted) Navigator.of(context).pop();
        } catch (e) {
          if (mounted) setState(() { _error = _friendlyError(e); _loading = false; });
        }
      },
    );
  }

  Widget _buildOtpForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Code envoyé au ${_phoneCtrl.text}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (_error != null) _errorBanner(),
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _verifyOtp(),
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Code à 6 chiffres',
              prefixIcon: Icon(Icons.sms_outlined),
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton(
              onPressed: _verifyOtp,
              child: const Text('Vérifier'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _reset(mode: _AuthMode.phone),
              child: const Text('Renvoyer un code'),
            ),
          ],
        ],
      );

  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6 || _verificationId == null) return;
    _run(() => ref
        .read(authServiceProvider)
        .verifyPhoneOtp(_verificationId!, otp));
  }

  Widget _errorBanner() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          _error!,
          style: const TextStyle(color: Colors.red, fontSize: 13),
        ),
      );
}
