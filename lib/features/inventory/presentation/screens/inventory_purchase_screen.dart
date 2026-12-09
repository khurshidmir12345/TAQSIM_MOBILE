import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/decimal_input.dart';
import '../../../home/presentation/widgets/entry_form_widgets.dart';
import '../../../setup/domain/models/ingredient_model.dart';
import '../../../setup/domain/providers/setup_provider.dart';
import '../../../setup/presentation/widgets/ingredient_form_sheet.dart';
import '../../domain/providers/inventory_provider.dart';
import '../widgets/inventory_format.dart';

/// Xom ashyo kirimi: nima → qancha → necha pulga. Birlik narxi va yangi
/// qoldiq darhol ko'rinadi; yo'q xom ashyo shu yerning o'zida qo'shiladi.
class InventoryPurchaseScreen extends ConsumerStatefulWidget {
  const InventoryPurchaseScreen({super.key, this.ingredientId});

  final String? ingredientId;

  @override
  ConsumerState<InventoryPurchaseScreen> createState() =>
      _InventoryPurchaseScreenState();
}

class _InventoryPurchaseScreenState
    extends ConsumerState<InventoryPurchaseScreen> {
  static const _quick = <num>[1, 5, 10, 25, 50];

  final _qtyCtl = TextEditingController();
  final _sumCtl = TextEditingController();
  String? _selectedId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.ingredientId;
    Future.microtask(() => ref.read(ingredientProvider.notifier).load());
  }

  @override
  void dispose() {
    _qtyCtl.dispose();
    _sumCtl.dispose();
    super.dispose();
  }

  double get _qty => parseDecimalInput(_qtyCtl.text) ?? 0;
  double get _sum =>
      parseDecimalInput(_sumCtl.text.replaceAll(RegExp(r'\s'), '')) ?? 0;

  IngredientModel? _ingredient(List<IngredientModel> items) {
    for (final i in items) {
      if (i.id == _selectedId) return i;
    }
    return null;
  }

  Future<void> _addNew() async {
    HapticFeedback.selectionClick();
    final before = {for (final i in ref.read(ingredientProvider).items) i.id};
    final ok = await showIngredientFormSheet(context);
    if (!ok || !mounted) return;
    final created = ref
        .read(ingredientProvider)
        .items
        .where((i) => !before.contains(i.id))
        .toList();
    if (created.isNotEmpty) setState(() => _selectedId = created.first.id);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final s = S.of(context);
    final id = _selectedId;
    if (id == null) {
      _snack(s.inventoryPickIngredient, error: true);
      return;
    }
    if (_qty <= 0 || _sum <= 0) {
      _snack(s.inventoryValidation, error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref
          .read(inventoryProvider.notifier)
          .purchase(
            ingredientId: id,
            quantity: _qty,
            totalAmount: _sum,
            date: DateFormat('yyyy-MM-dd').format(_date),
          );
      if (!mounted) return;
      _snack(s.inventoryRestockSaved);
      context.pop(true);
    } catch (e) {
      if (mounted) {
        _snack(
          e is ApiException ? e.message : s.snackbarErrorGeneric,
          error: true,
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final ingState = ref.watch(ingredientProvider);
    final items = ingState.items.where((i) => i.isActive).toList();
    final ing = _ingredient(ingState.items);
    final cur = invCurrency(ref, s);
    final unit = ing?.displayUnitLine ?? '';
    final unitPrice = _qty > 0 ? _sum / _qty : 0.0;
    final canSave = ing != null && _qty > 0 && _sum > 0;
    final isToday = DateUtils.isSameDay(_date, DateTime.now());

    final pickItems = [
      for (final i in items)
        EntryPickItem(
          id: i.id,
          title: i.name,
          subtitle: s.inventoryRemaining(
            '${invQty(context, i.stockQuantity)} ${i.displayUnitLine}',
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.inventoryRestockTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: ingState.isLoading && ingState.items.isEmpty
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
                        Row(
                          children: [
                            Expanded(
                              child: EntrySectionLabel(
                                s.inventoryPickIngredient,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: TextButton.icon(
                                onPressed: _addNew,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: Text(s.inventoryNewIngredient),
                              ),
                            ),
                          ],
                        ),
                        EntryProductPicker(
                          items: pickItems,
                          selectedId: _selectedId,
                          onSelected: (id) => setState(() => _selectedId = id),
                          searchHint: s.productionOutSearchHint,
                          searchEmpty: s.productionOutSearchEmpty,
                          emptyTitle: s.inventoryEmptyTitle,
                          emptySubtitle: s.inventoryNewIngredient,
                          changeLabel: s.entryChange,
                        ),
                        if (ing != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          EntrySectionLabel(s.inventoryQuantity),
                          EntryQuantityInput(
                            controller: _qtyCtl,
                            onChanged: () => setState(() {}),
                            unitLabel: unit,
                            allowDecimal: true,
                            quickValues: _quick,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          EntrySectionLabel(s.inventoryTotalAmount),
                          TextField(
                            controller: _sumCtl,
                            onChanged: (_) => setState(() {}),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: const [
                              DecimalTextInputFormatter(),
                            ],
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                            decoration: InputDecoration(
                              hintText: '0',
                              suffixText: cur,
                              suffixStyle: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: EntryStat(
                                  label: s.inventoryUnitPrice,
                                  value: unitPrice > 0
                                      ? '${invMoney(context, unitPrice)} $cur / $unit'
                                      : '—',
                                  highlight: true,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: EntryStat(
                                  label: s.inventoryStock,
                                  value:
                                      '${invQty(context, ing.stockQuantity + _qty)} $unit',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              ActionChip(
                                avatar: const Icon(
                                  Icons.event_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  isToday
                                      ? s.inventoryToday
                                      : DateFormat.yMMMd(
                                          Localizations.localeOf(
                                            context,
                                          ).toLanguageTag(),
                                        ).format(_date),
                                ),
                                onPressed: _pickDate,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.inventoryCashNote,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.3,
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
            EntryBottomBar(
              label: s.inventoryRestock,
              onPressed: canSave ? _save : null,
              isLoading: _saving,
              summaryLabel: canSave ? s.inventoryTotalAmount : null,
              summaryValue: canSave ? '${invMoney(context, _sum)} $cur' : null,
            ),
          ],
        ),
      ),
    );
  }
}
