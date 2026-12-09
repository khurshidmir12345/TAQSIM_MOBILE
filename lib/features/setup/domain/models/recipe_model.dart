import '../../../../core/utils/json_numbers.dart';
import '../../../auth/domain/models/measurement_unit_model.dart';
import 'bread_category_model.dart';
import 'ingredient_model.dart';

class RecipeIngredientModel {
  final String id;
  final String ingredientId;
  final IngredientModel? ingredient;
  final String quantity;
  final String? lineCost;

  const RecipeIngredientModel({
    required this.id,
    required this.ingredientId,
    this.ingredient,
    required this.quantity,
    this.lineCost,
  });

  factory RecipeIngredientModel.fromJson(Map<String, dynamic> json) {
    return RecipeIngredientModel(
      id: json['id'] as String,
      ingredientId: json['ingredient_id'] as String,
      ingredient: json['ingredient'] != null
          ? IngredientModel.fromJson(json['ingredient'] as Map<String, dynamic>)
          : null,
      quantity: json['quantity'].toString(),
      lineCost: json['line_cost']?.toString(),
    );
  }
}

/// Retseptning 1 partiyasidan chiqadigan mahsulot (odatiy miqdor).
class RecipeOutputModel {
  final String breadCategoryId;
  final BreadCategoryModel? breadCategory;
  final int quantity;

  const RecipeOutputModel({
    required this.breadCategoryId,
    this.breadCategory,
    required this.quantity,
  });

  factory RecipeOutputModel.fromJson(Map<String, dynamic> json) {
    final bc = json['bread_category'] as Map<String, dynamic>?;
    return RecipeOutputModel(
      breadCategoryId: json['bread_category_id'] as String,
      breadCategory: bc != null ? BreadCategoryModel.fromJson(bc) : null,
      quantity: jsonInt(json['quantity']),
    );
  }
}

class RecipeModel {
  static const kindSingle = 'single';
  static const kindMix = 'mix';

  final String id;
  final String shopId;

  /// `single` — bitta mahsulot retsepti; `mix` — aralash partiya (o'z xom
  /// ashyosi, bir partiyadan bir nechta mahsulot).
  final String kind;
  final String name;
  final BreadCategoryModel? breadCategory;
  final MeasurementUnitModel? measurementUnit;
  final int outputQuantity;

  /// Bir partiyadan chiqadigan mahsulotlar. Eski backend javobida bo'lmasa —
  /// [effectiveOutputs] asosiy mahsulotdan yasaydi.
  final List<RecipeOutputModel> outputs;
  final bool isActive;
  final List<RecipeIngredientModel> ingredients;
  final String? totalCost;
  final String? costPerBread;
  final String? flourPerBatch;
  final String? createdAt;

  const RecipeModel({
    required this.id,
    required this.shopId,
    this.kind = kindSingle,
    required this.name,
    this.breadCategory,
    this.measurementUnit,
    required this.outputQuantity,
    this.outputs = const [],
    this.isActive = true,
    this.ingredients = const [],
    this.totalCost,
    this.costPerBread,
    this.flourPerBatch,
    this.createdAt,
  });

  List<RecipeOutputModel> get effectiveOutputs {
    if (outputs.isNotEmpty) return outputs;
    final bc = breadCategory;
    if (bc == null) return const [];
    return [
      RecipeOutputModel(
        breadCategoryId: bc.id,
        breadCategory: bc,
        quantity: outputQuantity,
      ),
    ];
  }

  bool get isMix => kind == kindMix;

  /// Bir partiyadan bir nechta mahsulot chiqadimi.
  bool get isMulti => isMix || outputs.length > 1;

  /// Mahsulot retseptida — mahsulot nomi; aralash partiyada — o'z nomi.
  String get productDisplayName {
    if (isMix && name.trim().isNotEmpty) return name;
    return breadCategory?.name ?? name;
  }

  /// «Katta non 100 · Kichik non 120».
  String get outputsLine => effectiveOutputs
      .map((o) => '${o.breadCategory?.name ?? ''} ${o.quantity}')
      .join(' · ');

  bool producesCategory(String categoryId) =>
      effectiveOutputs.any((o) => o.breadCategoryId == categoryId);

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    final bcJson = json['bread_category'] as Map<String, dynamic>?;
    final muJson = json['measurement_unit'] as Map<String, dynamic>?;

    return RecipeModel(
      id: json['id'] as String,
      shopId: json['shop_id'] as String,
      kind: json['kind'] as String? ?? kindSingle,
      name: json['name'] as String,
      breadCategory: bcJson != null
          ? BreadCategoryModel.fromJson(bcJson)
          : null,
      measurementUnit: muJson != null
          ? MeasurementUnitModel.fromJson(muJson)
          : null,
      outputQuantity: jsonInt(json['output_quantity']),
      outputs:
          (json['outputs'] as List?)
              ?.map(
                (e) => RecipeOutputModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      isActive: json['is_active'] as bool? ?? true,
      ingredients:
          (json['ingredients'] as List?)
              ?.map(
                (e) =>
                    RecipeIngredientModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      totalCost: json['total_cost']?.toString(),
      costPerBread: json['cost_per_bread']?.toString(),
      flourPerBatch: json['flour_per_batch']?.toString(),
      createdAt: json['created_at'] as String?,
    );
  }
}
