import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:travelsplit/features/ads/domain/ad_config.dart';
import 'package:travelsplit/features/ads/presentation/ads_providers.dart';

/// Restrained adaptive banner. Hides itself if ads fail or SDK is unavailable.
class AdaptiveBannerAd extends ConsumerStatefulWidget {
  const AdaptiveBannerAd({super.key});

  @override
  ConsumerState<AdaptiveBannerAd> createState() => _AdaptiveBannerAdState();
}

class _AdaptiveBannerAdState extends ConsumerState<AdaptiveBannerAd> {
  BannerAd? _banner;
  var _loaded = false;
  var _loadAttempted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoad();
  }

  void _maybeLoad() {
    final enabled = ref.read(adsEnabledProvider);
    final ready = ref.read(adsSdkReadyProvider);
    if (enabled && ready && !_loadAttempted) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    if (_loadAttempted) return;
    _loadAttempted = true;

    final width = MediaQuery.sizeOf(context).width.truncate();
    AdSize size;
    try {
      size =
          await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width) ??
          AdSize.banner;
    } on Object {
      size = AdSize.banner;
    }

    if (!mounted) return;

    final banner = BannerAd(
      size: size,
      adUnitId: AdConfig.bannerAdUnitId,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _banner = null;
            _loaded = false;
          });
        },
      ),
      request: const AdRequest(),
    );

    _banner = banner;
    try {
      await banner.load();
    } on Object {
      banner.dispose();
      if (!mounted) return;
      setState(() {
        _banner = null;
        _loaded = false;
      });
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(adsEnabledProvider);
    if (!enabled) {
      return const SizedBox.shrink();
    }

    ref.listen<bool>(adsSdkReadyProvider, (previous, next) {
      if (next) {
        _maybeLoad();
      }
    });

    final banner = _banner;
    if (!_loaded || banner == null) {
      return const SizedBox.shrink();
    }

    // Parent shell applies bottom SafeArea; do not pad again here.
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: SizedBox(
        width: banner.size.width.toDouble(),
        height: banner.size.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}
