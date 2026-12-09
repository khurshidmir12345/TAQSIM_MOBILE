import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/inventory_models.dart';
import '../../domain/providers/inventory_provider.dart';
import '../widgets/inventory_format.dart';

enum _Filter { purchase, consumption, adjustment, all }

/// Ombor tarixi: sukut bo'yicha kirimlar. Qidiruv (xom ashyo nomi yoki
/// izoh) va tur bo'yicha filtr; kun bo'yicha guruhlangan, cheksiz aylantirish.
class InventoryHistoryScreen extends ConsumerStatefulWidget {
  const InventoryHistoryScreen({super.key, this.ingredientId});

  /// Berilsa — faqat shu xom ashyo (barcha turlar).
  final String? ingredientId;

  @override
  ConsumerState<InventoryHistoryScreen> createState() =>
      _InventoryHistoryScreenState();
}

class _InventoryHistoryScreenState
    extends ConsumerState<InventoryHistoryScreen> {
  final _searchCtl = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;

  late _Filter _filter = widget.ingredientId != null
      ? _Filter.all
      : _Filter.purchase;
  final List<InventoryMovement> _items = [];
  int _page = 1;
  bool _hasMore = true;
  bool _loading = false;
  bool _error = false;

  /// Eski so'rov javobi yangisini bosib ketmasligi uchun.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _load();
      }
    });
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String? get _type => switch (_filter) {
    _Filter.purchase => 'purchase',
    _Filter.consumption => 'consumption',
    _Filter.adjustment => 'adjustment',
    _Filter.all => null,
  };

  void _reload() {
    _generation++;
    setState(() {
      _items.clear();
      _page = 1;
      _hasMore = true;
      _loading = false;
      _error = false;
    });
    _load();
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    final shopId = ref.read(shopProvider).selected?.id;
    if (shopId == null) return;
    final gen = _generation;
    setState(() => _loading = true);
    try {
      final page = await ref
          .read(inventoryRepositoryProvider)
          .movements(
            shopId,
            page: _page,
            type: _type,
            search: _searchCtl.text,
            ingredientId: widget.ingredientId,
          );
      if (!mounted || gen != _generation) return;
      setState(() {
        _items.addAll(page.items);
        _hasMore = page.hasMore;
        _page++;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || gen != _generation) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _reload);
    setState(() {});
  }

  Future<void> _delete(InventoryMovement m) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ConfirmDialog.show(
      context,
      title: s.inventoryDeleteTitle,
      message: s.inventoryDeleteBody,
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
      isDestructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(inventoryProvider.notifier).deleteMovement(m);
      if (mounted) setState(() => _items.removeWhere((x) => x.id == m.id));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : s.snackbarErrorGeneric),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  String _dayLabel(BuildContext context, String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    final s = S.of(context);
    if (DateUtils.isSameDay(d, DateTime.now())) return s.inventoryToday;
    return DateFormat.yMMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(d);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final cur = invCurrency(ref, s);

    final rows = <Widget>[];
    String? day;
    for (final m in _items) {
      if (m.date != day) {
        day = m.date;
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
            child: Text(
              _dayLabel(context, m.date),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: cs.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ),
        );
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _MovementTile(
            movement: m,
            currency: cur,
            onLongPress: m.canDelete ? () => _delete(m) : null,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.inventoryHistory),
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                if (widget.ingredientId == null) ...[
                  TextField(
                    controller: _searchCtl,
                    onChanged: _onSearch,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: s.inventorySearchHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _searchCtl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchCtl.clear();
                                _reload();
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SegmentedTabs<_Filter>(
                  tabs: _Filter.values,
                  labelOf: (f) => switch (f) {
                    _Filter.purchase => s.inventoryRestock,
                    _Filter.consumption => s.inventoryTypeConsumption,
                    _Filter.adjustment => s.inventoryCount,
                    _Filter.all => s.inventoryTypeAll,
                  },
                  selected: _filter,
                  onChanged: (f) {
                    _filter = f;
                    _reload();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _reload(),
              child: ListView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  ...rows,
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (_error)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() => _error = false);
                            _load();
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(s.noInternet),
                        ),
                      ),
                    )
                  else if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 64),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 44,
                            color: cs.onSurface.withValues(alpha: 0.22),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.inventoryHistoryEmpty,
                            style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.5),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({
    required this.movement,
    required this.currency,
    this.onLongPress,
  });

  final InventoryMovement movement;
  final String currency;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = movement;
    final plus = m.quantity >= 0;
    final (IconData icon, Color color) = switch (m.type) {
      InventoryMovementType.purchase => (
        Icons.south_west_rounded,
        AppColors.success,
      ),
      InventoryMovementType.consumption => (
        Icons.north_east_rounded,
        cs.onSurface.withValues(alpha: 0.5),
      ),
      InventoryMovementType.adjustment => (
        Icons.fact_check_outlined,
        AppColors.warning,
      ),
    };
    final qty =
        '${plus ? '+' : '−'}${invQty(context, m.quantity.abs())} ${m.unit}';
    final sub = [
      if (m.type == InventoryMovementType.purchase)
        '${invMoney(context, m.unitPrice)} $currency / ${m.unit}',
      if (m.note != null && m.note!.trim().isNotEmpty) m.note!.trim(),
      if (m.createdByName != null) m.createdByName!,
    ].join(' · ');

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onLongPress: onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.ingredientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    qty,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: m.type == InventoryMovementType.consumption
                          ? cs.onSurface
                          : color,
                    ),
                  ),
                  if (m.type == InventoryMovementType.purchase)
                    Text(
                      '${invMoney(context, m.totalAmount)} $currency',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.55),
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
