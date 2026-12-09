import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/app_locale.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/decimal_input.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../auth/domain/models/measurement_unit_model.dart';
import '../../../auth/domain/providers/shop_provider.dart';
import '../../../home/presentation/widgets/entry_form_widgets.dart';
import '../../domain/models/bread_category_model.dart';
import '../../domain/models/ingredient_model.dart';
import '../../domain/models/recipe_model.dart';
import '../../domain/providers/setup_provider.dart';
import '../widgets/batch_unit_carousel.dart';
import '../widgets/custom_batch_unit_sheet.dart';
import '../widgets/ingredient_form_sheet.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_ingredient_widgets.dart';
import '../widgets/recipe_outputs_editor.dart';

/// «Bir dona» rejimining birligi — aralash partiyada ma'nosiz, yashiriladi.
const String _kPieceUnitCode = 'dona_batch';

/// Aralash partiya: bir partiyadan (1 qop xamir) bir nechta xil mahsulot.
///
/// O'z xom ashyo tarkibi bor. Mahsulotlar cheklanmagan — o'z retsepti bor
/// mahsulot ham, boshqa aralash partiyadagi mahsulot ham kira oladi.
/// Hammasi bitta sahifada: mahsulotlar → birlik → xom ashyo → nom.
/// [initial] berilsa — tahrirlash rejimi.
class MixRecipeScreen extends ConsumerStatefulWidget {
  const MixRecipeScreen({super.key, this.initial});

  final RecipeModel? initial;

  @override
  ConsumerState<MixRecipeScreen> createState() => _MixRecipeScreenState();
}

class _MixRecipeScreenState extends ConsumerState<MixRecipeScreen> {
  final List<RecipeOutputEntry> _outputs = [];
  final List<RecipeIngredientEntry> _ingredients = [];
  final _nameCtl = TextEditingController();

  String? _unitId;

  /// Foydalanuvchi nomni o'zi yozdimi — unda avtomatik nom qo'yilmaydi.
  bool _nameTouched = false;
  bool _isSaving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final r = widget.initial;
    if (r != null) {
      for (final o in r.effectiveOutputs) {
        _outputs.add(
          RecipeOutputEntry(
            categoryId: o.breadCategoryId,
            quantity: '${o.quantity}',
          ),
        );
      }
      for (final ri in r.ingredients) {
        _ingredients.add(
          RecipeIngredientEntry(
            ingredientId: ri.ingredientId,
            quantityController: TextEditingController(
              text: editableQuantity(ri.quantity),
            ),
            focusNode: FocusNode(),
          ),
        );
      }
      _unitId = r.measurementUnit?.id;
      _nameCtl.text = r.name;
      _nameTouched = true;
    }
    Future.microtask(() {
      ref.read(breadCategoryProvider.notifier).load();
      ref.read(ingredientProvider.notifier).load();
      ref.read(recipeProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    for (final o in _outputs) {
      o.dispose();
    }
    for (final e in _ingredients) {
      e.quantityController.dispose();
      e.focusNode.dispose();
    }
    _nameCtl.dispose();
    super.dispose();
  }

  // ─── Yordamchilar ──────────────────────────────────────────────────────

  String _localeCode() => (ref.read(localeProvider).value ?? AppLocale.uz).code;

  List<MeasurementUnitModel> _units() =>
      switch (ref.read(recipeBatchUnitsProvider)) {
        AsyncData<List<MeasurementUnitModel>>(:final value) => value,
        _ => const <MeasurementUnitModel>[],
      };

  MeasurementUnitModel? get _unit {
    for (final u in _units()) {
      if (u.id == _unitId) return u;
    }
    return widget.initial?.measurementUnit;
  }

  String _unitInline() =>
      _unit?.batchShortLabel(_localeCode()).toLowerCase() ?? '';

  BreadCategoryModel? _category(String id) {
    for (final c in ref.read(breadCategoryProvider).items) {
      if (c.id == id) return c;
    }
    return null;
  }

  IngredientModel? _ingredient(String? id) {
    for (final x in ref.read(ingredientProvider).items) {
      if (x.id == id) return x;
    }
    for (final ri
        in widget.initial?.ingredients ?? const <RecipeIngredientModel>[]) {
      if (ri.ingredientId == id) return ri.ingredient;
    }
    return null;
  }

  double _qty(RecipeIngredientEntry e) =>
      parseDecimalInput(e.quantityController.text) ?? 0;

  String _autoName() => _outputs
      .map((o) => _category(o.categoryId)?.name)
      .whereType<String>()
      .join(' + ');

  void _syncName() {
    if (!_nameTouched) _nameCtl.text = _autoName();
  }

  /// 1 partiya xom ashyo xarajati (joriy narxlar bilan).
  double _batchCost() {
    var total = 0.0;
    for (final e in _ingredients) {
      final ing = _ingredient(e.ingredientId);
      total += _qty(e) * (double.tryParse(ing?.pricePerUnit ?? '0') ?? 0);
    }
    return total;
  }

  /// Mahsulot boshiga taxminiy tannarx — backenddagi kabi sotuv qiymati bo'yicha.
  Map<String, double> _unitCosts(double batchCost) {
    var value = 0.0;
    for (final o in _outputs) {
      value += o.quantity * _price(o.categoryId);
    }
    final totalQty = _outputs.fold(0, (a, o) => a + o.quantity);
    return {
      for (final o in _outputs)
        if (o.quantity > 0)
          o.categoryId: value > 0
              ? batchCost * _price(o.categoryId) / value
              : (totalQty > 0 ? batchCost / totalQty : 0),
    };
  }

  double _price(String categoryId) =>
      double.tryParse(_category(categoryId)?.sellingPrice ?? '0') ?? 0;

  void _snack(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.error : AppColors.success,
      ),
    );
  }

