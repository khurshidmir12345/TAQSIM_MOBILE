import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../cash/domain/providers/cash_provider.dart';
import '../../../home/domain/providers/daily_provider.dart';
import '../../../setup/domain/providers/setup_provider.dart';
import '../../data/inventory_repository.dart';
import '../models/inventory_models.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepository(ref.read(apiClientProvider));
});

/// Ombor holati: qoldiqlar, qiymat va «kam qoldi» belgilari.
///
/// Do'kon almashsa avtomatik qayta yuklanadi. O'zgartiruvchi amallar (kirim,
/// sanash, o'chirish) shu yerda — ulardan keyin ombor, xom ashyolar ro'yxati
/// va kassa birga yangilanadi, ekranlar bir-biridan eskirib qolmaydi.
class InventoryNotifier extends AsyncNotifier<InventoryOverview> {
  InventoryRepository get _repo => ref.read(inventoryRepositoryProvider);

  String? get _shopId => ref.read(shopProvider).selected?.id;

  @override
  Future<InventoryOverview> build() async {
    final shopId = ref.watch(shopProvider.select((s) => s.selected?.id));
    if (shopId == null) return const InventoryOverview();
    // Chiqim qo'shilsa/o'zgarsa/o'chsa asosiy sahifa ro'yxatni qayta oladi —
    // ombor qoldig'i ham shu zahoti yangilansin.
    ref.listen(dailyReportProvider.select((s) => s.productions), (prev, next) {
      final tracks = ref.read(shopProvider).selected?.tracksInventory ?? false;
      if (tracks && !identical(prev, next)) refresh();
    });
    return _repo.overview(shopId);
  }

  Future<void> refresh() async {
    final shopId = _shopId;
    if (shopId == null) return;
    state = await AsyncValue.guard(() => _repo.overview(shopId));
  }

  Future<void> purchase({
    required String ingredientId,
    required double quantity,
    required double totalAmount,
    String? date,
  }) async {
    await _repo.purchase(
      _shopId!,
      ingredientId: ingredientId,
      quantity: quantity,
      totalAmount: totalAmount,
      date: date,
    );
    await _afterChange(cashChanged: true);
  }

  Future<void> adjust(String ingredientId, double actualQuantity) async {
    await _repo.adjust(
      _shopId!,
      ingredientId: ingredientId,
      actualQuantity: actualQuantity,
    );
    await _afterChange();
  }

  Future<void> setMinStock(String ingredientId, double? minStock) async {
    await _repo.setMinStock(_shopId!, ingredientId, minStock);
    await refresh();
  }

  Future<void> deleteMovement(InventoryMovement m) async {
    await _repo.deleteMovement(_shopId!, m.id);
    await _afterChange(cashChanged: m.type == InventoryMovementType.purchase);
  }

  Future<void> _afterChange({bool cashChanged = false}) async {
    ref
        .read(shopProvider.notifier)
        .markInventoryStarted(DateTime.now().toIso8601String());
    await refresh();
    ref.read(ingredientProvider.notifier).load();
    if (cashChanged && ref.exists(cashProvider)) {
      ref.read(cashProvider.notifier).refresh();
    }
  }
}

final inventoryProvider =
    AsyncNotifierProvider<InventoryNotifier, InventoryOverview>(
      InventoryNotifier.new,
    );
