import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../domain/models/inventory_models.dart';
import '../../domain/providers/inventory_provider.dart';
import '../widgets/inventory_format.dart';
import '../widgets/inventory_item_sheet.dart';

/// Xomashyo ombori: har xom ashyo qancha qolgani, ombor qiymati va kam
/// qolganlar. Asosiy amal — pastdagi «Kirim».
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  static const _searchThreshold = 7;
  final _searchCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(inventoryProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  void _purchase([String? ingredientId]) {
    HapticFeedback.selectionClick();
    context.push(
      ingredientId == null
          ? '/inventory/purchase'
          : '/inventory/purchase?ingredient=$ingredientId',
    );
  }

  /// Kam qolganlar tepada, keyin nom bo'yicha.
  List<InventoryItem> _sorted(List<InventoryItem> items) {
    final q = _searchCtl.text.trim().toLowerCase();
    final list = q.isEmpty
        ? [...items]
        : items.where((i) => i.name.toLowerCase().contains(q)).toList();
    list.sort((a, b) {
      if (a.isLow != b.isLow) return a.isLow ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final async = ref.watch(inventoryProvider);
    final cur = invCurrency(ref, s);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.inventoryTitle),
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: s.inventoryHistory,
            icon: const Icon(Icons.history_rounded),
            onPressed: () {
              HapticFeedback.selectionClick();
              context.push('/inventory/history');
            },
          ),
        ],
      ),
      body: async.when(
        loading: () => const AppLoading(),
        error: (_, _) => ErrorRetryWidget(
          message: s.noInternet,
          onRetry: () => ref.read(inventoryProvider.notifier).refresh(),
        ),
        data: (inv) {
          if (!inv.isStarted && inv.items.every((i) => i.stock == 0)) {
            return EmptyStateWidget(
              icon: Icons.inventory_2_outlined,
              title: s.inventoryEmptyTitle,
              subtitle: s.inventoryEmptySubtitle,
              actionLabel: s.inventoryRestock,
              onAction: _purchase,
            );
          }
          final items = _sorted(inv.items);
          final lowCount = inv.lowItems.length;

          return RefreshIndicator(
            onRefresh: () => ref.read(inventoryProvider.notifier).refresh(),
            color: cs.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                _SummaryCard(
                  value: '${invMoney(context, inv.totalValue)} $cur',
                  lowLabel: lowCount > 0 ? s.inventoryLowCount(lowCount) : null,
                ),
                const SizedBox(height: 12),
                if (inv.items.length >= _searchThreshold) ...[
                  TextField(
                    controller: _searchCtl,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: s.productionOutSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchCtl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () => setState(_searchCtl.clear),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                for (final it in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _StockTile(
                      item: it,
                      currency: cur,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        InventoryItemSheet.show(context, it.id);
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _purchase,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.inventoryRestock),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.value, this.lowLabel});

  final String value;
  final String? lowLabel;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withValues(alpha: isDark ? 0.22 : 0.1),
            cs.primary.withValues(alpha: isDark ? 0.08 : 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.inventoryTotalValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              if (lowLabel != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lowLabel!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({
    required this.item,
    required this.currency,
    required this.onTap,
  });

  final InventoryItem item;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final low = item.isLow;
    final stockColor = item.stock < 0 || item.isOut
        ? AppColors.error
        : low
        ? AppColors.warning
        : cs.onSurface;

    final days = item.daysLeft;
    final sub = days != null
        ? s.inventoryDaysLeft(invDays(context, days))
        : '${invMoney(context, item.unitPrice)} $currency / ${item.unit}';

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: low
                  ? AppColors.warning.withValues(alpha: 0.45)
                  : cs.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: low
                            ? AppColors.warning
                            : cs.onSurface.withValues(alpha: 0.55),
                        fontWeight: low ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${invQty(context, item.stock)} ${item.unit}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: stockColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (low)
                    Text(
                      item.stock <= 0 ? s.inventoryOut : s.inventoryLow,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: stockColor,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
