#!/usr/bin/env python3
"""Демо-бюджет для скриншотов магазина: сентябрь–октябрь целиком и начало
ноября 2026 (на эмуляторе 6 ноября). Реальные данные в кадр не попадают.

Запуск:  python3 store/demo/make_demo.py  → store/demo/budget.json
Залить на эмулятор (нужна debug-сборка, run-as):
  adb push store/demo/budget.json /data/local/tmp/budget.json
  adb shell run-as com.pinchukov.budget sh -c \
    'mkdir -p app_flutter/BudgetApp && cp /data/local/tmp/budget.json app_flutter/BudgetApp/budget.json'
"""

import json
import os
import random

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'budget.json')
TODAY = '2026-11-06'
MONTHS = ['2026-09', '2026-10', '2026-11']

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


def tx(date, title, cat, amount, income=False, **extra):
    t = {'id': nid('t'), 'date': date, 'title': title, 'cat': cat,
         'amount': amount, 'type': 'income' if income else 'expense'}
    t.update(extra)
    txs.append(t)


# Повседневные траты: (категория, названия, диапазон суммы, в месяц).
DAILY = [
    ('Продукты', ['Евроопт', 'Гиппо', 'Корона', 'Рынок', 'Санта'], (18, 75), 14),
    ('Кафе', ['Кофейня', 'Обед', 'Пицца', 'Суши'], (8, 45), 6),
    ('Транспорт', ['Метро', 'Такси', 'Бензин'], (3, 70), 7),
    ('Здоровье', ['Аптека', 'Стоматолог'], (12, 90), 2),
    ('Одежда', ['Куртка', 'Кроссовки', 'Футболки'], (40, 180), 1),
    ('Дом и быт', ['Хозтовары', 'Посуда', 'Лампочки'], (10, 60), 2),
    ('Развлечения', ['Кино', 'Боулинг', 'Концерт'], (15, 80), 2),
    ('Прочее', ['Подарок', 'Почта', 'Ремонт обуви'], (10, 60), 2),
]

for m in MONTHS:
    last = 6 if m == '2026-11' else 30
    share = 6 / 30 if m == '2026-11' else 1
    for cat, names, (lo, hi), n in DAILY:
        for _ in range(max(1, round(n * share)) if share == 1 or cat in (
                'Продукты', 'Кафе', 'Транспорт') else 0):
            day = rnd.randint(1, last)
            tx(f'{m}-{day:02d}', rnd.choice(names), cat, rnd.randint(lo, hi))

# Ежемесячные платежи по статьям.
ARTICLES = [
    {'id': 'a1', 'name': 'Дом', 'icon': 'house', 'color': 0xFF13726B,
     'limit': 1100, 'archived': False},
    {'id': 'a2', 'name': 'ЖКХ', 'icon': 'plug-zap', 'color': 0xFFC79A1E,
     'limit': 260, 'archived': False},
    {'id': 'a3', 'name': 'Автомобиль', 'icon': 'car', 'color': 0xFF5A6B85,
     'limit': 150, 'archived': False},
    {'id': 'a4', 'name': 'Дети', 'icon': 'baby', 'color': 0xFF3F72B5,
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
    {'id': i, 'title': t, 'cat': c, 'amount': a, 'due': d, 'article': ar,
     **({'fundedBy': f} if f else {}), 'start': '2026-09'}
    for i, t, c, a, d, ar, f in PAYMENTS
]

for m in MONTHS:
    for i, t, c, a, d, ar, f in PAYMENTS:
        if m == '2026-11' and d > 6:
            continue
        # Коммуналка в октябре вышла чуть больше плана — видно факт.
        amount = a + (12 if (i == 'p2' and m == '2026-10') else 0)
        tx(f'{m}-{d:02d}', t, c, amount, payment=i)

# Источники дохода.
PASSIVE = [
    {'id': 's_sal', 'type': 'salary', 'title': 'Зарплата', 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 2400, 'currency': '₽', 'fx': 1,
     'days': [5], 'capitalize': False, 'expect': True, 'start': '2026-09'},
    {'id': 's_adv', 'type': 'salary', 'title': 'Аванс', 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 1600, 'currency': '₽', 'fx': 1,
     'days': [20], 'capitalize': False, 'expect': True, 'start': '2026-09'},
    {'id': 's_dep', 'type': 'deposit', 'title': 'Резервный вклад',
     'bank': 'Приорбанк', 'capital': 15000, 'rate': 9, 'amount': 112.5,
     'currency': '₽', 'fx': 1, 'days': [10, 25], 'capitalize': False,
     'expect': True, 'start': '2026-09'},
    {'id': 's_cap', 'type': 'deposit', 'title': 'Накопительный вклад',
     'bank': 'Беларусбанк', 'capital': 500, 'rate': 4, 'amount': 0,
     'currency': 'USD', 'fx': 3.25, 'days': [1], 'capitalize': True,
     'expect': True, 'open': '2026-05-15', 'close': '2027-05-15',
     'start': '2026-05'},
    {'id': 's_garage', 'type': 'rent', 'title': 'Аренда гаража', 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 150, 'currency': '₽', 'fx': 1,
     'days': [3], 'capitalize': False, 'expect': True, 'start': '2026-09'},
    {'id': 's_cash', 'type': 'other', 'title': 'Кешбэк', 'bank': '',
     'capital': 0, 'rate': 0, 'amount': 40, 'currency': '₽', 'fx': 1,
     'days': [28], 'capitalize': False, 'expect': True, 'start': '2026-09'},
]
for s in PASSIVE:
    s['paidThrough'] = TODAY

PAYOUTS = [
    # источник, день, сумма, название
    ('s_sal', 5, 2400, 'Зарплата'),
    ('s_adv', 20, 1600, 'Аванс'),
    ('s_dep', 10, 56, 'Резервный вклад · 10-го'),
    ('s_dep', 25, 57, 'Резервный вклад · 25-го'),
    ('s_garage', 3, 150, 'Аренда гаража'),
    ('s_cash', 28, 40, 'Кешбэк'),
]
for m in MONTHS:
    for sid, d, a, title in PAYOUTS:
        if m == '2026-11' and d > 6:
            continue
        # В октябре зарплату дали с премией — план/факт в «Доходах».
        amount = a + (180 if (sid == 's_sal' and m == '2026-10') else 0)
        tx(f'{m}-{d:02d}', title, '', amount, income=True, passive=sid)

# Разовые доходы.
tx('2026-10-14', 'Подработка', '', 350, income=True)
tx('2026-11-02', 'Продал велосипед', '', 220, income=True)

data = {
    'cats': [{'name': n, 'color': c, 'limit': l} for n, c, l in CATS],
    'txs': sorted(txs, key=lambda t: t['date']),
    'articles': ARTICLES,
    'payments': payments,
    'passive': PASSIVE,
    'plan': 4000,
    'reminder': False,
    'currency': 'BYN',
    'theme': 'dark',
}

with open(OUT, 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=1)
print('demo:', OUT, len(txs), 'записей')
