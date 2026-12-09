import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/features/auth/domain/models/shop_model.dart';
import 'package:taqseem/features/auth/domain/providers/shop_provider.dart';
import 'package:taqseem/features/cash/domain/models/cash_model.dart';
import 'package:taqseem/features/cash/domain/providers/cash_provider.dart';
import 'package:taqseem/features/cash/presentation/screens/cash_screen.dart';

const _shop = ShopModel(id: 's1', name: 'Test shop', slug: 'test-shop');

class _TestShopNotifier extends ShopNotifier {
  @override
  ShopState build() => const ShopState(selected: _shop);
}

class _TestLocale extends LocaleNotifier {
  @override
  Future<AppLocale> build() async => AppLocale.uz;
}

class _TestCash extends CashNotifier {
  @override
  Future<CashState> build() async => CashState(
    entries: [
      CashEntry.fromJson({
        'id': 'e1',
        'type': 'expense',
        'source': 'manual',
        'category': 'gas',
        'category_name': 'Gaz',
        'amount': 150000,
        'description': 'Oylik gaz',
        'date': '2026-10-23 00:00:00',
        'created_at': '2026-10-23T08:00:00+05:00',
        'is_editable': true,
      }),
    ],
  );
}

void main() {
  testWidgets('tapping a manual entry opens edit/delete sheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shopProvider.overrideWith(_TestShopNotifier.new),
          localeProvider.overrideWith(_TestLocale.new),
          cashProvider.overrideWith(_TestCash.new),
        ],
        child: const MaterialApp(home: CashScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gaz'), findsOneWidget);
    await tester.tap(find.text('Gaz'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
  });
}
