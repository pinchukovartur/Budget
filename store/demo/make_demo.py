#!/usr/bin/env python3
"""Демо-бюджет для скриншотов магазина: два прошлых месяца целиком и
текущий до сегодняшнего дня (дата эмулятора). Реальные данные в кадр
не попадают. Пользовательские строки (магазины, платежи, банки)
переводятся по demo_i18n.json, категории — по l10n/strings.csv.

Запуск:  python3 store/demo/make_demo.py [lang] [yyyy-mm-dd]
         → store/demo/budget.json
Залить на эмулятор (нужна debug-сборка, run-as):
  adb push store/demo/budget.json /data/local/tmp/budget.json
  adb shell run-as com.pinchukov.budget sh -c \
    'mkdir -p app_flutter/BudgetApp && cp /data/local/tmp/budget.json app_flutter/BudgetApp/budget.json'
"""

import csv
import datetime
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'budget.json')
LANG = sys.argv[1] if len(sys.argv) > 1 else 'ru'
TODAY = sys.argv[2] if len(sys.argv) > 2 else datetime.date.today().isoformat()
_y, _m, TODAY_D = (int(x) for x in TODAY.split('-'))


def _mk(k):
    t = _y * 12 + _m - 1 + k
    return f'{t // 12}-{t % 12 + 1:02d}'


MONTHS = [_mk(-2), _mk(-1), _mk(0)]
CUR_M = MONTHS[2]
NEXT_M = _mk(1)
# Валюта: у приложения BYN, RUB, USD, EUR.
CURRENCY = {'ru': 'BYN', 'de': 'EUR', 'fr': 'EUR', 'it': 'EUR',
            'es': 'EUR'}.get(LANG, 'USD')

_I18N = json.load(open(os.path.join(HERE, 'demo_i18n.json'), encoding='utf-8'))
_CSV = {}
with open(os.path.join(HERE, '..', '..', 'l10n', 'strings.csv'),
          encoding='utf-8') as f:
    for row in csv.DictReader(f):
        _CSV[row['ru']] = row


def T(s):
    """Строка демо на языке LANG (« · 10-го» и т. п. — отдельно)."""
    if LANG == 'ru':
        return s
    if s in _I18N:
        return _I18N[s][LANG]
    if s in _CSV and _CSV[s].get(LANG):
        return _CSV[s][LANG]
    raise KeyError(s)

rnd = random.Random(42)
_id = 0


def nid(p='d'):
    global _id
    _id += 1
    return f'{p}{_id}'


CATS = [
    ('Жильё', '#7E6BB8', 1200),
    ('Продукты', '#4CAF6E', 900),
    ('Кафе', '#E0644A', 250),
    ('Транспорт', '#3F8FD6', 200),
    ('Здоровье', '#2BB3A3', 150),
    ('Подписки', '#C86B9A', 50),
    ('Одежда', '#D9A33B', 0),
    ('Дом и быт', '#6FA05A', 0),
    ('Развлечения', '#9C6BD6', 0),
    ('Прочее', '#8A93A5', 200),
]

txs = []


def tx(date, title, cat, amount, kind='expense', **extra):
    t = {'id': nid('t'), 'date': date, 'title': T(title),
         'cat': T(cat) if cat else '', 'amount': amount, 'type': kind}
    t.update(extra)
    txs.append(t)


def past(m, d):
    """День уже наступил (для текущего месяца — не позже сегодня)."""
    return m != CUR_M or d <= TODAY_D


# Повседневные траты: (категория, названия, диапазон суммы, в месяц).
DAILY = [
    ('Продукты', ['Евроопт', 'Гиппо', 'Корона', 'Рынок', 'Санта'], (12, 48), 14),
    ('Кафе', ['Кофейня', 'Обед', 'Пицца', 'Суши'], (6, 28), 6),
    ('Транспорт', ['Метро', 'Такси', 'Бензин'], (3, 70), 7),
    ('Здоровье', ['Аптека', 'Стоматолог'], (12, 90), 2),
    ('Одежда', ['Куртка', 'Кроссовки', 'Футболки'], (40, 180), 1),
    ('Дом и быт', ['Хозтовары', 'Посуда', 'Лампочки'], (10, 60), 2),
    ('Развлечения', ['Кино', 'Боулинг', 'Концерт'], (15, 80), 2),
    ('Прочее', ['Подарок', 'Почта', 'Ремонт обуви'], (10, 60), 2),
]

