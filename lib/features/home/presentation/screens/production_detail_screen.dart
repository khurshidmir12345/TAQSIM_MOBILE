import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/providers/daily_provider.dart';
import '../../../setup/domain/models/ingredient_model.dart';
import '../../../setup/domain/models/recipe_model.dart'
    show RecipeIngredientModel;
import '../../domain/models/bread_return_model.dart';
import '../../domain/models/production_model.dart';

/// Partiya batafsil: jami ko'rsatkichlar, mahsulotlar kesimi (bir partiyadan
/// bir nechta mahsulot chiqqan bo'lsa), vozvratlar va xom ashyo sarfi.
class ProductionDetailScreen extends ConsumerStatefulWidget {
  const ProductionDetailScreen({super.key, required this.batch});

  final ProductionBatch batch;

  @override
  ConsumerState<ProductionDetailScreen> createState() =>
      _ProductionDetailScreenState();
}

class _ProductionDetailScreenState
    extends ConsumerState<ProductionDetailScreen> {
  late ProductionBatch _batch;
  List<BreadReturnModel> _allReturns = const [];
  String? _deletingReturnId;

  @override
  void initState() {
    super.initState();
    _batch = widget.batch;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  String get _date =>
      _batch.date.length >= 10 ? _batch.date.substring(0, 10) : _batch.date;

  /// Asosiy sahifa shu kunni ko'rsatayotgan bo'lsa — uni ham yangilaymiz.
  /// Boshqa kun bo'lsa tegmaymiz: aks holda tarixdan ochilgan partiya
  /// asosiy sahifadagi sanani almashtirib yuborardi.
  Future<void> _syncDashboard() async {
    if (ref.read(dailyReportProvider).selectedDate == _date) {
      await ref.read(dailyReportProvider.notifier).loadDate(_date);
    }
  }

  /// Shu partiyaning yangi holati (birinchi qator id'si tahrirda saqlanadi,
  /// batch_id esa o'zgarishi mumkin) va shu kungi vozvratlar.
  Future<void> _reload({bool syncDashboard = false}) async {
    final shopId = ref.read(shopProvider).selected?.id;
    if (shopId == null) return;
    final repo = ref.read(dailyRepositoryProvider);
    final List<ProductionModel> list;
    try {
      final res = await Future.wait([
        repo.getProductions(shopId, _date),
        repo.getReturns(shopId, _date),
      ]);
      list = res[0] as List<ProductionModel>;
      _allReturns = res[1] as List<BreadReturnModel>;
    } catch (_) {
      return;
    }
    if (syncDashboard) await _syncDashboard();
    if (!mounted) return;
    ProductionModel? anchor;
    for (final p in list) {
      if (_batch.rows.any((r) => r.id == p.id)) {
        anchor = p;
        break;
      }
    }
    if (anchor == null) {
      setState(() {});
      return;
    }
    final key = anchor.batchKey;
    final rows = list.where((p) => p.batchKey == key).toList();
    setState(() => _batch = ProductionBatch(rows));
  }

  Future<void> _edit() async {
    final changed = await context.push<bool>(
      '/production-create',
      extra: _batch,
    );
    if (changed == true) await _reload(syncDashboard: true);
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

  Future<void> _confirmDeleteProduction() async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.productionDetailDeleteProductionTitle),
        content: Text(s.productionDetailDeleteProductionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final shop = ref.read(shopProvider).selected;
    if (shop == null) return;

    try {
      await ref
          .read(dailyRepositoryProvider)
          .deleteProduction(shop.id, _batch.first.id, wholeBatch: true);
      await _syncDashboard();
      if (!mounted) return;
      _snack(s.productionDetailProductionDeleted);
      context.pop();
    } catch (e) {
      if (!mounted) return;
      _snack(
        e is ApiException ? e.message : S.of(context).snackbarErrorGeneric,
        error: true,
      );
    }
  }

  List<BreadReturnModel> _returns(List<BreadReturnModel> all) {
    final ids = {for (final p in _batch.rows) p.id};
    final cats = {for (final p in _batch.rows) p.breadCategoryId};
    return all.where((r) {
      if (r.productionId != null) return ids.contains(r.productionId);
      final d = r.date.length >= 10 ? r.date.substring(0, 10) : r.date;
      return cats.contains(r.breadCategoryId) && d == _date;
    }).toList();
  }

  Future<void> _deleteReturn(BreadReturnModel r) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.productionDetailDeleteReturnTitle),
        content: Text(s.productionDetailDeleteReturnBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _deletingReturnId = r.id);
    try {
      await ref
          .read(dailyRepositoryProvider)
          .deleteReturn(ref.read(shopProvider).selected!.id, r.id);
      await _reload(syncDashboard: true);
      if (mounted) _snack(s.productionDetailReturnDeleted);
    } catch (_) {
      if (mounted) _snack(s.snackbarErrorGeneric, error: true);
    } finally {
      if (mounted) setState(() => _deletingReturnId = null);
    }
  }

  String _localeTag(BuildContext context) {
    final l = Localizations.localeOf(context);
    return l.countryCode != null && l.countryCode!.isNotEmpty
        ? '${l.languageCode}_${l.countryCode}'
        : l.languageCode;
  }

  String _fmtNum(BuildContext context, double n, {int maxFrac = 3}) {
    final tag = _localeTag(context);
    if (n == n.truncateToDouble() && maxFrac >= 0) {
      return NumberFormat.decimalPattern(tag).format(n);
    }
    return NumberFormat.decimalPatternDigits(
      locale: tag,
      decimalDigits: maxFrac,
    ).format(n);
  }

  String _fmtMoney(BuildContext context, double n) {
    final tag = _localeTag(context);
    return NumberFormat.decimalPatternDigits(
      locale: tag,
      decimalDigits: 2,
    ).format(n);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recipe = _batch.recipe;
    final ingredients = recipe?.ingredients ?? [];
    final batchCount = _batch.batchCount;
    final name = _batch.name(s.unknown);
    final unitCode =
        recipe?.measurementUnit?.batchShortLabel(_localeTag(context)) ?? '';
    final returns = _returns(_allReturns);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            surfaceTintColor: Colors.transparent,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: s.productionDetailEdit,
                onPressed: _edit,
              ),
              IconButton(
                style: IconButton.styleFrom(foregroundColor: AppColors.error),
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: s.productionDetailDeleteProductionTitle,
                onPressed: _confirmDeleteProduction,
              ),
            ],
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.productionDetailTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.65),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: _HeroSummary(
                cs: cs,
                isDark: isDark,
                s: s,
                fmt: (v) => _fmtMoney(context, v),
                isDirect: _batch.isDirect,
                batchCount: batchCount,
                batchUnit: unitCode.isNotEmpty ? unitCode : '—',
                bread: _batch.produced.toDouble(),
                returnQtyToday: _batch.returnsQuantity,
                returnsAmountToday: _batch.returnsAmount,
                flourKg: _batch.flourUsedKg,
                ingredientCost: _batch.ingredientCost,
                income: _batch.netRevenue,
                profit: _batch.netProfit,
                fmtNum: (v, {int maxFrac = 3}) =>
                    _fmtNum(context, v, maxFrac: maxFrac),
              ),
            ),
          ),
          if (_batch.isMulti)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: _ProductsCard(
                  rows: _batch.rows,
                  s: s,
                  cs: cs,
                  isDark: isDark,
                  fmtMoney: (v) => _fmtMoney(context, v),
                  fmtNum: (v) => _fmtNum(context, v, maxFrac: 0),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: _ReturnsCard(
                returns: returns,
                rows: _batch.rows,
                deletingId: _deletingReturnId,
                onDelete: _deleteReturn,
                s: s,
                cs: cs,
                isDark: isDark,
                fmtMoney: (v) => _fmtMoney(context, v),
              ),
            ),
          ),
          if (_batch.isDirect)
            const SliverToBoxAdapter(child: SizedBox.shrink())
          else if (ingredients.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  s.productionDetailNoIngredients,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.5),
                    height: 1.4,
                  ),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: _IngredientsSummaryCard(
                  ingredients: ingredients,
                  batchCount: batchCount,
                  cs: cs,
                  isDark: isDark,
                  s: s,
                  fmtNum: (v, {int maxFrac = 3}) =>
                      _fmtNum(context, v, maxFrac: maxFrac),
                  fmtMoney: (v) => _fmtMoney(context, v),
                  gramsLine: (ing, qtyTotal) =>
                      _gramsLine(context, s, ing, qtyTotal),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  String? _gramsLine(
    BuildContext context,
    S s,
    IngredientModel? ing,
    double qtyTotal,
  ) {
    if (ing == null) return null;
    final code = ing.measurementUnit?.code ?? '';
    if (code == 'kg') {
      final g = qtyTotal * 1000;
      return s.productionDetailGrams(_fmtNum(context, g, maxFrac: 0));
    }
    if (code == 'g') {
      return s.productionDetailGrams(_fmtNum(context, qtyTotal, maxFrac: 0));
    }
    return null;
  }
}

