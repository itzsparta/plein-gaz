// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app_theme.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'pages/stations_page.dart';
import 'providers/pro_status_provider.dart';
import 'providers/user_profile_provider.dart';
import 'services/app_logger.dart';
import 'services/auth_service.dart';
import 'services/purchase_service.dart';
import 'services/sentry_config.dart';
import 'widgets/offline_banner.dart';

const Locale _fallbackLocale = Locale('fr');

Locale resolveAppLocale(Locale? locale) {
  if (locale == null) return _fallbackLocale;
  for (final supported in AppL10n.supportedLocales) {
    if (supported.languageCode == locale.languageCode) {
      return supported;
    }
  }
  return _fallbackLocale;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await MobileAds.instance.initialize();
  final authService = AuthService();
  try {
    await authService.signInAnonymously().timeout(const Duration(seconds: 10));
  } catch (_) {
    // Firebase Auth inaccessible — l'app tourne sans compte
  }
  setupAppLogger();

  final uid = authService.currentUser?.uid;
  final purchaseService = PurchaseService();
  try {
    await purchaseService.configure(uid).timeout(const Duration(seconds: 8));
  } catch (_) {
    // RevenueCat inaccessible — isPro = false
  }

  await bootstrapWithSentry(() {
    runApp(
      ProviderScope(
        overrides: [
          purchaseServiceProvider.overrideWithValue(purchaseService),
        ],
        child: const CarbuSimulApp(),
      ),
    );
  });
}

class CarbuSimulApp extends ConsumerWidget {
  const CarbuSimulApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppL10n.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      localizationsDelegates: const [
        AppL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppL10n.supportedLocales,
      localeResolutionCallback: (locale, _) => resolveAppLocale(locale),
      builder: (context, child) =>
          OfflineBannerOverlay(child: child ?? const SizedBox.shrink()),
      home: const StationsPage(),
    );
  }
}
