import 'package:flutter/foundation.dart';

/// AdMob unit ids for this app.
///
/// Real ids arrive as --dart-define at build time. With none set, the placement is
/// OFF: an empty id means no ad request, and no test unit is ever substituted,
/// because a shipped test creative earns nothing and looks unbranded.
///
/// This file is the proof home: the only place in the app allowed to carry Google's
/// public test units, and only behind [proofMode].
class AdConfig {
  const AdConfig._();

  static const _bannerAndroid = String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const _bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');

  /// Proof builds (ADMOB_PROOF=true) may serve Google's public test units so the ad
  /// path can be proven end to end. Both terms are compile-time constants, so a
  /// release build cannot take this branch: it is compiled out.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  static String get bannerUnitId {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final real = ios ? _bannerIos : _bannerAndroid;
    if (real.isNotEmpty) return real;
    if (!proofMode) return '';
    return ios
        ? 'ca-app-pub-3940256099942544/2934735716'
        : 'ca-app-pub-3940256099942544/6300978111';
  }
}