BoxDecoration _cardDecoration(ColorScheme cs, bool isDark) => BoxDecoration(
  gradient: LinearGradient(
    colors: [
      cs.primary.withValues(alpha: isDark ? 0.18 : 0.08),
      cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.5),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  ),
  borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg + 4),
  border: Border.all(color: cs.outline.withValues(alpha: isDark ? 0.35 : 0.2)),
);

/// Bir partiyadan chiqqan mahsulotlar: miqdor, tushum, xarajat ulushi, foyda.
class _ProductsCard extends StatelessWidget {
  const _ProductsCard({
    required this.rows,
    required this.s,
    required this.cs,
    required this.isDark,
    required this.fmtMoney,
    required this.fmtNum,
  });

  final List<ProductionModel> rows;
  final S s;
  final ColorScheme cs;
  final bool isDark;
  final String Function(double) fmtMoney;
  final String Function(double) fmtNum;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(cs, isDark),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.productionDetailProducts,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.65),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: AppSpacing.lg,
                color: cs.outline.withValues(alpha: 0.18),
              ),
            _productRow(context, rows[i]),
          ],
        ],
      ),
    );
  }

  Widget _productRow(BuildContext context, ProductionModel p) {
    final profit = p.netProfit;
    final muted = cs.onSurface.withValues(alpha: 0.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                p.breadCategory?.name ?? s.unknown,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${fmtNum(p.breadProduced.toDouble())} ${s.pcs}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                '${s.income} ${fmtMoney(p.netRevenue)} · ${s.expense} ${fmtMoney(p.ingredientCost)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${profit >= 0 ? '+' : ''}${fmtMoney(profit)} ${s.currency}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: profit >= 0 ? AppColors.income : AppColors.error,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shu partiyaga yozilgan vozvratlar — o'chirish mumkin.
class _ReturnsCard extends StatelessWidget {
  const _ReturnsCard({
    required this.returns,
    required this.rows,
    required this.deletingId,
    required this.onDelete,
    required this.s,
    required this.cs,
    required this.isDark,
    required this.fmtMoney,
  });

  final List<BreadReturnModel> returns;
  final List<ProductionModel> rows;
  final String? deletingId;
  final ValueChanged<BreadReturnModel> onDelete;
  final S s;
  final ColorScheme cs;
  final bool isDark;
  final String Function(double) fmtMoney;

  String _name(BreadReturnModel r) {
    for (final p in rows) {
      if (p.breadCategoryId == r.breadCategoryId) {
        return p.breadCategory?.name ?? '';
      }
    }
    return r.breadCategory?.name ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final multi = rows.length > 1;
    return Container(
      decoration: _cardDecoration(cs, isDark),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.productionDetailEditReturnsTitle,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.65),
              fontWeight: FontWeight.w700,
            ),
          ),
          if (returns.isEmpty)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                s.productionDetailEditNoReturns,
                style: TextStyle(
                  color: cs.onSurface.withValues(alpha: 0.5),
                  height: 1.35,
                ),
              ),
            )
          else
            for (final r in returns)
              Row(
                children: [
                  const Icon(
                    Icons.undo_rounded,
                    size: 18,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${multi ? '${_name(r)} · ' : ''}${r.quantity} ${s.pcs} · ${fmtMoney(r.totalAmount)} ${s.currency}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  deletingId == r.id
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: s.delete,
                          onPressed: () => onDelete(r),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                        ),
                ],
              ),
        ],
      ),
    );
  }
}