for m in MONTHS:
    last = TODAY_D if m == CUR_M else 28
    share = last / 30
    for cat, names, (lo, hi), n in DAILY:
        for _ in range(max(1, round(n * share))):
            day = rnd.randint(1, last)
            tx(f'{m}-{day:02d}', rnd.choice(names), cat, rnd.randint(lo, hi))
# Сегодня уже есть пара трат — карточка дня не пустая.
tx(TODAY, 'Кофейня', 'Кафе', 6)
tx(TODAY, 'Евроопт', 'Продукты', 34)

# Ежемесячные платежи по статьям.
ARTICLES = [
    {'id': 'a1', 'name': T('Дом'), 'icon': 'house', 'color': 0xFF13726B,
     'limit': 1100, 'archived': False},
    {'id': 'a2', 'name': T('ЖКХ'), 'icon': 'plug-zap', 'color': 0xFFC79A1E,
     'limit': 260, 'archived': False},
    {'id': 'a3', 'name': T('Автомобиль'), 'icon': 'car', 'color': 0xFF5A6B85,
     'limit': 150, 'archived': False},
    {'id': 'a4', 'name': T('Дети'), 'icon': 'baby', 'color': 0xFF3F72B5,
     'limit': 200, 'archived': False},
]

PAYMENTS = [
    # id, название, категория, сумма, день, статья, из источника
    ('p1', 'Аренда квартиры', 'Жильё', 950, 5, 'a1', ''),
    ('p2', 'Коммунальные', 'Жильё', 165, 15, 'a2', ''),
    ('p3', 'Интернет', 'Подписки', 28, 12, 'a2', 's_cash'),
    ('p4', 'Мобильная связь', 'Подписки', 25, 20, 'a2', 's_dep'),
    ('p5', 'Страховка авто', 'Транспорт', 60, 18, 'a3', ''),
    ('p6', 'Бассейн ребёнку', 'Здоровье', 120, 3, 'a4', 's_garage'),
    ('p7', 'Подписка на музыку', 'Подписки', 12, 25, 'a2', 's_cash'),
]
payments = [
    {'id': i, 'title': T(t), 'cat': T(c), 'amount': a, 'due': d,
     'article': ar, **({'fundedBy': f} if f else {}), 'start': MONTHS[0]}
    for i, t, c, a, d, ar, f in PAYMENTS
]

for m in MONTHS:
    for i, t, c, a, d, ar, f in PAYMENTS:
        if not past(m, d):
            continue
        # Коммуналка в прошлом месяце вышла чуть больше плана — видно факт.
        amount = a + (12 if (i == 'p2' and m == MONTHS[1]) else 0)
        tx(f'{m}-{d:02d}', t, c, amount, payment=i)

# Источники дохода. currency '₽' — базовая валюта бюджета (passive.dart).
PASSIVE = [
    {'id': 's_sal', 'type': 'salary', 'title': T('Зарплата'), 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 3200, 'currency': '₽', 'fx': 1,
     'days': [5], 'capitalize': False, 'expect': True, 'start': MONTHS[0]},
    {'id': 's_adv', 'type': 'salary', 'title': T('Аванс'), 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 1600, 'currency': '₽', 'fx': 1,
     'days': [20], 'capitalize': False, 'expect': True, 'start': MONTHS[0]},
    {'id': 's_dep', 'type': 'deposit', 'title': T('Резервный вклад'),
     'bank': T('Приорбанк'), 'capital': 15000, 'rate': 9, 'amount': 112.5,
     'currency': '₽', 'fx': 1, 'days': [10, 25], 'capitalize': False,
     'expect': True, 'start': MONTHS[0]},
    {'id': 's_cap', 'type': 'deposit', 'title': T('Накопительный вклад'),
     'bank': T('Беларусбанк'), 'capital': 500, 'rate': 4, 'amount': 0,
     **({'currency': 'USD', 'fx': 3.25} if CURRENCY == 'BYN' else
        {'currency': '₽', 'fx': 1, 'capital': 5000}),
     'days': [1], 'capitalize': True,
     'expect': True, 'open': f'{_y - (1 if _m < 6 else 0)}-05-15',
     'close': f'{_y + (0 if _m < 6 else 1)}-05-15', 'start': MONTHS[0]},
    {'id': 's_garage', 'type': 'rent', 'title': T('Аренда гаража'),
     'bank': '', 'capital': 0, 'rate': 0, 'amount': 150, 'currency': '₽',
     'fx': 1, 'days': [3], 'capitalize': False, 'expect': True,
     'start': MONTHS[0]},
    {'id': 's_cash', 'type': 'other', 'title': T('Кешбэк'), 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 40, 'currency': '₽', 'fx': 1,
     'days': [28], 'capitalize': False, 'expect': True, 'start': MONTHS[0]},
]
for s in PASSIVE:
    s['paidThrough'] = TODAY

