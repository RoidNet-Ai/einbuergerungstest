import 'package:flutter/foundation.dart';

import 'core/config/ad_config.dart';

/// Central app configuration. Secrets are not committed: keys come from
/// --dart-define at build time (empty means the feature stays off).
class AppConfig {
  const AppConfig._();

  static const entitlement = 'pro';

  static const supportEmail = 'info@roidnet.com';
  static const developerUrl =
      'https://roidnet.com/?utm_source=einbuergerungstest&utm_medium=app&utm_campaign=settings';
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

  /// The banner placement, from lib/core/config/ad_config.dart: a real id when the
  /// build has one, otherwise empty and the placement is off.
  static String get bannerUnitId => AdConfig.bannerUnitId;
}
