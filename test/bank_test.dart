import 'dart:convert';
import 'dart:io';

import 'package:einbuergerungstest/data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = jsonDecode(File('assets/data/questions.json').readAsStringSync()) as List;
  final bank = Bank(raw.cast<Map<String, dynamic>>().map(Question.fromJson).toList());

  test('460 questions: 300 general + 16x10 state', () {
    expect(bank.all.length, 460);
    expect(bank.general.length, 300);
    for (final s in states) {
      expect(bank.byState[s]!.length, 10, reason: s);
    }
  });

  test('every question has 4 options and a valid key', () {
    for (final q in bank.all) {
      expect(q.options.length, 4, reason: q.id);
      expect(q.answer, inInclusiveRange(0, 3), reason: q.id);
    }
  });

  test('image options have 4 images', () {
    for (final q in bank.all.where((q) => q.images.isNotEmpty)) {
      expect(q.images.length == 1 || q.images.length == 4, true, reason: q.id);
      for (final f in q.images) {
        expect(File('assets/img/$f').existsSync(), true, reason: f);
      }
    }
  });

  test('exam has 30 general + 3 state questions', () {
    final e = bank.exam('Bayern');
    expect(e.length, examSize);
    expect(e.where((q) => q.state == null).length, 30);
    expect(e.where((q) => q.state == 'Bayern').length, 3);
  });

  test('general questions carry EN/AR/TR help', () {
    for (final q in bank.general) {
      expect(q.help.keys.toSet(), {'en', 'ar', 'tr', 'ru'}, reason: q.id);
    }
  });

  test('all 300 general questions have DE and EN explanations', () {
    for (final q in bank.general) {
      expect(q.explain['de'], isNotNull, reason: q.id);
      expect(q.explain['en'], isNotNull, reason: q.id);
    }
  });
}
