@Tags(['screenshots'])
library;

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:einbuergerungstest/data.dart';
import 'package:einbuergerungstest/main.dart';
import 'package:einbuergerungstest/monetization.dart';
import 'package:einbuergerungstest/screens.dart';
import 'package:einbuergerungstest/store.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    final b = await File('test/fonts/$f').readAsBytes();
    l.addFont(Future.value(ByteData.sublistView(b)));
  }
  await l.load();
}

final _key = GlobalKey();

Future<void> _shot(WidgetTester t, String lang, String name) async {
  // A frame is a function of the seed only if drawing it changes nothing in the
  // store. Snapshotted before the page is pumped, compared after the file is
  // written: a tap on the way to the screen shows up as a changed key, named,
  // with both values printed.
  final shotPrefs = await SharedPreferences.getInstance();
  final seededStoreAtShoot = <String, String>{
    for (final k in shotPrefs.getKeys()) k: shotPrefs.get(k).toString(),
  };
  await t.pump(const Duration(milliseconds: 400));
  final boundary = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await t.runAsync(() => boundary.toImage(pixelRatio: 3));
  final data = await t.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.png));
  final f = File('build/shots/$lang/$name.png')..createSync(recursive: true);
  f.writeAsBytesSync(data!.buffer.asUint8List());
  for (final k in seededStoreAtShoot.keys) {
    expect(shotPrefs.get(k).toString(), seededStoreAtShoot[k],
        reason: 'drawing $name changed "$k": seeded ${seededStoreAtShoot[k]}, '
            'stored ${shotPrefs.get(k)}. The frame shows the taps rather than '
            'the seed; run with --dart-define=CAPTURE_MODE=true.');
  }
}

Future<Store> _store(String lang) async {
  final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
  final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());
  final boxes = <String, int>{};
  for (var n = 1; n <= 300; n++) {
    if (n % 7 == 0) continue; // unseen
    boxes['g$n'] = n % 5 == 0 ? 1 : (n % 3 == 0 ? 2 : (n < 190 ? 4 : 3));
  }
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'paywall_seen': true,
    'welcome_seen': true,
    'ui': lang,
    'help': lang == 'de' ? 'en' : lang,
    'state': 'Berlin',
    'exam_date': DateTime.now().add(const Duration(days: 23)).toIso8601String().substring(0, 10),
    'boxes': jsonEncode(boxes),
    'exams': ['1:19', '2:24', '3:27', '4:29'],
  });
  final prefs = await SharedPreferences.getInstance();
  return Store(prefs, bank, Pro.disabled(prefs));
}

void main() {
  const langs = ['de', 'en', 'ar', 'tr', 'ru'];
  setUpAll(() async {
    await _font('Roboto', ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf']);
    await _font('NotoSansArabic', ['NotoSansArabic-Regular.ttf', 'NotoSansArabic-Bold.ttf']);
    await _font('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  for (final lang in langs) {
    testWidgets('screenshots $lang', (t) async {
      final store = await _store(lang);
      t.view.physicalSize = const Size(1080, 2160);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(key: _key, child: EinbuergerungApp(store)));
      await t.pumpAndSettle();
      await _shot(t, lang, '1_home');

      // exam question (text) with an option picked
      await t.tap(find.byIcon(Icons.assignment_turned_in));
      await t.pumpAndSettle();
      await t.tap(find.byType(InkWell).at(3));
      await t.pump();
      await _shot(t, lang, '2_exam');
      await t.pageBack();
      await t.pumpAndSettle();
      // The exam asks for confirmation before quitting.
      await t.tap(find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton)));
      await t.pumpAndSettle();

      // topics
      await t.ensureVisible(find.byIcon(Icons.category));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.category));
      await t.pumpAndSettle();
      await _shot(t, lang, '3_topics');
      await t.pageBack();
      await t.pumpAndSettle();

      // image question (state crest) answered correctly
      final q = store.bank.byId('Berlin1');
      Navigator.of(t.element(find.byType(HomeScreen))).push(MaterialPageRoute<void>(
          builder: (_) => QuizScreen(store, title: 'Berlin', questions: [q])));
      await t.pumpAndSettle();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pumpAndSettle();
      await t.tap(find
          .descendant(of: find.byType(GridView), matching: find.byType(InkWell))
          .at(q.answer));
      await t.pump();
      await _shot(t, lang, '4_image');
      await t.pageBack();
      await t.pumpAndSettle();

      // settings (languages)
      await t.tap(find.byIcon(Icons.tune));
      await t.pumpAndSettle();
      await _shot(t, lang, '5_settings');
    });
  }
}
