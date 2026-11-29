#!/usr/bin/env python3
"""Сырые кадры для стора на всех языках: демо-бюджет (make_demo.py)
заливается в debug-сборку на эмуляторе, экраны снимаются тапами
в store/raw/<lang>/. Дата эмулятора — середина месяца (иначе лимит на
день и календарь выглядят скучно); демо строится от неё.

    python3 -I store/demo/shoot.py en de ja      # без аргументов — все языки
"""
import os
import subprocess
import sys
import time

ADB = os.path.expanduser('~/Library/Android/sdk/platform-tools/adb')
PKG = 'com.pinchukov.budget'
ACT = f'{PKG}/com.pinchukovartur.budget.MainActivity'
HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(os.path.dirname(HERE), 'raw')
LANGS = ['ru', 'en', 'de', 'fr', 'it', 'es', 'pt', 'ja', 'ko', 'zh', 'zht']
# Нижняя навигация (y) и вкладки «Расходов» (y) при 1080x2400.
TAB_Y, SUB_Y = 2253, 341
TAB_X = {'daily': 115, 'calendar': 304, 'home': 540, 'income': 771, 'more': 960}


def sh(*a):
    return subprocess.run([ADB, 'shell', *a], capture_output=True, text=True).stdout


def tap(x, y, wait=2.0):
    sh('input', 'tap', str(x), str(y))
    time.sleep(wait)


def shot(path):
    with open(path, 'wb') as f:
        f.write(subprocess.run([ADB, 'exec-out', 'screencap', '-p'],
                               capture_output=True).stdout)


def demo_status_bar():
    sh('settings', 'put', 'global', 'sysui_demo_allowed', '1')
    for extra in (['-e', 'command', 'enter'],
                  ['-e', 'command', 'clock', '-e', 'hhmm', '0930'],
                  ['-e', 'command', 'network', '-e', 'mobile', 'hide'],
                  ['-e', 'command', 'notifications', '-e', 'visible', 'false'],
                  ['-e', 'command', 'battery', '-e', 'level', '100', '-e', 'plugged', 'false']):
        sh('am', 'broadcast', '-a', 'com.android.systemui.demo', *extra)


def seed(lang, theme='dark'):
    today = sh('date', '+%Y-%m-%d').strip()
    subprocess.run([sys.executable, '-I', os.path.join(HERE, 'make_demo.py'), lang, today],
                   check=True, env={**os.environ, 'DEMO_THEME': theme},
                   capture_output=True)
    subprocess.run([os.path.join(HERE, 'push.sh')], check=True, capture_output=True)
    time.sleep(22)


def shoot(lang):
    out = os.path.join(RAW, lang)
    os.makedirs(out, exist_ok=True)
    seed(lang)
    shot(f'{out}/01_home.png')
    tap(TAB_X['calendar'], TAB_Y)
    shot(f'{out}/02_calendar.png')
    tap(TAB_X['daily'], TAB_Y)
    shot(f'{out}/03_daily.png')
    tap(539, SUB_Y)                     # «Ежемесячные»
    shot(f'{out}/04_monthly.png')
    tap(869, SUB_Y)                     # «Запланированные»
    shot(f'{out}/05_planned.png')
    tap(TAB_X['income'], TAB_Y)
    shot(f'{out}/06_income.png')
    tap(TAB_X['more'], TAB_Y)
    tap(539, 544)                       # «Статистика»
    shot(f'{out}/07_stats.png')
    seed(lang, 'light')
    shot(f'{out}/08_light.png')


if __name__ == '__main__':
    demo_status_bar()
    for lang in sys.argv[1:] or LANGS:
        shoot(lang)
        print(lang, 'ok', flush=True)
