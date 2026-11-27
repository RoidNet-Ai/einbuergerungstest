"""Generate store listing files for en-US, de-DE, ar (Play) and en-US, de-DE, ar-SA (App Store).
Limits are asserted. Run: python3 tool/gen_listings.py"""
import json, os

SUP = {'en': 'For support and inquiries: info@roidnet.com', 'de': 'Support und Anfragen: info@roidnet.com', 'ar': 'للدعم والاستفسارات: info@roidnet.com'}

L = {}
L['en'] = dict(
 play_title='German Citizenship Test 2027',
 play_short='Einbürgerungstest practice: all 460 questions, 33-question exam, explanations.',
 play_full='''🇩🇪 German Citizenship Test 2027 - Einbürgerungstest practice with all 460 questions

Prepare for the German citizenship test (Einbürgerungstest, also called the Leben in Deutschland test) with every question from the published BAMF question catalogue: 300 general questions plus 10 questions for each of the 16 federal states. Practise the German citizenship test on your phone, at your own pace, and see after every answer WHY it is right.

✅ Exam simulation that follows the real Einbürgerungstest: 33 questions, 60 minutes, 17 correct answers to pass
✅ "Why?" explanations under each answer for the 300 general questions, in German and English
✅ Study path: questions you get wrong come back until you know them
✅ Practise the German citizenship test by topic: democracy and state, history and responsibility, Germany and Europe, people and society
✅ All 16 federal states with coat-of-arms and map questions

📖 HOW THE EINBÜRGERUNGSTEST WORKS

The Einbürgerungstest has 33 multiple-choice questions: 30 general questions and 3 about your federal state. You pass with 17 correct answers. This app trains exactly that format, so the real German citizenship test feels familiar. The questions stay in German, as in the real test.

🌍 HELP IN YOUR LANGUAGE

Under every question and answer you can switch on a translation in English, Arabic, Turkish or Russian. The translations are study aids; the German text is the one that counts in the Einbürgerungstest. The app itself speaks German, English, Arabic (right to left), Turkish and Russian.

🧠 LEARN SMARTER, NOT LONGER

Your mistake notebook collects every question you answered wrong last time. Bookmark hard questions. Set a daily goal and build a streak. Your readiness score shows how prepared you are for the Leben in Deutschland test. Hear questions and answers read aloud in German to train your listening.

📅 FREE TO PRACTISE

All 460 questions are free, with a free mock exam every day. Optional Pro unlocks unlimited mock exams, mistake drills and read-aloud. Pro is a one-time purchase or a short pass, with no automatic renewal. The app works without an internet connection.

ℹ️ GOOD TO KNOW

This app is an independent study aid. It is not affiliated with BAMF or any authority. It is based on the published BAMF question catalogue (as of 7 May 2025). Facts that change, such as office holders, are marked in the explanations. Check them on oet.bamf.de before your exam.

🚀 Start your Einbürgerungstest practice today and walk into the German citizenship test prepared.

''' + SUP['en'],
 ios_name='German Citizenship Test 2027',
 ios_sub='Einbürgerungstest practice',
 ios_kw='leben in deutschland,fragen,bamf,naturalization,33 questions,300,exam,mock,quiz,germany,state,study',
 ios_promo='All 460 questions of the Einbürgerungstest with explanations, a 33-question mock exam and your federal state. Practise a little every day.',
 ios_desc='''Prepare for the German citizenship test (Einbürgerungstest, also known as the Leben in Deutschland test) with all 460 questions from the published BAMF question catalogue.

You get the questions in German, as in the real test, and a clear reason behind each answer.

WHAT YOU GET
- Exam simulation: 33 questions, 60 minutes, 17 correct answers to pass
- "Why?" explanations for the 300 general questions, in German and English
- Study path that repeats the questions you get wrong
- Practice by topic and for all 16 federal states, with coat-of-arms and map questions
- Mistake notebook, bookmarks, daily goal and streak
- Readiness score for your Einbürgerungstest
- Read aloud in German
- Translation help in English, Arabic, Turkish and Russian
- Works without an internet connection, no account needed

HOW THE TEST WORKS
The Einbürgerungstest has 33 multiple-choice questions: 30 general and 3 about your federal state. 17 correct answers are enough to pass.

GOOD TO KNOW
This app is an independent study aid. It is not affiliated with BAMF or any authority. It is based on the published BAMF question catalogue (as of 7 May 2025). Translations are study aids; the German text is authoritative. Check changing facts on oet.bamf.de.

''' + SUP['en'],
 notes='Our first release\n- Einbürgerungstest practice with all 460 questions\n- 33-question mock exam like the real test\n- Explanations for the 300 general questions\n- Mistake notebook, bookmarks, daily goal and streak\n- Help in English, Arabic, Turkish and Russian\nEnjoying the app? Your rating helps us grow.',
 play_notes='🎉 Our First Release\n\n✅ Einbürgerungstest practice with all 460 questions\n✅ 33-question mock exam like the real German citizenship test\n✅ "Why?" explanations for the general questions\n🧠 Mistake notebook, bookmarks, daily goal and streak\n🌍 Help in English, Arabic, Turkish and Russian\n⭐ Enjoying the app? Your rating helps us grow!',
)
L['de'] = dict(
 play_title='Einbürgerungstest 2027 Trainer',
 play_short='Einbürgerungstest üben: alle 460 Fragen, 33er-Prüfung, Erklärungen, offline.',
 play_full='''🇩🇪 Einbürgerungstest 2027 Trainer - alle 460 Fragen zum Üben

Bereiten Sie sich auf den Einbürgerungstest vor, auch bekannt als Test "Leben in Deutschland". Sie üben mit allen Fragen aus dem veröffentlichten BAMF-Gesamtfragenkatalog: 300 allgemeine Fragen und je 10 Fragen für alle 16 Bundesländer. Nach jeder Antwort sehen Sie, WARUM sie richtig ist.

✅ Prüfungssimulation wie beim echten Einbürgerungstest: 33 Fragen, 60 Minuten, 17 richtige Antworten zum Bestehen
✅ Erklärung "Warum?" zu jeder Antwort der 300 allgemeinen Fragen, auf Deutsch und Englisch
✅ Lernpfad: falsch beantwortete Fragen kommen wieder, bis Sie sie können
✅ Einbürgerungstest üben nach Thema: Demokratie und Staat, Geschichte und Verantwortung, Deutschland und Europa, Mensch und Gesellschaft
✅ Alle 16 Bundesländer mit Wappen- und Kartenfragen

📖 SO LÄUFT DER EINBÜRGERUNGSTEST AB

Der Einbürgerungstest hat 33 Fragen im Multiple-Choice-Format: 30 allgemeine Fragen und 3 zu Ihrem Bundesland. Mit 17 richtigen Antworten haben Sie bestanden. Diese App trainiert genau diesen Ablauf, damit der echte Test vertraut wirkt. Die Fragen bleiben deutsch, wie in der Prüfung.

🌍 HILFE IN IHRER SPRACHE

Unter jeder Frage und Antwort können Sie eine Übersetzung auf Englisch, Arabisch, Türkisch oder Russisch einblenden. Die Übersetzungen sind Lernhilfen. Maßgeblich ist der deutsche Text. Die Oberfläche gibt es auf Deutsch, Englisch, Arabisch (von rechts nach links), Türkisch und Russisch.

🧠 SCHNELLER LERNEN

Das Fehlerheft sammelt alle Fragen, die Sie zuletzt falsch beantwortet haben. Merken Sie sich schwere Fragen, setzen Sie ein Tagesziel und bauen Sie eine Serie auf. Der Bereitschaftswert zeigt, wie gut Sie für den Test "Leben in Deutschland" vorbereitet sind. Fragen und Antworten lassen sich auf Deutsch vorlesen, so trainieren Sie auch das Hören.

📅 KOSTENLOS ÜBEN

Alle 460 Fragen sind kostenlos, dazu jeden Tag eine Probeprüfung. Optional schaltet Pro unbegrenzte Probeprüfungen, Fehlertraining und Vorlesen frei. Pro gibt es als Einmalkauf oder als kurzen Pass, ohne automatische Verlängerung. Die App funktioniert ohne Internetverbindung.

ℹ️ WICHTIG

Diese App ist ein unabhängiges Lernangebot und steht in keiner Verbindung zu BAMF oder einer Behörde. Grundlage ist der veröffentlichte Gesamtfragenkatalog des BAMF (Stand 7. Mai 2025). Veränderliche Angaben, etwa zu Amtsinhabern, sind in den Erklärungen markiert. Prüfen Sie sie vor der Prüfung auf oet.bamf.de.

🚀 Starten Sie jetzt Ihr Training für den Einbürgerungstest und gehen Sie gut vorbereitet in die Prüfung.

''' + SUP['de'],
 ios_name='Einbürgerungstest 2027 Trainer',
 ios_sub='Leben in Deutschland üben',
 ios_kw='fragen,test,bamf,300,33,fragenkatalog,online,prüfung,bundesland,zertifikat,lernen,nrw,bayern,berlin',
 ios_promo='Alle 460 Fragen zum Einbürgerungstest mit Erklärungen, Probeprüfung mit 33 Fragen und Ihrem Bundesland. Üben Sie jeden Tag ein bisschen.',
 ios_desc='''Bereiten Sie sich auf den Einbürgerungstest vor, auch bekannt als Test "Leben in Deutschland": mit allen 460 Fragen aus dem veröffentlichten BAMF-Gesamtfragenkatalog.

Die Fragen sind auf Deutsch, wie in der echten Prüfung, und zu jeder Antwort gibt es eine klare Erklärung.

DAS BEKOMMEN SIE
- Prüfungssimulation: 33 Fragen, 60 Minuten, 17 richtige Antworten zum Bestehen
- Erklärung "Warum?" zu den 300 allgemeinen Fragen, auf Deutsch und Englisch
- Lernpfad, der falsch beantwortete Fragen wiederholt
- Üben nach Thema und für alle 16 Bundesländer, mit Wappen- und Kartenfragen
- Fehlerheft, Merkliste, Tagesziel und Serie
- Bereitschaftswert für Ihren Einbürgerungstest
- Vorlesen auf Deutsch
- Übersetzungshilfe auf Englisch, Arabisch, Türkisch und Russisch
- Funktioniert ohne Internetverbindung, kein Konto nötig

SO LÄUFT DER TEST AB
Der Einbürgerungstest hat 33 Multiple-Choice-Fragen: 30 allgemeine und 3 zu Ihrem Bundesland. 17 richtige Antworten genügen zum Bestehen.

WICHTIG
Diese App ist ein unabhängiges Lernangebot und steht in keiner Verbindung zu BAMF oder einer Behörde. Grundlage ist der veröffentlichte Gesamtfragenkatalog des BAMF (Stand 7. Mai 2025). Übersetzungen sind Lernhilfen, maßgeblich ist der deutsche Text. Veränderliche Angaben prüfen Sie auf oet.bamf.de.

''' + SUP['de'],
 notes='Unsere erste Version\n- Einbürgerungstest üben mit allen 460 Fragen\n- Probeprüfung mit 33 Fragen wie im echten Test\n- Erklärungen zu den 300 allgemeinen Fragen\n- Fehlerheft, Merkliste, Tagesziel und Serie\n- Hilfe auf Englisch, Arabisch, Türkisch und Russisch\nGefällt Ihnen die App? Ihre Bewertung hilft uns.',
 play_notes='🎉 Unsere erste Version\n\n✅ Einbürgerungstest üben mit allen 460 Fragen\n✅ Probeprüfung mit 33 Fragen wie im echten Test\n✅ Erklärung "Warum?" zu den allgemeinen Fragen\n🧠 Fehlerheft, Merkliste, Tagesziel und Serie\n🌍 Hilfe auf Englisch, Arabisch, Türkisch und Russisch\n⭐ Gefällt Ihnen die App? Ihre Bewertung hilft uns!',
)
L['ar'] = dict(
 play_title='اختبار التجنيس ألمانيا 2027',
 play_short='تدرّب على اختبار التجنيس الألماني: 460 سؤالًا، محاكاة 33 سؤالًا، شرح الإجابات.',
 play_full='''🇩🇪 اختبار التجنيس ألمانيا 2027 - تدرّب على كل أسئلة اختبار الجنسية الألمانية (460 سؤالًا)

استعدّ لاختبار التجنيس في ألمانيا (Einbürgerungstest، ويُعرف أيضًا باختبار Leben in Deutschland) مع جميع أسئلة الكتالوج المنشور من المكتب الاتحادي للهجرة واللاجئين (BAMF): 300 سؤال عام و10 أسئلة لكل ولاية من الولايات الـ16. تدرّب على أسئلة الجنسية الألمانية في هاتفك وبوتيرتك، وبعد كل إجابة تعرف لماذا هي صحيحة.

✅ محاكاة اختبار التجنيس الألماني كما في الاختبار الحقيقي: 33 سؤالًا، 60 دقيقة، و17 إجابة صحيحة للنجاح
✅ شرح "لماذا؟" تحت كل إجابة للأسئلة العامة الـ300، بالألمانية والإنجليزية
✅ مسار تعلّم: الأسئلة التي تخطئ فيها تعود إليك حتى تتقنها
✅ تدرّب على أسئلة اختبار الجنسية الألمانية حسب الموضوع: الديمقراطية والدولة، التاريخ والمسؤولية، ألمانيا وأوروبا، الإنسان والمجتمع
✅ جميع الولايات الـ16 مع أسئلة الشعارات والخرائط

📖 كيف يعمل اختبار التجنيس (Einbürgerungstest)

يتكوّن الاختبار من 33 سؤالًا من نوع الاختيار من متعدد: 30 سؤالًا عامًا و3 أسئلة عن ولايتك. تنجح بـ17 إجابة صحيحة. يدرّبك التطبيق على هذا النمط بالضبط، فيصبح اختبار الجنسية الألمانية الحقيقي مألوفًا. تبقى الأسئلة بالألمانية كما في الاختبار الحقيقي.

🌍 مساعدة بالعربية

تحت كل سؤال وإجابة يمكنك تشغيل ترجمة عربية، أو إنجليزية أو تركية أو روسية. الترجمات وسيلة مساعدة للدراسة، والنص الألماني هو المعتمد في اختبار التجنيس. واجهة التطبيق متاحة بالعربية (من اليمين إلى اليسار) والألمانية والإنجليزية والتركية والروسية.

🧠 تعلّم أذكى في وقت أقصر

يجمع دفتر الأخطاء كل سؤال أخطأت فيه في المرة الأخيرة. احفظ الأسئلة الصعبة في المفضلة، وحدّد هدفًا يوميًا وابنِ سلسلة أيام متتالية. تُظهر لك درجة الجاهزية مدى استعدادك لاختبار Leben in Deutschland. استمع إلى الأسئلة والإجابات بالألمانية لتدريب أذنك.

📅 مجاني للتدريب

جميع الأسئلة الـ460 مجانية، مع اختبار تجريبي مجاني كل يوم. يفتح Pro الاختياري اختبارات تجريبية غير محدودة وتدريب دفتر الأخطاء والقراءة بصوت عالٍ. يُشترى Pro دفعة واحدة أو كتصريح قصير المدة دون تجديد تلقائي. يعمل التطبيق دون اتصال بالإنترنت.

ℹ️ للعلم

هذا التطبيق وسيلة دراسة مستقلة وليس تابعًا للمكتب الاتحادي (BAMF) أو أي جهة رسمية. يستند إلى كتالوج أسئلة BAMF المنشور (بتاريخ 7 مايو 2025). المعلومات المتغيرة مثل شاغلي المناصب مُعلَّمة في الشروحات. تحقق منها على oet.bamf.de قبل اختبارك.

🚀 ابدأ تدريبك على اختبار التجنيس الآن وادخل اختبار الجنسية الألمانية مستعدًا.

''' + SUP['ar'],
 ios_name='اختبار التجنيس ألمانيا 2027',
 ios_sub='تدرّب على Leben in Deutschland',
 ios_kw='الجنسية الألمانية,أسئلة,Einbürgerungstest,امتحان,BAMF,300,33,ولاية,ترجمة عربية,شرح,تدريب',
 ios_promo='كل أسئلة الـ460 لاختبار التجنيس مع شرح الإجابات، واختبار تجريبي من 33 سؤالًا، وأسئلة ولايتك. تدرّب قليلًا كل يوم.',
 ios_desc='''استعدّ لاختبار التجنيس في ألمانيا (Einbürgerungstest، ويُعرف أيضًا باختبار Leben in Deutschland) مع جميع الأسئلة الـ460 من كتالوج BAMF المنشور.

الأسئلة بالألمانية كما في الاختبار الحقيقي، ومع كل إجابة شرح واضح.

ماذا يقدّم لك التطبيق
- محاكاة الاختبار: 33 سؤالًا، 60 دقيقة، و17 إجابة صحيحة للنجاح
- شرح "لماذا؟" للأسئلة العامة الـ300، بالألمانية والإنجليزية
- مسار تعلّم يكرّر الأسئلة التي أخطأت فيها
- تدريب حسب الموضوع ولكل الولايات الـ16، مع أسئلة الشعارات والخرائط
- دفتر الأخطاء والمفضلة والهدف اليومي وسلسلة الأيام
- درجة الجاهزية لاختبارك
- قراءة الأسئلة بصوت عالٍ بالألمانية
- ترجمة مساعدة بالعربية والإنجليزية والتركية والروسية
- يعمل دون اتصال بالإنترنت وبلا حساب

كيف يعمل الاختبار
يتكوّن اختبار التجنيس من 33 سؤالًا من نوع الاختيار من متعدد: 30 عامًا و3 عن ولايتك. تكفي 17 إجابة صحيحة للنجاح.

للعلم
هذا التطبيق وسيلة دراسة مستقلة وليس تابعًا للمكتب الاتحادي (BAMF) أو أي جهة رسمية. يستند إلى كتالوج BAMF المنشور (بتاريخ 7 مايو 2025). الترجمات وسيلة مساعدة والنص الألماني هو المعتمد. تحقق من المعلومات المتغيرة على oet.bamf.de.

''' + SUP['ar'],
 notes='إصدارنا الأول\n- تدرّب على اختبار التجنيس بكل الأسئلة الـ460\n- اختبار تجريبي من 33 سؤالًا مثل الاختبار الحقيقي\n- شرح للأسئلة العامة الـ300\n- دفتر الأخطاء والمفضلة والهدف اليومي\n- مساعدة بالعربية والإنجليزية والتركية والروسية\nإذا أعجبك التطبيق، تقييمك يدعمنا.',
 play_notes='🎉 إصدارنا الأول\n\n✅ تدرّب على اختبار التجنيس بكل الأسئلة الـ460\n✅ اختبار تجريبي من 33 سؤالًا مثل الاختبار الحقيقي\n✅ شرح "لماذا؟" للأسئلة العامة\n🧠 دفتر الأخطاء والمفضلة والهدف اليومي\n🌍 مساعدة بالعربية والإنجليزية والتركية والروسية\n⭐ إذا أعجبك التطبيق، تقييمك يدعمنا!',
)

