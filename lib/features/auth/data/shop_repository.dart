import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../domain/models/business_type_model.dart';
import '../domain/models/currency_model.dart';
import '../domain/models/measurement_unit_model.dart';
import '../domain/models/shop_model.dart';

Map<String, dynamic> _body(Response response) {
  final raw = response.data;
  if (raw is Map<String, dynamic>) return raw;
  if (raw is String) return jsonDecode(raw) as Map<String, dynamic>;
  throw ApiException.invalidResponse();
}

class ShopRepository {
  final ApiClient _apiClient;

  ShopRepository(this._apiClient);

  // ─── Business Types ────────────────────────────────────────────────────────

  Future<List<BusinessTypeModel>> getBusinessTypes() async {
    try {
      final response = await _apiClient.dio.get('/v1/business-types');
      final data = _body(response)['data'] as Map<String, dynamic>;
      final list = data['business_types'] as List;
      return list
          .map((e) => BusinessTypeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ─── Currencies ────────────────────────────────────────────────────────────

  Future<List<CurrencyModel>> getCurrencies() async {
    try {
      final response = await _apiClient.dio.get('/v1/currencies');
      final data = _body(response)['data'] as Map<String, dynamic>;
      final list = data['currencies'] as List;
      return list
          .map((e) => CurrencyModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ─── Measurement Units ─────────────────────────────────────────────────────

  Future<List<MeasurementUnitModel>> getBatchMeasurementUnits() async {
    try {
      final response = await _apiClient.dio.get('/v1/measurement-units/batch');
      final body = _body(response);
      final list = body['data'] as List;
      return list
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Retsept partiya birliklari — tizimdagilar + do'konning o'zi qo'shganlari.
  Future<List<MeasurementUnitModel>> getShopBatchUnits(String shopId) async {
    try {
      final response = await _apiClient.dio.get(
        '/v1/shops/$shopId/measurement-units/batch',
      );
      final body = _body(response);
      final list = body['data'] as List;
      return list
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Do'kon uchun maxsus partiya birligi (nom + stiker).
  Future<MeasurementUnitModel> createCustomBatchUnit(
    String shopId, {
    required String name,
    required String icon,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/v1/shops/$shopId/measurement-units',
        data: {'name': name, 'icon': icon},
      );
      final body = _body(response);
      return MeasurementUnitModel.fromJson(
        body['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteCustomBatchUnit(String shopId, String unitId) async {
    try {
      await _apiClient.dio.delete(
        '/v1/shops/$shopId/measurement-units/$unitId',
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<MeasurementUnitModel>> getIngredientMeasurementUnits() async {
    try {
      final response = await _apiClient.dio.get(
        '/v1/measurement-units/ingredient',
      );
      final body = _body(response);
      final list = body['data'] as List;
      return list
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Mahsulotlar uchun 4 ta o'lchov birligi: Dona, Kilogram, Litr, Metr.
  Future<List<MeasurementUnitModel>> getProductMeasurementUnits() async {
    try {
      final response = await _apiClient.dio.get(
        '/v1/measurement-units/product',
      );
      final body = _body(response);
      final list = body['data'] as List;
      return list
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<MeasurementUnitModel>> getMeasurementUnits({String? type}) async {
    try {
      final response = await _apiClient.dio.get(
        '/v1/measurement-units',
        queryParameters: type != null ? {'type': type} : null,
      );
      final body = _body(response);
      final list = body['data'] as List;
      return list
          .map((e) => MeasurementUnitModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ─── Shops ─────────────────────────────────────────────────────────────────

  Future<List<ShopModel>> getShops() async {
    try {
      final response = await _apiClient.dio.get('/v1/shops');
      final data = _body(response)['data'] as Map<String, dynamic>;
      final list = data['shops'] as List;
      return list
          .map((e) => ShopModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ShopModel> createShop({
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
    try {
      final response = await _apiClient.dio.post(
        '/v1/shops',
        data: {
          'business_type_id': businessTypeId,
          'currency_id': ?currencyId,
          'name': name,
          'custom_business_type_name': ?customBusinessTypeName,
          if (ingredientUnitIds.isNotEmpty)
            'ingredient_unit_ids': ingredientUnitIds,
          if (batchUnitIds.isNotEmpty) 'batch_unit_ids': batchUnitIds,
          'description': ?description,
          'address': ?address,
          'phone': ?phone,
          'latitude': ?latitude,
          'longitude': ?longitude,
        },
      );
      final data = _body(response)['data'] as Map<String, dynamic>;
      return ShopModel.fromJson(data['shop'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ShopModel> updateShop(
    String shopId, {
    String? name,
    String? address,
    String? phone,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/v1/shops/$shopId',
        data: {
          'name': ?name,
          'address': ?address,
          'phone': ?phone,
          'latitude': ?latitude,
          'longitude': ?longitude,
        },
      );
      final data = _body(response)['data'] as Map<String, dynamic>;
      return ShopModel.fromJson(data['shop'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// «Mahsulot chiqdi» sozlamasi — qaytgan qiymat serverdagi holat.
  Future<bool> updateProductionSettings(
    String shopId, {
    required bool withoutRecipe,
  }) async {
    try {
      final response = await _apiClient.dio.put(
        '/v1/shops/$shopId/production-settings',
        data: {'without_recipe': withoutRecipe},
      );
      final data = _body(response)['data'] as Map<String, dynamic>;
      return data['without_recipe'] as bool? ?? withoutRecipe;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteShop(String shopId) async {
    try {
      await _apiClient.dio.delete('/v1/shops/$shopId');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
