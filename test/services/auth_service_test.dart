import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/services/auth_service.dart';

void main() {
  group('AuthService', () {
    test('signInAnonymously crée un utilisateur anonyme', () async {
      final mockAuth = MockFirebaseAuth();
      final service = AuthService(auth: mockAuth);
      await service.signInAnonymously();
      expect(mockAuth.currentUser, isNotNull);
      expect(mockAuth.currentUser!.isAnonymous, isTrue);
    });

    test(
      'signInAnonymously ne crée pas de second user si déjà connecté',
      () async {
        final mockAuth = MockFirebaseAuth(signedIn: true);
        final service = AuthService(auth: mockAuth);
        final userBefore = mockAuth.currentUser;
        await service.signInAnonymously();
        expect(mockAuth.currentUser, equals(userBefore));
      },
    );
  });
}