PLAY = {'en': 'en-US', 'de': 'de-DE', 'ar': 'ar'}
IOS = {'en': 'en-US', 'de': 'de-DE', 'ar': 'ar-SA'}
out = {}
for k, d in L.items():
    assert len(d['play_title']) <= 30, ('title', k, len(d['play_title']))
    assert len(d['play_short']) <= 80, ('short', k, len(d['play_short']))
    assert len(d['play_full']) <= 4000, ('full', k, len(d['play_full']))
    assert len(d['play_notes']) <= 500, ('pnotes', k, len(d['play_notes']))
    assert len(d['ios_name']) <= 30 and len(d['ios_sub']) <= 30, ('ios name/sub', k)
    assert len(d['ios_kw']) <= 100 and ', ' not in d['ios_kw'], ('kw', k, len(d['ios_kw']))
    assert len(d['ios_promo']) <= 170, ('promo', k, len(d['ios_promo']))
    assert len(d['ios_desc']) <= 4000, ('desc', k)
    assert '—' not in d['ios_desc'] and '#1' not in d['play_full']
    p = f'fastlane/metadata/android/{PLAY[k]}'
    os.makedirs(p + '/changelogs', exist_ok=True)
    open(p + '/title.txt', 'w', encoding='utf8').write(d['play_title'] + '\n')
    open(p + '/short_description.txt', 'w', encoding='utf8').write(d['play_short'] + '\n')
    open(p + '/full_description.txt', 'w', encoding='utf8').write(d['play_full'] + '\n')
    open(p + '/changelogs/default.txt', 'w', encoding='utf8').write(d['play_notes'] + '\n')
    i = f'fastlane/metadata/{IOS[k]}'
    os.makedirs(i, exist_ok=True)
    for f, key in [('name', 'ios_name'), ('subtitle', 'ios_sub'), ('keywords', 'ios_kw'), ('promotional_text', 'ios_promo'), ('description', 'ios_desc'), ('release_notes', 'notes')]:
        open(f'{i}/{f}.txt', 'w', encoding='utf8').write(d[key] + '\n')
    out[PLAY[k]] = {kk: vv for kk, vv in d.items()}
json.dump(out, open('store/listings.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
for k, d in L.items():
    print(k, 'title', len(d['play_title']), 'short', len(d['play_short']), 'full', len(d['play_full']), 'pnotes', len(d['play_notes']), 'kw', len(d['ios_kw']), 'promo', len(d['ios_promo']), 'desc', len(d['ios_desc']))
