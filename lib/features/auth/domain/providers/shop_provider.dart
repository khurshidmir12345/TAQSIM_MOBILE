import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/api/api_provider.dart';
import '../../data/shop_repository.dart';
import '../models/business_type_model.dart';
import '../models/currency_model.dart';
import '../models/measurement_unit_model.dart';
import '../models/shop_model.dart';

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepository(ref.read(apiClientProvider));
});

/// Fetches available business types (cached with AsyncNotifier).
final businessTypesProvider =
    AsyncNotifierProvider<_BusinessTypesNotifier, List<BusinessTypeModel>>(
      _BusinessTypesNotifier.new,
    );

class _BusinessTypesNotifier extends AsyncNotifier<List<BusinessTypeModel>> {
  @override
  Future<List<BusinessTypeModel>> build() {
    return ref.read(shopRepositoryProvider).getBusinessTypes();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(shopRepositoryProvider).getBusinessTypes(),
    );
  }
}

// ─── Currencies ───────────────────────────────────────────────────────────────

final currenciesProvider =
    AsyncNotifierProvider<_CurrenciesNotifier, List<CurrencyModel>>(
      _CurrenciesNotifier.new,
    );

class _CurrenciesNotifier extends AsyncNotifier<List<CurrencyModel>> {
  @override
  Future<List<CurrencyModel>> build() {
    return ref.read(shopRepositoryProvider).getCurrencies();
  }
}

/// Xom ashyo uchun faqat kg, l, m, ta (backend filtri).
final ingredientMeasurementUnitsProvider =
    AsyncNotifierProvider<
      _IngredientMeasurementUnitsNotifier,
      List<MeasurementUnitModel>
    >(_IngredientMeasurementUnitsNotifier.new);

class _IngredientMeasurementUnitsNotifier
    extends AsyncNotifier<List<MeasurementUnitModel>> {
  @override
  Future<List<MeasurementUnitModel>> build() {
    return ref.read(shopRepositoryProvider).getIngredientMeasurementUnits();
  }
}

/// Mahsulotlar uchun faqat ta, kg, l, m (backend filtri).
final productMeasurementUnitsProvider =
    AsyncNotifierProvider<
      _ProductMeasurementUnitsNotifier,
      List<MeasurementUnitModel>
    >(_ProductMeasurementUnitsNotifier.new);

class _ProductMeasurementUnitsNotifier
    extends AsyncNotifier<List<MeasurementUnitModel>> {
  @override
  Future<List<MeasurementUnitModel>> build() {
    return ref.read(shopRepositoryProvider).getProductMeasurementUnits();
  }
}

/// Retsept partiya birliklari (carousel).
///
/// Do'kon tanlangan bo'lsa `/v1/shops/{shop}/measurement-units/batch` —
/// tizim birliklari + do'konning o'zi qo'shganlari. Do'kon almashsa
/// avtomatik qayta yuklanadi.
final recipeBatchUnitsProvider =
    AsyncNotifierProvider<RecipeBatchUnitsNotifier, List<MeasurementUnitModel>>(
      RecipeBatchUnitsNotifier.new,
    );

class RecipeBatchUnitsNotifier
    extends AsyncNotifier<List<MeasurementUnitModel>> {
  @override
  Future<List<MeasurementUnitModel>> build() {
    final shopId = ref.watch(shopProvider.select((s) => s.selected?.id));
    final repo = ref.read(shopRepositoryProvider);
    if (shopId == null) return repo.getBatchMeasurementUnits();
    return repo.getShopBatchUnits(shopId);
  }

  /// Yangi maxsus birlik yaratadi va ro'yxatga qo'shadi.
  /// Xatolikda [ApiException] otadi — chaqiruvchi xabarni ko'rsatadi.
  Future<MeasurementUnitModel> addCustom({
    required String name,
    required String icon,
  }) async {
    final shopId = ref.read(shopProvider).selected!.id;
    final unit = await ref
        .read(shopRepositoryProvider)
        .createCustomBatchUnit(shopId, name: name, icon: icon);
    final current = state.value ?? const <MeasurementUnitModel>[];
    state = AsyncData([...current, unit]);
    return unit;
  }

  /// Maxsus birlikni o'chiradi (retseptda ishlatilgan bo'lsa backend rad etadi).
  Future<void> removeCustom(String unitId) async {
    final shopId = ref.read(shopProvider).selected!.id;
    await ref
        .read(shopRepositoryProvider)
        .deleteCustomBatchUnit(shopId, unitId);
    final current = state.value ?? const <MeasurementUnitModel>[];
    state = AsyncData(current.where((u) => u.id != unitId).toList());
  }
}

