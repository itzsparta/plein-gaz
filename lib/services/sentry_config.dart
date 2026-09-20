// lib/services/sentry_config.dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app_logger.dart';

/// DSN Sentry du projet. **À renseigner** dans la console Sentry
/// (Settings → Projects → Client Keys).
///
/// Laisser vide désactive complètement Sentry — l'app tournera normalement
/// sans reporting. Pratique pour les builds dev / contributeurs externes.
const String kSentryDsn = '';

/// Initialise Sentry et lance l'app. Remplace `runApp(...)` dans `main()`.
///
/// - Si [kSentryDsn] est vide : pas d'init, appelle directement [appRunner].
/// - Sinon : wrap [appRunner] dans `SentryFlutter.init` pour capturer :
///   - Les exceptions non gérées du zone (FlutterError + isolate errors)
///   - Les logs `WARNING+` relayés depuis `appLog` (breadcrumbs)
///   - Les `SEVERE+` relayés comme exceptions capturées
Future<void> bootstrapWithSentry(FutureOr<void> Function() appRunner) async {
  if (kSentryDsn.isEmpty) {
    await appRunner();
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = kSentryDsn;
      options.tracesSampleRate = 0.1; // 10% des transactions
      options.sendDefaultPii = false;
      options.attachScreenshot = false;
      options.debug = false;
    },
    appRunner: () async {
      _bridgeAppLogToSentry();
      await appRunner();
    },
  );
}

/// Relaye les événements de `appLog` vers Sentry :
/// - `INFO / FINE` → breadcrumb info
/// - `WARNING`     → breadcrumb warning
/// - `SEVERE+`     → `Sentry.captureException` (ou message si pas d'error)
void _bridgeAppLogToSentry() {
  appLog.onRecord.listen((rec) {
    if (rec.level < Level.WARNING) {
      Sentry.addBreadcrumb(
        Breadcrumb(
          message: rec.message,
          level: SentryLevel.info,
          category: rec.loggerName,
          timestamp: rec.time,
        ),
      );
      return;
    }

    if (rec.level < Level.SEVERE) {
      Sentry.addBreadcrumb(
        Breadcrumb(
          message: rec.message,
          level: SentryLevel.warning,
          category: rec.loggerName,
          timestamp: rec.time,
        ),
      );
      return;
    }

    // SEVERE+ : capture comme exception.
    if (rec.error != null) {
      Sentry.captureException(
        rec.error,
        stackTrace: rec.stackTrace,
        hint: Hint.withMap({'message': rec.message}),
      );
    } else {
      Sentry.captureMessage(rec.message, level: SentryLevel.error);
    }
  });
}

/// Widget wrapper à placer autour de [MaterialApp] pour activer le routing
/// observer (transactions de navigation). Sans effet si Sentry est désactivé.
NavigatorObserver? sentryNavigatorObserver() =>
    kSentryDsn.isEmpty ? null : SentryNavigatorObserver();