class _HeroSummary extends StatelessWidget {
  const _HeroSummary({
    required this.cs,
    required this.isDark,
    required this.s,
    required this.fmt,
    required this.isDirect,
    required this.batchCount,
    required this.batchUnit,
    required this.bread,
    required this.returnQtyToday,
    required this.returnsAmountToday,
    required this.flourKg,
    required this.ingredientCost,
    required this.income,
    required this.profit,
    required this.fmtNum,
  });

  final ColorScheme cs;
  final bool isDark;
  final S s;
  final String Function(double) fmt;

  /// Retseptsiz chiqim — partiya va xom ashyo qatorlari ko'rsatilmaydi.
  final bool isDirect;
  final double batchCount;
  final String batchUnit;
  final double bread;
  final int returnQtyToday;
  final double returnsAmountToday;
  final double? flourKg;
  final double ingredientCost;
  final double income;
  final double profit;
  final String Function(double, {int maxFrac}) fmtNum;

  @override
  Widget build(BuildContext context) {
    final profitPositive = profit >= 0;
    final border = cs.outline.withValues(alpha: isDark ? 0.35 : 0.2);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withValues(alpha: isDark ? 0.18 : 0.08),
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg + 4),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.productionDetailSummary,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.65),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!isDirect)
              _row(
                context,
                Icons.layers_outlined,
                s.productionDetailBatch,
                '${fmtNum(batchCount)} $batchUnit',
              ),
            _row(
              context,
              Icons.bakery_dining_outlined,
              s.productionDetailOutput,
              '${fmtNum(bread, maxFrac: 0)} ${s.pcs}',
            ),
            if (returnQtyToday > 0 || returnsAmountToday > 0)
              _row(
                context,
                Icons.undo_rounded,
                s.productionDetailReturnToday,
                returnQtyToday > 0 && returnsAmountToday > 0
                    ? '${fmtNum(returnQtyToday.toDouble(), maxFrac: 0)} ${s.pcs} · ${fmt(returnsAmountToday)} ${s.currency}'
                    : returnQtyToday > 0
                    ? '${fmtNum(returnQtyToday.toDouble(), maxFrac: 0)} ${s.pcs}'
                    : '${fmt(returnsAmountToday)} ${s.currency}',
                valueColor: AppColors.error,
              ),
            if (flourKg != null && flourKg! > 0)
              _row(
                context,
                Icons.grass_outlined,
                s.productionDetailFlour,
                '${fmtNum(flourKg!)} kg',
              ),
            if (!isDirect)
              _row(
                context,
                Icons.payments_outlined,
                s.productionDetailIngredientCost,
                '${fmt(ingredientCost)} ${s.currency}',
                valueColor: AppColors.warning,
              ),
            Divider(
              height: AppSpacing.lg,
              color: cs.outline.withValues(alpha: 0.2),
            ),
            _row(
              context,
              Icons.trending_up_rounded,
              s.productionDetailSalesEstimate,
              '${fmt(income)} ${s.currency}',
              valueColor: AppColors.income,
            ),
            _row(
              context,
              profitPositive
                  ? Icons.add_chart_rounded
                  : Icons.trending_down_rounded,
              s.profit,
              '${profitPositive ? '+' : ''}${fmt(profit)} ${s.currency}',
              valueColor: profitPositive ? AppColors.income : AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: cs.primary.withValues(alpha: 0.85)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.72),
                height: 1.25,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor ?? cs.onSurface,
            ),
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}