// ─── Measurement Units ────────────────────────────────────────────────────────

final measurementUnitsProvider =
    AsyncNotifierProvider<
      _MeasurementUnitsNotifier,
      List<MeasurementUnitModel>
    >(_MeasurementUnitsNotifier.new);

class _MeasurementUnitsNotifier
    extends AsyncNotifier<List<MeasurementUnitModel>> {
  @override
  Future<List<MeasurementUnitModel>> build() {
    return ref.read(shopRepositoryProvider).getMeasurementUnits();
  }
}

extension MeasurementUnitsExt on List<MeasurementUnitModel> {
  List<MeasurementUnitModel> get ingredients =>
      where((u) => u.isIngredient).toList();
  List<MeasurementUnitModel> get batches => where((u) => u.isBatch).toList();
}

// ─── Shop State ───────────────────────────────────────────────────────────────

const _kSelectedShopId = 'selected_shop_id_v1';

class ShopState {
  final List<ShopModel> shops;
  final ShopModel? selected;
  final bool isLoading;
  final String? error;

  /// Do'konlar serverdan kamida bir marta muvaffaqiyatli yuklanganmi.
  /// Navigatsiya uchun muhim: faqat shu `true` bo'lib, ro'yxat bo'sh bo'lsagina
  /// "biznes tanlash" sahifasiga yo'naltiramiz — aks holda login'dan keyin
  /// hali yuklanmagan paytda noto'g'ri sahifaga o'tib ketmaydi.
  final bool loadedOnce;

  const ShopState({
    this.shops = const [],
    this.selected,
    this.isLoading = false,
    this.error,
    this.loadedOnce = false,
  });

  ShopState copyWith({
    List<ShopModel>? shops,
    ShopModel? selected,
    bool? isLoading,
    String? error,
    bool? loadedOnce,
  }) {
    return ShopState(
      shops: shops ?? this.shops,
      selected: selected ?? this.selected,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      loadedOnce: loadedOnce ?? this.loadedOnce,
    );
  }
}

class ShopNotifier extends Notifier<ShopState> {
  @override
  ShopState build() => const ShopState();

  ShopRepository get _repo => ref.read(shopRepositoryProvider);

  Future<void> loadShops() async {
    state = state.copyWith(isLoading: true);
    try {
      final shops = await _repo.getShops();
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_kSelectedShopId);

      ShopModel? selected;
      if (savedId != null) {
        selected = shops.where((s) => s.id == savedId).firstOrNull;
      }
      final prevSelected = state.selected;
      if (selected == null && prevSelected != null) {
        selected = shops.where((s) => s.id == prevSelected.id).firstOrNull;
      }
      selected ??= shops.isNotEmpty ? shops.first : null;

      if (selected != null) {
        await prefs.setString(_kSelectedShopId, selected.id);
      } else {
        await prefs.remove(_kSelectedShopId);
      }

      state = state.copyWith(
        shops: shops,
        selected: selected,
        isLoading: false,
        loadedOnce: true,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _persistSelectedId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSelectedShopId, id);
  }

  void selectShop(ShopModel shop) {
    state = state.copyWith(selected: shop);
    Future.microtask(() => _persistSelectedId(shop.id));
  }

