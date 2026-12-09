import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/api/api_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../data/setup_repository.dart';
import '../models/bread_category_model.dart';
import '../models/ingredient_model.dart';
import '../models/recipe_model.dart';

final setupRepositoryProvider = Provider<SetupRepository>((ref) {
  return SetupRepository(ref.read(apiClientProvider));
});

String _shopId(Ref ref) => ref.read(shopProvider).selected!.id;

// -- BreadCategory --
class BreadCategoryListState {
  final List<BreadCategoryModel> items;
  final bool isLoading;
  final String? error;
  final String? errorCode;

  const BreadCategoryListState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.errorCode,
  });

  BreadCategoryListState copyWith({
    List<BreadCategoryModel>? items,
    bool? isLoading,
    String? error,
    String? errorCode,
  }) {
    return BreadCategoryListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      errorCode: errorCode,
    );
  }
}

class BreadCategoryNotifier extends Notifier<BreadCategoryListState> {
  @override
  BreadCategoryListState build() {
    // Do'kon almashsa eski ro'yxat darhol tozalanadi va yangisi yuklanadi —
    // aks holda oldingi do'kon ma'lumotlari ko'rinib qolardi.
    ref.listen(shopProvider.select((s) => s.selected?.id), (prev, next) {
      if (prev == next) return;
      state = const BreadCategoryListState();
      if (next != null) load();
    });
    return const BreadCategoryListState();
  }

  SetupRepository get _repo => ref.read(setupRepositoryProvider);

