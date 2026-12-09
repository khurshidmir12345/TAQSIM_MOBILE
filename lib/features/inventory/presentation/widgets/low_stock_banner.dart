import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/providers/inventory_provider.dart';

/// Asosiy sahifadagi ixcham «Kam qoldi: Un, Shakar» qatori.
///
/// Faqat ombor yuritilsa va omborga ruxsat bo'lsa ko'rinadi. Yopilsa — shu
/// ro'yxat o'zgarmaguncha (yangi xom ashyo kam qolmaguncha) qayta chiqmaydi.
class LowStockBanner extends ConsumerStatefulWidget {
  const LowStockBanner({super.key, required this.pad});

  final double pad;

  @override
  ConsumerState<LowStockBanner> createState() => _LowStockBannerState();
}

class _LowStockBannerState extends ConsumerState<LowStockBanner> {
  static const _prefKey = 'low_stock_dismissed';
  String? _dismissed;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() => _dismissed = prefs.getString(_prefKey));
    } catch (_) {}
  }

  Future<void> _dismiss(String signature) async {
    HapticFeedback.selectionClick();
    setState(() => _dismissed = signature);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, signature);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(
      shopProvider.select((s) => s.selected?.tracksInventory ?? false),
    );
    final allowed = ref.watch(hasPermissionProvider('manage_recipes'));
    if (!tracks || !allowed) return const SizedBox.shrink();

    final low = ref.watch(inventoryProvider).asData?.value.lowItems ?? const [];
    if (low.isEmpty) return const SizedBox.shrink();

    final shopId = ref.read(shopProvider).selected?.id ?? '';
    final ids = low.map((i) => i.id).toList()..sort();
    final signature = '$shopId:${ids.join(',')}';
    if (_dismissed == signature) return const SizedBox.shrink();

    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final names =
        low.take(3).map((i) => i.name).join(', ') +
        (low.length > 3 ? ' +${low.length - 3}' : '');

    return Padding(
      padding: EdgeInsets.fromLTRB(widget.pad, 12, widget.pad, 0),
      child: Material(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            context.push('/inventory');
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 18,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.inventoryLowBanner(names),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  iconSize: 16,
                  color: cs.onSurface.withValues(alpha: 0.45),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => _dismiss(signature),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
