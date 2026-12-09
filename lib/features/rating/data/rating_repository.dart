import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exceptions.dart';
import '../domain/models/rating_models.dart';

Map<String, dynamic> _data(Response response) {
  var raw = response.data;
  if (raw is String) raw = jsonDecode(raw);
  if (raw is Map<String, dynamic>) {
    return (raw['data'] as Map<String, dynamic>?) ?? const {};
  }
  throw ApiException.invalidResponse();
}

/// Biznes reytingi API'si.
class RatingRepository {
  RatingRepository(this._api);

  final ApiClient _api;

  String _shop(String shopId) => '/v1/shops/$shopId';

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<RatingOverview> overview(String shopId) => _guard(() async {
    final res = await _api.dio.get('${_shop(shopId)}/rating');
    return RatingOverview.fromJson(_data(res));
  });

  Future<RatingBusiness> business(String shopId, String targetId) =>
      _guard(() async {
        final res = await _api.dio.get(
          '${_shop(shopId)}/rating/businesses/$targetId',
        );
        return RatingBusiness.fromJson(
          _data(res)['business'] as Map<String, dynamic>,
        );
      });

  Future<RatingHistoryPage> history(String shopId, {int page = 1}) =>
      _guard(() async {
        final res = await _api.dio.get(
          '${_shop(shopId)}/rating/history',
          queryParameters: {'page': page},
        );
        final d = _data(res);
        return RatingHistoryPage(
          items: (d['items'] as List<dynamic>? ?? [])
              .map((e) => RatingAward.fromJson(e as Map<String, dynamic>))
              .toList(),
          total: (d['total'] as num?)?.toInt() ?? 0,
          hasMore: d['has_more'] as bool? ?? false,
          breakdown: {
            if (d['breakdown'] is Map)
              for (final e in (d['breakdown'] as Map).entries)
                ratingAwardTypeOf(e.key as String?): (e.value as num).toInt(),
          },
        );
      });

  /// Hali animatsiyasi ko'rsatilmagan ballar va jami ball.
  Future<(List<RatingAward>, int)> unseen(String shopId) => _guard(() async {
    final res = await _api.dio.get('${_shop(shopId)}/rating/unseen');
    final d = _data(res);
    final items = (d['items'] as List<dynamic>? ?? [])
        .map((e) => RatingAward.fromJson(e as Map<String, dynamic>))
        .toList();
    return (items, (d['total'] as num?)?.toInt() ?? 0);
  });

  Future<void> markSeen(String shopId, List<String> ids) => _guard(() async {
    await _api.dio.post('${_shop(shopId)}/rating/seen', data: {'ids': ids});
  });

  Future<RatingSettings> settings(String shopId) => _guard(() async {
    final res = await _api.dio.get('${_shop(shopId)}/rating/settings');
    return RatingSettings.fromJson(
      _data(res)['settings'] as Map<String, dynamic>,
    );
  });

  Future<RatingSettings> updateSettings(
    String shopId,
    Map<String, dynamic> body,
  ) => _guard(() async {
    final res = await _api.dio.put(
      '${_shop(shopId)}/rating/settings',
      data: body,
    );
    return RatingSettings.fromJson(
      _data(res)['settings'] as Map<String, dynamic>,
    );
  });

  Future<String?> uploadShopImage(String shopId, String filePath) =>
      _guard(() async {
        final form = FormData.fromMap({
          'image': await MultipartFile.fromFile(filePath),
        });
        final res = await _api.dio.post('${_shop(shopId)}/image', data: form);
        return _data(res)['image_url'] as String?;
      });

  Future<void> deleteShopImage(String shopId) => _guard(() async {
    await _api.dio.delete('${_shop(shopId)}/image');
  });
}
