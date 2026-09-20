import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/services/secrets.dart';
import 'package:pleingaz/services/sentry_config.dart';

void main() {
  group('bootstrapWithSentry', () {
    test('exécute toujours appRunner, DSN vide ou non', () async {
      var ran = false;
      await bootstrapWithSentry(() => ran = true);
      expect(ran, isTrue);
    });

    test('kSentryDsn provient de Secrets', () {
      expect(kSentryDsn, equals(Secrets.sentryDsn));
    });
  });
}
