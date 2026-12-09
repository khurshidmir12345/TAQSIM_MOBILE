import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

/// «Mahsulot chiqdi» / «Mahsulot qaytdi» formalari uchun umumiy bloklar.
///
/// Tamoyil: bitta sahifa, step bar yo'q. Mahsulot tanlangach ro'yxat
/// yig'ilib, tanlangan kartaga aylanadi — miqdor maydoni darhol yuqoriga
/// chiqadi. Miqdor −/+ va tezkor chiplar bilan klaviaturasiz kiritiladi.

/// Bo'lim sarlavhasi (kichik, xira) + ixtiyoriy o'ng tomondagi izoh.
class EntrySectionLabel extends StatelessWidget {
  const EntrySectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, left: 2, right: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (trailing != null && trailing!.isNotEmpty)
            Text(
              trailing!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: cs.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

/// Tanlov elementi: mahsulot yoki retsept (partiya).
class EntryPickItem {
  const EntryPickItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.badge,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Kichik belgi (masalan, ko'p mahsulotli partiya uchun «2»).
  final String? badge;
}

/// Tanlash: tanlanmagan bo'lsa — qidiruv + 2 ustunli ro'yxat;
/// tanlangach — bitta ixcham karta va «O'zgartirish».
class EntryProductPicker extends StatefulWidget {
  const EntryProductPicker({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    required this.searchHint,
    required this.searchEmpty,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.changeLabel,
    this.locked = false,
  });

  final List<EntryPickItem> items;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final String searchHint;
  final String searchEmpty;
  final String emptyTitle;
  final String emptySubtitle;
  final String changeLabel;

  /// Tahrirlash rejimi: tanlovni o'zgartirib bo'lmaydi.
  final bool locked;

  @override
  State<EntryProductPicker> createState() => _EntryProductPickerState();
}

class _EntryProductPickerState extends State<EntryProductPicker> {
  /// Shundan ko'p mahsulot bo'lsa qidiruv maydoni ko'rsatiladi.
  static const int _searchThreshold = 6;

  final _searchCtl = TextEditingController();
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _expanded = widget.selectedId == null;
  }

  @override
  void didUpdateWidget(covariant EntryProductPicker old) {
    super.didUpdateWidget(old);
    if (old.selectedId == null && widget.selectedId != null) {
      _expanded = false;
    }
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  EntryPickItem? get _selected {
    for (final c in widget.items) {
      if (c.id == widget.selectedId) return c;
    }
    return null;
  }

  void _pick(String id) {
    HapticFeedback.selectionClick();
    FocusScope.of(context).unfocus();
    _searchCtl.clear();
    setState(() => _expanded = false);
    widget.onSelected(id);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: (selected != null && (!_expanded || widget.locked))
          ? _SelectedProductCard(
              item: selected,
              changeLabel: widget.changeLabel,
              onChange: widget.locked
                  ? null
                  : () => setState(() => _expanded = true),
            )
          : _buildList(context),
    );
  }

  Widget _buildList(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final all = widget.items;

    if (all.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 44,
              color: cs.primary.withValues(alpha: 0.35),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.emptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.emptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: cs.onSurface.withValues(alpha: 0.4),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ),
      );
    }

    final q = _searchCtl.text.trim().toLowerCase();
    final visible = q.isEmpty
        ? all
        : all.where((c) => c.title.toLowerCase().contains(q)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (all.length > _searchThreshold) ...[
          TextField(
            controller: _searchCtl,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) {
              if (visible.length == 1) _pick(visible.first.id);
            },
            decoration: InputDecoration(
              hintText: widget.searchHint,
              isDense: true,
              prefixIcon: Icon(
                Icons.search_rounded,
                color: cs.onSurface.withValues(alpha: 0.45),
              ),
              suffixIcon: _searchCtl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () => setState(_searchCtl.clear),
                      icon: Icon(
                        Icons.close_rounded,
                        color: cs.onSurfaceVariant,
                        size: 20,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.45),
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
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(
              child: Text(
                widget.searchEmpty,
                style: TextStyle(
                  color: cs.onSurface.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: visible.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisExtent: 68,
            ),
            itemBuilder: (context, i) {
              final c = visible[i];
              return _ProductTile(
                item: c,
                selected: c.id == widget.selectedId,
                onTap: () => _pick(c.id),
              );
            },
          ),
      ],
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final EntryPickItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.1)
          : cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.5 : 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius + 2),
        side: BorderSide(
          color: selected ? AppColors.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: cs.onSurface,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                  if (item.badge != null) ...[
                    const SizedBox(width: 4),
                    _Badge(item.badge!),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
  }
}

class _SelectedProductCard extends StatelessWidget {
  const _SelectedProductCard({
    required this.item,
    required this.changeLabel,
    required this.onChange,
  });

  final EntryPickItem item;
  final String changeLabel;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
      borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChange,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.title.trim().isEmpty
                      ? '·'
                      : item.title.trim().characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: cs.onSurface,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              if (onChange != null)
                TextButton(
                  onPressed: onChange,
                  child: Text(
                    changeLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              else
                const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Partiyadan chiqqan bitta mahsulot: nom + izoh + ixcham −/+ miqdor.
class EntryItemRow extends StatelessWidget {
  const EntryItemRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.controller,
    required this.onChanged,
    this.unitLabel = '',
  });

  final String title;
  final String subtitle;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String unitLabel;

  int get _value => int.tryParse(controller.text.trim()) ?? 0;

  void _set(int v) {
    final text = v <= 0 ? '0' : '$v';
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final v = _value;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.5 : 0.55,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: v > 0
                        ? cs.onSurface
                        : cs.onSurface.withValues(alpha: 0.45),
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          _MiniStepButton(
            icon: Icons.remove_rounded,
            onTap: v > 0
                ? () {
                    HapticFeedback.lightImpact();
                    _set(v - 1);
                  }
                : null,
          ),
          SizedBox(
            width: 64,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onTap: () => controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              ),
              onChanged: (_) => onChanged(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
                hintText: '0',
                suffixText: unitLabel.isEmpty ? null : unitLabel,
                suffixStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface.withValues(alpha: 0.45),
                ),
              ),
            ),
          ),
          _MiniStepButton(
            icon: Icons.add_rounded,
            filled: true,
            onTap: () {
              HapticFeedback.lightImpact();
              _set(v + 1);
            },
          ),
        ],
      ),
    );
  }
}

