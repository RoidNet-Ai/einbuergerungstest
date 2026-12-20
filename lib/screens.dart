import 'dart:async';

import 'package:flutter/services.dart' show SystemNavigator;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'data.dart';
import 'main.dart' show crimson, gold;
import 'monetization.dart';
import 'paywall.dart';
import 'store.dart';
import 'strings.dart';

String _t(Store s, String k) => tr(s.ui, k);

/// Which empty state a quiz list shows when it has no questions.
enum EmptyKind { generic, notebook, bookmarks }

/// Value-moment paywall: once, after the first finished quiz or exam.
void _valueMoment(BuildContext context, Store s) {
  if (s.paywallSeen) return;
  s.markPaywallSeen();
  showPaywall(context, s.pro, s.ui,
      welcomeSeen: s.welcomeSeen, markWelcomeSeen: s.markWelcomeSeen);
}

/// Shows a short reason, then the paywall. Used by the free-tier limits.
Future<void> _gate(BuildContext context, Store s, String reasonKey) async {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(_t(s, reasonKey))));
  await showPaywall(context, s.pro, s.ui,
      welcomeSeen: s.welcomeSeen, markWelcomeSeen: s.markWelcomeSeen);
}

// ───────────────────────── Home ─────────────────────────

DateTime? _lastBack;

class HomeScreen extends StatelessWidget {
  const HomeScreen(this.store, {super.key});
  final Store store;

