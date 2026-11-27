import 'package:flutter/foundation.dart';

/// Central app configuration. Secrets are not committed: keys come from
/// --dart-define at build time (empty means the feature stays off).
class AppConfig {
  const AppConfig._();

  static const entitlement = 'pro';

  static const supportEmail = 'info@roidnet.com';
  static const developerUrl = 'https://roidnet.com/?utm_source=einbuergerungstest&utm_medium=app&utm_campaign=settings';
  static const playUrl =
      'https://play.google.com/store/apps/details?id=com.roidnet.einbuergerungstest&utm_source=app&utm_medium=share&utm_campaign=settings';

  /// Product ids to create in the stores and attach in RevenueCat.
  static const productIds = [
    'com.roidnet.einbuergerungstest.pass_1week',
    'com.roidnet.einbuergerungstest.pass_1month',
    'com.roidnet.einbuergerungstest.pro_lifetime',
    'com.roidnet.einbuergerungstest.pro_lifetime_welcome',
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
