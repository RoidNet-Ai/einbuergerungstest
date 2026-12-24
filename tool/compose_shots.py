"""Compose store screenshots from real app renders (build/shots/<lang>/N_*.png).
Run: flutter test --tags screenshots test/screenshot_test.dart && python3 tool/compose_shots.py
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

# The faces ship with the app. They used to come from /usr/share/fonts/truetype/noto/,
# so the frames could only be rebuilt on a machine that had Noto installed - and the
# repo held no font at all, which made it look like the art had no source.
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NOTO = os.path.join(ROOT, 'assets', 'fonts') + os.sep
W, H = 1080, 1920
INK = (20, 22, 28)
GOLD = (242, 183, 5)
CRIM = (214, 40, 57)

TEXT = {
 'de': [('Sicher durch den Test', 'Einbürgerungstest 2027'),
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
        ('Помощь на вашем языке', 'Русский · EN · AR · TR')],
}
FILES = ['1_home', '2_exam', '3_topics', '4_image', '5_settings']
ACC = [GOLD, CRIM, GOLD, CRIM, GOLD]


def font(lang, size, bold=True):
    if lang == 'ar':
        return ImageFont.truetype(NOTO + ('NotoSansArabic-Bold.ttf' if bold else 'NotoSansArabic-Regular.ttf'), size, layout_engine=ImageFont.Layout.RAQM)
    return ImageFont.truetype(NOTO + ('NotoSans-Bold.ttf' if bold else 'NotoSans-Regular.ttf'), size, layout_engine=ImageFont.Layout.RAQM)


def wrap(d, text, f, maxw, lang):
    if lang == 'ar':
        words = text.split(' ')
    else:
        words = text.split(' ')
    lines, cur = [], ''
    for w in words:
        t = (cur + ' ' + w).strip()
        if d.textlength(t, font=f) <= maxw:
            cur = t
        else:
            lines.append(cur)
            cur = w
    lines.append(cur)
    return lines


def make(lang, idx):
    head, pill = TEXT[lang][idx]
    acc = ACC[idx]
    bg = Image.new('RGB', (W, H), INK)
    glow = Image.new('RGB', (W, H), INK)
    gd = ImageDraw.Draw(glow)
    gd.ellipse((-200, 900, 900, 2000), fill=tuple(int(c * 0.35) for c in acc))
    gd.ellipse((500, -300, 1400, 600), fill=tuple(int(c * 0.22) for c in acc))
    glow = glow.filter(ImageFilter.GaussianBlur(160))
    bg = glow
    d = ImageDraw.Draw(bg)
    # flag stripe at top
    d.rectangle((0, 0, W, 14), fill=(0, 0, 0))
    d.rectangle((0, 14, W, 28), fill=CRIM)
    d.rectangle((0, 28, W, 42), fill=GOLD)
    # headline
    hf = font(lang, 92)
    lines = wrap(d, head, hf, W - 140, lang)
    while len(lines) > 2:
        hf = font(lang, hf.size - 6)
        lines = wrap(d, head, hf, W - 140, lang)
    y = 120
    for ln in lines:
        d.text((W / 2, y), ln, font=hf, fill=(255, 255, 255), anchor='mt')
        y += int(hf.size * 1.22)
    # keyword pill
    pf = font(lang, 44)
    tw = d.textlength(pill, font=pf)
    pw, ph = int(tw + 90), 92
    px, py = (W - pw) // 2, y + 24
    d.rounded_rectangle((px, py, px + pw, py + ph), radius=ph // 2, fill=acc)
    d.text((W / 2, py + ph / 2), pill, font=pf, fill=(0, 0, 0) if acc == GOLD else (255, 255, 255), anchor='mm')
    # device
    shot = Image.open(f'build/shots/{lang}/{FILES[idx]}.png').convert('RGB')
    sw = 700
    sh = int(sw * shot.height / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    bez = 20
    dx, dy = (W - sw) // 2, py + ph + 70
    rad = 78
    shadow = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((dx - bez, dy - bez + 26, dx + sw + bez, dy + sh + bez + 26), radius=rad + bez, fill=(0, 0, 0, 170))
    shadow = shadow.filter(ImageFilter.GaussianBlur(28))
    bg = Image.alpha_composite(bg.convert('RGBA'), shadow)
    d = ImageDraw.Draw(bg)
    d.rounded_rectangle((dx - bez, dy - bez, dx + sw + bez, dy + sh + bez), radius=rad + bez, fill=(8, 9, 12), outline=(70, 74, 86), width=3)
    mask = Image.new('L', (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw, sh), radius=rad, fill=255)
    bg.paste(shot, (dx, dy), mask)
    # camera dot
    d.ellipse((W / 2 - 13, dy + 18, W / 2 + 13, dy + 44), fill=(8, 9, 12))
    return bg.convert('RGB')


if __name__ == '__main__':
    for lang in TEXT:
        out = f'store/screenshots/{lang}'
        os.makedirs(out, exist_ok=True)
        for i in range(len(FILES)):
            make(lang, i).save(f'{out}/{i + 1:02d}.png')
    print('done')
