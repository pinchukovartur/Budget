import 'package:pinch_l10n/pinch_l10n.dart';

/// Вид накопления.
enum StashKind {
  /// Копилка на цель: отпуск, техника, ремонт.
  goal,

  /// Кубышка — подушка на чёрный день.
  reserve,

  /// Взнос пополняет вклад из «Доходов».
  deposit;

  String get label => switch (this) {
        goal => tr('Копилка'),
        reserve => tr('Кубышка'),
        deposit => tr('Депозит'),
      };

  String get hint => switch (this) {
        goal => tr('на цель: отпуск, техника, ремонт'),
        reserve => tr('подушка на чёрный день'),
        deposit => tr('взнос пополняет вклад из «Доходов»'),
      };

  static StashKind of(String name) => StashKind.values
      .firstWhere((k) => k.name == name, orElse: () => StashKind.goal);
}

/// Накопление: копилка, кубышка или депозит. Взносы разовые — когда
/// отложили, тогда и записали; из месяца в месяц ничего не повторяется.
/// Каждый взнос хранится записью с [BudgetTx.isSaving] и [BudgetTx.stashId]:
/// он не расход, но уменьшает свободные деньги месяца.
class Stash {
  Stash({
    required this.id,
    required this.kind,
    required this.title,
    this.goal = 0,
    this.depositId = '',
    this.archived = false,
  });

  final String id;
  StashKind kind;
  String title;

  /// Сколько всего хотим собрать; 0 — без цели.
  int goal;

  /// id вклада ([PassiveSource]) для [StashKind.deposit].
  String depositId;

  /// Удалено из списка; взносы остаются в истории и итогах.
  bool archived;

  factory Stash.fromJson(Map<String, dynamic> json) => Stash(
        id: json['id'] as String? ?? '',
        kind: StashKind.of(json['kind'] as String? ?? ''),
        title: json['title'] as String? ?? '',
        goal: (json['goal'] as num?)?.toInt() ?? 0,
        depositId: json['deposit'] as String? ?? '',
        archived: json['archived'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        if (goal > 0) 'goal': goal,
        if (depositId.isNotEmpty) 'deposit': depositId,
        if (archived) 'archived': true,
      };
}
