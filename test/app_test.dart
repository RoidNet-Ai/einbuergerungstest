import 'dart:convert';
import 'dart:io';

import 'package:einbuergerungstest/data.dart';
import 'package:einbuergerungstest/main.dart';
import 'package:einbuergerungstest/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home, exam and answer flow render without errors', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
    final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());
    final store = Store(prefs, bank);
    await t.binding.setSurfaceSize(const Size(430, 900));
    await t.pumpWidget(EinbuergerungApp(store));
    expect(find.text('Einbürgerungstest'), findsOneWidget);
    expect(find.text('Prüfung simulieren'), findsOneWidget);
    await t.tap(find.text('Prüfung simulieren'));
    await t.pumpAndSettle();
    expect(find.textContaining('Frage 1/33'), findsOneWidget);
    await t.tap(find.byType(InkWell).first);
    await t.pump();
    expect(store.readiness, greaterThan(0));
  });

  test('readiness rises with correct answers', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
    final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());
    final store = Store(prefs, bank);
    final r0 = store.readiness;
    for (final q in bank.general.take(50)) {
      await store.record(q, true);
    }
    expect(store.readiness, greaterThan(r0));
  });
}
