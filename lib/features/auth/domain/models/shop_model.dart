import 'business_type_model.dart';
import 'currency_model.dart';
import 'measurement_unit_model.dart';

class ShopLocation {
  final double latitude;
  final double longitude;

  const ShopLocation({required this.latitude, required this.longitude});

  factory ShopLocation.fromJson(Map<String, dynamic> json) {
    return ShopLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class ShopModel {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? address;
  final String? phone;
  final bool isActive;
  final String? userType;

  /// Joriy foydalanuvchining shu do'kondagi ruxsatlari (owner -> barchasi).
  final List<String> permissions;

  /// Hisob muddati bo'yicha ochiq bo'limlar: `reports`, `orders`,
  /// `employees`, `multi_shop`.
  ///
  /// `permissions` roldan (egasi/xodim) kelib chiqadi, bu esa hisob
  /// muddatidan — ikkalasi mustaqil va ikkalasi ham talab qilinadi.
  /// Ro'yxat egasining hisobidan hisoblanadi, shuning uchun xodim ham
  /// xuddi shu ro'yxatni oladi.
  final List<String> features;
  final String? createdAt;
  final String? businessTypeId;
  final BusinessTypeModel? businessType;
  final String? currencyId;
  final CurrencyModel? currency;
  final ShopLocation? location;
  final List<MeasurementUnitModel> measurementUnits;
  final String? customBusinessTypeName;

  /// «Mahsulot chiqdi»da retsepti yo'q mahsulotlar ham ko'rinsinmi.
  final bool productionWithoutRecipe;

  /// Xom ashyo ombori yuritila boshlangan payt (null — yuritilmaydi).
  final String? inventoryStartedAt;

  bool get tracksInventory => inventoryStartedAt != null;

  /// Biznes rasmi (reytingda va asosiy sahifada).
  final String? imageUrl;

  const ShopModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.address,
    this.phone,
    this.isActive = true,
    this.userType,
    this.permissions = const [],
    this.features = const [],
    this.createdAt,
    this.businessTypeId,
    this.businessType,
    this.currencyId,
    this.currency,
    this.location,
    this.measurementUnits = const [],
    this.customBusinessTypeName,
    this.productionWithoutRecipe = false,
    this.inventoryStartedAt,
    this.imageUrl,
  });

  ShopModel copyWith({
    bool? productionWithoutRecipe,
    String? inventoryStartedAt,
    String? imageUrl,
    bool clearImage = false,
  }) => ShopModel(
    id: id,
    name: name,
    slug: slug,
    description: description,
    address: address,
    phone: phone,
    isActive: isActive,
    userType: userType,
    permissions: permissions,
    features: features,
    createdAt: createdAt,
    businessTypeId: businessTypeId,
    businessType: businessType,
    currencyId: currencyId,
    currency: currency,
    location: location,
    measurementUnits: measurementUnits,
    customBusinessTypeName: customBusinessTypeName,
    productionWithoutRecipe:
        productionWithoutRecipe ?? this.productionWithoutRecipe,
    inventoryStartedAt: inventoryStartedAt ?? this.inventoryStartedAt,
    imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
  );

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    final locJson = json['location'] as Map<String, dynamic>?;
    final btJson = json['business_type'] as Map<String, dynamic>?;
    final curJson = json['currency'] as Map<String, dynamic>?;

    final unitsJson = json['measurement_units'] as List<dynamic>? ?? [];

    return ShopModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      userType: json['user_type'] as String?,
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      features:
          (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: json['created_at'] as String?,
      businessTypeId: json['business_type_id'] as String?,
      businessType: btJson != null ? BusinessTypeModel.fromJson(btJson) : null,
      currencyId: json['currency_id'] as String?,
      currency: curJson != null ? CurrencyModel.fromJson(curJson) : null,
      location: locJson != null ? ShopLocation.fromJson(locJson) : null,
      measurementUnits: unitsJson
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      customBusinessTypeName: json['custom_business_type'] as String?,
      productionWithoutRecipe:
          json['production_without_recipe'] as bool? ?? false,
      inventoryStartedAt: json['inventory_started_at'] as String?,
      imageUrl: json['image_url'] as String?,
    );
  }

  /// Current shop's terminology for [locale].
  BusinessTerminology terminology(String locale) {
    return businessType?.getTerminology(locale) ??
        BusinessTerminology.defaultTerminology;
  }
}
