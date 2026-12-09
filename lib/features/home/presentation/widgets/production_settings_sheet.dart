import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';
import '../../../auth/domain/providers/auth_provider.dart';

/// «Mahsulot chiqdi» sozlamalari (do'kon darajasida, faqat egasi).
///
/// Kalit bosilishi bilan ekran yangilanadi; server rad etsa — eski holatga
/// qaytadi va xabar chiqadi.
class ProductionSettingsSheet extends ConsumerWidget {
  const ProductionSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ProductionSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final value =
        ref
            .watch(shopProvider.select((st) => st.selected))
            ?.productionWithoutRecipe ??
        false;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.productionSettingsTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Material(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile.adaptive(
                value: value,
                onChanged: (v) => _set(context, ref, v),
                contentPadding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
                title: Text(
                  s.productionSettingWithoutRecipe,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    s.productionSettingWithoutRecipeDesc,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _set(BuildContext context, WidgetRef ref, bool v) async {
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    final error = S.of(context).snackbarErrorGeneric;
    final ok = await ref
        .read(shopProvider.notifier)
        .setProductionWithoutRecipe(v);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
      );
    }
  }
}