  void _go(BuildContext c, Widget w) =>
      Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, store.pro]),
      builder: (context, _) {
        final pct = (store.readiness * 100).round();
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            final now = DateTime.now();
            if (_lastBack != null &&
                now.difference(_lastBack!) < const Duration(seconds: 2)) {
              SystemNavigator.pop();
              return;
            }
            _lastBack = now;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                duration: const Duration(seconds: 2),
                content: Text(_t(store, 'pressAgain'))));
          },
          child: Scaffold(
          appBar: AppBar(
            title: Text(_t(store, 'title')),
            actions: [
              IconButton(
                tooltip: _t(store, 'settings'),
                icon: const Icon(Icons.tune),
                onPressed: () => _go(context, SettingsScreen(store)),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(child: AdBanner(store.pro)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _Flag(),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: store.readiness,
                                strokeWidth: 10,
                                strokeCap: StrokeCap.round,
                                backgroundColor: Colors.white12,
                              ),
                            ),
                            Text('$pct%',
                                style: const TextStyle(
                                    fontSize: 26, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_t(store, 'ready'),
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 6),
                            Text(
                                store.seen == 0
                                    ? _t(store, 'noSeen')
                                    : '${store.seen} ${_t(store, 'seen')} · ${store.mastered} ${_t(store, 'mastered')}',
                                style: const TextStyle(color: Colors.white70)),
                            Text(store.state,
                                style: const TextStyle(color: Colors.white54)),
                            Text(
                                '${store.answeredToday >= store.dailyGoal ? _t(store, 'goalDone') : '${store.answeredToday}/${store.dailyGoal} ${_t(store, 'today')}'}'
                                '${store.streak > 0 ? ' · ${store.streak} ${_t(store, 'streak')}' : ''}',
                                style: const TextStyle(color: gold, fontSize: 13)),
                            if (store.daysLeft != null)
                              Text('${store.daysLeft} ${_t(store, 'daysLeft')}',
                                  style: const TextStyle(color: Colors.white54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _Tile(Icons.assignment_turned_in, _t(store, 'exam'),
                  _t(store, 'examSub'),
                  onTap: () {
                    if (store.canStartMock || !store.gated) {
                      store.countMock();
                      _go(context, ExamScreen(store));
                    } else {
                      _gate(context, store, 'gateMock');
                    }
                  }),
              _Tile(Icons.route, _t(store, 'learn'), _t(store, 'learnSub'),
                  onTap: () => _go(
                      context,
                      QuizScreen(
                        store,
                        title: _t(store, 'learn'),
                        questions: store.queue(
                            [...store.bank.general, ...?store.bank.byState[store.state]],
                            20),
                      ))),
              _Tile(Icons.edit_note, _t(store, 'notebook'),
                  '${store.mistakes.length} · ${_t(store, 'notebookSub')}',
                  onTap: () {
                    if (store.gated) {
                      _gate(context, store, 'gateFeature');
                    } else {
                      _go(
                          context,
                          QuizScreen(store,
                              title: _t(store, 'notebook'),
                              empty: EmptyKind.notebook,
                              questions: [...store.mistakes]..shuffle()));
                    }
                  }),
              _Tile(Icons.bookmark, _t(store, 'bookmarks'),
                  '${store.bookmarks.length} · ${_t(store, 'bookmarkSub')}',
                  onTap: () => _go(
                      context,
                      QuizScreen(store,
                          title: _t(store, 'bookmarks'),
                          empty: EmptyKind.bookmarks,
                          questions: store.bookmarks))),
              _Tile(Icons.category, _t(store, 'topics'), null,
                  onTap: () => _go(context, TopicsScreen(store))),
              _Tile(Icons.location_city, _t(store, 'stateQ'), store.state,
                  onTap: () => _go(
                      context,
                      QuizScreen(
                        store,
                        title: store.state,
                        questions: store.queue(
                            store.bank.byState[store.state] ?? const [], 10),
                      ))),
              if (!store.pro.isPro && store.pro.billingAvailable)
                _Tile(Icons.workspace_premium, _t(store, 'removeAds'), null,
                    onTap: () => showPaywall(context, store.pro, store.ui,
                        welcomeSeen: store.welcomeSeen,
                        markWelcomeSeen: store.markWelcomeSeen)),
              const SizedBox(height: 16),
              Text(_t(store, 'disclaimer'),
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ));
      },
    );
  }
}

class _Flag extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: const Column(children: [
          SizedBox(height: 5, width: double.infinity, child: ColoredBox(color: Colors.black)),
          SizedBox(height: 5, width: double.infinity, child: ColoredBox(color: crimson)),
          SizedBox(height: 5, width: double.infinity, child: ColoredBox(color: gold)),
        ]),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.title, this.sub, {required this.onTap});
  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          leading: Icon(icon, color: gold, size: 30),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: sub == null ? null : Text(sub!),
          trailing: Icon(Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left
              : Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

// ───────────────────────── Topics ─────────────────────────

class TopicsScreen extends StatelessWidget {
  const TopicsScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_t(store, 'topics'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final t in topics)
            Builder(builder: (context) {
              final pool = store.bank.general
                  .where((q) => q.n >= t.from && q.n <= t.to)
                  .toList();
              final done = pool.where((q) => (store.box(q.id) ?? 0) >= 3).length;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(_t(store, t.id),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(
                        value: done / pool.length, minHeight: 6),
                  ),
                  trailing: Text('$done/${pool.length}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => QuizScreen(store,
                        title: _t(store, t.id),
                        questions: store.queue(pool, pool.length)),
                  )),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ───────────────────────── Question card ─────────────────────────

class QuestionCard extends StatelessWidget {
  const QuestionCard(this.store, this.q,
      {super.key, this.picked, this.reveal = false, required this.onPick});
  final Store store;
  final Question q;
  final int? picked;
  final bool reveal;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final h = store.showHelp ? q.help[store.help] : null;
    final rtl = store.help == 'ar';
    Color? border(int i) {
      if (!reveal) return picked == i ? gold : null;
      if (i == q.answer) return Colors.greenAccent;
      if (i == picked) return crimson;
      return null;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(q.text,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.3)),
        ),
        if (h != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: SizedBox(
                width: double.infinity,
                child: Text(h.q,
                    style: const TextStyle(color: Colors.white60, fontSize: 15, height: 1.3)),
              ),
            ),
          ),
        if (q.images.length == 1) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset('assets/img/${q.images.first}',
                fit: BoxFit.contain,
                height: 220,
                errorBuilder: (_, _, _) => Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F222B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                          child: Icon(Icons.broken_image_outlined,
                              color: Colors.white38, size: 40)),
                    )),
          ),
          if (q.credit != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${_t(store, 'photoCredit')}: ${q.credit}',
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ),
        ],
        const SizedBox(height: 14),
        if (q.imageOptions)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1,
            children: [
              for (var i = 0; i < 4; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: reveal ? null : () => onPick(i),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: border(i) ?? Colors.white24, width: 4),
                    ),
                    child: Image.asset('assets/img/${q.images[i]}',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.broken_image_outlined,
                                color: Colors.black26))),
                  ),
                ),
            ],
          )
        else
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: reveal ? null : () => onPick(i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F222B),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: border(i) ?? Colors.white12, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SizedBox(
                          width: double.infinity,
                          child: Text(q.options[i],
                              style: const TextStyle(fontSize: 16)),
                        ),
                      ),
                      if (h != null && i < h.o.length)
                        Directionality(
                          textDirection:
                              rtl ? TextDirection.rtl : TextDirection.ltr,
                          child: SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(h.o[i],
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 14)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        if (reveal && q.explain['de'] != null) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gold.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.lightbulb_outline, color: gold, size: 18),
                  const SizedBox(width: 6),
                  Text(_t(store, 'why'),
                      style: const TextStyle(color: gold, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 6),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(q.explain['de']!,
                        style: const TextStyle(fontSize: 15, height: 1.35)),
                  ),
                ),
                if (store.showHelp && q.explain[store.help] != null)
                  Directionality(
                    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(q.explain[store.help]!,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 14, height: 1.35)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ───────────────────────── Quiz (instant feedback) ─────────────────────────

class QuizScreen extends StatefulWidget {
  const QuizScreen(this.store,
      {super.key,
      required this.title,
      required this.questions,
      this.empty = EmptyKind.generic});
  final Store store;
  final String title;
  final List<Question> questions;
  final EmptyKind empty;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int i = 0;
  int? picked;
  int right = 0;
  final tts = FlutterTts();

  Store get s => widget.store;
  Question get q => widget.questions[i];

  @override
  void dispose() {
    tts.stop().catchError((_) => 0);
    super.dispose();
  }

  Future<void> _speak() async {
    try {
      await tts.setLanguage('de-DE');
      await tts.stop();
      await tts.speak('${q.text}. ${q.imageOptions ? '' : q.options.join('. ')}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_t(s, 'ttsFailed'))));
      }
    }
  }

  Future<void> _pick(int a) async {
    setState(() => picked = a);
    final ok = a == q.answer;
    if (ok) right++;
    await s.record(q, ok);
  }

  void _next() {
    if (i + 1 >= widget.questions.length) {
      final nav = Navigator.of(context);
      nav.pop();
      _valueMoment(nav.context, s);
      return;
    }
    setState(() {
      i++;
      picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      final (icon, color, titleKey, bodyKey) = switch (widget.empty) {
        EmptyKind.notebook => (
            Icons.task_alt,
            Colors.greenAccent,
            'emptyNotebookTitle',
            'emptyNotebookBody'
          ),
        EmptyKind.bookmarks => (
            Icons.bookmark_border,
            Colors.white24,
            'emptyBookmarkTitle',
            'emptyBookmarkBody'
          ),
        EmptyKind.generic => (
            Icons.inbox_outlined,
            Colors.white24,
            'emptyList',
            null
          ),
      };
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: color),
                const SizedBox(height: 16),
                Text(_t(s, titleKey),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                if (bodyKey != null) ...[
                  const SizedBox(height: 8),
                  Text(_t(s, bodyKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white60, height: 1.35)),
                ],
              ],
            ),
          ),
        ),
      );
    }
    final revealed = picked != null;
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} · ${i + 1}/${widget.questions.length}'),
        actions: [
          IconButton(
              tooltip: _t(s, 'bookmark'),
              icon: Icon(s.isMarked(q.id) ? Icons.bookmark : Icons.bookmark_border,
                  color: s.isMarked(q.id) ? gold : null),
              onPressed: () async {
                await s.toggleMark(q.id);
                if (mounted) setState(() {});
              }),
          IconButton(
              tooltip: _t(s, 'listen'),
              icon: const Icon(Icons.volume_up),
              onPressed: () {
                if (s.gated) {
                  _gate(context, s, 'gateFeature');
                } else {
                  _speak();
                }
              }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
              value: (i + (revealed ? 1 : 0)) / widget.questions.length),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: QuestionCard(s, q,
                picked: picked, reveal: revealed, onPick: _pick),
          ),
          if (revealed)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      picked == q.answer ? _t(s, 'correct') : _t(s, 'wrong'),
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: picked == q.answer
                              ? Colors.greenAccent
                              : crimson),
                    ),
                    if (picked != q.answer)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            q.imageOptions
                                ? 'Bild ${q.answer + 1}'
                                : q.options[q.answer],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton(
                        onPressed: _next,
                        child: Text(i + 1 >= widget.questions.length
                            ? _t(s, 'finish')
                            : _t(s, 'next'))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────────────────── Exam ─────────────────────────

class ExamScreen extends StatefulWidget {
  const ExamScreen(this.store, {super.key});
  final Store store;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late final List<Question> qs = widget.store.bank.exam(widget.store.state);
  late final List<int?> answers = List.filled(qs.length, null);
  int i = 0;
  int left = 60 * 60;
  Timer? timer;
  bool done = false;

  Store get s => widget.store;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (done) return;
      setState(() => left--);
      if (left <= 0) _finish();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  int get correct {
    var c = 0;
    for (var k = 0; k < qs.length; k++) {
      if (answers[k] == qs[k].answer) c++;
    }
    return c;
  }

  Future<void> _finish() async {
    if (done) return;
    done = true;
    timer?.cancel();
    for (var k = 0; k < qs.length; k++) {
      if (answers[k] != null) await s.record(qs[k], answers[k] == qs[k].answer);
    }
    await s.addExam(correct);
    if (mounted) {
      setState(() {});
      _valueMoment(context, s);
    }
  }

  Future<void> _confirmQuit() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(_t(s, 'quit')),
        content: Text(_t(s, 'quitExamBody')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dctx).pop(false),
              child: Text(_t(s, 'cancel'))),
          FilledButton(
              onPressed: () => Navigator.of(dctx).pop(true),
              child: Text(_t(s, 'leave'))),
        ],
      ),
    );
    if (yes == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (done) return _result(context);
    final mm = (left ~/ 60).toString().padLeft(2, '0');
    final ss = (left % 60).toString().padLeft(2, '0');
    final last = i == qs.length - 1;
    return PopScope(
      canPop: done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !done) _confirmQuit();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text('${_t(s, 'question')} ${i + 1}/${qs.length}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
                child: Text('$mm:$ss',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: left <= 300 ? crimson : null))),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: QuestionCard(s, qs[i],
                picked: answers[i],
                onPick: (a) => setState(() => answers[i] = a)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  if (i > 0)
                    IconButton.filledTonal(
                        onPressed: () => setState(() => i--),
                        icon: Icon(Directionality.of(context) ==
                                TextDirection.rtl
                            ? Icons.arrow_forward
                            : Icons.arrow_back)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: answers[i] == null
                          ? null
                          : last
                              ? _finish
                              : () => setState(() => i++),
                      child: Text(last ? _t(s, 'finish') : _t(s, 'next')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _result(BuildContext context) {
    final ok = correct >= passMark;
    final wrong = [
      for (var k = 0; k < qs.length; k++)
        if (answers[k] != qs[k].answer) qs[k]
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_t(s, 'exam'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(ok ? Icons.verified : Icons.cancel,
              size: 72, color: ok ? Colors.greenAccent : crimson),
          const SizedBox(height: 8),
          Center(
              child: Text('$correct / ${qs.length}',
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800))),
          Center(
              child: Text('$passMark ${_t(s, 'passNeed')}',
                  style: const TextStyle(color: Colors.white54, fontSize: 13))),
          Center(
              child: Text(left <= 0 ? _t(s, 'time') : _t(s, ok ? 'passed' : 'failed'),
                  style: const TextStyle(fontSize: 20))),
          const SizedBox(height: 20),
          if (wrong.isNotEmpty)
            FilledButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => QuizScreen(s,
                      title: _t(s, 'review'), questions: wrong))),
              child: Text('${_t(s, 'review')} (${wrong.length})'),
            ),
          const SizedBox(height: 10),
          OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(_t(s, 'again'))),
        ],
      ),
    );
  }
}

