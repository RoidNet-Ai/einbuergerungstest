import 'package:flutter/foundation.dart';

/// Central app configuration. Secrets are not committed: keys come from
/// --dart-define at build time (empty means the feature stays off).
class AppConfig {
  const AppConfig._();

  static const entitlement = 'pro';

  /// Product ids to create in the stores and attach in RevenueCat.
  static const productIds = [
    'com.roidnet.einbuergerungstest.pro_month',
    'com.roidnet.einbuergerungstest.pro_lifetime',
  ];

  static const _rcAndroid = String.fromEnvironment('RC_ANDROID_KEY');
  static const _rcIos = String.fromEnvironment('RC_IOS_KEY');

  static String get revenueCatKey =>
      defaultTargetPlatform == TargetPlatform.iOS ? _rcIos : _rcAndroid;

  // Ads: Google's public test units in debug; release needs real ids via
  // --dart-define, otherwise no ads are requested.
  static const _bannerAndroid = String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const _bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');

  static String get bannerUnitId {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (kDebugMode) {
      return ios
          ? 'ca-app-pub-3940256099942544/2934735716'
          : 'ca-app-pub-3940256099942544/6300978111';
    }
    return ios ? _bannerIos : _bannerAndroid;
  }
}
