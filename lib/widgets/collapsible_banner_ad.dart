// lib/widgets/collapsible_banner_ad.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../providers/pro_status_provider.dart';

const _testIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
const _testIdIos = 'ca-app-pub-3940256099942544/2934735716';
const _prodIdAndroid = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';
const _prodIdIos = 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX';

class CollapsibleBannerAd extends ConsumerStatefulWidget {
  const CollapsibleBannerAd({super.key});

  @override
  ConsumerState<CollapsibleBannerAd> createState() =>
      _CollapsibleBannerAdState();
}

class _CollapsibleBannerAdState extends ConsumerState<CollapsibleBannerAd> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _collapsed = false;

  String get _adUnitId {
    if (kDebugMode) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? _testIdIos
          : _testIdAndroid;
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? _prodIdIos
        : _prodIdAndroid;
  }

  @override
  void initState() {
    super.initState();
    _ad = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(proStatusProvider).value ?? false;
    if (isPro || !_loaded || _ad == null) return const SizedBox.shrink();

    if (_collapsed) {
      return GestureDetector(
        onTap: () => setState(() => _collapsed = false),
        child: Container(
          height: 24,
          color: Colors.grey.shade200,
          child: const Center(child: Icon(Icons.expand_less, size: 16)),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => setState(() => _collapsed = true),
          child: Container(
            color: Colors.grey.shade200,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [Icon(Icons.expand_more, size: 16)],
            ),
          ),
        ),
        SizedBox(
          width: _ad!.size.width.toDouble(),
          height: _ad!.size.height.toDouble(),
          child: AdWidget(ad: _ad!),
        ),
      ],
    );
  }
}
