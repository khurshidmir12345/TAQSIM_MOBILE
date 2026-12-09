import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/providers/terminology_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../setup/domain/models/bread_category_model.dart';
import '../../../setup/domain/models/recipe_model.dart';
import '../../../setup/domain/providers/setup_provider.dart';
import '../../domain/models/production_model.dart';
import '../../domain/providers/daily_provider.dart';
import '../widgets/entry_form_widgets.dart';
import '../widgets/production_settings_sheet.dart';

/// «Mahsulot chiqdi» — bitta sahifa: nima → miqdor → saqlash.
///
/// Retseptli chiqimda har mahsulotning «1 partiyaga nechta» nisbati
/// saqlanadi: partiya soni o'zgarsa mahsulot sonlari doim shu nisbatdan
/// qayta hisoblanadi, foydalanuvchi sonni tuzatsa — nisbat yangilanadi.
/// Do'kon sozlamasi yoqilgan bo'lsa retsepti yo'q mahsulotlar ham ro'yxatda —
/// ularda faqat soni kiritiladi. [initial] berilsa — tahrirlash rejimi.
class ProductionCreateScreen extends ConsumerStatefulWidget {
  const ProductionCreateScreen({super.key, this.initial});

  final ProductionBatch? initial;

  @override
  ConsumerState<ProductionCreateScreen> createState() =>
      _ProductionCreateScreenState();
}

