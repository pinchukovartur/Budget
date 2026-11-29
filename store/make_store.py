#!/usr/bin/env python3
"""Материалы для Google Play: значок 512x512 и картинка для описания
(feature graphic) 1024x500.

Композиция как у QuizExcellence (store/make_store.py там): иконка слева,
название шрифтом Akrobat и зелёная черта. Фон — тот же тёмно-синий, что
у иконки: картинка читается одним цветом, иконка без рамки и свечения.

Запуск:  python3 store/make_store.py [lang ...]  → store/screenshots/<lang>/
"""

import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'store')
FONT = os.path.join(ROOT, 'assets', 'fonts', 'Akrobat-Bold.otf')
ICON = os.path.join(ROOT, 'store', 'source', 'app_icon_source.png')

FEATURE = (1024, 500)
PHONE = (1080, 1920)          # 9:16, требование Google Play к скриншотам
RAW = os.path.join(ROOT, 'store', 'raw')
SHOTS_OUT = os.path.join(ROOT, 'store', 'screenshots')

# Скриншоты — на фоне светлой темы приложения (lightPalette): тёмно-синий
# на всей площади кадра был слишком густым. Сверху чуть светлее,
# за телефоном — мягкое зелёное и бирюзовое свечение.
SHOT_BG_TOP = (220, 228, 245)     # #DCE4F5
SHOT_BG_BOTTOM = (201, 212, 236)  # #C9D4EC — фон светлой темы
SHOT_TEXT = (18, 22, 34)
SHOT_MUTED = (78, 90, 120)
SHOT_ACCENT = (47, 122, 77)       # #2F7A4D — зелёный светлой темы
GLOW_GREEN = (93, 190, 126)       # #5DBE7E
GLOW_TEAL = (30, 191, 163)        # #1EBFA3

# Сырые кадры эмулятора (store/demo/shoot.py) по порядку; подписи —
# store_texts.TEXTS[lang]['shots'].
SHOTS = ['01_home.png', '02_calendar.png', '03_daily.png', '04_monthly.png',
         '05_planned.png', '06_income.png', '07_stats.png', '08_light.png']

# Фон иконки (замерен по краям store/source/app_icon_source.png).
BG = (4, 37, 80)             # #042550
TEXT = (255, 255, 255)
ACCENT = (93, 190, 126)      # #5DBE7E — зелёный приложения
MUTED = (168, 188, 222)      # подзаголовок — светлый синий
CHIP = (16, 56, 108)         # плашки чуть светлее фона
CHIP_LINE = (40, 84, 140)

# Название, слоган и плашки разделов — из store_texts по языку.
NAME = SLOGAN = ''
CHIPS = []

# Akrobat — латиница и кириллица; для CJK — системные шрифты macOS
# (путь, индекс начертания в .ttc).
FONT_SPEC = FONT
CJK = {
    'ja': ('/System/Library/Fonts/Hiragino Sans GB.ttc', 2),
    'zh': ('/System/Library/Fonts/Hiragino Sans GB.ttc', 2),
    'zht': ('/System/Library/Fonts/Hiragino Sans GB.ttc', 2),
    'ko': ('/System/Library/Fonts/AppleSDGothicNeo.ttc', 6),
}
FEATURE_OUT = os.path.join(OUT, 'feature_graphic.png')


def ttf(size):
    if isinstance(FONT_SPEC, tuple):
        return ImageFont.truetype(FONT_SPEC[0], size, index=FONT_SPEC[1])
    return ImageFont.truetype(FONT_SPEC, size)


def use_lang(lang):
    global RAW, SHOTS_OUT, FEATURE_OUT, NAME, SLOGAN, CHIPS, FONT_SPEC, CAPTIONS
    from store_texts import TEXTS
    t = TEXTS[lang]

    def nb(x):
        # В Akrobat нет неразрывного пробела (французское « ?»).
        return x.replace('\u00a0', ' ').replace('\u202f', ' ')

    NAME, SLOGAN, CHIPS = nb(t['name']), nb(t['slogan']), [nb(c) for c in t['chips']]
    CAPTIONS = [(nb(a), nb(b)) for a, b in t['shots']]
    FONT_SPEC = CJK.get(lang, FONT)
    RAW = os.path.join(ROOT, 'store', 'raw', lang)
    SHOTS_OUT = os.path.join(ROOT, 'store', 'screenshots', lang)
    FEATURE_OUT = os.path.join(SHOTS_OUT, 'feature_graphic.png')


# Сглаживание скруглений: рисуем крупно и уменьшаем.
SS = 4


def scene(size):
    """Фон: сплошной цвет фона иконки."""
    return Image.new('RGBA', size, (*BG, 255))


def rounded_mask(size, radius):
    big = Image.new('L', (size * SS, size * SS), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        [0, 0, size * SS - 1, size * SS - 1], radius=radius * SS, fill=255)
    return big.resize((size, size), Image.LANCZOS)


