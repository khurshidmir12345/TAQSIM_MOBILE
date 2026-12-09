import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../domain/models/bread_category_model.dart';

/// Retseptdagi bitta chiqadigan mahsulot qatori.
class RecipeOutputEntry {
  RecipeOutputEntry({required this.categoryId, String quantity = ''})
    : controller = TextEditingController(text: quantity),
      focusNode = FocusNode();

  final String categoryId;
  final TextEditingController controller;
  final FocusNode focusNode;

  int get quantity => int.tryParse(controller.text.trim()) ?? 0;

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

/// «1 qopdan nima chiqadi?» — bitta yoki bir nechta mahsulot.
///
/// Oddiy holatda bitta qator (avvalgi «mahsulot soni» maydoni bilan bir xil
/// ko'rinish). «Yana mahsulot qo'shish» bosilsa — bir xamirdan chiqadigan
/// boshqa mahsulot qo'shiladi. Bu odatiy taqsimot: chiqim kiritilganda
/// har safar o'zgartirish mumkin.
class RecipeOutputsEditor extends StatelessWidget {
  const RecipeOutputsEditor({
    super.key,
    required this.entries,
    required this.categories,
    required this.takenCategoryIds,
    required this.label,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
    this.onSubmitted,
    this.canAdd = true,
    this.fallbackName = '—',
  });

  final List<RecipeOutputEntry> entries;
  final List<BreadCategoryModel> categories;

  /// Boshqa retseptlarda ishlatilgan mahsulotlar — qo'shib bo'lmaydi.
  final Set<String> takenCategoryIds;

  /// Sarlavha, masalan «1 qopdan qancha mahsulot chiqadi?».
  final String label;
  final VoidCallback onChanged;

  /// Tanlangan mahsulotlar (bir yo'la bir nechtasi).
  final ValueChanged<List<String>> onAdd;
  final ValueChanged<int> onRemove;
  final VoidCallback? onSubmitted;

  /// «Bir dona» rejimida qo'shimcha mahsulot ma'nosiz — tugma yashiriladi.
  final bool canAdd;

  /// Mahsuloti topilmagan qator nomi (eski, mahsulotsiz retsept).
  final String fallbackName;

  BreadCategoryModel? _cat(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<BreadCategoryModel> get _available {
    final used = {for (final e in entries) e.categoryId};
    return categories
        .where((c) => !used.contains(c.id) && !takenCategoryIds.contains(c.id))
        .toList();
  }

  Future<void> _pick(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final ids = await showModalBottomSheet<List<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ProductMultiPickSheet(available: _available),
    );
    if (ids != null && ids.isNotEmpty) {
      HapticFeedback.selectionClick();
      onAdd(ids);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final multi = entries.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            color: cs.onSurface.withValues(alpha: 0.7),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < entries.length; i++) ...[
          _OutputRow(
            name: _cat(entries[i].categoryId)?.name ?? fallbackName,
            entry: entries[i],
            onChanged: onChanged,
            onRemove: multi ? () => onRemove(i) : null,
            onSubmitted: () {
              if (i + 1 < entries.length) {
                entries[i + 1].focusNode.requestFocus();
              } else {
                onSubmitted?.call();
              }
            },
          ),
          const SizedBox(height: 8),
        ],
        if (canAdd)
          _AddOutputButton(
            title: s.recipeOutputsAdd,
            subtitle: multi ? null : s.recipeOutputsAddHint,
            onTap: () => _pick(context),
          ),
        if (multi) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: cs.onSurface.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.recipeOutputsMultiHint,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Mahsulotlarni bir yo'la belgilab qo'shish.
class _ProductMultiPickSheet extends StatefulWidget {
  const _ProductMultiPickSheet({required this.available});

  final List<BreadCategoryModel> available;

  @override
  State<_ProductMultiPickSheet> createState() => _ProductMultiPickSheetState();
}

class _ProductMultiPickSheetState extends State<_ProductMultiPickSheet> {
  final _picked = <String>[];

  void _toggle(String id) {
    HapticFeedback.selectionClick();
    setState(() => _picked.contains(id) ? _picked.remove(id) : _picked.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final available = widget.available;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                s.recipeOutputsPickTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (available.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Text(
                  s.recipeOutputsPickEmpty,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                ),
              )
            else ...[
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  itemCount: available.length,
                  itemBuilder: (_, i) {
                    final c = available[i];
                    final on = _picked.contains(c.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: on
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : cs.surfaceContainerHighest.withValues(
                                alpha: 0.45,
                              ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: on ? AppColors.primary : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _toggle(c.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 150),
                                  child: Icon(
                                    on
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    key: ValueKey(on),
                                    color: on
                                        ? AppColors.primary
                                        : cs.onSurface.withValues(alpha: 0.3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: FilledButton(
                  onPressed: _picked.isEmpty
                      ? null
                      : () => Navigator.pop(context, List<String>.of(_picked)),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _picked.isEmpty
                        ? s.recipeOutputsAdd
                        : s.recipeOutputsAddCount(_picked.length),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OutputRow extends StatelessWidget {
  const _OutputRow({
    required this.name,
    required this.entry,
    required this.onChanged,
    required this.onRemove,
    required this.onSubmitted,
  });

  final String name;
  final RecipeOutputEntry entry;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 6, onRemove != null ? 4 : 6, 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),
          SizedBox(
            width: 116,
            child: TextField(
              controller: entry.controller,
              focusNode: entry.focusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmitted(),
              textAlign: TextAlign.center,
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
                suffixText: s.pcs,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.6,
                  ),
                ),
              ),
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: s.delete,
              onPressed: onRemove,
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: cs.onSurface.withValues(alpha: 0.45),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddOutputButton extends StatelessWidget {
  const _AddOutputButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: AppColors.primary.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              const Icon(
                Icons.add_circle_outline_rounded,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
