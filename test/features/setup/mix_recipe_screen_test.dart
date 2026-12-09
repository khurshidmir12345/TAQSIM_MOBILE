import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/features/auth/domain/models/measurement_unit_model.dart';
import 'package:taqseem/features/auth/domain/models/shop_model.dart';
import 'package:taqseem/features/auth/domain/providers/shop_provider.dart';
import 'package:taqseem/features/setup/domain/models/bread_category_model.dart';
import 'package:taqseem/features/setup/domain/models/ingredient_model.dart';
import 'package:taqseem/features/setup/domain/providers/setup_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:taqseem/features/setup/domain/models/recipe_model.dart';
import 'package:taqseem/features/setup/presentation/screens/mix_recipe_screen.dart';

const _shop = ShopModel(id: 's1', name: 'Test shop', slug: 'test-shop');

const _units = [
  MeasurementUnitModel(
    id: 'u-qop',
    type: 'batch',
    code: 'qop',
    icon: '🧺',
    name: 'Qop',
    names: {'uz': 'Qop'},
    examples: {},
    sortOrder: 1,
  ),
  MeasurementUnitModel(
    id: 'u-dona',
    type: 'batch',
    code: 'dona_batch',
    icon: '🔢',
    name: 'Dona (partiya)',
    names: {'uz': 'Dona (partiya)'},
    examples: {},
    sortOrder: 2,
  ),
  MeasurementUnitModel(
    id: 'u-custom',
    type: 'batch',
    code: 'custom_abc',
    icon: '🍽️',
    name: 'Laganda',
    names: {'uz': 'Laganda'},
    examples: {},
    sortOrder: 3,
    isCustom: true,
  ),
];

const _categories = [
  BreadCategoryModel(
    id: 'c1',
    shopId: 's1',
    name: 'Oq non',
    sellingPrice: '4000',
  ),
  BreadCategoryModel(
    id: 'c2',
    shopId: 's1',
    name: 'Patir',
    sellingPrice: '6000',
  ),
];

const _ingredients = [
  IngredientModel(
    id: 'i1',
    shopId: 's1',
    name: 'Un',
    unit: 'kg',
    pricePerUnit: '5000',
  ),
  IngredientModel(
    id: 'i2',
    shopId: 's1',
    name: 'Tuz',
    unit: 'kg',
    pricePerUnit: '2000',
  ),
];

class _TestShopNotifier extends ShopNotifier {
  @override
  ShopState build() => const ShopState(selected: _shop);
}

class _TestCategories extends BreadCategoryNotifier {
  @override
  BreadCategoryListState build() =>
      const BreadCategoryListState(items: _categories);

  @override
  Future<void> load() async {}
}

class _TestIngredients extends IngredientNotifier {
  @override
  IngredientListState build() => const IngredientListState(items: _ingredients);

  @override
  Future<void> load() async {}
}

/// «Oq non» ning o'z retsepti bor — aralash partiyaga baribir qo'shiladi
/// va xom ashyosi bir bosishda nusxalanadi.
const _oqNonRecipe = RecipeModel(
  id: 'r1',
  shopId: 's1',
  name: 'Oq non',
  breadCategory: BreadCategoryModel(
    id: 'c1',
    shopId: 's1',
    name: 'Oq non',
    sellingPrice: '4000',
  ),
  outputQuantity: 80,
  ingredients: [
    RecipeIngredientModel(id: 'ri1', ingredientId: 'i1', quantity: '50'),
    RecipeIngredientModel(id: 'ri2', ingredientId: 'i2', quantity: '1'),
  ],
);

Map<String, Object?>? _created;

class _TestRecipes extends RecipeNotifier {
  @override
  RecipeListState build() => const RecipeListState(items: [_oqNonRecipe]);

  @override
  Future<void> load() async {}

  @override
  Future<bool> create({
    String? breadCategoryId,
    String kind = RecipeModel.kindSingle,
    required String measurementUnitId,
    required String name,
    required int outputQuantity,
    required List<Map<String, dynamic>> ingredients,
    List<Map<String, dynamic>>? outputs,
  }) async {
    _created = {
      'kind': kind,
      'breadCategoryId': breadCategoryId,
      'unit': measurementUnitId,
      'name': name,
      'outputs': outputs,
      'ingredients': ingredients,
    };
    return true;
  }
}

class _TestBatchUnits extends RecipeBatchUnitsNotifier {
  @override
  Future<List<MeasurementUnitModel>> build() async => _units;
}

class _TestLocale extends LocaleNotifier {
  @override
  Future<AppLocale> build() async => AppLocale.uz;
}

Future<void> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push('/mix'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(path: '/mix', builder: (_, _) => const MixRecipeScreen()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shopProvider.overrideWith(_TestShopNotifier.new),
        breadCategoryProvider.overrideWith(_TestCategories.new),
        ingredientProvider.overrideWith(_TestIngredients.new),
        recipeProvider.overrideWith(_TestRecipes.new),
        recipeBatchUnitsProvider.overrideWith(_TestBatchUnits.new),
        localeProvider.overrideWith(_TestLocale.new),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _created = null);

  testWidgets('mix batch: pick several products, copy ingredients, save', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Aralash partiya'), findsOneWidget);
    // Birinchi «to'plam» birligi (qop) o'zi tanlangan.
    expect(find.text('1 qopdan qancha mahsulot chiqadi?'), findsOneWidget);

    // Bir yo'la ikkita mahsulot — «Oq non» ning o'z retsepti bo'lsa ham.
    await tester.tap(find.text('Yana mahsulot qo‘shish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oq non').last);
    await tester.tap(find.text('Patir').last);
    await tester.pump();
    await tester.tap(find.text('Qo‘shish (2)'));
    await tester.pumpAndSettle();

    // Nom avtomatik.
    expect(find.widgetWithText(TextField, 'Oq non + Patir'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '100');
    await tester.enterText(find.byType(TextField).at(1), '50');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ActionChip, 'Oq non'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '50'), findsNWidgets(2));

    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();

    expect(_created, isNotNull);
    expect(_created!['kind'], 'mix');
    expect(_created!['breadCategoryId'], isNull);
    expect(_created!['unit'], 'u-qop');
    expect(_created!['name'], 'Oq non + Patir');
    expect(_created!['outputs'], [
      {'bread_category_id': 'c1', 'quantity': 100},
      {'bread_category_id': 'c2', 'quantity': 50},
    ]);
    expect((_created!['ingredients'] as List).length, 2);
  });

  testWidgets('mix batch needs at least two products', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Yana mahsulot qo‘shish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patir').last);
    await tester.pump();
    await tester.tap(find.text('Qo‘shish (1)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(find.text('Kamida 2 ta mahsulot qo‘shing'), findsOneWidget);
    expect(_created, isNull);
  });
}
