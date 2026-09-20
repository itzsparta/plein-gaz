import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/services/sentry_config.dart';

void main() {
  group('bootstrapWithSentry', () {
    test('exécute toujours appRunner, DSN vide ou non', () async {
      var ran = false;
      await bootstrapWithSentry(() => ran = true);
      expect(ran, isTrue);
    });

    test('kSentryDsn n est pas une valeur codee en dur', () {
      final source = File('lib/services/sentry_config.dart').readAsStringSync();
      final match = RegExp(
        r'const\s+String\s+kSentryDsn\s*=\s*([^;]+);',
      ).firstMatch(source);
      expect(
        match,
        isNotNull,
        reason: 'la declaration de kSentryDsn doit rester reperable',
      );
      final assigned = match!.group(1)!.replaceAll(RegExp(r'\s+'), ' ').trim();
      expect(
        assigned,
        equals('Secrets.sentryDsn'),
        reason:
            'le DSN doit venir de Secrets : une regression vers une chaine '
            'codee en dur desactiverait silencieusement Sentry, ce que ce '
            'test existe pour empecher',
      );
    });
  });
}
