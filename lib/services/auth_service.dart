import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signInAnonymously() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  static bool _googleInitialized = false;

  Future<User> signInWithGoogle() async {
    final signIn = GoogleSignIn.instance;
    if (!_googleInitialized) {
      // serverClientId omis : résolu automatiquement depuis
      // `default_web_client_id` (généré par google-services.json).
      await signIn.initialize();
      _googleInitialized = true;
    }
    final googleUser = await signIn.authenticate(scopeHint: const ['email']);
    final credential = GoogleAuthProvider.credential(
      idToken: googleUser.authentication.idToken,
    );
    return _linkOrSignIn(credential);
  }

  Future<User> signInWithApple() async {
    final apple = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final credential = OAuthProvider('apple.com').credential(
      idToken: apple.identityToken,
      accessToken: apple.authorizationCode,
    );
    return _linkOrSignIn(credential);
  }

  // Email / mot de passe
  Future<User> signInWithEmail(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user!;
  }

  Future<User> registerWithEmail(String email, String password) async {
    final user = _auth.currentUser;
    if (user != null && user.isAnonymous) {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );
      final result = await user.linkWithCredential(credential);
      return result.user!;
    }
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user!;
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  // Téléphone / SMS OTP
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    // Auto-retrieval (Android uniquement)
    void Function(PhoneAuthCredential)? onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        // Android: détection auto du code SMS
        if (onAutoVerified != null) {
          onAutoVerified(credential);
        } else {
          await _linkOrSignIn(credential);
        }
      },
      verificationFailed: (e) => onError(e.message ?? e.code),
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
      timeout: const Duration(seconds: 60),
    );
  }

  Future<User> verifyPhoneOtp(String verificationId, String smsCode) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _linkOrSignIn(credential);
  }

  Future<User> _linkOrSignIn(AuthCredential credential) async {
    final user = _auth.currentUser;
    if (user != null && user.isAnonymous) {
      try {
        final result = await user.linkWithCredential(credential);
        return result.user!;
      } on FirebaseAuthException catch (e) {
        // Compte déjà existant → on sign-in directement
        if (e.code == 'credential-already-in-use') {
          final result = await _auth.signInWithCredential(credential);
          return result.user!;
        }
        rethrow;
      }
    }
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }

  Future<void> signOut() => _auth.signOut();
}
