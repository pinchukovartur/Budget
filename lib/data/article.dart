import 'package:pinch_l10n/pinch_l10n.dart';

/// Статья бюджета: группирует ежемесячные платежи (Дом, Автомобиль, Дети…)
/// и задаёт общий лимит. Платежи ссылаются на статью по id, поэтому
/// переименование ничего не ломает.
class Article {
  Article({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.limit = 0,
    this.archived = false,
  });

  final String id;
  String name;

  /// Ключ из [articleIcons].
  String icon;

  /// Цвет в формате 0xFFRRGGBB.
  int color;

  /// Лимит в месяц, 0 — без лимита.
  int limit;

  /// Статья в архиве скрыта, её платежи уходят в «Без статьи».
  bool archived;

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        icon: json['icon'] as String? ?? 'house',
        color: (json['color'] as num?)?.toInt() ?? articlePalette.first,
        limit: (json['limit'] as num?)?.toInt() ?? 0,
        archived: json['archived'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'limit': limit,
        'archived': archived,
      };
}

/// Иконки статей из дизайна (ключи — имена lucide-иконок макета).
const articleIconKeys = [
  'house',
  'car',
  'baby',
  'trees',
  'plug-zap',
  'paw-print',
  'sprout',
  'graduation-cap',
  'heart-pulse',
  'plane',
  'dumbbell',
  'gift',
];

/// Палитра статей — категориальные цвета дизайн-системы (--cat-*).
const articlePalette = [
  0xFF13726B,
  0xFFC9733A,
  0xFF3F72B5,
  0xFFB8495B,
  0xFF6E8B3D,
  0xFF8A5CB5,
  0xFFC79A1E,
  0xFF7C7A3A,
];

/// Стартовые статьи из дизайна, без лимитов.
List<Article> seedArticles() => [
      Article(id: 'a1', name: tr('Дом'), icon: 'house', color: 0xFF13726B),
      Article(id: 'a2', name: tr('ЖКХ'), icon: 'plug-zap', color: 0xFFC79A1E),
      Article(id: 'a3', name: tr('Автомобиль'), icon: 'car', color: 0xFF5A6B85),
      Article(id: 'a4', name: tr('Дети'), icon: 'baby', color: 0xFF3F72B5),
    ];
