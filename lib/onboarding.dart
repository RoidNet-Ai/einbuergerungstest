import 'package:material_ui/material_ui.dart';

import 'data.dart';
import 'store.dart';
import 'strings.dart';

/// 4 short screens: value, language help, state and exam date, then done.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen(this.store, {super.key, required this.onDone});
  final Store store;
  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final page = PageController();
  int i = 0;
  static const total = 4;

  Store get s => widget.store;
  String t(String k) => tr(s.ui, k);

  Future<void> _next() async {
    if (i == total - 1) {
      widget.onDone();
      return;
    }
    await page.nextPage(
        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  Widget _step(IconData icon, String title, String body, [Widget? extra]) =>
      Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 20),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Text(body, textAlign: TextAlign.center),
            if (extra != null) ...[const SizedBox(height: 20), extra],
          ],
        ),
      );

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
      initialDate: now.add(const Duration(days: 30)),
    );
    if (d != null) {
      await s.set('exam_date', d.toIso8601String().substring(0, 10));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                    onPressed: widget.onDone, child: Text(t('skip'))),
              ),
              Expanded(
                child: PageView(
                  controller: page,
                  onPageChanged: (v) => setState(() => i = v),
                  children: [
                    _step(Icons.fact_check, t('ob1Title'), t('ob1Body')),
                    _step(
                      Icons.translate,
                      t('ob2Title'),
                      t('ob2Body'),
                      Wrap(spacing: 8, children: [
                        for (final e in {
                          'off': t('off'),
                          'en': 'English',
                          'ar': 'العربية',
                          'tr': 'Türkçe',
                          'ru': 'Русский'
                        }.entries)
                          ChoiceChip(
                            label: Text(e.value),
                            selected: s.help == e.key,
                            onSelected: (_) => s.set('help', e.key),
                          ),
                      ]),
                    ),
                    _step(
                      Icons.location_city,
                      t('ob3Title'),
                      t('ob3Body'),
                      DropdownButton<String>(
                        value: s.state,
                        items: [
                          for (final x in states)
                            DropdownMenuItem(value: x, child: Text(x)),
                        ],
                        onChanged: (v) => v == null ? null : s.set('state', v),
                      ),
                    ),
                    _step(
                      Icons.event,
                      t('ob4Title'),
                      t('ob4Body'),
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(s.examDate ?? t('pickDate')),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < total; k++)
                    Container(
                      width: k == i ? 20 : 8,
                      height: 8,
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: k == i
                            ? Theme.of(context).colorScheme.primary
                            : Colors.white24,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                    onPressed: _next,
                    child: Text(i == total - 1 ? t('start') : t('next'))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
