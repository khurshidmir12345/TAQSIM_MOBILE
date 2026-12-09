import '../../../../core/utils/json_numbers.dart';
import '../../../setup/domain/models/bread_category_model.dart';
import '../../../setup/domain/models/recipe_model.dart';

class ProductionModel {
  final String id;
  final String shopId;

  /// Retseptsiz chiqimda null.
  final String? recipeId;

  /// Bir partiyadan chiqqan mahsulotlar umumiy `batchId` bilan; oddiy chiqimda null.
  final String? batchId;

  /// Butun partiya soni (qatorning [batchCount] i — faqat uning ulushi).
  final double batchTotalCount;
  final String breadCategoryId;
  final String date;
  final double batchCount;
  final double? flourUsedKg;
  final int breadProduced;
  final double ingredientCost;
  final String? notes;
  final String createdBy;
  final BreadCategoryModel? breadCategory;
  final RecipeModel? recipe;
  final String? createdAt;

  /// Backend: shu tur bo‘yicha vozvrat summasining ushbu partiyaga ulushi.
  final double returnsAmount;
  final int returnsQuantityAllocated;

  /// Brutto tushum (chiqim × narx).
  final double grossRevenue;

  /// Netto tushum (brutto − returns_amount).
  final double netRevenue;

  /// Netto foyda (net_revenue − ingredient_cost).
  final double netProfit;

  const ProductionModel({
    required this.id,
    required this.shopId,
    this.recipeId,
    this.batchId,
    double? batchTotalCount,
    required this.breadCategoryId,
    required this.date,
    required this.batchCount,
    this.flourUsedKg,
    required this.breadProduced,
    required this.ingredientCost,
    this.notes,
    required this.createdBy,
    this.breadCategory,
    this.recipe,
    this.createdAt,
    this.returnsAmount = 0,
    this.returnsQuantityAllocated = 0,
    this.grossRevenue = 0,
    this.netRevenue = 0,
    this.netProfit = 0,
  }) : batchTotalCount = batchTotalCount ?? batchCount;

  factory ProductionModel.fromJson(Map<String, dynamic> json) {
    final breadCategory = json['bread_category'] != null
        ? BreadCategoryModel.fromJson(
            json['bread_category'] as Map<String, dynamic>,
          )
        : null;
    final breadProduced = jsonInt(json['bread_produced']);
    final price = double.tryParse(breadCategory?.sellingPrice ?? '0') ?? 0;
    final fallbackGross = breadProduced * price;
    final ingredientCost = jsonDouble(json['ingredient_cost']);
    final ra = jsonDouble(json['returns_amount'] ?? 0);
    final gross = json['gross_revenue'] != null
        ? jsonDouble(json['gross_revenue'])
        : fallbackGross;
    final netRev = json['net_revenue'] != null
        ? jsonDouble(json['net_revenue'])
        : (gross - ra);
    final netPf = json['net_profit'] != null
        ? jsonDouble(json['net_profit'])
        : (netRev - ingredientCost);

    return ProductionModel(
      id: json['id'] as String,
      shopId: json['shop_id'] as String,
      // Backend retseptsiz chiqimda bo'sh satr yuboradi (eski ilovalar uchun).
      recipeId: switch (json['recipe_id']) {
        final String id when id.isNotEmpty => id,
        _ => null,
      },
      batchId: json['batch_id'] as String?,
      batchTotalCount: json['batch_total_count'] != null
          ? jsonDouble(json['batch_total_count'])
          : null,
      breadCategoryId: json['bread_category_id'] as String,
      date: json['date'] as String,
      batchCount: jsonDouble(json['batch_count']),
      flourUsedKg: json['flour_used_kg'] != null
          ? jsonDouble(json['flour_used_kg'])
          : null,
      breadProduced: breadProduced,
      ingredientCost: ingredientCost,
      notes: json['notes'] as String?,
      createdBy: json['created_by'] as String,
      breadCategory: breadCategory,
      recipe: json['recipe'] != null
          ? RecipeModel.fromJson(json['recipe'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String?,
      returnsAmount: ra,
      returnsQuantityAllocated: jsonInt(
        json['returns_quantity_allocated'] ?? 0,
      ),
      grossRevenue: gross,
      netRevenue: netRev,
      netProfit: netPf,
    );
  }

  double get sellingAmount => grossRevenue;

  /// Partiyani guruhlash kaliti.
  String get batchKey => batchId ?? id;

  /// Retseptsiz chiqim — partiya, xom ashyo va xarajat yo'q.
  bool get isDirect => recipeId == null;
}

/// Bitta partiya: bir yoki bir nechta mahsulot qatori ([ProductionModel]).
///
/// Backend har mahsulotni alohida qator qilib saqlaydi (hisobot, kassa va
/// vozvrat shu qatorlar bilan ishlaydi); ekranda esa ular bitta karta.
class ProductionBatch {
  ProductionBatch(this.rows) : assert(rows.isNotEmpty);

  final List<ProductionModel> rows;

  ProductionModel get first => rows.first;
  String get key => first.batchKey;
  bool get isMulti => rows.length > 1;
  String get date => first.date;
  String? get createdAt => first.createdAt;
  RecipeModel? get recipe => first.recipe;
  bool get isDirect => first.isDirect;

  double get batchCount => first.batchTotalCount;
  int get produced => rows.fold(0, (a, p) => a + p.breadProduced);
  double get ingredientCost => rows.fold(0.0, (a, p) => a + p.ingredientCost);
  double get grossRevenue => rows.fold(0.0, (a, p) => a + p.grossRevenue);
  double get netRevenue => rows.fold(0.0, (a, p) => a + p.netRevenue);
  double get netProfit => rows.fold(0.0, (a, p) => a + p.netProfit);
  double get returnsAmount => rows.fold(0.0, (a, p) => a + p.returnsAmount);
  int get returnsQuantity =>
      rows.fold(0, (a, p) => a + p.returnsQuantityAllocated);
  double? get flourUsedKg {
    final list = rows.map((p) => p.flourUsedKg).whereType<double>().toList();
    if (list.isEmpty) return null;
    return list.fold<double>(0, (a, b) => a + b);
  }

  /// «Non»; aralash partiyada — uning nomi, bo'lmasa «Non + Somsa».
  String name(String fallback) {
    final r = recipe;
    if (r != null && r.isMix && r.name.trim().isNotEmpty) return r.name;
    final names = rows
        .map((p) => p.breadCategory?.name)
        .whereType<String>()
        .toList();
    if (names.isEmpty) return recipe?.productDisplayName ?? fallback;
    return names.join(' + ');
  }

  /// Ro'yxatdagi qatorlarni partiyalarga guruhlaydi (tartib saqlanadi).
  static List<ProductionBatch> group(List<ProductionModel> list) {
    final order = <String>[];
    final map = <String, List<ProductionModel>>{};
    for (final p in list) {
      final k = p.batchKey;
      final bucket = map[k];
      if (bucket == null) {
        map[k] = [p];
        order.add(k);
      } else {
        bucket.add(p);
      }
    }
    return [for (final k in order) ProductionBatch(map[k]!)];
  }
}