class _MiniStepButton extends StatelessWidget {
  const _MiniStepButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return Material(
      color: filled
          ? AppColors.primary.withValues(alpha: 0.12)
          : cs.surface.withValues(alpha: enabled ? 1 : 0.5),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 22,
            color: filled
                ? AppColors.primary
                : cs.onSurface.withValues(alpha: enabled ? 0.75 : 0.25),
          ),
        ),
      ),
    );
  }
}

/// Katta raqam + −/+ tugmalari + tezkor chiplar. Klaviatura ixtiyoriy.
class EntryQuantityInput extends StatelessWidget {
  const EntryQuantityInput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.unitLabel = '',
    this.allowDecimal = false,
    this.quickValues = const [],
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final String unitLabel;
  final bool allowDecimal;
  final List<num> quickValues;

  double get _value =>
      double.tryParse(controller.text.trim().replaceAll(',', '.')) ?? 0;

  static String formatValue(num v) {
    if (v == v.truncateToDouble()) return v.toInt().toString();
    var s = v.toStringAsFixed(2);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  void _set(num v) {
    final text = v <= 0 ? '' : formatValue(v);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged();
  }

  void _step(int delta) {
    HapticFeedback.lightImpact();
    final next = _value + delta;
    _set(next < 0 ? 0 : next);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = _value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withValues(
              alpha: isDark ? 0.5 : 0.55,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusXl),
          ),
          child: Row(
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                onTap: current > 0 ? () => _step(-1) : null,
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: controller,
                      keyboardType: allowDecimal
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        allowDecimal
                            ? FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*[.,]?\d{0,2}'),
                              )
                            : FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(7),
                      ],
                      onTap: () => controller.selection = TextSelection(
                        baseOffset: 0,
                        extentOffset: controller.text.length,
                      ),
                      onChanged: (_) => onChanged(),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                        color: cs.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        hintText: '0',
                        hintStyle: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.2),
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (unitLabel.isNotEmpty)
                      Text(
                        unitLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                  ],
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                filled: true,
                onTap: () => _step(1),
              ),
            ],
          ),
        ),
        if (quickValues.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var i = 0; i < quickValues.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _QuickChip(
                    label: formatValue(quickValues[i]),
                    selected: current == quickValues[i],
                    onTap: () {
                      HapticFeedback.selectionClick();
                      FocusScope.of(context).unfocus();
                      _set(quickValues[i]);
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return Material(
      color: filled
          ? AppColors.primary
          : cs.surface.withValues(alpha: enabled ? 1 : 0.5),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Icon(
            icon,
            size: 28,
            color: filled
                ? Colors.white
                : cs.onSurface.withValues(alpha: enabled ? 0.8 : 0.25),
          ),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : cs.outline.withValues(alpha: 0.25),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: selected
                    ? AppColors.primary
                    : cs.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ixcham ko'rsatkich: kichik yorliq + katta qiymat.
class EntryStat extends StatelessWidget {
  const EntryStat({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.08)
            : cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.5 : 0.55),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: highlight ? AppColors.primary : cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ogohlantirish kartasi (sariq).
class EntryWarning extends StatelessWidget {
  const EntryWarning(
    this.message, {
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final String message;

  /// Ixtiyoriy amal (masalan, muammoni shu yerning o'zida hal qilish).
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 10),
                  FilledButton.tonal(
                    onPressed: onAction,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      actionLabel!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastki panel: tugma doim ko'rinadi (klaviatura ochiq bo'lsa ham uning
/// ustida turadi — Scaffold `resizeToAvoidBottomInset`).
class EntryBottomBar extends StatelessWidget {
  const EntryBottomBar({
    super.key,
    required this.label,
    required this.onPressed,
    required this.isLoading,
    this.summaryLabel,
    this.summaryValue,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? summaryLabel;
  final String? summaryValue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasSummary = summaryLabel != null && summaryValue != null;
    return Material(
      color: cs.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: cs.outline.withValues(alpha: 0.12)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasSummary)
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: 10,
                      left: 2,
                      right: 2,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            summaryLabel!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        Text(
                          summaryValue!,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                FilledButton(
                  onPressed: isLoading ? null : onPressed,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.borderRadiusLg,
                      ),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