// ───────────────────────── Settings ─────────────────────────

class SettingsScreen extends StatelessWidget {
  const SettingsScreen(this.store, {super.key});
  final Store store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(_t(store, 'settings'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Drop(
              label: _t(store, 'bundesland'),
              value: store.state,
              items: {for (final s in states) s: s},
              onChanged: (v) => store.set('state', v),
            ),
            _Drop(
              label: _t(store, 'uiLang'),
              value: store.ui,
              items: uiLangs,
              onChanged: (v) => store.set('ui', v),
            ),
            _Drop(
              label: _t(store, 'helpLang'),
              value: store.help,
              items: {'off': _t(store, 'off'), 'en': 'English', 'ar': 'العربية', 'tr': 'Türkçe', 'ru': 'Русский'},
              onChanged: (v) => store.set('help', v),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(_t(store, 'helpNote'),
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ),
            const Divider(height: 32),
            if (store.examScores.isNotEmpty) ...[
              Text(_t(store, 'history2'),
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                for (final c in store.examScores.reversed.take(10))
                  Chip(
                    label: Text('$c/33'),
                    backgroundColor: c >= passMark ? Colors.green.shade900 : Colors.red.shade900,
                  ),
              ]),
              const Divider(height: 32),
            ],
            Text(_t(store, 'about'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(_t(store, 'disclaimer'), style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.star_rate_rounded),
              title: Text(_t(store, 'rateApp')),
              onTap: () async {
                final r = InAppReview.instance;
                if (await r.isAvailable()) {
                  await r.requestReview();
                } else {
                  await r.openStoreListing();
                }
              },
            ),
            Builder(
              builder: (ctx) => ListTile(
                leading: const Icon(Icons.ios_share),
                title: Text(_t(store, 'shareApp')),
                onTap: () {
                  // iPad needs an anchor rect for the share sheet.
                  final box = ctx.findRenderObject() as RenderBox?;
                  final origin = box == null
                      ? null
                      : box.localToGlobal(Offset.zero) & box.size;
                  SharePlus.instance.share(ShareParams(
                    text: '${_t(store, 'shareText')} ${AppConfig.playUrl}',
                    sharePositionOrigin: origin,
                  ));
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(_t(store, 'feedback')),
              subtitle: const Text(AppConfig.supportEmail),
              onTap: () => launchUrl(Uri(
                  scheme: 'mailto',
                  path: AppConfig.supportEmail,
                  queryParameters: {'subject': 'Einbürgerungstest 2027'})),
            ),
            ListTile(
              leading: const Icon(Icons.public),
              title: Text(_t(store, 'devBy')),
              subtitle: const Text('roidnet.com'),
              onTap: () => launchUrl(Uri.parse(AppConfig.developerUrl),
                  mode: LaunchMode.externalApplication),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (dctx) => AlertDialog(
                      title: Text(_t(store, 'reset')),
                      content: Text(_t(store, 'resetConfirm')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.of(dctx).pop(false),
                            child: Text(_t(store, 'cancel'))),
                        FilledButton(
                            onPressed: () => Navigator.of(dctx).pop(true),
                            child: Text(_t(store, 'reset'))),
                      ],
                    ),
                  );
                  if (yes == true) await store.reset();
                },
                child: Text(_t(store, 'reset'))),
          ],
        ),
      ),
    );
  }
}

class _Drop extends StatelessWidget {
  const _Drop({required this.label, required this.value, required this.items, required this.onChanged});
  final String label;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          items: [
            for (final e in items.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => v == null ? null : onChanged(v),
        ),
      );
}
