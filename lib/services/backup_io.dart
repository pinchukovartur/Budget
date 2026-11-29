import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Запись выгрузок в файлы и выбор файла копии.
abstract class BackupIo {
  static const _android = MethodChannel('budget/export');

  /// Сохраняет текст в «Загрузки» (Android), иначе — в папку приложения
  /// BudgetApp/Exports. Возвращает путь для показа пользователю.
  static Future<String> save(
      String fileName, String content, String mimeType) async {
    if (Platform.isAndroid) {
      try {
        final path = await _android.invokeMethod<String>('saveToDownloads', {
          'fileName': fileName,
          'content': content,
          'mimeType': mimeType,
        });
        if (path != null) return path;
      } on PlatformException {
        // Фолбэк ниже.
      }
    }
    final base = await getApplicationDocumentsDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory('${base.path}${sep}BudgetApp${sep}Exports');
    await dir.create(recursive: true);
    final file = File('${dir.path}$sep$fileName');
    await file.writeAsString(content, flush: true);
    return file.path;
  }

  /// Диалог выбора JSON-файла. null — выбор отменён;
  /// исключение — файл не прочитался.
  static Future<String?> pickJson() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = picked?.path;
    if (path == null) return null;
    return File(path).readAsString();
  }
}
