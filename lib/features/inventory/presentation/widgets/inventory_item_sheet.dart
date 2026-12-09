import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/utils/decimal_input.dart';
import '../../domain/models/inventory_models.dart';
import '../../domain/providers/inventory_provider.dart';
import 'inventory_format.dart';

/// Bitta xom ashyo: qoldiq, narx, qancha kunga yetishi va amallar —
/// kirim, sanash (haqiqiy qoldiqni kiritish), chegara va tarix.
class InventoryItemSheet extends ConsumerStatefulWidget {
  const InventoryItemSheet({super.key, required this.ingredientId});

  final String ingredientId;

  static Future<void> show(BuildContext context, String ingredientId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => InventoryItemSheet(ingredientId: ingredientId),
    );
  }

  @override
  ConsumerState<InventoryItemSheet> createState() => _InventoryItemSheetState();
}

class _InventoryItemSheetState extends ConsumerState<InventoryItemSheet> {
  final _countCtl = TextEditingController();
  bool _counting = false;
  bool _busy = false;

  @override
  void dispose() {
    _countCtl.dispose();
    super.dispose();
  }

  InventoryItem? _item() {
    final inv = ref.watch(inventoryProvider).asData?.value;
    for (final i in inv?.items ?? const <InventoryItem>[]) {
      if (i.id == widget.ingredientId) return i;
    }
    return null;
  }

  Future<void> _run(Future<void> Function() action, String okMessage) async {
    final messenger = ScaffoldMessenger.of(context);
    final s = S.of(context);
    setState(() => _busy = true);
    try {
      await action();
      messenger.showSnackBar(
        SnackBar(
          content: Text(okMessage),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.success,
        ),
      );
      if (mounted) setState(() => _counting = false);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : s.snackbarErrorGeneric),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _saveCount(InventoryItem it) async {
    final v = parseDecimalInput(_countCtl.text);
    if (v == null || v < 0) return;
    FocusScope.of(context).unfocus();
    await _run(
      () => ref.read(inventoryProvider.notifier).adjust(it.id, v),
      S.of(context).inventoryCountSaved,
    );
  }

  Future<void> _editMinStock(InventoryItem it) async {
    final s = S.of(context);
    final ctl = TextEditingController(
      text: it.ingredient.minStock == null
          ? ''
          : invQty(context, it.ingredient.minStock!).replaceAll(' ', ''),
    );
    // null — bekor; -1 — avtomatik; boshqasi — chegara.
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.inventoryMinStock),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [DecimalTextInputFormatter()],
              decoration: InputDecoration(suffixText: it.unit, hintText: '0'),
            ),
            const SizedBox(height: 8),
            Text(
              s.inventoryMinStockAuto,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(
                  ctx,
                ).colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, -1.0),
            child: Text(s.inventoryAuto),
          ),
          FilledButton(
            onPressed: () {
              final v = parseDecimalInput(ctl.text);
              Navigator.pop(ctx, v == null || v < 0 ? -1.0 : v);
            },
            child: Text(s.inventorySave),
          ),
        ],
      ),
    );
    ctl.dispose();
    if (result == null || !mounted) return;
    await _run(
      () => ref
          .read(inventoryProvider.notifier)
          .setMinStock(it.id, result < 0 ? null : result),
      s.inventoryCountSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final it = _item();
    if (it == null) {
      return const SizedBox(height: 160);
    }
    final cur = invCurrency(ref, s);
    final stockColor = it.isLow ? AppColors.warning : cs.onSurface;
    final days = it.daysLeft;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            it.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                invQty(context, it.stock),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: it.stock < 0 ? AppColors.error : stockColor,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  it.unit,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
              const Spacer(),
              if (days != null)
                Text(
                  s.inventoryDaysLeft(invDays(context, days)),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: it.isLow
                        ? AppColors.warning
                        : cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: s.inventoryUnitPrice,
                  value: '${invMoney(context, it.unitPrice)} $cur / ${it.unit}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                  label: s.inventoryValue,
                  value: '${invMoney(context, it.value)} $cur',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Material(
            color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _busy ? null : () => _editMinStock(it),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.inventoryMinStock,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      it.ingredient.minStock == null
                          ? s.inventoryAuto
                          : '${invQty(context, it.ingredient.minStock!)} ${it.unit}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: cs.onSurface.withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: !_counting
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _countCtl,
                            autofocus: true,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: const [
                              DecimalTextInputFormatter(decimalDigits: 3),
                            ],
                            onSubmitted: (_) => _saveCount(it),
                            decoration: InputDecoration(
                              labelText: s.inventoryCountHint,
                              suffixText: it.unit,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _busy ? null : () => _saveCount(it),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                          ),
                          child: Text(s.inventorySave),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _counting = !_counting;
                            _countCtl.text = invQty(
                              context,
                              it.stock < 0 ? 0 : it.stock,
                            ).replaceAll(RegExp(r'\s'), '');
                          });
                        },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 50),
                  ),
                  icon: const Icon(Icons.fact_check_outlined, size: 18),
                  label: Text(s.inventoryCount),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/inventory/purchase?ingredient=${it.id}');
                  },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(s.inventoryRestock),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/inventory/history?ingredient=${it.id}');
            },
            icon: const Icon(Icons.history_rounded, size: 18),
            label: Text(s.inventoryHistory),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
