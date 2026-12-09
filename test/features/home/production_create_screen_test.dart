import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/features/auth/domain/models/shop_model.dart';
import 'package:taqseem/features/auth/domain/providers/shop_provider.dart';
import 'package:taqseem/features/home/presentation/screens/production_create_screen.dart';
import 'package:taqseem/features/setup/domain/models/bread_category_model.dart';
import 'package:taqseem/features/setup/domain/models/recipe_model.dart';
import 'package:taqseem/features/setup/domain/providers/setup_provider.dart';

const _shop = ShopModel(
  id: 's1',
  name: 'Test shop',
  slug: 'test-shop',
  userType: 'owner',
);
const _lepyoshka = BreadCategoryModel(
  id: 'c3',
  shopId: 's1',
  name: 'Lepyoshka',
  sellingPrice: '3000',
);

const _small = BreadCategoryModel(
  id: 'c1',
  shopId: 's1',
  name: 'Kichik non',
  sellingPrice: '1000',
);
const _big = BreadCategoryModel(
  id: 'c2',
  shopId: 's1',
  name: 'Katta non',
  sellingPrice: '2000',
);

const _mix = RecipeModel(
  id: 'r1',
  shopId: 's1',
  kind: RecipeModel.kindMix,
  name: 'Aralash',
  outputQuantity: 110,
  outputs: [
    RecipeOutputModel(
      breadCategoryId: 'c1',
      breadCategory: _small,
      quantity: 10,
    ),
    RecipeOutputModel(
      breadCategoryId: 'c2',
      breadCategory: _big,
      quantity: 100,
    ),
  ],
  totalCost: '50000',
);

class _TestShopNotifier extends ShopNotifier {
  @override
  ShopState build() => const ShopState(selected: _shop);

  @override
  Future<bool> setProductionWithoutRecipe(bool value) async {
    state = state.copyWith(
      selected: state.selected!.copyWith(productionWithoutRecipe: value),
    );
    return true;
  }
}

class _TestCategories extends BreadCategoryNotifier {
  @override
  BreadCategoryListState build() =>
      const BreadCategoryListState(items: [_small, _big, _lepyoshka]);
  @override
  Future<void> load() async {}
}

class _TestRecipes extends RecipeNotifier {
  @override
  RecipeListState build() => const RecipeListState(items: [_mix]);
  @override
  Future<void> load() async {}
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
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shopProvider.overrideWith(_TestShopNotifier.new),
        breadCategoryProvider.overrideWith(_TestCategories.new),
        recipeProvider.overrideWith(_TestRecipes.new),
        localeProvider.overrideWith(_TestLocale.new),
      ],
      child: const MaterialApp(home: ProductionCreateScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

String _qty(WidgetTester tester, int index) {
  final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
  return fields[index].controller!.text;
}

void main() {
  testWidgets('batch count scales every output of a mix recipe', (
    tester,
  ) async {
    await _pump(tester);
    final n = tester.widgetList(find.byType(TextField)).length;
    // Oxirgi ikkitasi — mahsulot sonlari.
    expect(_qty(tester, n - 2), '10');
    expect(_qty(tester, n - 1), '100');

    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(_qty(tester, n - 2), '30');
    expect(_qty(tester, n - 1), '300');
    // Taxminiy tushum: 30×1000 + 300×2000.
    expect(find.textContaining('630'), findsWidgets);
  });

  testWidgets('a corrected count keeps following the batch count', (
    tester,
  ) async {
    await _pump(tester);
    final n = tester.widgetList(find.byType(TextField)).length;

    // 1 qopdan 12 ta kichik non chiqdi (odatda 10).
    await tester.enterText(find.byType(TextField).at(n - 2), '12');
    await tester.pumpAndSettle();
    expect(find.text('Odatiyga qaytarish'), findsOneWidget);

    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(_qty(tester, n - 2), '24');
    expect(_qty(tester, n - 1), '200');

    await tester.tap(find.text('Odatiyga qaytarish'));
    await tester.pumpAndSettle();
    expect(_qty(tester, n - 2), '20');
    expect(find.text('Odatiyga qaytarish'), findsNothing);
  });

  testWidgets('settings switch lists products without a recipe', (
    tester,
  ) async {
    await _pump(tester);
    // Bitta retsept — avtomatik tanlangan, Lepyoshka ko'rinmaydi.
    expect(find.text('Lepyoshka'), findsNothing);

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retseptsiz mahsulotlar'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Retseptsiz mahsulotlar'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text("O'zgartirish"));
    await tester.pumpAndSettle();
    expect(find.text('Lepyoshka'), findsOneWidget);

    await tester.tap(find.text('Lepyoshka'));
    await tester.pumpAndSettle();
    expect(find.text('Nechta chiqdi?'), findsOneWidget);
    await tester.tap(find.text('50'));
    await tester.pumpAndSettle();
    expect(find.textContaining('150'), findsWidgets);
  });
}
