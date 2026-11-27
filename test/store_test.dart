import 'dart:convert';
import 'dart:io';

import 'package:einbuergerungstest/data.dart';
import 'package:einbuergerungstest/monetization.dart';
import 'package:einbuergerungstest/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('mistakes, bookmarks, streak, daily count', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
    final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());
    final s = Store(p, bank, Pro.disabled(p));
    final a = bank.general[0], b = bank.general[1];
    await s.record(a, false);
    await s.record(b, true);
    expect(s.mistakes.map((q) => q.id), [a.id]);
    await s.record(a, true);
    expect(s.mistakes, isEmpty);
    expect(s.answeredToday, 3);
    expect(s.streak, 1);
    await s.toggleMark(a.id);
    expect(s.bookmarks.single.id, a.id);
    await s.toggleMark(a.id);
    expect(s.bookmarks, isEmpty);
  });

  test('free tier: one mock per day, not gated without billing', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
    final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());
    final s = Store(p, bank, Pro.disabled(p));
    expect(s.canStartMock, true);
    await s.countMock();
    expect(s.canStartMock, false);
    expect(s.gated, false); // billing not configured: nothing is locked
  });
}