  /// Chiqishda state tozalanadi, lekin oxirgi tanlangan biznes ID'si
  /// `SharedPreferences`'da qoladi — shu hisob qayta kirsa, aynan oxirgi
  /// ishlatgan biznesi tanlangan holda ochiladi (`loadShops` ID'ni baribir
  /// yangi ro'yxatga tekshiradi, shuning uchun boshqa hisob uchun xavfsiz).
  Future<void> resetOnLogout() async {
    state = const ShopState();
  }

  Future<void> createShop({
    required String businessTypeId,
    String? currencyId,
    required String name,
    String? customBusinessTypeName,
    List<String> ingredientUnitIds = const [],
    List<String> batchUnitIds = const [],
    String? description,
    String? address,
    String? phone,
    double? latitude,
    double? longitude,
  }) async {
    final shop = await _repo.createShop(
      businessTypeId: businessTypeId,
      currencyId: currencyId,
      name: name,
      customBusinessTypeName: customBusinessTypeName,
      ingredientUnitIds: ingredientUnitIds,
      batchUnitIds: batchUnitIds,
      description: description,
      address: address,
      phone: phone,
      latitude: latitude,
      longitude: longitude,
    );
    final newList = [...state.shops, shop];
    state = state.copyWith(shops: newList, selected: shop);
    await _persistSelectedId(shop.id);
  }

  Future<bool> updateShop(
    String shopId, {
    String? name,
    String? address,
  }) async {
    try {
      final updated = await _repo.updateShop(
        shopId,
        name: name,
        address: address,
      );
      final newList = [
        for (final s in state.shops) s.id == shopId ? updated : s,
      ];
      state = state.copyWith(
        shops: newList,
        selected: state.selected?.id == shopId ? updated : state.selected,
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Retseptsiz chiqim sozlamasi. Ekran darhol yangilanadi; server rad etsa
  /// eski holatga qaytadi.
  Future<bool> setProductionWithoutRecipe(bool value) async {
    final shop = state.selected;
    if (shop == null) return false;
    _replaceShop(shop.copyWith(productionWithoutRecipe: value));
    try {
      final saved = await _repo.updateProductionSettings(
        shop.id,
        withoutRecipe: value,
      );
      if (saved != value) {
        _replaceShop(shop.copyWith(productionWithoutRecipe: saved));
      }
      return true;
    } catch (_) {
      _replaceShop(shop);
      return false;
    }
  }

  /// Birinchi kirim yoki sanashdan keyin — ombor yuritila boshlandi.
  void markInventoryStarted(String startedAt) {
    final shop = state.selected;
    if (shop == null || shop.tracksInventory) return;
    _replaceShop(shop.copyWith(inventoryStartedAt: startedAt));
  }

  /// Biznes rasmi yangilanganda (reyting sozlamalaridan).
  void setShopImage(String shopId, String? imageUrl) {
    final shop =
        state.shops.where((s) => s.id == shopId).firstOrNull ?? state.selected;
    if (shop == null || shop.id != shopId) return;
    _replaceShop(
      shop.copyWith(imageUrl: imageUrl, clearImage: imageUrl == null),
    );
  }

  void _replaceShop(ShopModel updated) {
    state = state.copyWith(
      shops: [for (final s in state.shops) s.id == updated.id ? updated : s],
      selected: state.selected?.id == updated.id ? updated : state.selected,
    );
  }

  Future<bool> deleteShop(String shopId) async {
    try {
      await _repo.deleteShop(shopId);
      final newList = state.shops.where((s) => s.id != shopId).toList();
      final prefs = await SharedPreferences.getInstance();

      ShopModel? newSelected = state.selected;
      if (state.selected?.id == shopId) {
        newSelected = newList.isNotEmpty ? newList.first : null;
        if (newSelected != null) {
          await prefs.setString(_kSelectedShopId, newSelected.id);
        } else {
          await prefs.remove(_kSelectedShopId);
        }
      }

      state = state.copyWith(shops: newList, selected: newSelected);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final shopProvider = NotifierProvider<ShopNotifier, ShopState>(
  ShopNotifier.new,
);
