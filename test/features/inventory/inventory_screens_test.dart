import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/features/auth/domain/models/shop_model.dart';
import 'package:taqseem/features/auth/domain/providers/shop_provider.dart';
import 'package:taqseem/features/inventory/domain/models/inventory_models.dart';
import 'package:taqseem/features/inventory/domain/providers/inventory_provider.dart';
import 'package:taqseem/features/inventory/presentation/screens/inventory_purchase_screen.dart';
import 'package:taqseem/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:taqseem/features/setup/domain/models/ingredient_model.dart';
import 'package:taqseem/features/setup/domain/providers/setup_provider.dart';

const _shop = ShopModel(
  id: 's1',
  name: 'Test shop',
  slug: 'test-shop',
  userType: 'owner',
  inventoryStartedAt: '2026-11-09T00:00:00Z',
);

const _un = IngredientModel(
  id: 'i1',
  shopId: 's1',
  name: 'Un',
  unit: 'kg',
  pricePerUnit: '6000',
  stockQuantity: 120,
);
const _shakar = IngredientModel(
  id: 'i2',
  shopId: 's1',
  name: 'Shakar',
  unit: 'kg',
  pricePerUnit: '12000',
  stockQuantity: 3,
);

class _Shop extends ShopNotifier {
  @override
  ShopState build() => const ShopState(selected: _shop);
}

class _Locale extends LocaleNotifier {
  @override
  Future<AppLocale> build() async => AppLocale.uz;
}

class _Ingredients extends IngredientNotifier {
  @override
  IngredientListState build() =>
      const IngredientListState(items: [_un, _shakar]);
  @override
  Future<void> load() async {}
}

class _Inventory extends InventoryNotifier {
  final purchases = <(String, double, double)>[];

  @override
  Future<InventoryOverview> build() async => const InventoryOverview(
    startedAt: '2026-11-09T00:00:00Z',
    totalValue: 756000,
    items: [
      InventoryItem(ingredient: _un, dailyUsage: 10, daysLeft: 12),
      InventoryItem(
        ingredient: _shakar,
        dailyUsage: 2,
        daysLeft: 1.5,
        isLow: true,
      ),
    ],
  );

  @override
  Future<void> refresh() async {}

  @override
  Future<void> purchase({
    required String ingredientId,
    required double quantity,
    required double totalAmount,
    String? date,
  }) async {
    purchases.add((ingredientId, quantity, totalAmount));
  }
}

late _Inventory _inv;
ThemeData? _theme;

Future<void> _pump(WidgetTester tester, Widget home) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shopProvider.overrideWith(_Shop.new),
        localeProvider.overrideWith(_Locale.new),
        ingredientProvider.overrideWith(_Ingredients.new),
        inventoryProvider.overrideWith(() => _inv = _Inventory()),
      ],
      child: MaterialApp(theme: _theme, home: home),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('stock list shows value, low items first with days left', (
    tester,
  ) async {
    await _pump(tester, const InventoryScreen());

    expect(find.text('Xomashyo ombori'), findsOneWidget);
    expect(find.textContaining('756'), findsOneWidget);
    expect(find.text('1 ta kam qoldi'), findsOneWidget);
    expect(find.text('Kam qoldi'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'~1[.,]5 kunga yetadi')),
      findsOneWidget,
    );
    // Kam qolgan tepada.
    final shakarY = tester.getTopLeft(find.text('Shakar')).dy;
    final unY = tester.getTopLeft(find.text('Un')).dy;
    expect(shakarY, lessThan(unY));
  });

  testWidgets('purchase computes unit price and new stock', (tester) async {
    await _pump(tester, const InventoryPurchaseScreen(ingredientId: 'i1'));

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '65000');
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp('6[\\s,.\u00a0]?500')), findsWidgets);
    expect(find.text('130 kg'), findsOneWidget);

    await tester.tap(find.text('Kirim').last);
    await tester.pumpAndSettle();
    expect(_inv.purchases, [('i1', 10.0, 65000.0)]);
  });
}
