import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/article.dart';
import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/category.dart';
import '../data/passive.dart';
import '../data/payment.dart';
import '../data/planned.dart';
import '../data/saving.dart';
import '../data/stash.dart';
import '../services/backup.dart';
import '../services/backup_io.dart';
import '../services/budget_math.dart';
import '../services/calendar.dart';
import '../services/capital.dart';
import '../services/fmt.dart';
import '../services/home.dart';
import '../services/home_widget.dart';
import '../services/passive.dart';
import '../services/payments.dart';
import '../services/planned.dart';
import '../services/stash.dart';
import '../services/store.dart';
import '../services/tips.dart';
import '../services/widget_summary.dart';
import 'analytics_screen.dart';
import 'app_colors.dart';
import 'calendar_screen.dart';
import 'savings_ui.dart';
import 'language_sheet.dart';
import 'history_screen.dart';
import 'income_screen.dart';
import 'home_screen.dart';
import 'monthly_screen.dart';
import 'nav.dart';
import 'passive_screen.dart';
import 'planned_screen.dart';
import 'settings_screen.dart';
import 'sheets.dart';
import 'stash_screen.dart';

/// Корневой экран: нижняя навигация из пяти вкладок, раздел «Ещё»
/// с подразделами, кнопка действия вкладки, шторки.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  Store? _store;
  BudgetData? _data;

  AppTab _tab = AppTab.home;

  /// Основные разделы листаются свайпом, как панели хаба в QuizExcellence.
  late final PageController _pages =
      PageController(initialPage: mainTabs.indexOf(AppTab.home));

  /// Идёт прокрутка по нажатию кнопки или жестом по нижней панели:
  /// промежуточные страницы не считаются открытыми.
  bool _jumping = false;
  String _monthKey = monthKeyOf(isoToday());
  String _selectedCat = '';

  /// Открытый вид раздела «Расходы».
  SpendMode _spendMode = SpendMode.daily;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pages.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Категория по умолчанию: «Продукты» — по старому русскому имени
  /// в сохранённых данных или по переведённому, иначе первая.
  String _defaultCat(BudgetData d) {
    final c = d.catByName('Продукты') ?? // l10n-ignore
        d.catByName(tr('Продукты'));
    return c?.name ?? (d.cats.isEmpty ? '' : d.cats.first.name);
  }

  Future<void> _init() async {
    final store = await Store.open();
    final data = await store.load();
    if (!mounted) return;
    cur = AppCurrency.of(data.currency).symbol;
    themeDark.value = data.darkTheme;
    L10n.setLanguage(data.language);
    setState(() {
      _store = store;
      _data = data;
      _selectedCat = _defaultCat(data);
    });
    await _autoCredit();

    // Виджет «Сводка месяца»: «+ Расход» открывает окно новой траты.
    HomeWidget.onAction(_onWidgetAction);
    final action = await HomeWidget.initialAction();
    if (action != null) _onWidgetAction(action);
  }

  void _onWidgetAction(String action) {
    if (!mounted || _data == null) return;
    if (action == 'add_expense') {
      _openSpend(SpendMode.daily);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openTxSheet();
      });
    }
  }

  /// Приложение вернулось из фона — мог наступить день выплаты.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _autoCredit();
  }

  /// Зачисляет выплаты зарплаты и пассивного дохода, день которых наступил.
  Future<void> _autoCredit() async {
    final data = _data;
    if (data == null || _store == null) return;
    final base = DateTime.now().microsecondsSinceEpoch;
    var n = 0;
    final added = autoCredit(data, isoToday(), () => 'a$base-${n++}');
    await _persist();
    if (mounted && added > 0) setState(() {});
  }

  /// Сохраняет данные и обновляет виджет рабочего стола.
  Future<void> _persist() async {
    await _store!.save(_data!);
    await HomeWidget.update(widgetSummary(_data!, isoToday()));
  }

  void _toast(String msg) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(msg,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: AppColors.bg, fontWeight: FontWeight.w500, fontSize: 13)),
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
      width: 280,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
      duration: const Duration(milliseconds: 1800),
    ));
  }

  // ---------- Месяцы ----------

  /// Месяцы с записями — для графика «Аналитики».
  List<String> get _keys => monthKeys(_data!, isoToday());

  /// Листать можно на год вперёд (планирование платежей) и на год назад,
  /// а если записи старше — до самой ранней.
  String get _minMonth {
    final yearAgo = addMonths(monthKeyOf(isoToday()), -12);
    final first = _keys.first;
    return first.compareTo(yearAgo) < 0 ? first : yearAgo;
  }

  String get _maxMonth => addMonths(monthKeyOf(isoToday()), 12);

  String get _mk => _monthKey;

  String get _prevMk => addMonths(_mk, -1);

  bool get _isCurrentMonth => _mk == monthKeyOf(isoToday());

  /// Дата для новых записей: сегодня, либо последний день листаемого месяца.
  String get _quickDate => _isCurrentMonth
      ? isoToday()
      : '$_mk-${daysInMonth(_mk).toString().padLeft(2, '0')}';

  void _shiftMonth(int n) {
    final next = addMonths(_mk, n);
    if (next.compareTo(_minMonth) < 0 || next.compareTo(_maxMonth) > 0) return;
    setState(() => _monthKey = next);
  }

  /// «Март» для текущего года, «Март 2027» — для остальных.
  String get _monthLabel {
    final name = monthsNom[monthNum(_mk) - 1];
    return yearNum(_mk) == yearNum(isoToday()) ? name : '$name ${yearNum(_mk)}';
  }

  // ---------- Записи ----------

  String _newId() => 'x${DateTime.now().microsecondsSinceEpoch}';

  Future<void> _openTxSheet({
    BudgetTx? existing,
    bool income = false,
    String kind = '',
    String amount = '',
    String currency = '',
    String passiveId = '',
    String? date,
  }) async {
    final lastIncome = <String, BudgetTx>{};
    final lastFx = <String, double>{};
    for (final t in [..._data!.txs]..sort((a, b) => a.date.compareTo(b.date))) {
      if (t.isIncome && !t.isLinked) lastIncome[t.title] = t;
      if (t.isForeign) lastFx[t.currency] = t.fx;
    }
    for (final p in _data!.passive) {
      if (p.currency != baseCurrency) {
        if (p.id == passiveId) {
          lastFx[p.currency] = p.fx;
        } else {
          lastFx.putIfAbsent(p.currency, () => p.fx);
        }
      }
    }
    if (existing != null && !existing.isIncome && existing.cat.isNotEmpty) {
      _selectedCat = existing.cat;
    }
    final source = _data!.passiveById(existing?.passiveId ?? passiveId);
    final result = await showAppSheet<TxSheetResult>(
      context,
      TxSheet(
        existing: existing,
        date: existing?.date ?? date ?? _quickDate,
        initialAmount: amount,
        initialCurrency: currency,
        income: income || kind.isNotEmpty,
        initialTitle: kind,
        lastIncome: lastIncome,
        lastFx: lastFx,
        budgetCode: _data!.currency,
        category: _selectedCat,
        catColor: _data!.colorOf(_selectedCat),
        onPickCategory: _pickCategory,
        sourceName: source?.title,
      ),
    );
    if (result == null) return;

    if (result.action == TxSheetAction.source) {
      await _openPassiveSheet(source);
      return;
    }

    if (result.action == TxSheetAction.delete) {
      _data!.txs.removeWhere((t) => t.id == existing!.id);
      await _persist();
      setState(() {});
      _toast(tr('Запись удалена'));
      return;
    }

    final title = result.title.isNotEmpty
        ? result.title
        : (result.isIncome ? tr('Приход') : result.cat);
    if (existing != null) {
      final i = _data!.txs.indexWhere((t) => t.id == existing.id);
      _data!.txs[i] = existing.copyWith(
        date: result.date,
        title: title,
        cat: result.cat,
        amount: result.amount,
        isIncome: result.isIncome,
        currency: result.currency,
        orig: result.orig,
        fx: result.fx,
      );
      await _persist();
      setState(() {});
      _toast(tr('Запись обновлена'));
    } else {
      _data!.txs.add(BudgetTx(
        id: _newId(),
        date: result.date,
        title: title,
        cat: result.cat,
        amount: result.amount,
        isIncome: result.isIncome,
        currency: result.currency,
        orig: result.orig,
        fx: result.fx,
        passiveId: passiveId,
      ));
      await _persist();
      setState(() {});
      _toast(
          tr('Добавлено {amount}', {'amount': '${money(result.amount)} $cur'}));
    }
  }

  // ---------- Категории ----------

  Future<(String, int)?> _pickCategory() async {
    final name = await showAppSheet<String>(
      context,
      CategoryPickerSheet(cats: _data!.cats, selected: _selectedCat),
    );
    if (name == null) return null;
    if (name == createNewSentinel) {
      final created = await _openCatSheet();
      if (created == null) return null;
      return (created.name, created.color);
    }
    setState(() => _selectedCat = name);
    return (name, _data!.colorOf(name));
  }

  /// Создание/редактирование категории. Возвращает сохранённую (для выбора
  /// её в пикере), null — если закрыли или удалили.
  Future<Category?> _openCatSheet({Category? existing}) async {
    final result = await showAppSheet<CatSheetResult>(
      context,
      CatEditSheet(
        existing: existing,
        takenNames: {
          for (final c in _data!.cats)
            if (existing == null || c.name != existing.name) c.name,
        },
      ),
    );
    if (result == null) return null;

    if (result.action == CatSheetAction.delete) {
      // Траты удалённой категории переносятся в «Прочее».
      final fallback = (_data!.catByName('Прочее') ?? // l10n-ignore
                  _data!.catByName(tr('Прочее')))
              ?.name ??
          (_data!.cats.firstWhere((c) => c.name != existing!.name,
              orElse: () => existing!)).name;
      _data!.cats.removeWhere((c) => c.name == existing!.name);
      for (var i = 0; i < _data!.txs.length; i++) {
        if (_data!.txs[i].cat == existing!.name) {
          _data!.txs[i] = _data!.txs[i].copyWith(cat: fallback);
        }
      }
      if (_selectedCat == existing!.name) {
        _selectedCat = _data!.cats.isEmpty ? '' : _data!.cats.first.name;
      }
      await _persist();
      setState(() {});
      _toast(tr('Категория удалена, траты перенесены в «{other}»',
          {'other': fallback}));
      return null;
    }

    if (existing == null) {
      final cat =
          Category(name: result.name, color: result.color, limit: result.limit);
      _data!.cats.add(cat);
      _selectedCat = cat.name;
      await _persist();
      setState(() {});
      _toast(tr('Категория добавлена'));
      return cat;
    }

    final oldName = existing.name;
    existing
      ..name = result.name
      ..color = result.color
      ..limit = result.limit;
    if (oldName != result.name) {
      for (var i = 0; i < _data!.txs.length; i++) {
        if (_data!.txs[i].cat == oldName) {
          _data!.txs[i] = _data!.txs[i].copyWith(cat: result.name);
        }
      }
      if (_selectedCat == oldName) _selectedCat = result.name;
    }
    await _persist();
    setState(() {});
    _toast(tr('Сохранено'));
    return existing;
  }

  void _openCatByName(String name) {
    final cat = _data!.catByName(name);
    if (cat != null) _openCatSheet(existing: cat);
  }

  // ---------- Настройки ----------

  Future<void> _openIncomeSheet() async {
    final plan =
        await showAppSheet<int>(context, IncomeSheet(plan: _data!.plan));
    if (plan == null) return;
    _data!.plan = plan;
    await _persist();
    setState(() {});
    _toast(tr('Доход обновлён'));
  }

  Future<void> _openCurrencySheet() async {
    final picked = await showAppSheet<AppCurrency>(
      context,
      CurrencySheet(selected: AppCurrency.of(_data!.currency)),
    );
    if (picked == null) return;
    _data!.currency = picked.code;
    cur = picked.symbol;
    await _persist();
    setState(() {});
    _toast(tr('Валюта: {currency}', {'currency': picked.title}));
  }

  // ---------- Сбережения ----------

  Future<void> _openSavingSheet(Saving? existing) async {
    final data = _data!;
    final result = await showAppSheet<SavingSheetResult>(
      context,
      SavingSheet(
        existing: existing,
        budgetCode: data.currency,
        rates: (c) => rateOf(data, c),
        newId: _newId(),
      ),
    );
    if (result == null) return;
    if (result.delete) {
      data.savings.removeWhere((s) => s.id == existing!.id);
      await _persist();
      setState(() {});
      _toast(tr('«{title}» удалено', {'title': existing!.title}));
      return;
    }
    final saving = result.saving!;
    if (result.rate != null) data.rates[saving.currency] = result.rate!;
    final i = data.savings.indexWhere((s) => s.id == saving.id);
    if (i >= 0) {
      data.savings[i] = saving;
    } else {
      data.savings.add(saving);
    }
    await _persist();
    setState(() {});
    _toast(i >= 0
        ? tr('Сбережение сохранено')
        : tr('Сбережение «{title}» добавлено', {'title': saving.title}));
  }

  Future<void> _openRatesSheet() async {
    final data = _data!;
    final rates = await showAppSheet<Map<String, double>>(
      context,
      RatesSheet(budgetCode: data.currency, rates: (c) => rateOf(data, c)),
    );
    if (rates == null) return;
    data.rates
      ..clear()
      ..addAll(rates);
    await _persist();
    setState(() {});
    _toast(tr('Курсы сохранены'));
  }

  Future<void> _openDeferSheet() async {
    final data = _data!;
    final id = await showAppSheet<String>(
      context,
      DeferSheet(
        articles: [
          for (final a in data.articles)
            if (!a.archived) a
        ],
        selected: data.deferArticleId,
      ),
    );
    if (id == null) return;
    data.deferArticleId = id;
    await _persist();
    setState(() {});
  }

  Future<void> _openLanguageSheet() async {
    final picked = await showAppSheet<String>(
      context,
      LanguageSheet(selected: _data!.language),
    );
    if (picked == null) return;
    _data!.language = picked.isEmpty ? null : picked;
    L10n.setLanguage(_data!.language);
    await _persist();
    setState(() {});
  }

  Future<void> _toggleTheme() async {
    _data!.darkTheme = !_data!.darkTheme;
    themeDark.value = _data!.darkTheme;
    await _persist();
    setState(() {});
  }

  Future<void> _toggleTips() async {
    _data!.showTips = !_data!.showTips;
    await _persist();
    setState(() {});
  }

  Future<void> _toggleReminder() async {
    _data!.reminder = !_data!.reminder;
    await _persist();
    setState(() {});
  }

  Future<void> _resetAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.sheet,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(tr('Сбросить все данные?'),
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.ink)),
        content: Text(
            tr('Все записи и категории вернутся к начальному состоянию. '
                'Действие необратимо.'),
            style: TextStyle(
                fontSize: 14, height: 1.5, color: AppColors.secondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Отмена'), style: TextStyle(color: AppColors.ink)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('Сбросить'), style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // Валюта — настройка, а не данные: при сбросе сохраняется.
    _data = BudgetData.initial()..currency = _data!.currency;
    _monthKey = monthKeyOf(isoToday());
    _selectedCat = _defaultCat(_data!);
    _search.clear();
    await _persist();
    setState(() {});
    _toast(tr('Данные сброшены'));
  }

  // ---------- Резервная копия и экспорт ----------

  Future<void> _saveExport(
      String fileName, String content, String mime, String title) async {
    try {
      final path = await BackupIo.save(fileName, content, mime);
      if (!mounted) return;
      await _info(title, tr('Файл сохранён:\n{path}', {'path': path}));
    } catch (e) {
      if (mounted) _toast(tr('Не удалось сохранить файл'));
    }
  }

  Future<void> _backupSave() => _saveExport(
      exportFileName(DateTime.now(), 'json'),
      backupJson(_data!, DateTime.now()),
      'application/json',
      tr('Копия сохранена'));

  Future<void> _exportText() => _saveExport(
      exportFileName(DateTime.now(), 'txt', kind: 'export'),
      budgetText(_data!, DateTime.now()),
      'text/plain',
      tr('Выгрузка готова'));

  Future<void> _backupRestore() async {
    String? text;
    try {
      text = await BackupIo.pickJson();
    } catch (_) {
      _toast(tr('Не удалось прочитать файл'));
      return;
    }
    if (text == null || !mounted) return;
    final restored = parseBackup(text);
    if (restored == null) {
      await _info(
          tr('Это не копия бюджета'),
          tr('Выберите файл budget_backup_….json, сохранённый этим '
              'приложением.'));
      return;
    }
    final summary = BackupSummary(restored);
    final ok = await _confirm(
      tr('Восстановить из копии?'),
      tr(
          '{summary}\n\nВсе текущие данные будут заменены содержимым копии. '
          'Сначала можно сохранить копию текущих.',
          {'summary': summary.lines.join('\n')}),
      tr('Восстановить'),
    );
    if (ok != true) return;
    _data = restored;
    cur = AppCurrency.of(restored.currency).symbol;
    themeDark.value = restored.darkTheme;
    L10n.setLanguage(restored.language);
    _monthKey = monthKeyOf(isoToday());
    _selectedCat = _defaultCat(restored);
    _search.clear();
    await _persist();
    setState(() {});
    _toast(tr('Данные восстановлены'));
    await _autoCredit();
  }

  Future<void> _info(String title, String text) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.sheet,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(title,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink)),
          content: SelectableText(text,
              style: TextStyle(
                  fontSize: 14, height: 1.5, color: AppColors.secondary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('OK', style: TextStyle(color: AppColors.accent)),
            ),
          ],
        ),
      );

  Future<bool?> _confirm(String title, String text, String action) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.sheet,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text(title,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink)),
          content: Text(text,
              style: TextStyle(
                  fontSize: 14, height: 1.5, color: AppColors.secondary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('Отмена'), style: TextStyle(color: AppColors.ink)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action, style: TextStyle(color: AppColors.red)),
            ),
          ],
        ),
      );

  // ---------- Ежемесячные ----------

  Future<void> _openPay(PaymentRow row) async {
    final p = row.payment;
    final result = await showAppSheet<PaySheetResult>(
      context,
      PaySheet(
        row: row,
        articleName: _data!.articleById(p.articleId)?.name,
        sourceName: _data!.passiveById(p.fundedBy)?.title,
        monthKey: _mk,
      ),
    );
    if (result == null) return;
    if (result.action == PayAction.edit) {
      await _openPaymentSheet(p.articleId, existing: p);
      return;
    }
    final String msg;
    switch (result.action) {
      case PayAction.edit:
        return;
      case PayAction.pay:
        _data!.txs.add(BudgetTx(
          id: _newId(),
          date: paymentDate(_mk, p.due, isoToday()),
          title: p.title,
          cat: p.cat,
          amount: result.amount,
          paymentId: p.id,
        ));
        msg = tr('«{title}» оплачено: {amount}',
            {'title': p.title, 'amount': '${money(result.amount)} $cur'});
      case PayAction.unpay:
        _data!.txs.removeWhere((t) => t.id == row.tx!.id);
        msg = tr('Оплата отменена');
      case PayAction.pause:
        if (row.paused) {
          p.pausedFrom = null;
          msg = tr('Платёж возобновлён');
        } else {
          p.pausedFrom = _mk;
          msg = tr('Платёж приостановлен с {month}',
              {'month': monthsGen[monthNum(_mk) - 1]});
        }
      case PayAction.delete:
        // С первого месяца — удаляем шаблон целиком, иначе обрезаем
        // повторение: прошлые месяцы и оплаты остаются.
        if (p.startMonth.compareTo(_mk) >= 0) {
          _data!.payments.removeWhere((x) => x.id == p.id);
        } else {
          p.endMonth = _mk;
        }
        msg = tr('«{title}» удалён с {month}',
            {'title': p.title, 'month': monthsGen[monthNum(_mk) - 1]});
    }
    await _persist();
    setState(() {});
    _toast(msg);
  }

  Future<void> _openPaymentSheet(String articleId, {Payment? existing}) async {
    final draft = await showAppSheet<PaymentDraft>(
      context,
      PaymentSheet(
        existing: existing,
        articles: _data!.articles,
        cats: _data!.cats,
        presetArticleId: articleId,
        monthKey: _mk,
        sources: fundingOptions(_data!, _mk, isoToday(), existing?.id ?? ''),
      ),
    );
    if (draft == null) return;
    if (existing != null) {
      existing
        ..title = draft.title
        ..amount = draft.amount
        ..due = draft.due
        ..cat = draft.cat
        ..articleId = draft.articleId
        ..fundedBy = draft.fundedBy;
      // Выключили повтор — этот месяц последний; включили — бессрочно.
      if (!draft.repeat) {
        existing.endMonth ??= nextMonthKey(_mk);
      } else {
        existing.endMonth = null;
      }
      await _persist();
      setState(() {});
      _toast(tr('Платёж сохранён'));
      return;
    }
    _data!.payments.add(Payment(
      id: _newId(),
      title: draft.title,
      cat: draft.cat,
      amount: draft.amount,
      due: draft.due,
      articleId: draft.articleId,
      fundedBy: draft.fundedBy,
      startMonth: _mk,
      endMonth: draft.repeat ? null : nextMonthKey(_mk),
    ));
    await _persist();
    setState(() {});
    _toast(draft.repeat
        ? tr('«{title}» добавлен — будет повторяться', {'title': draft.title})
        : tr('«{title}» добавлен', {'title': draft.title}));
  }

  // ---------- Накопления ----------

  Future<void> _openStashSheet(
      {Stash? existing,
      StashKind kind = StashKind.goal,
      String depositId = ''}) async {
    final today = isoToday();
    final result = await showAppSheet<StashSheetResult>(
      context,
      StashSheet(
        existing: existing,
        kind: kind,
        depositId: depositId,
        deposits: depositOptions(_data!, monthKeyOf(today)),
        paymentsPlan: monthlyTotals(paymentRows(_data!, _mk, today)).plan,
      ),
    );
    if (result == null) return;
    switch (result.action) {
      case StashSheetAction.newDeposit:
        // Открываем вклад и возвращаемся к накоплению уже с ним.
        final before = {for (final p in _data!.passive) p.id};
        await _openPassiveSheet(null,
            type: PassiveType.deposit, offerFromBudget: false);
        final added =
            _data!.passive.where((p) => !before.contains(p.id)).firstOrNull;
        if (added != null && mounted) {
          await _openStashSheet(
              existing: existing, kind: StashKind.deposit, depositId: added.id);
        }
        return;
      case StashSheetAction.archive:
        existing!.archived = true;
        await _persist();
        setState(() {});
        _toast(tr('«{title}» удалено', {'title': existing.title}));
        return;
      case StashSheetAction.save:
        if (existing != null) {
          existing
            ..kind = result.kind
            ..title = result.title
            ..goal = result.goal
            ..depositId = result.depositId;
        } else {
          _data!.stashes.add(Stash(
            id: _newId(),
            kind: result.kind,
            title: result.title,
            goal: result.goal,
            depositId: result.depositId,
          ));
        }
        await _persist();
        setState(() {});
        _toast(existing != null
            ? tr('Накопление сохранено')
            : tr('Накопление «{title}» добавлено', {'title': result.title}));
    }
  }

  Future<void> _openStash(StashRow row) async {
    final result = await showAppSheet<StashActionResult>(
        context, StashActionSheet(row: row, monthKey: _mk));
    if (result == null) return;
    final s = row.stash;
    final deposit = row.deposit;
    final String msg;
    switch (result.action) {
      case StashAction.edit:
        await _openStashSheet(existing: s);
        return;
      case StashAction.put:
        _data!.txs.add(BudgetTx(
          id: _newId(),
          date: _quickDate,
          title: s.title,
          cat: '',
          amount: result.amount,
          isSaving: true,
          stashId: s.id,
          toCapital: result.toCapital,
        ));
        if (deposit != null && result.toCapital) {
          topUpDeposit(deposit, result.amount);
        }
        msg = deposit != null && result.toCapital
            ? tr('«{title}» пополнен на {amount}', {
                'title': deposit.title,
                'amount': '${money(result.amount)} $cur'
              })
            : tr('В «{title}» отложено {amount}',
                {'title': s.title, 'amount': '${money(result.amount)} $cur'});
      case StashAction.undo:
        final t = result.tx!;
        _data!.txs.removeWhere((x) => x.id == t.id);
        if (deposit != null && t.toCapital) {
          topUpDeposit(deposit, t.amount, sign: -1);
        }
        msg =
            tr('Взнос {amount} отменён', {'amount': '${money(t.amount)} $cur'});
    }
    await _persist();
    setState(() {});
    _toast(msg);
  }

  /// Вклад открыт на деньги из бюджета месяца: сумма открытия — взнос
  /// в накопление этого вклада (капитал уже её включает).
  void _recordOpening(PassiveSource s) {
    final foreign = s.currency != baseCurrency && s.fx > 0;
    final amount = (foreign ? s.capital * s.fx : s.capital).round();
    if (amount <= 0) return;
    var stash = _data!.stashes
        .where((x) => !x.archived && x.depositId == s.id)
        .firstOrNull;
    if (stash == null) {
      stash = Stash(
          id: _newId(),
          kind: StashKind.deposit,
          title: s.title,
          depositId: s.id);
      _data!.stashes.add(stash);
    }
    final today = isoToday();
    final open = s.openDate;
    _data!.txs.add(BudgetTx(
      id: '${_newId()}o',
      date: open != null && open.compareTo(today) <= 0 ? open : today,
      title: stash.title,
      cat: '',
      amount: amount,
      isSaving: true,
      stashId: stash.id,
    ));
  }

  // ---------- Запланированные ----------

  Future<void> _openPlannedSheet(
      {PlannedExpense? existing, String? date}) async {
    final draft = await showAppSheet<PlannedDraft>(
      context,
      PlannedSheet(
          existing: existing, cats: _data!.cats, date: date ?? _quickDate),
    );
    if (draft == null) return;
    if (existing != null) {
      existing
        ..title = draft.title
        ..amount = draft.amount
        ..cat = draft.cat
        ..date = draft.date;
      _toast(tr('Сохранено'));
    } else {
      _data!.planned.add(PlannedExpense(
        id: _newId(),
        title: draft.title,
        amount: draft.amount,
        cat: draft.cat,
        date: draft.date,
      ));
      _toast(tr('«{title}» запланировано на {date}',
          {'title': draft.title, 'date': dateLabel(draft.date)}));
    }
    // Трату могли запланировать на другой месяц — показываем его.
    _monthKey = monthKeyOf(draft.date).compareTo(_maxMonth) <= 0
        ? monthKeyOf(draft.date)
        : _monthKey;
    await _persist();
    setState(() {});
  }

  Future<void> _openPlanned(PlannedRow row) async {
    final result = await showAppSheet<PlannedActionResult>(
        context, PlannedActionSheet(row: row));
    if (result == null) return;
    final item = row.item;
    final String msg;
    switch (result.action) {
      case PlannedAction.edit:
        await _openPlannedSheet(existing: item);
        return;
      case PlannedAction.buy:
        final today = isoToday();
        _data!.txs.add(BudgetTx(
          id: _newId(),
          // Купили раньше плана — сегодня; иначе в день плана, если он
          // уже прошёл, а на будущее записывать нельзя.
          date: item.date.compareTo(today) > 0 ? today : item.date,
          title: item.title,
          cat: item.cat,
          amount: result.amount,
          plannedId: item.id,
        ));
        msg = tr('«{title}» куплено: {amount}',
            {'title': item.title, 'amount': '${money(result.amount)} $cur'});
      case PlannedAction.unbuy:
        _data!.txs.removeWhere((t) => t.id == row.tx!.id);
        msg = tr('Покупка отменена');
      case PlannedAction.postpone:
        final next = addMonths(item.monthKey, 1);
        final day =
            int.parse(item.date.substring(8, 10)).clamp(1, daysInMonth(next));
        item.date = '$next-${day.toString().padLeft(2, '0')}';
        msg = tr('«{title}» перенесено на {date}',
            {'title': item.title, 'date': dateLabel(item.date)});
      case PlannedAction.delete:
        _data!.planned.removeWhere((p) => p.id == item.id);
        msg = tr('«{title}» удалено из плана', {'title': item.title});
    }
    await _persist();
    setState(() {});
    _toast(msg);
  }

  Future<void> _openArticleSheet(Article? existing) async {
    final result = await showAppSheet<ArticleSheetResult>(
      context,
      ArticleSheet(
        existing: existing,
        takenNames: {
          for (final a in _data!.articles)
            if (!a.archived && a.id != existing?.id) a.name,
        },
      ),
    );
    if (result == null) return;
    if (result.archive) {
      existing!.archived = true;
      await _persist();
      setState(() {});
      _toast(tr('Статья «{name}» в архиве. Платежи сохранены.',
          {'name': existing.name}));
      return;
    }
    if (existing == null) {
      _data!.articles.add(Article(
        id: _newId(),
        name: result.name,
        icon: result.icon,
        color: result.color,
        limit: result.limit,
      ));
    } else {
      existing
        ..name = result.name
        ..icon = result.icon
        ..color = result.color
        ..limit = result.limit;
    }
    await _persist();
    setState(() {});
    _toast(existing == null
        ? tr('Статья «{name}» создана', {'name': result.name})
        : tr('Статья сохранена'));
  }

  // ---------- Пассивный доход ----------

  /// Ввести фактическую сумму ожидаемой выплаты: окно прихода с планом
  /// из источника. Запись привязана к источнику, поэтому автозачисление её
  /// не задвоит.
  Future<void> _recordPayout(PassiveRow row, int day) async {
    final s = row.source;
    final p = row.pending
        .firstWhere((p) => p.day == day, orElse: () => row.pending.first);
    final title = s.capitalize
        ? tr('{title} · закрытие', {'title': s.title})
        : row.payouts.length > 1
            ? tr('{title} · {day}-го', {'title': s.title, 'day': p.day})
            : s.title;
    final date = row.payoutDate(p);
    final today = isoToday();
    final foreign = s.currency != baseCurrency && s.fx > 0;
    final amount = foreign ? p.amount / s.fx : p.amount.toDouble();
    await _openTxSheet(
      income: true,
      kind: title,
      amount: decimalText((amount * 100).round() / 100),
      currency: foreign ? s.currency : '',
      passiveId: s.id,
      date: date.compareTo(today) > 0 ? today : date,
    );
  }

  /// Платежи, оплачиваемые из источника, возвращаются на основной бюджет.
  void _unlinkPayments(String sourceId) {
    for (final p in _data!.payments) {
      if (p.fundedBy == sourceId) p.fundedBy = '';
    }
  }

  Future<void> _openPassiveSheet(PassiveSource? existing,
      {PassiveType type = PassiveType.deposit,
      bool offerFromBudget = true}) async {
    final rows = incomeRows(_data!, _mk, isoToday());
    final row = existing == null
        ? null
        : rows.where((r) => r.source.id == existing.id).firstOrNull;
    final result = await showAppSheet<PassiveSheetResult>(
      context,
      PassiveSheet(
        row: row,
        monthKey: _mk,
        todayIso: isoToday(),
        budgetCode: _data!.currency,
        initialType: type,
        offerFromBudget: offerFromBudget,
      ),
    );
    if (result == null) return;
    final String msg;
    switch (result.action) {
      case PassiveAction.delete:
        final s = existing!;
        if (s.startMonth.compareTo(_mk) >= 0) {
          _data!.passive.removeWhere((x) => x.id == s.id);
        } else {
          s.endMonth = _mk;
        }
        _unlinkPayments(s.id);
        msg = tr('«{title}» удалён', {'title': s.title});
      case PassiveAction.unconfirm:
        final last = row!.txs.last;
        _data!.txs.removeWhere((t) => t.id == last.id);
        msg = tr('Отменено: «{title}»', {'title': last.title});
      case PassiveAction.save:
        final d = result.draft!;
        final s = existing ??
            PassiveSource(
              id: _newId(),
              type: d.type,
              title: d.title,
              amount: d.amount,
              days: d.days,
              startMonth: _mk,
            );
        s
          ..type = d.type
          ..title = d.title
          ..bank = d.bank
          ..capital = d.capital
          ..rate = d.rate
          ..amount = d.amount
          ..currency = d.currency
          ..fx = d.fx
          ..days = d.days
          ..openDate = d.openDate
          ..closeDate = d.closeDate
          ..capitalize = d.capitalize
          ..expect = d.expect
          ..pausedFrom = d.paused ? (s.pausedFrom ?? _mk) : null;
        if (s.capitalize || s.isSalary) _unlinkPayments(s.id);
        // Дни выплат могли поменяться — пересчитываем зачисление текущего
        // месяца (уже записанные выплаты не задваиваются).
        s.paidThrough = null;
        if (existing == null) _data!.passive.add(s);
        msg = tr('«{title}» сохранён', {'title': s.title});
        if (existing == null && d.fromBudget) _recordOpening(s);
    }
    await _persist();
    setState(() {});
    _toast(msg);
    await _autoCredit();
  }

  // ---------- Build ----------

  /// «Расходы» сразу на нужном виде.
  void _openSpend(SpendMode mode) {
    _spendMode = mode;
    _openTab(AppTab.daily);
  }

  void _openTab(AppTab tab) {
    if (tab == AppTab.daily && _tab != AppTab.daily) _search.clear();
    setState(() => _tab = tab);
    _scrollTo(mainOf(tab), 320);
  }

  Future<void> _scrollTo(AppTab main, int ms) async {
    final index = mainTabs.indexOf(main);
    if (!_pages.hasClients || _pages.page?.round() == index) return;
    _jumping = true;
    await _pages.animateToPage(index,
        duration: Duration(milliseconds: ms), curve: Curves.easeOutCubic);
    _jumping = false;
  }

  /// Страницу долистали свайпом.
  void _onPageChanged(int index) {
    if (_jumping) return;
    _selectMain(mainTabs[index]);
  }

  void _selectMain(AppTab main) {
    if (mainOf(_tab) == main) return;
    if (main == AppTab.daily) _search.clear();
    FocusScope.of(context).unfocus();
    setState(() => _tab = main);
  }

  /// Жест по нижней панели: страницы идут за пальцем.
  void _barDragStart() => _jumping = true;

  void _barDragTo(double position) {
    if (_pages.hasClients) {
      _pages.jumpTo(position * _pages.position.viewportDimension);
    }
  }

  Future<void> _barDragEnd(int index) async {
    await _pages.animateToPage(index,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic);
    _jumping = false;
    _selectMain(mainTabs[index]);
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    final today = isoToday();
    final stats = monthStats(data, _mk, prevKey: _prevMk, todayIso: today);
    final summary = homeSummary(data, _mk, today);

    Widget bodyOf(AppTab tab) => switch (tab) {
          AppTab.home => HomeScreen(
              summary: summary,
              tips: data.showTips
                  ? homeTips(data, summary, _mk, today)
                  : const [],
              passive: passiveRows(data, _mk, today),
              monthKey: _mk,
              onOpenSavings: () => _openSpend(SpendMode.planned),
              onOpenMonthly: () => _openSpend(SpendMode.monthly),
              onOpenPassive: () => _openTab(AppTab.income),
              onOpenIncome: () => _openTab(AppTab.income),
              onAddIncome: () => _openTxSheet(income: true),
            ),
          AppTab.daily => HistoryScreen(
              data: data,
              monthKey: _mk,
              search: _search,
              onOpenTx: (t) => _openTxSheet(existing: t),
              onChanged: () => setState(() {}),
              mode: _spendMode,
              onMode: (v) {
                FocusScope.of(context).unfocus();
                setState(() => _spendMode = v);
              },
              monthlyView: MonthlyScreen(
                data: data,
                monthKey: _mk,
                todayIso: today,
                onPay: _openPay,
                onAddPayment: _openPaymentSheet,
                onArticle: _openArticleSheet,
              ),
              plannedView: PlannedView(
                data: data,
                monthKey: _mk,
                todayIso: today,
                onOpen: _openPlanned,
                onAdd: () => _openPlannedSheet(),
                stashes: stashRows(data, _mk),
                onOpenStash: _openStash,
                onAddStash: () => _openStashSheet(),
              ),
            ),
          AppTab.calendar => CalendarScreen(
              month: calendarMonth(data, _mk, today),
              onOpenTx: (t) => _openTxSheet(existing: t),
              onPay: _openPay,
              onOpenPlanned: _openPlanned,
              onAddExpense: (date) => _openTxSheet(date: date),
              onPlan: (date) => _openPlannedSheet(date: date),
            ),
          AppTab.more => MoreScreen(
              onTab: _openTab,
              subtitles: {
                AppTab.accounts: tr('капитал, курсы валют, подушка'),
                AppTab.stats: tr('сравнение месяцев, категории'),
                AppTab.settings: tr('категории, лимиты, плановый доход'),
              },
            ),
          AppTab.income => IncomeScreen(
              txs: [
                for (final t in txsOfMonth(data, _mk))
                  if (t.isIncome) t,
              ],
              salary: salaryRows(data, _mk, today),
              passive: passiveRows(data, _mk, today),
              monthKey: _mk,
              todayIso: today,
              onOpenTx: (t) => _openTxSheet(existing: t),
              onAdd: (kind) => _openTxSheet(income: true, kind: kind),
              onEditSource: _openPassiveSheet,
              onRecord: _recordPayout,
              onNewSource: (type) => _openPassiveSheet(null, type: type),
              salaryIds: {
                for (final p in data.passive)
                  if (p.isSalary) p.id,
              },
            ),
          AppTab.accounts => ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              children: [
                CushionCard(
                  cushion: cushionOf(data, today),
                  deferArticle: data.articleById(data.deferArticleId)?.name,
                ),
                const SizedBox(height: 20),
                SavingsSection(
                  lines: capitalLines(data, today),
                  rates: data.rates,
                  budgetCode: data.currency,
                  deferArticle: data.articleById(data.deferArticleId),
                  onOpenSaving: (id) => _openSavingSheet(
                      data.savings.where((s) => s.id == id).firstOrNull),
                  onAddSaving: () => _openSavingSheet(null),
                  onOpenRates: _openRatesSheet,
                  onOpenDefer: _openDeferSheet,
                ),
              ],
            ),
          AppTab.stats => AnalyticsScreen(
              data: data,
              keys: {
                ..._keys,
                if (_mk.compareTo(monthKeyOf(today)) <= 0) _mk,
              }.toList()
                ..sort(),
              monthKey: _mk,
              stats: stats,
              insight: _keys.first.compareTo(_mk) < 0
                  ? biggestMover(data, _mk, _prevMk)
                  : null,
              onOpenCat: _openCatByName,
              cushion: cushionOf(data, today),
              onOpenSavings: () => _openTab(AppTab.accounts),
            ),
          AppTab.settings => SettingsScreen(
              data: data,
              spentThisMonth: spentByCat(txsOfMonth(data, monthKeyOf(today))),
              onOpenIncome: _openIncomeSheet,
              onOpenCat: (c) => _openCatSheet(existing: c),
              onNewCat: () => _openCatSheet(),
              onToggleReminder: _toggleReminder,
              onToggleTips: _toggleTips,
              onToggleTheme: _toggleTheme,
              onAddWidget: () async {
                if (!await HomeWidget.pin()) {
                  _toast(
                      tr('Долгое нажатие на рабочем столе → Виджеты → Бюджет'));
                }
              },
              onOpenCurrency: _openCurrencySheet,
              onOpenLanguage: _openLanguageSheet,
              onReset: _resetAll,
              onBackupSave: _backupSave,
              onBackupRestore: _backupRestore,
              onExportText: _exportText,
            ),
        };

    bool hasMonth(AppTab t) =>
        !t.isSub && t != AppTab.more || t == AppTab.stats;

    /// Страница раздела: шапка листается вместе с содержимым.
    Widget pageOf(AppTab main) {
      final t = main == AppTab.more && _tab.isSub ? _tab : main;
      return Column(
        children: [
          SectionAppBar(
            title: t.title,
            onBack: t.isSub ? () => _openTab(AppTab.more) : null,
            month: hasMonth(t)
                ? MonthSwitcher(
                    label: _monthLabel,
                    canPrev: _mk.compareTo(_minMonth) > 0,
                    canNext: _mk.compareTo(_maxMonth) < 0,
                    onPrev: () => _shiftMonth(-1),
                    onNext: () => _shiftMonth(1),
                  )
                : null,
          ),
          Expanded(child: bodyOf(t)),
        ],
      );
    }

    final fab = switch (_tab) {
      AppTab.daily => switch (_spendMode) {
          SpendMode.daily => (tr('Расход'), () => _openTxSheet()),
          SpendMode.monthly => (tr('Платёж'), () => _openPaymentSheet('')),
          SpendMode.planned => (tr('План'), () => _openPlannedSheet()),
        },
      AppTab.home => (tr('Расход'), () => _openTxSheet()),
      AppTab.income => (tr('Доход'), () => _openTxSheet(income: true)),
      _ => null,
    };
    final overdue = overdueCount(paymentRows(data, monthKeyOf(today), today));

    return PopScope(
      canPop: !_tab.isSub,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _openTab(AppTab.more);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: PageView(
                controller: _pages,
                onPageChanged: _onPageChanged,
                children: [for (final m in mainTabs) pageOf(m)],
              ),
            ),
          ),
        ),
        floatingActionButton:
            fab == null ? null : AppFab(label: fab.$1, onTap: fab.$2),
        bottomNavigationBar: AppTabBar(
          controller: _pages,
          tab: _tab,
          onTab: _openTab,
          onDragStart: _barDragStart,
          onDragTo: _barDragTo,
          onDragEnd: _barDragEnd,
          badges: {AppTab.daily: overdue},
        ),
      ),
    );
  }
}
