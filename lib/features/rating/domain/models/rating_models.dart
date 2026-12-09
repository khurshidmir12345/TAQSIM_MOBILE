int _int(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

double? _double(dynamic v) =>
    v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));

/// Reytingdagi bitta biznes.
class RatingLeader {
  const RatingLeader({
    required this.rank,
    required this.shopId,
    required this.name,
    required this.points,
    this.imageUrl,
    this.isMe = false,
  });

  final int rank;
  final String shopId;
  final String name;
  final String? imageUrl;
  final int points;
  final bool isMe;

  factory RatingLeader.fromJson(Map<String, dynamic> j) => RatingLeader(
    rank: _int(j['rank']),
    shopId: j['shop_id'] as String,
    name: j['name'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
    points: _int(j['points']),
    isMe: j['is_me'] as bool? ?? false,
  );
}

/// Joriy biznesning holati.
class RatingMe {
  const RatingMe({
    required this.shopId,
    required this.name,
    required this.points,
    required this.isPremium,
    required this.total,
    this.rank,
    this.imageUrl,
  });

  final String shopId;
  final String name;
  final String? imageUrl;
  final int points;

  /// Reytingdagi o'rni; premium bo'lmasa null.
  final int? rank;
  final bool isPremium;

  /// Reytingdagi bizneslar soni.
  final int total;

  factory RatingMe.fromJson(Map<String, dynamic> j) => RatingMe(
    shopId: j['shop_id'] as String,
    name: j['name'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
    points: _int(j['points']),
    rank: j['rank'] == null ? null : _int(j['rank']),
    isPremium: j['is_premium'] as bool? ?? false,
    total: _int(j['total']),
  );
}

/// Ball qoidalari (serverdagi `config/rating.php`).
class RatingRules {
  const RatingRules({this.premium = 30, this.production = 1, this.setup = 3});

  final int premium;
  final int production;
  final int setup;

  factory RatingRules.fromJson(Map<String, dynamic>? j) => RatingRules(
    premium: _int(j?['premium'] ?? 30),
    production: _int(j?['production'] ?? 1),
    setup: _int(j?['setup'] ?? 3),
  );
}

class RatingOverview {
  const RatingOverview({
    required this.me,
    required this.leaders,
    required this.rules,
  });

  final RatingMe me;
  final List<RatingLeader> leaders;
  final RatingRules rules;

  factory RatingOverview.fromJson(Map<String, dynamic> j) => RatingOverview(
    me: RatingMe.fromJson(j['me'] as Map<String, dynamic>),
    leaders: (j['leaders'] as List<dynamic>? ?? [])
        .map((e) => RatingLeader.fromJson(e as Map<String, dynamic>))
        .toList(),
    rules: RatingRules.fromJson(j['rules'] as Map<String, dynamic>?),
  );
}

class RatingLocation {
  const RatingLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String? address;

  static RatingLocation? fromJson(dynamic j) {
    if (j is! Map) return null;
    final lat = _double(j['latitude']);
    final lng = _double(j['longitude']);
    if (lat == null || lng == null) return null;
    return RatingLocation(
      latitude: lat,
      longitude: lng,
      address: j['address'] as String?,
    );
  }
}

class RatingProduct {
  const RatingProduct({required this.id, required this.name, this.imageUrl});

  final String id;
  final String name;
  final String? imageUrl;

  factory RatingProduct.fromJson(Map<String, dynamic> j) => RatingProduct(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
  );
}

/// Reytingda biznes ustiga bosilganda — egasi ruxsat bergan ma'lumotlar.
class RatingBusiness {
  const RatingBusiness({
    required this.shopId,
    required this.name,
    required this.points,
    this.rank,
    this.imageUrl,
    this.businessType,
    this.phone,
    this.location,
    this.products = const [],
  });

  final String shopId;
  final String name;
  final String? imageUrl;
  final int points;
  final int? rank;
  final String? businessType;
  final String? phone;
  final RatingLocation? location;
  final List<RatingProduct> products;

  factory RatingBusiness.fromJson(Map<String, dynamic> j) => RatingBusiness(
    shopId: j['shop_id'] as String,
    name: j['name'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
    points: _int(j['points']),
    rank: j['rank'] == null ? null : _int(j['rank']),
    businessType: j['business_type'] as String?,
    phone: j['phone'] as String?,
    location: RatingLocation.fromJson(j['location']),
    products: (j['products'] as List<dynamic>? ?? [])
        .map((e) => RatingProduct.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

/// Ball turi.
enum RatingAwardType { premium, production, setup, other }

/// Bitta ball yozuvi (tarix va animatsiya uchun).
class RatingAward {
  const RatingAward({
    required this.id,
    required this.type,
    required this.points,
    required this.ref,
    this.createdAt,
  });

  final String id;
  final RatingAwardType type;
  final int points;

  /// Kunlik chiqimda — sana (`2026-11-27`).
  final String ref;
  final DateTime? createdAt;

  factory RatingAward.fromJson(Map<String, dynamic> j) => RatingAward(
    id: j['id'] as String,
    type: ratingAwardTypeOf(j['type'] as String?),
    points: _int(j['points']),
    ref: j['ref'] as String? ?? '',
    createdAt: DateTime.tryParse(j['created_at'] as String? ?? '')?.toLocal(),
  );
}

class RatingHistoryPage {
  const RatingHistoryPage({
    required this.items,
    required this.total,
    required this.hasMore,
    this.breakdown = const {},
  });

  final List<RatingAward> items;
  final int total;
  final bool hasMore;

  /// Turlar bo'yicha jami ball.
  final Map<RatingAwardType, int> breakdown;
}

RatingAwardType ratingAwardTypeOf(String? v) => switch (v) {
  'premium' => RatingAwardType.premium,
  'production' => RatingAwardType.production,
  'setup' => RatingAwardType.setup,
  _ => RatingAwardType.other,
};

/// Reytingda nimalar ko'rinishi (egasi belgilaydi).
class RatingSettings {
  const RatingSettings({
    this.showPhone = false,
    this.showProducts = false,
    this.showLocation = false,
    this.phone,
    this.imageUrl,
    this.location,
  });

  final bool showPhone;
  final bool showProducts;
  final bool showLocation;

  /// Egasining tasdiqlangan raqami (email/Google bilan kirganda null).
  final String? phone;
  final String? imageUrl;
  final RatingLocation? location;

  factory RatingSettings.fromJson(Map<String, dynamic> j) => RatingSettings(
    showPhone: j['show_phone'] as bool? ?? false,
    showProducts: j['show_products'] as bool? ?? false,
    showLocation: j['show_location'] as bool? ?? false,
    phone: j['phone'] as String?,
    imageUrl: j['image_url'] as String?,
    location: RatingLocation.fromJson(j['location']),
  );
}
