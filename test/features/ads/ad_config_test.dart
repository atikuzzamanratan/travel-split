import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/features/ads/domain/ad_config.dart';

void main() {
  test('forceTestAds keeps Google sample banner unit', () {
    expect(AdConfig.forceTestAds, isTrue);
    expect(AdConfig.bannerAdUnitId, AdConfig.testBannerAdUnitId);
    expect(AdConfig.bannerAdUnitId, startsWith('ca-app-pub-3940256099942544/'));
  });
}