def rounded_outline(size, radius, color, width):
    big = Image.new('RGBA', (size * SS, size * SS), (0, 0, 0, 0))
    ImageDraw.Draw(big).rounded_rectangle(
        [0, 0, size * SS - 1, size * SS - 1],
        radius=radius * SS, outline=color, width=width * SS)
    return big.resize((size, size), Image.LANCZOS)


def rounded_icon(size, radius):
    icon = Image.open(ICON).convert('RGBA').resize((size, size), Image.LANCZOS)
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    out.paste(icon, (0, 0), rounded_mask(size, radius))
    return out


def fit(draw, text, max_w, start, floor=20):
    size = start
    while size > floor:
        font = ttf(size)
        if draw.textlength(text, font=font) <= max_w:
            return font
        size -= 2
    return ttf(floor)


def make_icon():
    """Значок Google Play: квадрат без скруглений — маску кладёт магазин."""
    icon = Image.open(ICON).convert('RGBA').resize((512, 512), Image.LANCZOS)
    icon.save(os.path.join(OUT, 'icon_512.png'), optimize=True)
    print('   %-22s 512x512' % 'icon_512.png')


def make_feature():
    w, h = FEATURE
    img = scene((w, h))

    size = 280
    ix, iy = 76, (h - size) // 2
    radius = 62

    # Фон иконки совпадает с фоном картинки — она встаёт без рамки.
    # Края растушёваны: у исходника фон чуть неоднородный, и иначе
    # проступал бы квадрат.
    icon = Image.open(ICON).convert('RGBA').resize((size, size), Image.LANCZOS)
    pad = 26
    mask = Image.new('L', (size, size), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [pad, pad, size - pad, size - pad], radius=radius, fill=255)
    icon.putalpha(mask.filter(ImageFilter.GaussianBlur(14)))
    img.alpha_composite(icon, (ix, iy))

    draw = ImageDraw.Draw(img)
    tx = ix + size + 56
    avail = w - tx - 50

    f_name = fit(draw, NAME, avail, 96)
    f_slog = fit(draw, SLOGAN, avail, 34)
    # Плашки: все четыре в одну строку — при нехватке места мельче.
    chip_size, chip_pad = 24, 18
    while True:
        f_chip = ttf(chip_size)
        total = sum(draw.textlength(c, font=f_chip) + chip_pad * 2
                    for c in CHIPS) + 12 * (len(CHIPS) - 1)
        if total <= w - 40 - (ix + size + 56) or chip_size <= 14:
            break
        chip_size -= 1
        chip_pad = max(10, chip_pad - 1)

    chip_h = 42
    block = f_name.size + 16 + f_slog.size + 22 + 8 + 28 + chip_h
    ty = (h - block) // 2

    draw.text((tx, ty), NAME, font=f_name, fill=TEXT)
    sy = ty + f_name.size + 16
    draw.text((tx, sy), SLOGAN, font=f_slog, fill=MUTED)
    dy = sy + f_slog.size + 22
    draw.rounded_rectangle([tx, dy, tx + 86, dy + 8], radius=4, fill=ACCENT)

    # Плашки разделов — как карточки приложения.
    cy = dy + 8 + 28
    cx = tx
    for text in CHIPS:
        tw = draw.textlength(text, font=f_chip)
        cw = int(tw + chip_pad * 2)
        if cx + cw > w - 40:
            break
        draw.rounded_rectangle([cx, cy, cx + cw, cy + chip_h],
                               radius=chip_h // 2, fill=CHIP,
                               outline=CHIP_LINE, width=2)
        draw.text((cx + chip_pad, cy + (chip_h - f_chip.size) / 2 - 2), text,
                  font=f_chip, fill=TEXT)
        cx += cw + 12

    os.makedirs(os.path.dirname(FEATURE_OUT), exist_ok=True)
    img.convert('RGB').save(FEATURE_OUT, optimize=True)
    print('   %-22s %dx%d' % ('feature_graphic.png', w, h))


def rounded_mask_wh(w, h, radius):
    big = Image.new('L', (w * SS, h * SS), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        [0, 0, w * SS - 1, h * SS - 1], radius=radius * SS, fill=255)
    return big.resize((w, h), Image.LANCZOS)


