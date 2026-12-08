import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'monetization.dart';
import 'strings.dart';

import 'features/settings/settings_page.dart';
const welcomeOfferingId = 'welcome';

/// Opens the full-screen paywall. When the user closes the first paywall,
/// a one-time welcome offer (offering "welcome") follows if it exists.
Future<void> showPaywall(BuildContext context, Pro pro, String ui,
    {required bool welcomeSeen, required VoidCallback markWelcomeSeen}) async {
  if (pro.isPro || !pro.billingAvailable) return;
  final nav = Navigator.of(context);
  await nav.push(MaterialPageRoute<void>(
      fullscreenDialog: true, builder: (_) => PaywallScreen(pro, ui)));
  if (pro.isPro || welcomeSeen) return;
  final welcome = await pro.offering(welcomeOfferingId);
  if (welcome == null || welcome.availablePackages.isEmpty) return;
  markWelcomeSeen();
  await nav.push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(pro, ui, welcome: true)));
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen(this.pro, this.ui, {super.key, this.welcome = false});
  final Pro pro;
  final String ui;
  final bool welcome;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  List<Package> pkgs = [];
  Package? selected;
  bool loading = true;
  bool busy = false;
  String? error;

  String t(String k) => tr(widget.ui, k);

  // Kind comes from the product id (catalog: pass_1week, pass_1month,
  // pro_lifetime[_welcome]); package ids are custom for the passes.
  static String _kind(Package p) {
    final id = p.storeProduct.identifier;
    if (id.contains('lifetime') || p.packageType == PackageType.lifetime) return 'life';
    if (id.contains('1week') || p.packageType == PackageType.weekly) return 'week';
    if (id.contains('1day')) return 'day';
    if (id.contains('1month') || p.packageType == PackageType.monthly) return 'month';
    return 'other';
  }

  // Order: week, month, lifetime (default, highlighted).
  static int _rank(Package p) =>
      const {'day': 0, 'week': 1, 'month': 2, 'life': 3, 'other': 2}[_kind(p)]!;

  Package? _highlight(List<Package> l) {
    for (final p in l) {
      if (_kind(p) == 'life') return p;
    }
    return l.isEmpty ? null : l.first;
  }

  @override
  void initState() {
    super.initState();
    widget.pro.offering(widget.welcome ? welcomeOfferingId : null).then((o) {
      if (!mounted) return;
      final l = [...?o?.availablePackages]..sort((a, b) => _rank(a).compareTo(_rank(b)));
      setState(() {
        pkgs = l;
        selected = _highlight(l);
        loading = false;
      });
    });
  }

  String _title(Package p) => switch (_kind(p)) {
        'week' => t('planWeek'),
        'month' => t('planMonth'),
        'life' => t('planLife'),
        _ => p.storeProduct.title.split('(').first.trim(),
      };

  /// Honest per-week equivalent for the month pass.
  String? _perWeek(Package p) {
    if (_kind(p) != 'month') return null;
    final v = p.storeProduct.price / 4.345;
    return '${p.storeProduct.currencyCode} ${v.toStringAsFixed(2)} / ${t('perWeek')}';
  }

  String? _trial(Package p) => null; // no trial products in this catalog

  Future<void> _run(Future<String?> Function() f) async {
    setState(() {
      busy = true;
      error = null;
    });
    final e = await f();
    if (!mounted) return;
    setState(() {
      busy = false;
      error = e;
    });
    if (widget.pro.isPro) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sel = selected;
    final hl = _highlight(pkgs);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RoidnetSettingsPage())),
          ),
          IconButton(
            tooltip: t('close'),
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const Icon(Icons.workspace_premium, size: 56),
          const SizedBox(height: 8),
          Text(widget.welcome ? t('welcomeTitle') : t('proTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(widget.welcome ? t('welcomeBody') : t('proBody'),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          if (loading) const Center(child: CircularProgressIndicator()),
          if (!loading && pkgs.isEmpty)
            Text(t('proUnavailable'), textAlign: TextAlign.center),
          for (final p in pkgs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: busy ? null : () => setState(() => selected = p),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      width: p == sel ? 3 : 1,
                      color: p == sel
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white24,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Text(_title(p),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 16)),
                              if (p == hl && pkgs.length > 1) ...[
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(t('bestValue')),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ]),
                            if (_perWeek(p) != null)
                              Text(_perWeek(p)!,
                                  style: const TextStyle(color: Colors.white60)),
                          ],
                        ),
                      ),
                      Text(p.storeProduct.priceString,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ),
          if (sel != null && _trial(sel) != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_trial(sel)!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70)),
            ),
          if (sel != null)
            FilledButton(
              onPressed: busy ? null : () => _run(() => widget.pro.buy(sel)),
              child: Text(t('continue')),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error!, style: const TextStyle(color: Colors.redAccent)),
            ),
          TextButton(
            onPressed: busy ? null : () => _run(widget.pro.restore),
            child: Text(t('restore')),
          ),
          Text(t('payNote'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}
