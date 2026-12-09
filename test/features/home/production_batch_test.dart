import 'package:flutter_test/flutter_test.dart';
import 'package:taqseem/features/home/domain/models/production_model.dart';
import 'package:taqseem/features/setup/domain/models/recipe_model.dart';

Map<String, dynamic> _row(
  String id,
  String cat,
  String name, {
  String? batchId,
  int produced = 10,
  num cost = 100,
  num batch = 1,
  num? total,
}) => {
  'id': id,
  'shop_id': 's1',
  'recipe_id': 'r1',
  'batch_id': batchId,
  'batch_total_count': total,
  'bread_category_id': cat,
  'bread_category': {
    'id': cat,
    'shop_id': 's1',
    'name': name,
    'selling_price': '1000',
  },
  'date': '2026-10-31',
  'batch_count': '$batch',
  'bread_produced': produced,
  'ingredient_cost': '$cost',
  'created_by': 'u1',
  'gross_revenue': produced * 1000,
  'net_revenue': produced * 1000,
  'net_profit': produced * 1000 - cost,
};

void main() {
  test('rows sharing batch_id become one batch with summed totals', () {
    final list = [
      ProductionModel.fromJson(
        _row(
          'a',
          'non',
          'Non',
          batchId: 'b1',
          produced: 80,
          cost: 150,
          batch: 1.3333,
          total: 2,
        ),
      ),
      ProductionModel.fromJson(
        _row(
          'b',
          'somsa',
          'Somsa',
          batchId: 'b1',
          produced: 40,
          cost: 75,
          batch: 0.6667,
          total: 2,
        ),
      ),
      ProductionModel.fromJson(_row('c', 'patir', 'Patir', produced: 30)),
    ];

    final batches = ProductionBatch.group(list);

    expect(batches, hasLength(2));
    final multi = batches.first;
    expect(multi.isMulti, isTrue);
    expect(multi.name('?'), 'Non + Somsa');
    expect(multi.produced, 120);
    expect(multi.ingredientCost, 225);
    expect(multi.batchCount, 2);
    expect(multi.grossRevenue, 120000);

    final single = batches.last;
    expect(single.isMulti, isFalse);
    expect(single.key, 'c');
    expect(single.batchCount, 1);
  });

  test('recipe outputs parse and legacy recipe falls back to one output', () {
    final multi = RecipeModel.fromJson({
      'id': 'r1',
      'shop_id': 's1',
      'kind': 'mix',
      'name': 'Oddiy xamir',
      'output_quantity': 120,
      'bread_category': null,
      'outputs': [
        {
          'bread_category_id': 'non',
          'quantity': 80,
          'bread_category': {
            'id': 'non',
            'shop_id': 's1',
            'name': 'Non',
            'selling_price': '4000',
          },
        },
        {
          'bread_category_id': 'somsa',
          'quantity': 40,
          'bread_category': {
            'id': 'somsa',
            'shop_id': 's1',
            'name': 'Somsa',
            'selling_price': '8000',
          },
        },
      ],
    });
    expect(multi.isMix, isTrue);
    expect(multi.isMulti, isTrue);
    expect(multi.productDisplayName, 'Oddiy xamir');
    expect(multi.outputsLine, 'Non 80 · Somsa 40');
    expect(multi.producesCategory('somsa'), isTrue);

    final legacy = RecipeModel.fromJson({
      'id': 'r2',
      'shop_id': 's1',
      'name': 'Patir',
      'output_quantity': 60,
      'bread_category': {
        'id': 'patir',
        'shop_id': 's1',
        'name': 'Patir',
        'selling_price': '6000',
      },
    });
    expect(legacy.isMix, isFalse);
    expect(legacy.isMulti, isFalse);
    expect(legacy.effectiveOutputs.single.quantity, 60);
    expect(legacy.productDisplayName, 'Patir');
  });
}
