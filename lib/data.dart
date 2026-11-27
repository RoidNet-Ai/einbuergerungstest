import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

/// Topic grouping of the 300 general questions (app grouping, not official).
class Topic {
  const Topic(this.id, this.from, this.to);
  final String id;
  final int from;
  final int to;
}

const topics = <Topic>[
  Topic('democracy', 1, 153),
  Topic('history', 154, 228),
  Topic('europe', 229, 240),
  Topic('society', 241, 300),
];

const states = <String>[
  'Baden-Württemberg',
  'Bayern',
  'Berlin',
  'Brandenburg',
  'Bremen',
  'Hamburg',
  'Hessen',
  'Mecklenburg-Vorpommern',
  'Niedersachsen',
  'Nordrhein-Westfalen',
  'Rheinland-Pfalz',
  'Saarland',
  'Sachsen',
  'Sachsen-Anhalt',
  'Schleswig-Holstein',
  'Thüringen',
];

class Question {
  Question(this.id, this.state, this.n, this.text, this.options, this.answer,
      this.images, this.credit, this.help, [this.explain = const {}]);

  factory Question.fromJson(Map<String, dynamic> j) {
    final help = <String, ({String q, List<String> o})>{};
    for (final l in const ['en', 'ar', 'tr', 'ru']) {
      final h = j[l];
      if (h is Map) {
        help[l] = (
          q: h['q'] as String,
          o: (h['o'] as List).cast<String>(),
        );
      }
    }
    return Question(
      j['id'] as String,
      j['state'] as String?,
      j['n'] as int,
      j['q'] as String,
      (j['o'] as List).cast<String>(),
      j['a'] as int,
      ((j['img'] as List?) ?? const []).cast<String>(),
      j['credit'] as String?,
      help,
      {
        for (final e in ((j['x'] as Map?) ?? const {}).entries)
          e.key as String: e.value as String,
      },
    );
  }

  final String id;
  final String? state;
  final int n;
  final String text;
  final List<String> options;
  final int answer;
  final List<String> images;
  final String? credit;
  /// Short "why" per language (de always when present).
  final Map<String, String> explain;
  final Map<String, ({String q, List<String> o})> help;

  bool get imageOptions => images.length == 4;
  Topic? get topic {
    if (state != null) return null;
    for (final t in topics) {
      if (n >= t.from && n <= t.to) return t;
    }
    return null;
  }
}

class Bank {
  Bank(this.all)
      : general = all.where((q) => q.state == null).toList(),
        byState = {
          for (final s in states) s: all.where((q) => q.state == s).toList(),
        };

  static Future<Bank> load() async {
    final raw = await rootBundle.loadString('assets/data/questions.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return Bank(list.map(Question.fromJson).toList());
  }

  final List<Question> all;
  final List<Question> general;
  final Map<String, List<Question>> byState;

  Question byId(String id) => all.firstWhere((q) => q.id == id);

  /// Real exam shape: 30 general + 3 questions of the chosen state.
  List<Question> exam(String state, [Random? rnd]) {
    final r = rnd ?? Random();
    final g = [...general]..shuffle(r);
    final s = [...(byState[state] ?? const <Question>[])]..shuffle(r);
    return [...g.take(30), ...s.take(3)];
  }
}

const passMark = 17;
const examSize = 33;
