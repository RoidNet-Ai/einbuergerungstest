import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

/// Local-only progress: Leitner boxes, exam history, settings.
class Store extends ChangeNotifier {
  Store(this._p, this.bank) {
    final raw = _p.getString('boxes');
    if (raw != null) {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      m.forEach((k, v) => _boxes[k] = v as int);
    }
    _exams = _p.getStringList('exams') ?? [];
  }

  final SharedPreferences _p;
  final Bank bank;
  final Map<String, int> _boxes = {};
  List<String> _exams = [];

  static const maxBox = 4;
  static const _weight = [0.2, 0.45, 0.65, 0.8, 0.92];

  String get state => _p.getString('state') ?? 'Berlin';
  String get ui => _p.getString('ui') ?? 'de';
  String get help => _p.getString('help') ?? 'off';
  bool get showHelp => help != 'off';

  Future<void> set(String k, String v) async {
    await _p.setString(k, v);
    notifyListeners();
  }

  int? box(String id) => _boxes[id];

  Future<void> record(Question q, bool ok) async {
    final b = _boxes[q.id] ?? 0;
    _boxes[q.id] = ok ? (b + 1).clamp(0, maxBox) : 0;
    await _p.setString('boxes', jsonEncode(_boxes));
    notifyListeners();
  }

  Future<void> addExam(int correct) async {
    _exams = [..._exams, '${DateTime.now().millisecondsSinceEpoch}:$correct'];
    if (_exams.length > 30) _exams = _exams.sublist(_exams.length - 30);
    await _p.setStringList('exams', _exams);
    notifyListeners();
  }

  List<int> get examScores =>
      _exams.map((e) => int.parse(e.split(':')[1])).toList();

  int get seen => _boxes.length;
  int get mastered => _boxes.values.where((b) => b >= 3).length;

  /// Estimated chance of answering a question right, averaged over the
  /// 300 general questions and the chosen state's 10.
  double get readiness {
    final pool = [...bank.general, ...?bank.byState[state]];
    var sum = 0.0;
    for (final q in pool) {
      final b = _boxes[q.id];
      sum += b == null ? 0.25 : _weight[b];
    }
    return sum / pool.length;
  }

  /// Weak-first study queue: lowest box first, unseen before learned.
  List<Question> queue(Iterable<Question> pool, int count) {
    final l = pool.toList()..shuffle();
    int rank(Question q) => _boxes[q.id] == null ? 1 : (_boxes[q.id]! == 0 ? 0 : _boxes[q.id]! + 1);
    l.sort((a, b) => rank(a).compareTo(rank(b)));
    return l.take(count).toList();
  }

  Future<void> reset() async {
    _boxes.clear();
    _exams = [];
    await _p.remove('boxes');
    await _p.remove('exams');
    notifyListeners();
  }
}