class _ProductionCreateScreenState
    extends ConsumerState<ProductionCreateScreen> {
  static const _quickBatches = <num>[0.5, 1, 2, 3, 5];
  static const _quickPieces = <num>[10, 20, 50, 100, 200];

  /// Tanlov ro'yxatida retseptsiz mahsulot id'si shu prefiks bilan.
  static const _directPrefix = 'p:';

  final _batchCtl = TextEditingController(text: '1');

  /// Retseptsiz chiqim soni.
  final _directCtl = TextEditingController();

  /// bread_category_id → haqiqiy chiqqan miqdor.
  final Map<String, TextEditingController> _itemCtls = {};

  /// bread_category_id → 1 partiyaga to'g'ri keladigan miqdor.
  final Map<String, double> _rates = {};

  /// Retsept id'si yoki `p:<bread_category_id>` (retseptsiz).
  String? _selectedId;

  bool _isSaving = false;
  bool _showIngredients = false;

  bool get _isEdit => widget.initial != null;

  String? get _directCategoryId {
    final id = _selectedId;
    if (id == null || !id.startsWith(_directPrefix)) return null;
    return id.substring(_directPrefix.length);
  }

  bool get _isDirect => _directCategoryId != null;

  @override
  void initState() {
    super.initState();
    final init = widget.initial;
    if (init != null) {
      if (init.isDirect) {
        _selectedId = '$_directPrefix${init.first.breadCategoryId}';
        _directCtl.text = '${init.produced}';
      } else {
        _selectedId = init.first.recipeId;
        final batch = init.batchCount;
        _batchCtl.text = EntryQuantityInput.formatValue(batch);
        for (final p in init.rows) {
          _itemCtls[p.breadCategoryId] = TextEditingController(
            text: '${p.breadProduced}',
          );
          _rates[p.breadCategoryId] = batch > 0 ? p.breadProduced / batch : 0;
        }
      }
    }
    Future.microtask(() {
      ref.read(breadCategoryProvider.notifier).load();
      ref.read(recipeProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _batchCtl.dispose();
    _directCtl.dispose();
    for (final c in _itemCtls.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _localeTag(BuildContext context) {
    final l = Localizations.localeOf(context);
    return l.countryCode != null && l.countryCode!.isNotEmpty
        ? '${l.languageCode}_${l.countryCode}'
        : l.languageCode;
  }

  String _fmtNum(BuildContext context, dynamic v) {
    final n = double.tryParse(v?.toString() ?? '0') ?? 0;
    final tag = _localeTag(context);
    if (n == n.truncateToDouble()) {
      return NumberFormat.decimalPattern(tag).format(n);
    }
    return NumberFormat.decimalPatternDigits(
      locale: tag,
      decimalDigits: 2,
    ).format(n);
  }

  String _moneySuffix(S s) {
    final sym = ref.read(shopProvider).selected?.currency?.symbol;
    if (sym != null && sym.isNotEmpty) return sym;
    return s.currency;
  }

  RecipeModel? get _recipe {
    final id = _selectedId;
    if (id == null || _isDirect) return null;
    for (final r in ref.read(recipeProvider).items) {
      if (r.id == id) return r;
    }
    // Tahrirlash: retsept o'chirilgan bo'lsa ham chiqimdagi nusxasi bor.
    return widget.initial?.recipe;
  }

  double get _batchCount =>
      double.tryParse(_batchCtl.text.trim().replaceAll(',', '.')) ?? 0;

  int get _directQty => int.tryParse(_directCtl.text.trim()) ?? 0;

  int _itemQty(String catId) =>
      int.tryParse(_itemCtls[catId]?.text.trim() ?? '') ?? 0;

  /// Retsept mahsulotlari + tahrirlashda partiyada bor, lekin retseptda
  /// endi yo'q mahsulotlar.
  List<String> _itemIds(RecipeModel r) {
    final ids = [for (final o in r.effectiveOutputs) o.breadCategoryId];
    for (final id in _itemCtls.keys) {
      if (!ids.contains(id)) ids.add(id);
    }
    return ids;
  }

  int _totalPieces(RecipeModel r) =>
      _itemIds(r).fold(0, (a, id) => a + _itemQty(id));

  Map<String, double> _defaultRates(RecipeModel r) => {
    for (final o in r.effectiveOutputs)
      o.breadCategoryId: o.quantity.toDouble(),
  };

  /// Taqsimot retseptdagidan farq qiladimi («Odatiyga qaytarish» uchun).
  bool _isCustomSplit(RecipeModel r) {
    final def = _defaultRates(r);
    for (final id in {...def.keys, ..._rates.keys}) {
      if (((_rates[id] ?? 0) - (def[id] ?? 0)).abs() > 0.0001) return true;
    }
    return false;
  }

  /// Nisbat × partiya → har mahsulot soni.
  void _applyBatch() {
    final batch = _batchCount;
    _rates.forEach((id, rate) {
      final text = '${(rate * batch).round()}';
      final ctl = _itemCtls[id];
      if (ctl == null) {
        _itemCtls[id] = TextEditingController(text: text);
      } else if (ctl.text != text) {
        ctl.text = text;
      }
    });
  }

  /// Retseptning odatiy taqsimotiga qaytaradi.
  void _resetRates() {
    final r = _recipe;
    if (r == null) return;
    final def = _defaultRates(r);
    for (final id in {..._rates.keys, ...def.keys}) {
      _rates[id] = def[id] ?? 0;
    }
    _applyBatch();
  }

  /// Foydalanuvchi sonni tuzatdi — 1 partiyaga nisbat yangilanadi, keyingi
  /// partiya o'zgarishlarida shu nisbat saqlanadi.
  void _onItemChanged(String id) {
    final batch = _batchCount;
    if (batch > 0) _rates[id] = _itemQty(id) / batch;
    setState(() {});
  }

  void _select(String id) {
    setState(() {
      _selectedId = id;
      _showIngredients = false;
      for (final c in _itemCtls.values) {
        c.dispose();
      }
      _itemCtls.clear();
      _rates.clear();
      _directCtl.clear();
      _resetRates();
    });
  }

  BreadCategoryModel? _category(String id, [RecipeModel? r]) {
    for (final o in r?.effectiveOutputs ?? const <RecipeOutputModel>[]) {
      if (o.breadCategoryId == id && o.breadCategory != null) {
        return o.breadCategory;
      }
    }
    for (final c in ref.read(breadCategoryProvider).items) {
      if (c.id == id) return c;
    }
    for (final p in widget.initial?.rows ?? const <ProductionModel>[]) {
      if (p.breadCategoryId == id) return p.breadCategory;
    }
    return null;
  }

  double _price(BreadCategoryModel? c) =>
      double.tryParse(c?.sellingPrice ?? '0') ?? 0;

  double _salesValue(RecipeModel r) {
    var sum = 0.0;
    for (final id in _itemIds(r)) {
      sum += _itemQty(id) * _price(_category(id, r));
    }
    return sum;
  }

  double _cost(RecipeModel r) =>
      (double.tryParse(r.totalCost ?? '0') ?? 0) * _batchCount;

  Future<void> _save() async {
    final s = S.of(context);
    final directId = _directCategoryId;
    final r = _recipe;
    if (directId == null && r == null) {
      _showError(s.productionOutValidationSelectProduct);
      return;
    }

    final Map<String, int> items;
    if (directId != null) {
      items = {directId: _directQty};
    } else {
      if (_batchCount <= 0) {
        _showError(s.productionOutValidationBatch);
        return;
      }
      items = {for (final id in _itemIds(r!)) id: _itemQty(id)};
    }
    if (items.values.every((q) => q <= 0)) {
      _showError(s.productionOutItemsEmpty);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    final shopId = ref.read(shopProvider).selected!.id;
    final term = ref.read(terminologyProvider);
    final total = items.values.fold(0, (a, b) => a + b);
    final repo = ref.read(dailyRepositoryProvider);

    try {
      final init = widget.initial;
      if (init != null) {
        await repo.updateProduction(
          shopId,
          init.first.id,
          batchCount: directId == null ? _batchCount : null,
          items: items,
        );
        final day = init.date.length >= 10
            ? init.date.substring(0, 10)
            : init.date;
        if (ref.read(dailyReportProvider).selectedDate == day) {
          await ref.read(dailyReportProvider.notifier).loadDate(day);
        }
      } else {
        final primary =
            directId ??
            (r!.effectiveOutputs.isNotEmpty
                ? r.effectiveOutputs.first.breadCategoryId
                : items.keys.first);
        await repo.createProduction(
          shopId,
          recipeId: r?.id,
          breadCategoryId: primary,
          date: DateTime.now().toIso8601String().split('T').first,
          batchCount: directId == null ? _batchCount : null,
          items: items,
        );
        ref.read(dailyReportProvider.notifier).loadToday();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? s.productionDetailBatchUpdated
                : s.productionOutSuccess(
                    _fmtNum(context, total),
                    term.productUnit,
                  ),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(true);
    } catch (e) {
      if (mounted) {
        _showError(e is ApiException ? e.message : s.snackbarErrorGeneric);
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
      ),
    );
  }

  /// Retsept kartasi: nom va qisqa izoh («Non 80 · Somsa 40 / qop»).
  EntryPickItem _pickItem(BuildContext context, RecipeModel r, S s) {
    final unit = r.measurementUnit?.batchShortLabel(_localeTag(context)) ?? '';
    final outs = r.effectiveOutputs;
    String subtitle;
    if (r.isMulti) {
      final parts = outs
          .map((o) => '${o.breadCategory?.name ?? ''} ${o.quantity}')
          .join(' · ');
      subtitle = unit.isNotEmpty ? '$parts / 1 $unit' : parts;
    } else {
      final c = outs.isNotEmpty ? outs.first.breadCategory : r.breadCategory;
      subtitle = _priceLine(context, c, s.currency);
    }
    return EntryPickItem(
      id: r.id,
      title: r.productDisplayName,
      subtitle: subtitle,
      badge: r.isMulti ? '${outs.length}' : null,
    );
  }

  String _priceLine(BuildContext context, BreadCategoryModel? c, String money) {
    final price = NumberFormat.decimalPattern(
      _localeTag(context),
    ).format(_price(c));
    return '$price ${c?.priceSuffix(money) ?? money}';
  }

  /// Tanlov ro'yxati: faol retseptlar + (sozlama yoqilgan bo'lsa) retsepti
  /// yo'q mahsulotlar. Tahrirlashda tanlangan element doim ro'yxatda.
  List<EntryPickItem> _pickItems(
    BuildContext context,
    S s,
    List<RecipeModel> recipes,
    bool withoutRecipe,
  ) {
    final items = [for (final x in recipes) _pickItem(context, x, s)];
    final directId = _directCategoryId;
    if (withoutRecipe || directId != null) {
      for (final c in ref.read(breadCategoryProvider).items) {
        final included =
            withoutRecipe &&
            c.isActive &&
            !recipes.any((r) => r.producesCategory(c.id));
        if (!included && c.id != directId) continue;
        items.add(
          EntryPickItem(
            id: '$_directPrefix${c.id}',
            title: c.name,
            subtitle: _priceLine(context, c, s.currency),
          ),
        );
      }
    }
    final sel = _selectedId;
    if (_isEdit && sel != null && !items.any((i) => i.id == sel)) {
      final r = _recipe;
      if (r != null) {
        items.add(_pickItem(context, r, s));
      } else if (directId != null) {
        final c = _category(directId);
        items.add(
          EntryPickItem(
            id: sel,
            title: c?.name ?? '—',
            subtitle: _priceLine(context, c, s.currency),
          ),
        );
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final term = ref.watch(terminologyProvider);
    final recipeState = ref.watch(recipeProvider);
    final catState = ref.watch(breadCategoryProvider);
    final isOwner = ref.watch(isOwnerProvider);
    final withoutRecipe = ref.watch(
      shopProvider.select(
        (st) => st.selected?.productionWithoutRecipe ?? false,
      ),
    );
    final recipes = recipeState.items.where((r) => r.isActive).toList();
    final pickItems = _pickItems(context, s, recipes, withoutRecipe);

    // Sozlama o'chirilib, tanlangan retseptsiz mahsulot ro'yxatdan chiqsa.
    if (!_isEdit &&
        _selectedId != null &&
        pickItems.isNotEmpty &&
        !pickItems.any((i) => i.id == _selectedId)) {
      _selectedId = null;
    }
    // Tanlash uchun bitta variant bo'lsa — darhol tanlanadi.
    if (_selectedId == null && pickItems.length == 1) {
      _selectedId = pickItems.first.id;
      _resetRates();
    }
    // Retseptlar keyinroq yuklangan bo'lsa — taqsimotni to'ldiramiz.
    if (_selectedId != null && !_isDirect && _rates.isEmpty) _resetRates();

    final r = _recipe;
    final directId = _directCategoryId;
    final loading =
        (recipeState.isLoading && recipeState.items.isEmpty) ||
        (withoutRecipe && catState.isLoading && catState.items.isEmpty);
    final total = directId != null
        ? _directQty
        : (r != null ? _totalPieces(r) : 0);
    final canSave =
        (directId != null || (r != null && _batchCount > 0)) && total > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? s.productionEditTitle : s.productionOutTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (isOwner && !_isEdit)
            IconButton(
              tooltip: s.productionSettingsTitle,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () {
                HapticFeedback.selectionClick();
                FocusScope.of(context).unfocus();
                ProductionSettingsSheet.show(context);
              },
            ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm,
                        AppSpacing.md,
                        AppSpacing.lg,
                      ),
                      children: [
                        EntrySectionLabel(s.productionOutRecipeLabel),
                        if (pickItems.isEmpty)
                          EntryWarning(
                            s.productionOutNoRecipes,
                            actionLabel: isOwner && !withoutRecipe
                                ? s.productionOutEnableWithoutRecipe
                                : null,
                            onAction: () => ref
                                .read(shopProvider.notifier)
                                .setProductionWithoutRecipe(true),
                          )
                        else
                          EntryProductPicker(
                            items: pickItems,
                            selectedId: _selectedId,
                            onSelected: _select,
                            locked: _isEdit,
                            searchHint: s.productionOutSearchHint,
                            searchEmpty: s.productionOutSearchEmpty,
                            emptyTitle: s.productCategoriesEmptyTitle,
                            emptySubtitle: s.productCategoriesEmptySubtitle,
                            changeLabel: s.entryChange,
                          ),
                        if (directId != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _buildDirect(context, s, directId),
                        ] else if (r != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _buildBatchSection(context, s, r, term.productUnit),
                          const SizedBox(height: AppSpacing.lg),
                          _buildItems(context, s, r),
                          const SizedBox(height: AppSpacing.md),
                          _buildResult(context, s, r),
                        ],
                      ],
                    ),
            ),
            EntryBottomBar(
              label: _isEdit ? s.productionOutSaveChanges : s.productionOutCta,
              onPressed: canSave ? _save : null,
              isLoading: _isSaving,
              summaryLabel: canSave ? s.productionOutTotalPieces : null,
              summaryValue: canSave
                  ? s.productionOutTotalOutput(
                      _fmtNum(context, total),
                      term.productUnit,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  /// Retseptsiz: faqat soni va taxminiy tushum.
  Widget _buildDirect(BuildContext context, S s, String catId) {
    final money = _moneySuffix(s);
    final sales = _directQty * _price(_category(catId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EntrySectionLabel(s.productionOutQtyTitle),
        EntryQuantityInput(
          controller: _directCtl,
          onChanged: () => setState(() {}),
          unitLabel: s.pcs,
          quickValues: _quickPieces,
        ),
        const SizedBox(height: AppSpacing.md),
        EntryStat(
          label: s.productionDetailSalesEstimate,
          value: '${_fmtNum(context, sales)} $money',
          highlight: true,
        ),
      ],
    );
  }

  Widget _buildBatchSection(
    BuildContext context,
    S s,
    RecipeModel r,
    String productUnit,
  ) {
    final unit = r.measurementUnit?.batchShortLabel(_localeTag(context)) ?? '';
    final perBatch = !r.isMulti && unit.isNotEmpty
        ? '1 $unit = ${_fmtNum(context, r.outputQuantity)} $productUnit'
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EntrySectionLabel(s.productionOutStep2Title, trailing: perBatch),
        EntryQuantityInput(
          controller: _batchCtl,
          onChanged: () => setState(_applyBatch),
          unitLabel: unit,
          allowDecimal: true,
          quickValues: _quickBatches,
        ),
      ],
    );
  }

  /// «Nima chiqdi?» — har mahsulot soni partiyaga ergashadi; tuzatilsa
  /// yangi nisbat keyingi partiya o'zgarishlarida ham saqlanadi.
  Widget _buildItems(BuildContext context, S s, RecipeModel r) {
    final ids = _itemIds(r);
    final money = _moneySuffix(s);
    final custom = _isCustomSplit(r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: EntrySectionLabel(s.productionOutItemsTitle)),
            if (custom)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TextButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(_resetRates);
                  },
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(s.productionOutItemsReset),
                ),
              ),
          ],
        ),
        for (final id in ids) ...[
          Builder(
            builder: (context) {
              final c = _category(id, r);
              final ctl = _itemCtls.putIfAbsent(
                id,
                () => TextEditingController(text: '0'),
              );
              return EntryItemRow(
                title: c?.name ?? '—',
                subtitle: _priceLine(context, c, money),
                controller: ctl,
                unitLabel: s.pcs,
                onChanged: () => _onItemChanged(id),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (r.isMulti && !custom)
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 2),
            child: Text(
              s.productionOutItemsHint,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildResult(BuildContext context, S s, RecipeModel r) {
    final cs = Theme.of(context).colorScheme;
    final money = _moneySuffix(s);
    final cost = _cost(r);
    final sales = _salesValue(r);
    final batch = _batchCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: EntryStat(
                label: s.productionDetailSalesEstimate,
                value: '${_fmtNum(context, sales)} $money',
                highlight: true,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: EntryStat(
                label: s.productionOutCostLabel,
                value: '${_fmtNum(context, cost)} $money',
              ),
            ),
          ],
        ),
        if (r.ingredients.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.18)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                InkWell(
                  onTap: () =>
                      setState(() => _showIngredients = !_showIngredients),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 18,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${s.productionOutIngredientsPreview} (${r.ingredients.length})',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: _showIngredients ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.expand_more_rounded,
                            color: cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: !_showIngredients
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                          child: Column(
                            children: r.ingredients.map((ri) {
                              final qty =
                                  (double.tryParse(ri.quantity) ?? 0) * batch;
                              final ing = ri.ingredient;
                              final u = ing?.displayUnitLine ?? '';
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 5,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        ing?.name ?? '—',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: cs.onSurface.withValues(
                                            alpha: 0.75,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      u.isNotEmpty
                                          ? '${_fmtNum(context, qty)} $u'
                                          : _fmtNum(context, qty),
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
