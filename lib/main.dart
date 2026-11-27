import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'monetization.dart';
import 'onboarding.dart';
import 'paywall.dart';
import 'screens.dart';
import 'store.dart';
import 'strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bank = await Bank.load();
  final pro = Pro(prefs);
  runApp(EinbuergerungApp(Store(prefs, bank, pro)));
  unawaited(pro.init());
  AppLifecycleListener(onResume: pro.refresh);
}

final _navKey = GlobalKey<NavigatorState>();

const ink = Color(0xFF14161C);
const gold = Color(0xFFF2B705);
const crimson = Color(0xFFD62839);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: gold,
    brightness: Brightness.dark,
    surface: ink,
  ).copyWith(primary: gold, onPrimary: Colors.black, error: crimson);
  return ThemeData(
    useMaterial3: true,
    fontFamilyFallback: const ['NotoSansArabic'],
    colorScheme: scheme,
    scaffoldBackgroundColor: ink,
    cardTheme: CardThemeData(
      color: const Color(0xFF1F222B),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    appBarTheme: const AppBarTheme(backgroundColor: ink, elevation: 0),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

class EinbuergerungApp extends StatelessWidget {
  const EinbuergerungApp(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: tr(store.ui, 'title'),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (context, child) => Directionality(
          textDirection:
              store.ui == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
        home: store.onboarded
            ? HomeScreen(store)
            : OnboardingScreen(store, onDone: () async {
                await store.setOnboarded();
                final ctx = _navKey.currentContext;
                if (ctx != null && ctx.mounted) {
                  showPaywall(ctx, store.pro, store.ui,
                      welcomeSeen: store.welcomeSeen,
                      markWelcomeSeen: store.markWelcomeSeen);
                }
              }),
        navigatorKey: _navKey,
      ),
    );
  }
}
