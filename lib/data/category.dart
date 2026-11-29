import 'package:pinch_l10n/pinch_l10n.dart';

/// Категория расходов. Имя — идентификатор: записи ссылаются на категорию
/// по имени, переименование обновляет и записи (как в прототипе).
class Category {
  Category({required this.name, required this.color, this.limit = 0});

  String name;

  /// Цвет в формате 0xFFRRGGBB.
  int color;

  /// Лимит в месяц, 0 — без лимита.
  int limit;

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        name: json['name'] as String? ?? '',
        color: _parseColor(json['color']),
        limit: (json['limit'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'color':
            '#${color.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
        'limit': limit,
      };

  static int _parseColor(Object? raw) {
    if (raw is int) return 0xFF000000 | raw;
    if (raw is String && raw.startsWith('#') && raw.length == 7) {
      return 0xFF000000 | int.parse(raw.substring(1), radix: 16);
    }
    return 0xFF8A8578;
  }
}

/// Стартовый набор категорий из прототипа.
List<Category> seedCategories() => [
      Category(name: tr('Жильё'), color: 0xFF6E5A8C, limit: 22000),
      Category(name: tr('Продукты'), color: 0xFF2E6F55, limit: 20000),
      Category(name: tr('Кафе'), color: 0xFFB4462F, limit: 8000),
      Category(name: tr('Транспорт'), color: 0xFF3A5C86, limit: 7000),
      Category(name: tr('Здоровье'), color: 0xFF2F7A7A, limit: 5000),
      Category(name: tr('Подписки'), color: 0xFF8C5A6E, limit: 1500),
      Category(name: tr('Одежда'), color: 0xFF7A6A4F),
      Category(name: tr('Дом и быт'), color: 0xFF4F7A5E),
      Category(name: tr('Развлечения'), color: 0xFF8C4F7A),
      Category(name: tr('Прочее'), color: 0xFF8A8578, limit: 6000),
    ];

/// Палитра для новых категорий.
const categoryPalette = [
  0xFF2E6F55,
  0xFFB4462F,
  0xFF3A5C86,
  0xFF6E5A8C,
  0xFF2F7A7A,
  0xFF8C5A6E,
  0xFF7A6A4F,
  0xFF8A8578,
  0xFF9C6B3F,
  0xFF4F7A5E,
];