PAYOUTS = [
    # источник, день, сумма, название
    ('s_sal', 5, 3200, T('Зарплата')),
    ('s_adv', 20, 1600, T('Аванс')),
    ('s_dep', 10, 56, T('Резервный вклад')),
    ('s_dep', 25, 57, T('Резервный вклад')),
    ('s_garage', 3, 150, T('Аренда гаража')),
    ('s_cash', 28, 40, T('Кешбэк')),
]
for m in MONTHS:
    for sid, d, a, title in PAYOUTS:
        if not past(m, d):
            continue
        # В прошлом месяце зарплату дали с премией — план/факт в «Доходах».
        amount = a + (180 if (sid == 's_sal' and m == MONTHS[1]) else 0)
        txs.append({'id': nid('t'), 'date': f'{m}-{d:02d}', 'title': title,
                    'cat': '', 'amount': amount, 'type': 'income',
                    'passive': sid})

# Разовые доходы.
tx(f'{MONTHS[1]}-14', 'Подработка', '', 350, 'income')
tx(f'{CUR_M}-02', 'Продал велосипед', '', 220, 'income')

# Накопления: цели и резерв, взносы каждый месяц.
STASHES = [
    {'id': 'g1', 'kind': 'goal', 'title': T('Отпуск на море'), 'goal': 3000,
     'deposit': '', 'archived': False},
    {'id': 'g2', 'kind': 'goal', 'title': T('Новый ноутбук'), 'goal': 2200,
     'deposit': '', 'archived': False},
    {'id': 'g3', 'kind': 'reserve', 'title': T('Резервный вклад'),
     'goal': 20000, 'deposit': 's_dep', 'archived': False},
]
for m in MONTHS:
    if past(m, 6):
        tx(f'{m}-06', 'Отпуск на море', '', 400, 'saving', stash='g1')
    if past(m, 21):
        tx(f'{m}-21', 'Новый ноутбук', '', 250, 'saving', stash='g2')

# Запланированные покупки: одна в этом месяце впереди, одна — в следующем.
PLANNED = [
    {'id': 'pl1', 'title': T('Подарок маме на юбилей'), 'amount': 180,
     'cat': T('Прочее'), 'date': f'{CUR_M}-26'},
    {'id': 'pl2', 'title': T('Зимние шины'), 'amount': 420,
     'cat': T('Транспорт'), 'date': f'{NEXT_M}-05'},
]

data = {
    'cats': [{'name': T(n), 'color': c, 'limit': l} for n, c, l in CATS],
    'txs': sorted(txs, key=lambda t: t['date']),
    'articles': ARTICLES,
    'payments': payments,
    'passive': PASSIVE,
    'planned': PLANNED,
    'stashes': STASHES,
    'plan': 4000,
    'reminder': False,
    'currency': CURRENCY,
    'theme': os.environ.get('DEMO_THEME', 'dark'),
    'showTips': False,
    'language': LANG,
}

with open(OUT, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=1)
print('demo:', LANG, TODAY, CURRENCY, len(txs), 'записей')
