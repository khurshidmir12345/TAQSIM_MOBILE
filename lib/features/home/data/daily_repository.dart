import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../domain/models/bread_return_model.dart';
import '../../statistics/domain/models/statistics_model.dart';
import '../domain/models/daily_report_model.dart';
import '../domain/models/ingredient_usage_model.dart';
import '../domain/models/expense_category_option.dart';
import '../domain/models/expense_model.dart';
import '../domain/models/paginated_result.dart';
import '../domain/models/production_model.dart';

Map<String, dynamic> _body(Response response) {
  final raw = response.data;
  if (raw is Map<String, dynamic>) return raw;
  if (raw is String) return jsonDecode(raw) as Map<String, dynamic>;
  throw ApiException.invalidResponse();
}

class DailyRepository {
  final ApiClient _apiClient;

  DailyRepository(this._apiClient);

  String _shopPath(String shopId) => '/v1/shops/$shopId';

  Future<PaginatedResult<ProductionModel>> fetchProductionsPaginated(
    String shopId, {
    required int page,
    int perPage = 20,
  }) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/productions',
        queryParameters: {'paginate': true, 'page': page, 'per_page': perPage},
      );
      final root = _body(res);
      final list = root['data'] as List;
      final meta = root['meta'] as Map<String, dynamic>;
      final items = list
          .map((e) => ProductionModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return PaginatedResult<ProductionModel>(
        items: items,
        currentPage: (meta['current_page'] as num).toInt(),
        lastPage: (meta['last_page'] as num).toInt(),
        perPage: (meta['per_page'] as num).toInt(),
        total: (meta['total'] as num).toInt(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaginatedResult<BreadReturnModel>> fetchReturnsPaginated(
    String shopId, {
    required int page,
    int perPage = 20,
  }) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/returns',
        queryParameters: {'paginate': true, 'page': page, 'per_page': perPage},
      );
      final root = _body(res);
      final list = root['data'] as List;
      final meta = root['meta'] as Map<String, dynamic>;
      final items = list
          .map((e) => BreadReturnModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return PaginatedResult<BreadReturnModel>(
        items: items,
        currentPage: (meta['current_page'] as num).toInt(),
        lastPage: (meta['last_page'] as num).toInt(),
        perPage: (meta['per_page'] as num).toInt(),
        total: (meta['total'] as num).toInt(),
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<ProductionModel>> getProductions(
    String shopId,
    String date,
  ) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/productions',
        queryParameters: {'date': date},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      final list = data['productions'] as List;
      return list
          .map((e) => ProductionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// [recipeId] null — retseptsiz chiqim: faqat [items] (mahsulot → soni).
  Future<ProductionModel> createProduction(
    String shopId, {
    String? recipeId,
    required String breadCategoryId,
    required String date,
    double? batchCount,
    Map<String, int>? items,
  }) async {
    try {
      final res = await _apiClient.dio.post(
        '${_shopPath(shopId)}/productions',
        data: {
          'recipe_id': ?recipeId,
          'bread_category_id': breadCategoryId,
          'date': date,
          'batch_count': ?batchCount,
          // Bir partiyadan bir nechta mahsulot: mahsulot → haqiqiy miqdor.
          if (items != null) 'items': _itemsPayload(items),
        },
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ProductionModel.fromJson(
        data['production'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  List<Map<String, dynamic>> _itemsPayload(Map<String, int> items) => [
    for (final e in items.entries)
      {'bread_category_id': e.key, 'quantity': e.value},
  ];

  /// [wholeBatch] — partiyadagi barcha mahsulot qatorlarini o'chiradi.
  Future<void> deleteProduction(
    String shopId,
    String id, {
    bool wholeBatch = false,
  }) async {
    try {
      await _apiClient.dio.delete(
        '${_shopPath(shopId)}/productions/$id',
        queryParameters: wholeBatch ? {'whole_batch': 1} : null,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ProductionModel> updateProduction(
    String shopId,
    String productionId, {
    double? batchCount,
    Map<String, int>? items,
  }) async {
    try {
      final res = await _apiClient.dio.put(
        '${_shopPath(shopId)}/productions/$productionId',
        data: {
          'batch_count': ?batchCount,
          if (items != null) 'items': _itemsPayload(items),
        },
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ProductionModel.fromJson(
        data['production'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<BreadReturnModel>> getReturns(String shopId, String date) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/returns',
        queryParameters: {'date': date},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      final list = data['returns'] as List;
      return list
          .map((e) => BreadReturnModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<BreadReturnModel> createReturn(
    String shopId, {
    required String productionId,
    required String breadCategoryId,
    required String date,
    required int quantity,
    required double pricePerUnit,
    String? reason,
  }) async {
    try {
      final res = await _apiClient.dio.post(
        '${_shopPath(shopId)}/returns',
        data: {
          'production_id': productionId,
          'bread_category_id': breadCategoryId,
          'date': date,
          'quantity': quantity,
          'price_per_unit': pricePerUnit,
          'reason': ?reason,
        },
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return BreadReturnModel.fromJson(data['return'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteReturn(String shopId, String id) async {
    try {
      await _apiClient.dio.delete('${_shopPath(shopId)}/returns/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<ExpenseModel>> getExpenses(
    String shopId,
    String date, {
    String? locale,
  }) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/expenses',
        queryParameters: {'date': date, 'locale': ?locale},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      final list = data['expenses'] as List;
      return list
          .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ExpenseModel> createExpense(
    String shopId, {
    required String category,
    String? description,
    required double amount,
    required String date,
  }) async {
    try {
      final res = await _apiClient.dio.post(
        '${_shopPath(shopId)}/expenses',
        data: {
          'category': category,
          'amount': amount,
          'date': date,
          'description': ?description,
        },
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ExpenseModel.fromJson(data['expense'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ExpenseModel> updateExpense(
    String shopId,
    String expenseId, {
    String? category,
    String? description,
    double? amount,
    String? date,
  }) async {
    try {
      final payload = <String, dynamic>{
        'category': ?category,
        'description': ?description,
        'amount': ?amount,
        'date': ?date,
      };
      final res = await _apiClient.dio.put(
        '${_shopPath(shopId)}/expenses/$expenseId',
        data: payload,
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ExpenseModel.fromJson(data['expense'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteExpense(String shopId, String expenseId) async {
    try {
      await _apiClient.dio.delete('${_shopPath(shopId)}/expenses/$expenseId');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<ExpenseCategoryOption>> fetchExpenseCategories(
    String shopId, {
    String? search,
    required String locale,
  }) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/expense-categories',
        queryParameters: {
          'locale': locale,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
        },
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      final list = data['categories'] as List;
      return list
          .map((e) => ExpenseCategoryOption.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ExpenseCategoryOption> createExpenseCategory(
    String shopId, {
    required String name,
    String? locale,
  }) async {
    try {
      final res = await _apiClient.dio.post(
        '${_shopPath(shopId)}/expense-categories',
        data: {'name': name, 'locale': ?locale},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ExpenseCategoryOption.fromJson(
        data['category'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DailyReportModel> getDailyReport(String shopId, String date) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/reports/daily',
        queryParameters: {'date': date},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return DailyReportModel.fromJson(data['report'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Kun bo'yicha ishlatilgan xom ashyo (miqdor + qiymat).
  Future<IngredientUsageModel> getIngredientUsage(
    String shopId,
    String date,
  ) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/reports/ingredients',
        queryParameters: {'date': date},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return IngredientUsageModel.fromJson(
        data['usage'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DailyReportModel> getRangeReport(
    String shopId,
    String from,
    String to,
  ) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/reports/range',
        queryParameters: {'from': from, 'to': to},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return DailyReportModel.fromJson(data['report'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Statistika sahifasi uchun: kunlik qator, umumiy summalar va asl tannarx.
  /// Oraliq berilmasa server oxirgi 30 kunni qaytaradi.
  Future<StatisticsModel> getStatistics(
    String shopId, {
    String? from,
    String? to,
    String? period,
  }) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/reports/statistics',
        queryParameters: {'from': ?from, 'to': ?to, 'period': ?period},
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return StatisticsModel.fromJson(
        data['statistics'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ShopSummaryModel> getShopSummary(String shopId) async {
    try {
      final res = await _apiClient.dio.get(
        '${_shopPath(shopId)}/reports/summary',
      );
      final data = _body(res)['data'] as Map<String, dynamic>;
      return ShopSummaryModel.fromJson(data['summary'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

class ShopSummaryModel {
  final double prodIncome;
  final double prodExpense;
  final double prodProfit;
  final double returnsTotal;
  final double expensesTotal;

  const ShopSummaryModel({
    required this.prodIncome,
    required this.prodExpense,
    required this.prodProfit,
    required this.returnsTotal,
    required this.expensesTotal,
  });

  factory ShopSummaryModel.fromJson(Map<String, dynamic> json) {
    final prod = json['production'] as Map<String, dynamic>? ?? {};
    return ShopSummaryModel(
      prodIncome: (prod['income'] as num?)?.toDouble() ?? 0,
      prodExpense: (prod['expense'] as num?)?.toDouble() ?? 0,
      prodProfit: (prod['profit'] as num?)?.toDouble() ?? 0,
      returnsTotal: (json['returns_total'] as num?)?.toDouble() ?? 0,
      expensesTotal: (json['expenses_total'] as num?)?.toDouble() ?? 0,
    );
  }
}