  Future<void> _syncImage(
    String shopId,
    String kind,
    String id,
    String? imagePath,
    bool removeImage,
  ) => _syncImageWith(_repo, shopId, kind, id, imagePath, removeImage);

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repo.getBreadCategories(_shopId(ref));
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create({
    required String name,
    required double sellingPrice,
    required String currencyId,
    required String measurementUnitId,
    String? imagePath,
  }) async {
    try {
      final created = await _repo.createBreadCategory(
        _shopId(ref),
        name: name,
        sellingPrice: sellingPrice,
        currencyId: currencyId,
        measurementUnitId: measurementUnitId,
      );
      await _syncImage(
        _shopId(ref),
        'bread-categories',
        created.id,
        imagePath,
        false,
      );
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        errorCode: e is ApiException ? e.code : null,
      );
      return false;
    }
  }

  Future<bool> update({
    required String id,
    required String name,
    required double sellingPrice,
    required String currencyId,
    required String measurementUnitId,
    String? imagePath,
    bool removeImage = false,
  }) async {
    try {
      await _repo.updateBreadCategory(
        _shopId(ref),
        id,
        name: name,
        sellingPrice: sellingPrice,
        currencyId: currencyId,
        measurementUnitId: measurementUnitId,
      );
      await _syncImage(
        _shopId(ref),
        'bread-categories',
        id,
        imagePath,
        removeImage,
      );
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repo.deleteBreadCategory(_shopId(ref), id);
      await load();
      // Mahsulot o'chirilganda, backendda unga bog'liq retseptlar ham
      // soft-delete bo'ladi (BreadCategory::booted). Lokal retsept state'i
      // eskirib qolmasligi uchun shu yerda ham yangilab qo'yamiz.
      await ref.read(recipeProvider.notifier).load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

/// Formadagi rasm o'zgarishini serverga yuboradi. Rasm xatosi asosiy saqlashni
/// bekor qilmaydi — mahsulot saqlangan, rasmni keyin qayta yuklash mumkin.
Future<void> _syncImageWith(
  SetupRepository repo,
  String shopId,
  String kind,
  String id,
  String? imagePath,
  bool removeImage,
) async {
  try {
    if (imagePath != null) {
      await repo.uploadImage(shopId, kind, id, imagePath);
    } else if (removeImage) {
      await repo.deleteImage(shopId, kind, id);
    }
  } catch (_) {}
}

final breadCategoryProvider =
    NotifierProvider<BreadCategoryNotifier, BreadCategoryListState>(
      BreadCategoryNotifier.new,
    );

// -- Ingredient --
class IngredientListState {
  final List<IngredientModel> items;
  final bool isLoading;
  final String? error;

  const IngredientListState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  IngredientListState copyWith({
    List<IngredientModel>? items,
    bool? isLoading,
    String? error,
  }) {
    return IngredientListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class IngredientNotifier extends Notifier<IngredientListState> {
  @override
  IngredientListState build() {
    // Do'kon almashsa eski ro'yxat darhol tozalanadi va yangisi yuklanadi —
    // aks holda oldingi do'kon ma'lumotlari ko'rinib qolardi.
    ref.listen(shopProvider.select((s) => s.selected?.id), (prev, next) {
      if (prev == next) return;
      state = const IngredientListState();
      if (next != null) load();
    });
    return const IngredientListState();
  }

  SetupRepository get _repo => ref.read(setupRepositoryProvider);

  Future<void> _syncImage(
    String shopId,
    String kind,
    String id,
    String? imagePath,
    bool removeImage,
  ) => _syncImageWith(_repo, shopId, kind, id, imagePath, removeImage);

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repo.getIngredients(_shopId(ref));
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create({
    required String name,
    required String measurementUnitId,
    required double pricePerUnit,
    required String currencyId,
    bool isFlour = false,
    String? imagePath,
  }) async {
    try {
      final created = await _repo.createIngredient(
        _shopId(ref),
        name: name,
        measurementUnitId: measurementUnitId,
        pricePerUnit: pricePerUnit,
        currencyId: currencyId,
        isFlour: isFlour,
      );
      await _syncImage(
        _shopId(ref),
        'ingredients',
        created.id,
        imagePath,
        false,
      );
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> update({
    required String id,
    required String name,
    required String measurementUnitId,
    required double pricePerUnit,
    required String currencyId,
    String? imagePath,
    bool removeImage = false,
  }) async {
    try {
      await _repo.updateIngredient(
        _shopId(ref),
        id,
        name: name,
        measurementUnitId: measurementUnitId,
        pricePerUnit: pricePerUnit,
        currencyId: currencyId,
      );
      await _syncImage(_shopId(ref), 'ingredients', id, imagePath, removeImage);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repo.deleteIngredient(_shopId(ref), id);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final ingredientProvider =
    NotifierProvider<IngredientNotifier, IngredientListState>(
      IngredientNotifier.new,
    );

// -- Recipe --
class RecipeListState {
  final List<RecipeModel> items;
  final bool isLoading;
  final String? error;

  const RecipeListState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  RecipeListState copyWith({
    List<RecipeModel>? items,
    bool? isLoading,
    String? error,
  }) {
    return RecipeListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RecipeNotifier extends Notifier<RecipeListState> {
  @override
  RecipeListState build() {
    // Do'kon almashsa eski ro'yxat darhol tozalanadi va yangisi yuklanadi —
    // aks holda oldingi do'kon ma'lumotlari ko'rinib qolardi.
    ref.listen(shopProvider.select((s) => s.selected?.id), (prev, next) {
      if (prev == next) return;
      state = const RecipeListState();
      if (next != null) load();
    });
    return const RecipeListState();
  }

  SetupRepository get _repo => ref.read(setupRepositoryProvider);

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final items = await _repo.getRecipes(_shopId(ref));
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> create({
    String? breadCategoryId,
    String kind = RecipeModel.kindSingle,
    required String measurementUnitId,
    required String name,
    required int outputQuantity,
    required List<Map<String, dynamic>> ingredients,
    List<Map<String, dynamic>>? outputs,
  }) async {
    try {
      await _repo.createRecipe(
        _shopId(ref),
        breadCategoryId: breadCategoryId,
        kind: kind,
        measurementUnitId: measurementUnitId,
        name: name,
        outputQuantity: outputQuantity,
        ingredients: ingredients,
        outputs: outputs,
      );
      await load();
      return true;
    } catch (e) {
      // Ekranda server xabari (masalan, validatsiya) ko'rsatilsin.
      state = state.copyWith(
        error: e is ApiException ? e.message : e.toString(),
      );
      return false;
    }
  }

  Future<bool> update({
    required String id,
    required int outputQuantity,
    required List<Map<String, dynamic>> ingredients,
    List<Map<String, dynamic>>? outputs,
    String? name,
    String? measurementUnitId,
  }) async {
    try {
      await _repo.updateRecipe(
        _shopId(ref),
        id,
        outputQuantity: outputQuantity,
        ingredients: ingredients,
        outputs: outputs,
        name: name,
        measurementUnitId: measurementUnitId,
      );
      await load();
      return true;
    } catch (e) {
      // Ekranda server xabari (masalan, validatsiya) ko'rsatilsin.
      state = state.copyWith(
        error: e is ApiException ? e.message : e.toString(),
      );
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _repo.deleteRecipe(_shopId(ref), id);
      await load();
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }
}

final recipeProvider = NotifierProvider<RecipeNotifier, RecipeListState>(
  RecipeNotifier.new,
);
