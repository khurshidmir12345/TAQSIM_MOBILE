import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../domain/models/production_model.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../setup/domain/models/bread_category_model.dart';
import '../../../setup/domain/providers/setup_provider.dart';
import '../../domain/providers/daily_provider.dart';
import '../widgets/entry_form_widgets.dart';

/// «Mahsulot qaytdi» — bitta sahifa: mahsulot → partiya → miqdor/narx → saqlash.
class ReturnCreateScreen extends ConsumerStatefulWidget {
  const ReturnCreateScreen({super.key});

  @override
  ConsumerState<ReturnCreateScreen> createState() => _ReturnCreateScreenState();
}

class _ReturnCreateScreenState extends ConsumerState<ReturnCreateScreen> {
  static const _quickQty = <num>[1, 2, 5, 10, 20];

  final _quantityCtl = TextEditingController();
  final _priceCtl = TextEditingController();
  final _reasonCtl = TextEditingController();
  final _reasonFocus = FocusNode();

  String? _selectedCategoryId;
  String? _selectedProductionId;
  bool _isSaving = false;
  bool _showReason = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(breadCategoryProvider.notifier).load();
      await ref.read(dailyReportProvider.notifier).loadToday();
    });
  }

  @override
  void dispose() {
    _quantityCtl.dispose();
    _priceCtl.dispose();
    _reasonCtl.dispose();
    _reasonFocus.dispose();
    super.dispose();
  }

  String _localeTag(BuildContext context) {
    final l = Localizations.localeOf(context);
    return l.countryCode != null && l.countryCode!.isNotEmpty
        ? '${l.languageCode}_${l.countryCode}'
        : l.languageCode;
  }

  String _fmtNum(BuildContext context, double n) {
    final tag = _localeTag(context);
    if (n == n.truncateToDouble()) {
      return NumberFormat.decimalPattern(tag).format(n);
    }
    return NumberFormat.decimalPatternDigits(
      locale: tag,
      decimalDigits: 2,
    ).format(n);
  }

  String _fmtPriceLine(BuildContext context, BreadCategoryModel c, S s) {
    final n = double.tryParse(c.sellingPrice) ?? 0;
    final numStr = NumberFormat.decimalPattern(_localeTag(context)).format(n);
    return '$numStr ${c.priceSuffix(s.currency)}';
  }

  String _moneySuffix(WidgetRef ref, S s) {
    final sym = ref.read(shopProvider).selected?.currency?.symbol;
    if (sym != null && sym.isNotEmpty) return sym;
    return s.currency;
  }

  String _todayIso() => DateTime.now().toIso8601String().split('T').first;

  List<ProductionModel> _productionsForCategory(String categoryId) {
    final day = _todayIso();
    final list = ref
        .read(dailyReportProvider)
        .productions
        .where((p) => p.breadCategoryId == categoryId && p.date == day)
        .toList();
    list.sort((a, b) {
      final ca = a.createdAt;
      final cb = b.createdAt;
      if (ca != null && cb != null) return cb.compareTo(ca);
      return 0;
    });
    return list;
  }

  void _ensureProductionSelection(String categoryId) {
    final list = _productionsForCategory(categoryId);
    if (list.isEmpty) {
      if (_selectedProductionId != null) {
        setState(() => _selectedProductionId = null);
      }
      return;
    }
    final valid =
        _selectedProductionId != null &&
        list.any((p) => p.id == _selectedProductionId);
    if (!valid) {
      setState(() => _selectedProductionId = list.first.id);
    }
  }

  /// «2 qop · 80 ta» — bir nechta mahsulotli partiyada butun partiya soni,
  /// miqdor esa faqat shu mahsulotniki.
  String _productionLine(BuildContext context, ProductionModel p, S s) {
    final unit =
        p.recipe?.measurementUnit?.batchShortLabel(_localeTag(context)) ?? '';
    final b = _fmtNum(context, p.batchTotalCount);
    return '$b $unit · ${p.breadProduced} ${s.pcs}';
  }

  String _productionTime(ProductionModel p) {
    final raw = p.createdAt;
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return '';
    return DateFormat.Hm().format(dt);
  }

  void _selectCategory(String categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      for (final c in ref.read(breadCategoryProvider).items) {
        if (c.id == categoryId) {
          final price = double.tryParse(c.sellingPrice) ?? 0;
          _priceCtl.text = price > 0
              ? EntryQuantityInput.formatValue(price)
              : '';
          break;
        }
      }
      if (_quantityCtl.text.trim().isEmpty) _quantityCtl.text = '1';
    });
    _ensureProductionSelection(categoryId);
  }

  int get _qty => int.tryParse(_quantityCtl.text.trim()) ?? 0;

  double get _price =>
      double.tryParse(_priceCtl.text.trim().replaceAll(',', '.')) ?? 0;

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showInfo(S s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.returnProfitInfoTitle,
                style: Theme.of(
                  ctx,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                s.returnProfitInfoBody,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                  color: Theme.of(
                    ctx,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final s = S.of(context);
    if (_selectedCategoryId == null) {
      _showError(s.returnValidationSelectProduct);
      return;
    }
    if (_qty <= 0) {
      _showError(s.returnValidationQty);
      return;
    }
    if (_price <= 0) {
      _showError(s.returnValidationPrice);
      return;
    }
    if (_selectedProductionId == null) {
      _showError(s.returnNoProductionForCategory);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    final shopId = ref.read(shopProvider).selected!.id;

    try {
      await ref
          .read(dailyRepositoryProvider)
          .createReturn(
            shopId,
            productionId: _selectedProductionId!,
            breadCategoryId: _selectedCategoryId!,
            date: _todayIso(),
            quantity: _qty,
            pricePerUnit: _price,
            reason: _reasonCtl.text.trim().isEmpty
                ? null
                : _reasonCtl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.returnSuccess),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.success,
          ),
        );
        ref.read(dailyReportProvider.notifier).loadToday();
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final msg = e is ApiException
            ? e.message
            : S.of(context).snackbarErrorGeneric;
        _showError(msg);
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final catState = ref.watch(breadCategoryProvider);
    final categories = catState.items;
    final daily = ref.watch(dailyReportProvider);

    ref.listen(dailyReportProvider, (previous, next) {
      final id = _selectedCategoryId;
      if (id != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _ensureProductionSelection(id);
        });
      }
    });

    final prods = _selectedCategoryId != null
        ? _productionsForCategory(_selectedCategoryId!)
        : const <ProductionModel>[];
    final canSave =
        _selectedCategoryId != null &&
        _selectedProductionId != null &&
        _qty > 0 &&
        _price > 0;
    final total = _qty * _price;
    final money = _moneySuffix(ref, s);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.returnCreateTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: s.returnProfitInfoTitle,
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showInfo(s),
          ),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: catState.isLoading && categories.isEmpty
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
                        EntrySectionLabel(s.returnCategoryLabel),
                        EntryProductPicker(
                          items: [
                            for (final c in categories)
                              EntryPickItem(
                                id: c.id,
                                title: c.name,
                                subtitle: _fmtPriceLine(context, c, s),
                              ),
                          ],
                          selectedId: _selectedCategoryId,
                          onSelected: _selectCategory,
                          searchHint: s.returnSearchHint,
                          searchEmpty: s.returnSearchEmpty,
                          emptyTitle: s.productCategoriesEmptyTitle,
                          emptySubtitle: s.productCategoriesEmptySubtitle,
                          changeLabel: s.entryChange,
                        ),
                        if (_selectedCategoryId != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          if (prods.isEmpty && !daily.isLoading)
                            EntryWarning(s.returnNoProductionForCategory)
                          else if (prods.length > 1) ...[
                            EntrySectionLabel(s.returnProductionLabel),
                            _buildProductionChoices(context, s, prods),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          if (prods.isNotEmpty) ...[
                            EntrySectionLabel(
                              s.returnQuantityTitle,
                              trailing: prods.length == 1
                                  ? _productionLine(context, prods.first, s)
                                  : null,
                            ),
                            EntryQuantityInput(
                              controller: _quantityCtl,
                              onChanged: () => setState(() {}),
                              unitLabel: s.returnPieceSuffix,
                              quickValues: _quickQty,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _buildPriceRow(context, s, money),
                            const SizedBox(height: AppSpacing.sm),
                            _buildReason(context, s),
                          ],
                        ],
                      ],
                    ),
            ),
            EntryBottomBar(
              label: s.returnCta,
              onPressed: canSave ? _save : null,
              isLoading: _isSaving,
              summaryLabel: canSave ? s.returnTotalLabel : null,
              summaryValue: canSave
                  ? '${_fmtNum(context, total)} $money'
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductionChoices(
    BuildContext context,
    S s,
    List<ProductionModel> prods,
  ) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: prods.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final p = prods[i];
          final selected = p.id == _selectedProductionId;
          final time = _productionTime(p);
          return Material(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.1)
                : cs.surfaceContainerHighest.withValues(alpha: 0.55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadius + 2),
              side: BorderSide(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 1.5,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedProductionId = p.id);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _productionLine(context, p, s),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: selected ? AppColors.primary : cs.onSurface,
                      ),
                    ),
                    if (time.isNotEmpty)
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Narx odatda avtomatik to'g'ri — shuning uchun ixcham qator.
  Widget _buildPriceRow(BuildContext context, S s, String money) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.returnPriceLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cs.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ),
          SizedBox(
            width: 150,
            child: TextField(
              controller: _priceCtl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d{0,2}')),
              ],
              textAlign: TextAlign.end,
              onChanged: (_) => setState(() {}),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: cs.surface,
                hintText: '0',
                suffixText: money,
                suffixStyle: TextStyle(
                  color: cs.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
                  borderSide: BorderSide(color: cs.primary, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sabab ixtiyoriy — yashirin, kerak bo'lsa bir bosishda ochiladi.
  Widget _buildReason(BuildContext context, S s) {
    final cs = Theme.of(context).colorScheme;
    if (!_showReason) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () {
            setState(() => _showReason = true);
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _reasonFocus.requestFocus(),
            );
          },
          icon: const Icon(Icons.add_comment_outlined, size: 18),
          label: Text(s.returnAddReason),
        ),
      );
    }
    return TextField(
      controller: _reasonCtl,
      focusNode: _reasonFocus,
      maxLines: 2,
      minLines: 1,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        labelText: s.returnReasonLabel,
        hintText: s.returnReasonHint,
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
      ),
    );
  }
}
