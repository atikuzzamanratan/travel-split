import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// When false, banner widgets stay hidden (used in widget tests).
final adsEnabledProvider = Provider<bool>((ref) => true);

final adsSdkReadyProvider = NotifierProvider<AdsSdkReadyController, bool>(
  AdsSdkReadyController.new,
);

final class AdsSdkReadyController extends Notifier<bool> {
  @override
  bool build() => false;

  void markReady() => state = true;

  void markUnavailable() => state = false;
}

/// Soft-init Mobile Ads. Failures must not block the app.
Future<void> initializeMobileAds(ProviderContainer container) async {
  if (!container.read(adsEnabledProvider)) {
    container.read(adsSdkReadyProvider.notifier).markUnavailable();
    return;
  }
  try {
    await MobileAds.instance.initialize();
    container.read(adsSdkReadyProvider.notifier).markReady();
  } on Object {
    container.read(adsSdkReadyProvider.notifier).markUnavailable();
  }
}