/// Yuqoridagi «Bugungi yopilgan partiya» kartasiga o‘xshash bitta konteyner,
/// ichida har bir ingredient — 2 qator (nom + summa/miqdor, keyin birlik narxi).
class _IngredientsSummaryCard extends StatelessWidget {
  const _IngredientsSummaryCard({
    required this.ingredients,
    required this.batchCount,
    required this.cs,
    required this.isDark,
    required this.s,
    required this.fmtNum,
    required this.fmtMoney,
    required this.gramsLine,
  });

  final List<RecipeIngredientModel> ingredients;
  final double batchCount;
  final ColorScheme cs;
  final bool isDark;
  final S s;
  final String Function(double, {int maxFrac}) fmtNum;
  final String Function(double) fmtMoney;
  final String? Function(IngredientModel? ing, double qtyTotal) gramsLine;

  @override
  Widget build(BuildContext context) {
    final border = cs.outline.withValues(alpha: isDark ? 0.35 : 0.2);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withValues(alpha: isDark ? 0.18 : 0.08),
            cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg + 4),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.productionDetailBreakdown,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.65),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < ingredients.length; i++) ...[
              if (i > 0)
                Divider(
                  height: AppSpacing.lg,
                  thickness: 1,
                  color: cs.outline.withValues(alpha: 0.18),
                ),
              _IngredientCompactBlock(
                ri: ingredients[i],
                batchCount: batchCount,
                cs: cs,
                s: s,
                fmtNum: fmtNum,
                fmtMoney: fmtMoney,
                gramsLine: gramsLine,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IngredientCompactBlock extends StatelessWidget {
  const _IngredientCompactBlock({
    required this.ri,
    required this.batchCount,
    required this.cs,
    required this.s,
    required this.fmtNum,
    required this.fmtMoney,
    required this.gramsLine,
  });

  final RecipeIngredientModel ri;
  final double batchCount;
  final ColorScheme cs;
  final S s;
  final String Function(double, {int maxFrac}) fmtNum;
  final String Function(double) fmtMoney;
  final String? Function(IngredientModel? ing, double qtyTotal) gramsLine;

  @override
  Widget build(BuildContext context) {
    final ing = ri.ingredient;
    final qtyPerRecipe = double.tryParse(ri.quantity) ?? 0;
    final qtyTotal = qtyPerRecipe * batchCount;
    final linePerRecipe =
        double.tryParse(ri.lineCost ?? '') ??
        (qtyPerRecipe * (double.tryParse(ing?.pricePerUnit ?? '0') ?? 0));
    final lineTotal = linePerRecipe * batchCount;
    final unit = ing?.displayUnitLine ?? '';
    final qtyStr = unit.isNotEmpty
        ? '${fmtNum(qtyTotal)} $unit'
        : fmtNum(qtyTotal);
    final gLine = gramsLine(ing, qtyTotal);
    final pricePerUnit = double.tryParse(ing?.pricePerUnit ?? '0') ?? 0;
    final unitForPrice = ing?.measurementUnit?.name.trim();
    final priceRight = unitForPrice != null && unitForPrice.isNotEmpty
        ? '$unitForPrice / ${fmtMoney(pricePerUnit)} ${s.currency}'
        : '${fmtMoney(pricePerUnit)} ${s.currency} / ${unit.isNotEmpty ? unit : '—'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.3,
                    color: cs.onSurface.withValues(alpha: 0.88),
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    TextSpan(text: ing?.name ?? '—'),
                    TextSpan(
                      text: ' / ${s.productionDetailOneRecipeBatch}',
                      style: TextStyle(
                        color: cs.onSurface.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              flex: 0,
              child: Text(
                '${fmtMoney(lineTotal)} ${s.currency} / $qtyStr',
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                s.productionDetailPricePerUnit,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              flex: 0,
              child: Text(
                priceRight,
                textAlign: TextAlign.right,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
        if (gLine != null) ...[
          const SizedBox(height: 4),
          Text(
            gLine,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.48),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
