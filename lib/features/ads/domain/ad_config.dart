import 'package:flutter/foundation.dart';

/// AdMob configuration. Development always uses Google sample test IDs.
///
/// Never click live ads while testing. Replace [production*] values before a
/// Play Store release that serves real inventory.
abstract final class AdConfig {
  /// Google sample App ID (Android). Required in the AndroidManifest.
  static const androidTestApplicationId =
      'ca-app-pub-3940256099942544~3347511713';

  /// Google sample banner unit (Android / iOS shared sample).
  static const testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';

  /// Placeholder — set before shipping real ads.
  static const productionAndroidBannerAdUnitId =
      'ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY';

  /// When true, banners use [testBannerAdUnitId] regardless of build mode.
  /// Keep true until production unit IDs are configured and reviewed.
  static const forceTestAds = true;

  static String get bannerAdUnitId {
    if (forceTestAds || kDebugMode) {
      return testBannerAdUnitId;
    }
    return productionAndroidBannerAdUnitId;
  }
}
