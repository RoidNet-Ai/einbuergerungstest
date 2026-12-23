# -*- coding: utf-8 -*-
"""Copy lifted from tool/compose_shots.py so the gates can read it.

Extracted by AST from the repo's own source, not retyped.
No price, no free claim, no ranking claim.

The frames are drawn by tool/compose_shots.py, which also reads fonts and inputs from
absolute paths outside the repo. This file is the copy side only: it
exists so the gates can run without a renderer.
"""

TEXT = {'de': [('Sicher durch den Test', 'Einbürgerungstest 2027'),
        ('33 Fragen wie in der Prüfung', 'Prüfung simulieren'),
        ('Alle 460 Fragen', 'Leben in Deutschland Test'),
        ('Wappen und Karten üben', 'Fragen zu Ihrem Bundesland'),
        ('Hilfe in Ihrer Sprache', 'Deutsch · English · Türkçe · Русский')],
 'en': [('Pass with confidence', 'German Citizenship Test 2027'),
        ('33 questions like the real exam', 'Exam simulation'),
        ('All 460 questions', 'Leben in Deutschland test'),
        ('Practise crests and maps', 'Your federal state questions'),
        ('Help in your language', 'English · Deutsch · Türkçe · Русский')],
 'ar': [('اجتز الاختبار بثقة', 'اختبار التجنيس ألمانيا 2027'),
        ('33 سؤالًا مثل الاختبار الحقيقي', 'محاكاة الاختبار'),
        ('كل الأسئلة الـ 460', 'Leben in Deutschland'),
        ('تدرّب على الشعارات والخرائط', 'أسئلة ولايتك'),
        ('مساعدة بلغتك', 'العربية · EN · TR · RU')],
 'tr': [('Güvenle geç', 'Einbürgerungstest 2027'),
        ('Gerçek sınav gibi 33 soru', 'Sınav simülasyonu'),
        ('460 sorunun tamamı', 'Leben in Deutschland testi'),
        ('Arma ve harita soruları', 'Eyalet soruları'),
        ('Kendi dilinde yardım', 'Türkçe · EN · AR · RU')],
 'ru': [('Сдайте уверенно', 'Тест на гражданство Германии 2027'),
        ('33 вопроса как на экзамене', 'Симуляция экзамена'),
        ('Все 460 вопросов', 'Leben in Deutschland тест'),
        ('Гербы и карты', 'Вопросы вашей земли'),
        ('Помощь на вашем языке', 'Русский · EN · AR · TR')]}


def _flat(x):
    if isinstance(x, str):
        return [x]
    if isinstance(x, (list, tuple)):
        out = []
        for y in x:
            out += _flat(y)
        return out
    return []


def as_frames():
    frames = []
    for name, val in list(globals().items()):
        if name.startswith("_") or not isinstance(val, (dict, list)) or not val:
            continue
        pairs = val.items() if isinstance(val, dict) else [("", val)]
        for lang, rows in pairs:
            if not isinstance(rows, (list, tuple)):
                continue
            for row in rows:
                texts = _flat(row)
                if not texts:
                    continue
                frames.append({"lang": str(lang), "pill": texts[0],
                               "sub": " ".join(texts[1:]),
                               "lines": [[(t, True)] for t in texts[1:]]})
    return frames


def as_brand():
    return {"brand": {}}
