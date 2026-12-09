import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../../setup/domain/models/ingredient_model.dart';
import '../domain/models/inventory_models.dart';

Map<String, dynamic> _body(Response response) {
  final raw = response.data;
  if (raw is Map<String, dynamic>) return raw;
  if (raw is String) return jsonDecode(raw) as Map<String, dynamic>;
  throw ApiException.invalidResponse();
}

/// Xom ashyo ombori API'si.
class InventoryRepository {
  InventoryRepository(this._api);

  final ApiClient _api;

  String _path(String shopId) => '/v1/shops/$shopId/inventory';

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<InventoryOverview> overview(String shopId) => _guard(() async {
    final res = await _api.dio.get(_path(shopId));
    return InventoryOverview.fromJson(
      _body(res)['data'] as Map<String, dynamic>,
    );
  });

  Future<InventoryMovementPage> movements(
    String shopId, {
    int page = 1,
    String? type,
    String? search,
    String? ingredientId,
  }) => _guard(() async {
    final res = await _api.dio.get(
      '${_path(shopId)}/movements',
      queryParameters: {
        'page': page,
        'type': ?type,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'ingredient_id': ?ingredientId,
      },
    );
    final body = _body(res);
    final meta = body['meta'] as Map<String, dynamic>? ?? const {};
    final items = (body['data'] as List)
        .map((e) => InventoryMovement.fromJson(e as Map<String, dynamic>))
        .toList();
    final current = (meta['current_page'] as num?)?.toInt() ?? page;
    final last = (meta['last_page'] as num?)?.toInt() ?? page;
    return InventoryMovementPage(items, current < last);
  });

  Future<IngredientModel> purchase(
    String shopId, {
    required String ingredientId,
    required double quantity,
    required double totalAmount,
    String? date,
  }) => _guard(() async {
    final res = await _api.dio.post(
      '${_path(shopId)}/purchases',
      data: {
        'ingredient_id': ingredientId,
        'quantity': quantity,
        'total_amount': totalAmount,
        'date': ?date,
      },
    );
    final data = _body(res)['data'] as Map<String, dynamic>;
    return IngredientModel.fromJson(data['ingredient'] as Map<String, dynamic>);
  });

  Future<IngredientModel> adjust(
    String shopId, {
    required String ingredientId,
    required double actualQuantity,
  }) => _guard(() async {
    final res = await _api.dio.post(
      '${_path(shopId)}/adjustments',
      data: {'ingredient_id': ingredientId, 'actual_quantity': actualQuantity},
    );
    final data = _body(res)['data'] as Map<String, dynamic>;
    return IngredientModel.fromJson(data['ingredient'] as Map<String, dynamic>);
  });

  Future<void> setMinStock(
    String shopId,
    String ingredientId,
    double? minStock,
  ) => _guard(() async {
    await _api.dio.put(
      '${_path(shopId)}/ingredients/$ingredientId/min-stock',
      data: {'min_stock': minStock},
    );
  });

  Future<void> deleteMovement(String shopId, String id) => _guard(() async {
    await _api.dio.delete('${_path(shopId)}/movements/$id');
  });
}
