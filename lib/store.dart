import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'monetization.dart';

/// Local-only progress: Leitner boxes, exam history, settings.
class Store extends ChangeNotifier {
  /// True while the store screenshots are being rendered. A capture drives the
  /// app to reach the screens it photographs, and a tap records an answer, which
  /// makes the figures in a frame a function of the harness rather than of the
  /// seed. `!kReleaseMode` is part of the constant: a flag a release build can
  /// reach is a flag the app's own rule refuses.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  Store(this._p, this.bank, this.pro) {
    final raw = _p.getString('boxes');
    if (raw != null) {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      m.forEach((k, v) => _boxes[k] = v as int);
    }
    _exams = _p.getStringList('exams') ?? [];
    _marks = (_p.getStringList('bookmarks') ?? []).toSet();
    _days = _p.getStringList('days') ?? [];
  }

  final SharedPreferences _p;
  final Bank bank;
  final Pro pro;
  final Map<String, int> _boxes = {};
  List<String> _exams = [];
  Set<String> _marks = {};
  List<String> _days = []; // 'yyyy-mm-dd:count'

  static const maxBox = 4;
  static const _weight = [0.2, 0.45, 0.65, 0.8, 0.92];

  String get state => _p.getString('state') ?? 'Berlin';
  String get ui => _p.getString('ui') ?? 'de';
  String get help => _p.getString('help') ?? 'off';
  bool get showHelp => help != 'off';

  String? get examDate => _p.getString('exam_date');
  int? get daysLeft {
    final d = examDate;
    if (d == null) return null;
    final n = DateTime.now();
    final diff = DateTime.parse(d).difference(DateTime(n.year, n.month, n.day)).inDays;
    return diff < 0 ? null : diff;
  }

  bool get onboarded => _p.getBool('onboarded') ?? false;
  Future<void> setOnboarded() async {
    await _p.setBool('onboarded', true);
    notifyListeners();
  }

  bool get welcomeSeen => _p.getBool('welcome_seen') ?? false;
  Future<void> markWelcomeSeen() => _p.setBool('welcome_seen', true);

  bool get paywallSeen => _p.getBool('paywall_seen') ?? false;
  Future<void> markPaywallSeen() => _p.setBool('paywall_seen', true);

  Future<void> set(String k, String v) async {
    await _p.setString(k, v);
    notifyListeners();
  }

  int? box(String id) => _boxes[id];

  Future<void> record(Question q, bool ok) async {
    if (captureMode) return;
    final b = _boxes[q.id] ?? 0;
    _boxes[q.id] = ok ? (b + 1).clamp(0, maxBox) : 0;
    _countToday();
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

  // ── Mistake notebook: questions whose latest answer was wrong. ──
  List<Question> get mistakes =>
      bank.all.where((q) => _boxes[q.id] == 0).toList();

  // ── Free tier: 1 full mock exam per day (counted when it starts). ──
  static const freeMocksPerDay = 1;
  int get mocksToday {
    final k = _key(DateTime.now());
    return _p.getString('mock_day') == k ? (_p.getInt('mock_n') ?? 0) : 0;
  }

  bool get canStartMock => pro.isPro || mocksToday < freeMocksPerDay;
  Future<void> countMock() async {
    final k = _key(DateTime.now());
    await _p.setString('mock_day', k);
    await _p.setInt('mock_n', mocksToday + 1);
  }

  /// Gating only applies where a purchase is possible (billing configured).
  bool get gated => !pro.isPro && pro.billingAvailable;

  // ── Bookmarks ──
  bool isMarked(String id) => _marks.contains(id);
  List<Question> get bookmarks => bank.all.where((q) => _marks.contains(q.id)).toList();
  Future<void> toggleMark(String id) async {
    _marks.contains(id) ? _marks.remove(id) : _marks.add(id);
    await _p.setStringList('bookmarks', _marks.toList());
    notifyListeners();
  }

  // ── Daily goal and streak (days with at least one answer). ──
  static String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  int get dailyGoal => _p.getInt('daily_goal') ?? 10;
  Future<void> setDailyGoal(int n) async {
    await _p.setInt('daily_goal', n);
    notifyListeners();
  }

  void _countToday() {
    final k = _key(DateTime.now());
    final i = _days.indexWhere((e) => e.startsWith('$k:'));
    final n = i < 0 ? 0 : int.parse(_days[i].split(':')[1]);
    if (i < 0) {
      _days.add('$k:1');
    } else {
      _days[i] = '$k:${n + 1}';
    }
    if (_days.length > 400) _days = _days.sublist(_days.length - 400);
    _p.setStringList('days', _days);
  }

  int get answeredToday {
    final k = _key(DateTime.now());
    for (final e in _days) {
      if (e.startsWith('$k:')) return int.parse(e.split(':')[1]);
    }
    return 0;
  }

  /// Consecutive days with practice, ending today (or yesterday if today is
  /// still empty, so the streak is not lost before the day is over).
  int get streak {
    final set = _days.map((e) => e.split(':')[0]).toSet();
    var d = DateTime.now();
    if (!set.contains(_key(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (set.contains(_key(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  Future<void> reset() async {
    _boxes.clear();
    _exams = [];
    _marks = {};
    _days = [];
    await _p.remove('bookmarks');
    await _p.remove('days');
    await _p.remove('boxes');
    await _p.remove('exams');
    notifyListeners();
  }
}
