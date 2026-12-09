import '../../../../core/utils/json_numbers.dart';
import '../../../setup/domain/models/ingredient_model.dart';

/// Ombordagi bitta xom ashyo: qoldiq + sarf tezligi.
class InventoryItem {
  const InventoryItem({
    required this.ingredient,
    this.dailyUsage = 0,
    this.daysLeft,
    this.isLow = false,
  });

  final IngredientModel ingredient;

  /// So'nggi 14 kunlik o'rtacha kunlik sarf.
  final double dailyUsage;

  /// Qoldiq necha kunga yetadi (sarf bo'lmasa null).
  final double? daysLeft;
  final bool isLow;

  String get id => ingredient.id;
  String get name => ingredient.name;
  String get unit => ingredient.displayUnitLine;
  double get stock => ingredient.stockQuantity;
  double get unitPrice => double.tryParse(ingredient.pricePerUnit) ?? 0;
  double get value => (stock > 0 ? stock : 0) * unitPrice;
  bool get isOut => stock <= 0 && dailyUsage > 0;

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
    ingredient: IngredientModel.fromJson(json),
    dailyUsage: jsonDouble(json['daily_usage'] ?? 0),
    daysLeft: json['days_left'] == null ? null : jsonDouble(json['days_left']),
    isLow: json['is_low'] as bool? ?? false,
  );
}

class InventoryOverview {
  const InventoryOverview({
    this.startedAt,
    this.totalValue = 0,
    this.items = const [],
  });

  final String? startedAt;
  final double totalValue;
  final List<InventoryItem> items;

  bool get isStarted => startedAt != null;
  List<InventoryItem> get lowItems => items.where((i) => i.isLow).toList();

  factory InventoryOverview.fromJson(Map<String, dynamic> json) =>
      InventoryOverview(
        startedAt: json['started_at'] as String?,
        totalValue: jsonDouble(json['total_value'] ?? 0),
        items: (json['ingredients'] as List? ?? const [])
            .map((e) => InventoryItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

enum InventoryMovementType { purchase, consumption, adjustment }

class InventoryMovement {
  const InventoryMovement({
    required this.id,
    required this.type,
    required this.ingredientId,
    required this.ingredientName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.date,
    this.note,
    this.createdByName,
  });

  final String id;
  final InventoryMovementType type;
  final String ingredientId;
  final String ingredientName;
  final String unit;

  /// Ishorali: kirim +, sarf −.
  final double quantity;
  final double unitPrice;
  final double totalAmount;
  final String date;
  final String? note;
  final String? createdByName;

  bool get canDelete => type != InventoryMovementType.consumption;

  factory InventoryMovement.fromJson(Map<String, dynamic> json) =>
      InventoryMovement(
        id: json['id'] as String,
        type: switch (json['type']) {
          'consumption' => InventoryMovementType.consumption,
          'adjustment' => InventoryMovementType.adjustment,
          _ => InventoryMovementType.purchase,
        },
        ingredientId: json['ingredient_id'] as String,
        ingredientName: json['ingredient_name'] as String? ?? '—',
        unit: json['unit'] as String? ?? '',
        quantity: jsonDouble(json['quantity']),
        unitPrice: jsonDouble(json['unit_price'] ?? 0),
        totalAmount: jsonDouble(json['total_amount'] ?? 0),
        date: json['date'] as String? ?? '',
        note: json['note'] as String?,
        createdByName: json['created_by_name'] as String?,
      );
}

class InventoryMovementPage {
  const InventoryMovementPage(this.items, this.hasMore);

  final List<InventoryMovement> items;
  final bool hasMore;
}
