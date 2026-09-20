import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/services/interstitial_ad_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAd implements ShowableAd {
  int showCount = 0;
  int disposeCount = 0;

  @override
  Future<void> show() async => showCount++;

  @override
  void dispose() => disposeCount++;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  InterstitialAdService serviceWith(
    _FakeAd ad, {
    String id = 'ca-app-pub-1/2',
  }) => InterstitialAdService(loader: (_) async => ad, adUnitIdOverride: id);

  group('InterstitialAdService.showIfEligible', () {
    test('n affiche rien pour un utilisateur Pro', () async {
      final ad = _FakeAd();
      final shown = await serviceWith(ad).showIfEligible(isPro: true);
      expect(shown, isFalse);
      expect(ad.showCount, equals(0));
    });

    test('affiche une fois toutes les trois ouvertures', () async {
      final ad = _FakeAd();
      final service = serviceWith(ad);
      expect(await service.showIfEligible(isPro: false), isFalse); // 1re
      expect(await service.showIfEligible(isPro: false), isFalse); // 2e
      expect(await service.showIfEligible(isPro: false), isTrue); // 3e
      expect(ad.showCount, equals(1));
    });

    test('libere l annonce apres affichage', () async {
      final ad = _FakeAd();
      final service = serviceWith(ad);
      await service.showIfEligible(isPro: false);
      await service.showIfEligible(isPro: false);
      await service.showIfEligible(isPro: false);
      expect(ad.disposeCount, equals(1));
    });

    test('n affiche rien quand l identifiant AdMob est vide', () async {
      final ad = _FakeAd();
      final service = serviceWith(ad, id: '');
      await service.showIfEligible(isPro: false);
      await service.showIfEligible(isPro: false);
      final shown = await service.showIfEligible(isPro: false);
      expect(shown, isFalse);
      expect(ad.showCount, equals(0));
    });

    test('n affiche rien quand le chargement echoue', () async {
      final service = InterstitialAdService(
        loader: (_) async => null,
        adUnitIdOverride: 'ca-app-pub-1/2',
      );
      await service.showIfEligible(isPro: false);
      await service.showIfEligible(isPro: false);
      expect(await service.showIfEligible(isPro: false), isFalse);
    });

    test(
      'le compteur avance meme pour un utilisateur Pro passe en gratuit',
      () async {
        final ad = _FakeAd();
        final service = serviceWith(ad);
        await service.showIfEligible(isPro: true);
        await service.showIfEligible(isPro: true);
        expect(await service.showIfEligible(isPro: false), isFalse);
      },
    );
  });

  group('awaitAdLoad', () {
    test('resout avec l annonce quand elle arrive a temps', () async {
      final ad = _FakeAd();
      final result = await awaitAdLoad((onLoaded, onFailed) {
        onLoaded(ad);
      });
      expect(result, same(ad));
      expect(ad.disposeCount, equals(0));
    });

    test('resout a null quand le chargement echoue', () async {
      final result = await awaitAdLoad((onLoaded, onFailed) {
        onFailed();
      });
      expect(result, isNull);
    });

    test('libere l annonce arrivee apres le delai', () async {
      final ad = _FakeAd();
      void Function(ShowableAd)? lateOnLoaded;
      final result = await awaitAdLoad((onLoaded, onFailed) {
        lateOnLoaded = onLoaded;
      }, timeout: const Duration(milliseconds: 20));
      expect(result, isNull);
      lateOnLoaded!(ad);
      expect(ad.disposeCount, equals(1));
    });
  });
}