  // ─── Mahsulotlar ───────────────────────────────────────────────────────

  void _onAddOutputs(List<String> ids) {
    final added = [for (final id in ids) RecipeOutputEntry(categoryId: id)];
    setState(() {
      _outputs.addAll(added);
      _syncName();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && added.isNotEmpty) added.first.focusNode.requestFocus();
    });
  }

  void _onRemoveOutput(int i) {
    final e = _outputs[i];
    setState(() {
      _outputs.removeAt(i);
      _syncName();
    });
    e.dispose();
  }

  // ─── Birlik ────────────────────────────────────────────────────────────

  Future<void> _onAddCustomUnit() async {
    final s = S.of(context);
    FocusScope.of(context).unfocus();
    final unit = await showCustomBatchUnitSheet(context);
    if (unit == null || !mounted) return;
    setState(() => _unitId = unit.id);
    _snack(s.recipeCustomUnitSaved, error: false);
  }

  Future<void> _onDeleteCustomUnit(MeasurementUnitModel unit) async {
    final s = S.of(context);
    final ok = await ConfirmDialog.show(
      context,
      title: s.recipeCustomUnitDeleteTitle,
      message: s.recipeCustomUnitDeleteBody(
        unit.batchShortLabel(_localeCode()),
      ),
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(recipeBatchUnitsProvider.notifier).removeCustom(unit.id);
      if (mounted && _unitId == unit.id) setState(() => _unitId = null);
    } catch (e) {
      if (mounted) {
        _snack(e is ApiException ? e.message : s.snackbarErrorGeneric);
      }
    }
  }

  // ─── Xom ashyo ─────────────────────────────────────────────────────────

  void _onIngredientTap(IngredientModel ing) {
    if (_ingredients.any((e) => e.ingredientId == ing.id)) {
      _snack(S.of(context).recipeValidationDuplicateIngredient);
      return;
    }
    final entry = RecipeIngredientEntry(
      ingredientId: ing.id,
      quantityController: TextEditingController(),
      focusNode: FocusNode(),
    );
    setState(() => _ingredients.add(entry));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) entry.focusNode.requestFocus();
    });
  }

  void _removeIngredient(int i) {
    final e = _ingredients[i];
    setState(() => _ingredients.removeAt(i));
    e.quantityController.dispose();
    e.focusNode.dispose();
  }

  /// Mavjud retseptning xom ashyosini bir bosishda olish.
  Future<void> _copyFrom(RecipeModel r) async {
    final s = S.of(context);
    if (_ingredients.isNotEmpty) {
      final ok = await ConfirmDialog.show(
        context,
        title: s.mixCopyConfirmTitle,
        message: s.mixCopyConfirmBody(r.productDisplayName),
        confirmLabel: s.mixCopyConfirmAction,
        cancelLabel: s.cancel,
      );
      if (!ok || !mounted) return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      for (final e in _ingredients) {
        e.quantityController.dispose();
        e.focusNode.dispose();
      }
      _ingredients
        ..clear()
        ..addAll([
          for (final ri in r.ingredients)
            RecipeIngredientEntry(
              ingredientId: ri.ingredientId,
              quantityController: TextEditingController(
                text: editableQuantity(ri.quantity),
              ),
              focusNode: FocusNode(),
            ),
        ]);
      // Birlik tanlanmagan bo'lsa — manba retseptnikini olamiz.
      _unitId ??= r.measurementUnit?.id;
    });
  }

  // ─── Saqlash ───────────────────────────────────────────────────────────

  Future<void> _save() async {
    final s = S.of(context);
    FocusScope.of(context).unfocus();

    if (_outputs.length < 2) {
      _snack(s.mixValidationProducts);
      return;
    }
    for (final o in _outputs) {
      if (o.quantity <= 0) {
        _snack(s.recipeValidationOutput);
        o.focusNode.requestFocus();
        return;
      }
    }
    if (_unitId == null) {
      _snack(s.recipeValidationBatch);
      return;
    }
    if (_ingredients.isEmpty) {
      _snack(s.recipeValidationIngredients);
      return;
    }
    for (final e in _ingredients) {
      if (_qty(e) <= 0) {
        _snack(s.recipeValidationQuantityMissing);
        e.focusNode.requestFocus();
        return;
      }
    }
    final name = _nameCtl.text.trim().isEmpty
        ? _autoName()
        : _nameCtl.text.trim();

    setState(() => _isSaving = true);
    final outputs = [
      for (final o in _outputs)
        {'bread_category_id': o.categoryId, 'quantity': o.quantity},
    ];
    final ingredients = [
      for (final e in _ingredients)
        {'ingredient_id': e.ingredientId!, 'quantity': _qty(e)},
    ];
    final total = _outputs.fold(0, (a, o) => a + o.quantity);
    final notifier = ref.read(recipeProvider.notifier);
    final ok = _isEdit
        ? await notifier.update(
            id: widget.initial!.id,
            outputQuantity: total,
            outputs: outputs,
            ingredients: ingredients,
            name: name,
            measurementUnitId: _unitId,
          )
        : await notifier.create(
            kind: RecipeModel.kindMix,
            measurementUnitId: _unitId!,
            name: name,
            outputQuantity: total,
            outputs: outputs,
            ingredients: ingredients,
          );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) {
      _snack(
        _isEdit ? s.recipeUpdateSuccess : s.recipeSaveSuccess,
        error: false,
      );
      context.pop();
    } else {
      final err = ref.read(recipeProvider).error;
      _snack(err != null && err.isNotEmpty ? err : s.recipeErrorSnackbar);
    }
  }

  // ─── UI ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final categories = ref.watch(breadCategoryProvider).items;
    final allIngredients = ref.watch(ingredientProvider).items;
    final recipes = ref.watch(recipeProvider).items;
    final batchAsync = ref.watch(recipeBatchUnitsProvider);

    // Birlik tanlanmagan bo'lsa — birinchi «to'plam» birligi (qop, blok...).
    if (_unitId == null) {
      for (final u in _units()) {
        if (u.code != _kPieceUnitCode) {
          _unitId = u.id;
          break;
        }
      }
    }
    if (!_nameTouched && _nameCtl.text.isEmpty && _outputs.isNotEmpty) {
      _nameCtl.text = _autoName();
    }

    final unit = _unitInline();
    final addedIds = {for (final e in _ingredients) e.ingredientId};
    final available = allIngredients
        .where((i) => !addedIds.contains(i.id))
        .toList();
    final copySources = recipes
        .where((r) => r.id != widget.initial?.id && r.ingredients.isNotEmpty)
        .toList();
    final cost = _batchCost();
    final unitCosts = _unitCosts(cost);
    final money = s.currency;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _isSaving ? null : () => context.pop(),
        ),
        title: Text(_isEdit ? s.mixEditTitle : s.mixCreateTitle),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                // Karusellar ekran chetigacha; qolgan bloklar _Section ichida 16px.
                padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
                children: [
                  _Section(
                    number: 1,
                    title: s.mixProductsTitle,
                    hint: s.mixProductsHint,
                    child: RecipeOutputsEditor(
                      entries: _outputs,
                      categories: categories,
                      takenCategoryIds: const {},
                      label: unit.isNotEmpty
                          ? s.recipeOutputLabelDynamic(unit)
                          : s.recipeOutputLabel,
                      onChanged: () => setState(() {}),
                      onAdd: _onAddOutputs,
                      onRemove: _onRemoveOutput,
                    ),
                  ),
                  _Section(
                    number: 2,
                    title: s.mixUnitTitle,
                    padChild: false,
                    child: BatchUnitCarousel(
                      async: batchAsync,
                      selectedId: _unitId,
                      hiddenCode: _kPieceUnitCode,
                      onSelect: (id) => setState(() => _unitId = id),
                      onAddCustom: _onAddCustomUnit,
                      onDeleteCustom: _onDeleteCustomUnit,
                      localizedName: (u) => u.batchShortLabel(_localeCode()),
                      addLabel: s.recipeCustomUnitAdd,
                      emptyText: s.recipeValidationBatch,
                      errorText: s.snackbarErrorGeneric,
                    ),
                  ),
                  _Section(
                    number: 3,
                    title: unit.isNotEmpty
                        ? s.recipeIngredientsSectionTitleDynamic(unit)
                        : s.recipeIngredientsSectionTitle,
                    padChild: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (copySources.isNotEmpty) ...[
                          _CopyFromRow(
                            label: s.mixCopyFrom,
                            recipes: copySources,
                            onTap: _copyFrom,
                          ),
                          const SizedBox(height: 10),
                        ],
                        IngredientChipCarousel(
                          available: available,
                          onTap: _onIngredientTap,
                          onCreateNew: () async {
                            final saved = await showIngredientFormSheet(
                              context,
                            );
                            if (saved && mounted) setState(() {});
                          },
                          newLabel: s.recipeCreateNewIngredientShort,
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _ingredients.isEmpty
                              ? RecipeInfoBox(
                                  text: s.recipeValidationIngredients,
                                  icon: Icons.arrow_upward_rounded,
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < _ingredients.length;
                                      i++
                                    )
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: IngredientEntryTile(
                                          name:
                                              _ingredient(
                                                _ingredients[i].ingredientId,
                                              )?.name ??
                                              '—',
                                          controller: _ingredients[i]
                                              .quantityController,
                                          focusNode: _ingredients[i].focusNode,
                                          unitCode: _capitalize(
                                            _ingredient(
                                                  _ingredients[i].ingredientId,
                                                )?.displayUnitLine ??
                                                '',
                                          ),
                                          onChanged: () => setState(() {}),
                                          onRemove: () => _removeIngredient(i),
                                          onSubmitted: () =>
                                              FocusScope.of(context).unfocus(),
                                        ),
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                  _Section(
                    number: 4,
                    title: s.mixNameLabel,
                    child: TextField(
                      controller: _nameCtl,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => _nameTouched = true,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: s.mixNameHint,
                        filled: true,
                        fillColor: cs.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (unitCosts.isNotEmpty && cost > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _UnitCostCard(
                        title: s.mixUnitCostTitle,
                        lines: [
                          for (final o in _outputs)
                            if (unitCosts[o.categoryId] != null)
                              (
                                _category(o.categoryId)?.name ?? '—',
                                '${formatRecipeMoney(context, unitCosts[o.categoryId])} $money',
                              ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            EntryBottomBar(
              label: s.actionSave,
              onPressed: _save,
              isLoading: _isSaving,
              summaryLabel: cost > 0
                  ? (unit.isNotEmpty
                        ? s.mixBatchCost(unit)
                        : s.recipeCardStatTitleBatchCost)
                  : null,
              summaryValue: cost > 0
                  ? '${formatRecipeMoney(context, cost)} $money'
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String code) => code.isEmpty
      ? code
      : code.substring(0, 1).toUpperCase() +
            (code.length > 1 ? code.substring(1).toLowerCase() : '');
}

/// Raqamli bo'lim: «1  Qaysi mahsulotlar chiqadi?».
class _Section extends StatelessWidget {
  const _Section({
    required this.number,
    required this.title,
    required this.child,
    this.hint,
    this.padChild = true,
  });

  final int number;
  final String title;
  final String? hint;
  final Widget child;

  /// Karusellarning o'z ichki chekkasi bor — ular uchun false.
  final bool padChild;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const side = EdgeInsets.symmetric(horizontal: 16);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: side,
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 50, right: 16),
              child: Text(
                hint!,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (padChild) Padding(padding: side, child: child) else child,
        ],
      ),
    );
  }
}

/// «Retseptdan olish:» — mavjud retseptlar chiplari.
class _CopyFromRow extends StatelessWidget {
  const _CopyFromRow({
    required this.label,
    required this.recipes,
    required this.onTap,
  });

  final String label;
  final List<RecipeModel> recipes;
  final ValueChanged<RecipeModel> onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: recipes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          if (i == 0) {
            return Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface.withValues(alpha: 0.55),
                ),
              ),
            );
          }
          final r = recipes[i - 1];
          return ActionChip(
            avatar: const Icon(
              Icons.content_copy_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            label: Text(r.productDisplayName),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            backgroundColor: AppColors.primary.withValues(alpha: 0.05),
            onPressed: () => onTap(r),
          );
        },
      ),
    );
  }
}

/// Har mahsulotning taxminiy 1 dona tannarxi.
class _UnitCostCard extends StatelessWidget {
  const _UnitCostCard({required this.title, required this.lines});

  final String title;
  final List<(String, String)> lines;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.calculate_outlined,
                size: 18,
                color: AppColors.primary.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final (name, value) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
