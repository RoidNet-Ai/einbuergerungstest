import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

/// "pro" entitlement (RevenueCat). Offerings are fetched dynamically, so
/// product ids and prices can be changed in the dashboards later.
class Pro extends ChangeNotifier {
  Pro(this._prefs)
      : _passExpiry = _prefs.getInt('passExpiry') ?? 0,
        _durable = _prefs.getBool('proDurable') ?? false {
    _isPro = _durable || _passExpiry > DateTime.now().millisecondsSinceEpoch;
  }

  /// Inert instance for tests: never touches the network.
  Pro.disabled(this._prefs)
      : _isPro = false,
        _disabled = true,
        _passExpiry = 0,
        _durable = false;

  final SharedPreferences _prefs;
  bool _isPro = false;
  int _passExpiry;
  bool _durable;
  bool _disabled = false;
  bool _ready = false;

  bool get isPro => _isPro;
  bool get adsEnabled => !_disabled;
  bool get billingAvailable => _ready;

  Future<void> init() async {
    if (_disabled || AppConfig.revenueCatKey.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(AppConfig.revenueCatKey));
      _ready = true;
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Purchases init failed: $e');
    }
  }

  /// Days of access per pass product (suffix of the product id). Passes are
  /// non-renewing: iOS non-renewing subscriptions carry no duration and
  /// RevenueCat never expires them, so expiry is computed here from the
  /// purchase date: purchase date + pass days.
  static int? passDays(String productId) {
    final id = productId.split(':').first;
    if (id.endsWith('pass_1day')) return 1;
    if (id.endsWith('pass_1week')) return 7;
    if (id.endsWith('pass_1month')) return 30;
    return null;
  }

  /// Latest pass expiry in ms since epoch (0 = none). Pure, for tests.
  static int passExpiryMs(Iterable<(String, DateTime)> purchases) {
    var best = 0;
    for (final (id, at) in purchases) {
      final d = passDays(id);
      if (d == null) continue;
      final e = at.add(Duration(days: d)).millisecondsSinceEpoch;
      if (e > best) best = e;
    }
    return best;
  }

  void _apply(CustomerInfo info) {
    // Passes: purchase date + days, kept locally (survives offline).
    final tx = <(String, DateTime)>[];
    for (final t in info.nonSubscriptionTransactions) {
      final at = DateTime.tryParse(t.purchaseDate);
      if (at != null) tx.add((t.productIdentifier, at));
    }
    final stored = _prefs.getInt('passExpiry') ?? 0;
    final fresh = passExpiryMs(tx);
    if (fresh > stored) {
      _passExpiry = fresh;
      _prefs.setInt('passExpiry', fresh);
    }
    // Entitlement counts only when it comes from a product that is not a
    // pass (lifetime, or a subscription added later).
    final ent = info.entitlements.active[AppConfig.entitlement];
    final entPro = ent != null && passDays(ent.productIdentifier) == null;
    final life = tx.any((t) => t.$1.endsWith('pro_lifetime'));
    _durable = entPro || life;
    _prefs.setBool('proDurable', _durable);
    _refresh();
  }

  /// Re-evaluate time-based expiry (call on app resume).
  void refresh() => _refresh();

  void _refresh() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final active = _durable || _passExpiry > now;
    if (active != _isPro) {
      _isPro = active;
      _prefs.setBool('pro', active);
      notifyListeners();
    }
  }

  /// When the current pass ends, or null (no pass / lifetime).
  DateTime? get passEndsAt => !_durable && _passExpiry > DateTime.now().millisecondsSinceEpoch
      ? DateTime.fromMillisecondsSinceEpoch(_passExpiry)
      : null;

  /// [id] null = current offering; 'welcome' = one-time welcome offer
  /// (an offering with that identifier in RevenueCat; absent = no offer).
  Future<Offering?> offering([String? id]) async {
    if (!_ready) return null;
    try {
      final o = await Purchases.getOfferings();
      return id == null ? o.current : o.getOffering(id);
    } catch (e) {
      debugPrint('Offerings failed: $e');
      return null;
    }
  }

  /// Returns null on success, or an error text.
  Future<String?> buy(Package p) async {
    try {
      final r = await Purchases.purchase(PurchaseParams.package(p));
      _apply(r.customerInfo);
      return null;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) return null;
      return e.message ?? 'Error';
    }
  }

  Future<String?> restore() async {
    try {
      _apply(await Purchases.restorePurchases());
      return null;
    } on PlatformException catch (e) {
      return e.message ?? 'Error';
    }
  }
}

/// Ads: UMP consent first, nothing is requested for Pro users or when no
/// ad unit is configured.
class Ads {
  static bool _started = false;
  static bool ready = false;

  static Future<void> init(Pro pro) async {
    if (_started || pro.isPro || AppConfig.bannerUnitId.isEmpty) return;
    _started = true;
    try {
      await _start();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }

  static Future<void> _start() async {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        done.complete();
      },
      (_) => done.complete(),
    );
    await done.future;
    if (await ConsentInformation.instance.canRequestAds()) {
      await MobileAds.instance.initialize();
      ready = true;
    }
  }
}

/// Collapses to nothing while loading, on failure and for Pro users.
class AdBanner extends StatefulWidget {
  const AdBanner(this.pro, {super.key});
  final Pro pro;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    widget.pro.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _changed() {
    if (widget.pro.isPro) {
      _ad?.dispose();
      _ad = null;
      _loaded = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    if (widget.pro.isPro || !widget.pro.adsEnabled) return;
    await Ads.init(widget.pro);
    if (!Ads.ready || !mounted || widget.pro.isPro) return;
    final w = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w);
    if (size == null) return;
    _ad = BannerAd(
      adUnitId: AppConfig.bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
          if (mounted) setState(() => _loaded = false);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    widget.pro.removeListener(_changed);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (widget.pro.isPro || !_loaded || ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
