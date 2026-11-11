import 'dart:convert';

import 'package:flutter/services.dart';

/// Канал к нативному виджету рабочего стола (MainActivity.kt).
///
/// [update] передаёт виджету свежую сводку; [onAction] получает команды из
/// виджета — например, «+ Расход» открывает окно новой траты.
class HomeWidget {
  static const _channel = MethodChannel('budget/widget');

  /// Обновить виджеты. Ошибки глушим: нет виджета или платформа не Android —
  /// приложение работает как обычно.
  static Future<void> update(Map<String, Object?> summary) async {
    try {
      await _channel.invokeMethod('update', jsonEncode(summary));
    } on MissingPluginException {
      // iOS, тесты, десктоп — виджетов нет.
    } on PlatformException {
      // Виджет не обновился — не повод ломать сохранение.
    }
  }

  /// Попросить лаунчер добавить виджет на рабочий стол. false — лаунчер так
  /// не умеет или это не Android.
  static Future<bool> pin() async {
    try {
      return await _channel.invokeMethod<bool>('pin') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Команда, с которой приложение открыли из виджета (холодный старт).
  static Future<String?> initialAction() async {
    try {
      return await _channel.invokeMethod<String>('initialAction');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Команды из виджета, пока приложение уже открыто.
  static void onAction(void Function(String action) handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'action' && call.arguments is String) {
        handler(call.arguments as String);
      }
    });
  }
}