def framed(path, target_w, radius, bezel):
    """Скриншот в тёмном корпусе со скруглением, без растяжения."""
    shot = Image.open(path).convert('RGB')
    inner_w = target_w - bezel * 2
    inner_h = round(shot.height * inner_w / shot.width)
    shot = shot.resize((inner_w, inner_h), Image.LANCZOS)
    body_h = inner_h + bezel * 2
    body = Image.new('RGBA', (target_w, body_h), (0, 0, 0, 0))
    big = Image.new('RGBA', (target_w * SS, body_h * SS), (0, 0, 0, 0))
    ImageDraw.Draw(big).rounded_rectangle(
        [0, 0, target_w * SS - 1, body_h * SS - 1],
        radius=(radius + bezel) * SS,
        fill=(14, 18, 28, 255), outline=(255, 255, 255, 46), width=2 * SS)
    body.alpha_composite(big.resize((target_w, body_h), Image.LANCZOS))
    body.paste(shot, (bezel, bezel), rounded_mask_wh(inner_w, inner_h, radius))
    return body


def centered(draw, text, font, y, w, fill):
    draw.text(((w - draw.textlength(text, font=font)) / 2, y),
              text, font=font, fill=fill)


def shot_scene(size, phone_box):
    """Светлый фон со свечением за телефоном и под заголовком."""
    w, h = size
    grad = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / (h - 1)
        grad.putpixel((0, y), tuple(
            int(SHOT_BG_TOP[i] + (SHOT_BG_BOTTOM[i] - SHOT_BG_TOP[i]) * t)
            for i in range(3)))
    img = grad.resize((w, h)).convert('RGBA')

    x0, y0, x1, y1 = phone_box

    def glow(color, box, alpha, blur):
        # Размываем только маску, цвет сплошной: иначе прозрачный чёрный
        # подмешивается при размытии и даёт серые разводы.
        nonlocal img
        mask = Image.new('L', (w, h), 0)
        ImageDraw.Draw(mask).ellipse(box, fill=alpha)
        layer = Image.new('RGBA', (w, h), (*color, 255))
        layer.putalpha(mask.filter(ImageFilter.GaussianBlur(blur)))
        img = Image.alpha_composite(img, layer)

    # Белый блик под заголовком — текст «стоит на свету».
    glow((255, 255, 255), [w * 0.05, -h * 0.08, w * 0.95, h * 0.18], 170, 90)
    # Зелёный ореол вокруг телефона, бирюзовый — ниже и правее.
    glow(GLOW_GREEN, [x0 - 150, y0 + 80, x1 + 150, y1 - 80], 120, 120)
    glow(GLOW_TEAL, [x0 + 60, y0 + (y1 - y0) * 0.5, x1 + 240, y1 + 140],
         90, 120)
    return img


def make_shot(raw_name, title, subtitle, out_name):
    w, h = PHONE
    img = Image.new('RGBA', PHONE)
    draw = ImageDraw.Draw(img)
    max_w = w - int(w * 0.07) * 2

    f_title = fit(draw, title, max_w, int(w * 0.082))
    y = int(h * 0.045)
    f_sub = fit(draw, subtitle, max_w, int(w * 0.040))
    y2 = y + f_title.size + int(h * 0.012)
    dash_y = y2 + f_sub.size + int(h * 0.020)
    dash = int(w * 0.042)

    # Телефон: по высоте влезает в остаток кадра.
    top = dash_y + int(h * 0.035)
    bezel = max(10, int(w * 0.013))
    radius = int(w * 0.04)
    src = Image.open(os.path.join(RAW, raw_name))
    avail_h = h - top - int(h * 0.03)
    body_w = min(int(w * 0.74),
                 int((avail_h - bezel * 2) * src.width / src.height)
                 + bezel * 2)
    body = framed(os.path.join(RAW, raw_name), body_w, radius, bezel)
    bx = (w - body_w) // 2

    img = shot_scene(PHONE, (bx, top, bx + body_w, top + body.height))
    draw = ImageDraw.Draw(img)
    centered(draw, title, f_title, y, w, SHOT_TEXT)
    centered(draw, subtitle, f_sub, y2, w, SHOT_MUTED)
    draw.rounded_rectangle([w / 2 - dash, dash_y, w / 2 + dash, dash_y + 8],
                           radius=4, fill=SHOT_ACCENT)

    shadow = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [bx, top + 22, bx + body_w, top + body.height + 22],
        radius=radius + bezel, fill=(20, 30, 60, 90))
    img = Image.alpha_composite(img, shadow.filter(ImageFilter.GaussianBlur(28)))
    img.alpha_composite(body, (bx, top))

    os.makedirs(SHOTS_OUT, exist_ok=True)
    img.convert('RGB').save(os.path.join(SHOTS_OUT, out_name), optimize=True)
    print('   %-22s %dx%d' % (out_name, w, h))


def make_shots():
    for raw_name, (title, subtitle) in zip(SHOTS, CAPTIONS):
        if os.path.exists(os.path.join(RAW, raw_name)):
            make_shot(raw_name, title, subtitle, raw_name)


if __name__ == '__main__':
    import sys
    from store_texts import TEXTS
    make_icon()
    for lang in sys.argv[1:] or list(TEXTS):
        print(lang)
        use_lang(lang)
        make_feature()
        make_shots()
