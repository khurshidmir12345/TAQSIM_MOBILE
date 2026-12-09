import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/features/auth/domain/models/shop_model.dart';
import 'package:taqseem/features/auth/domain/providers/shop_provider.dart';
import 'package:taqseem/features/rating/data/rating_repository.dart';
import 'package:taqseem/features/rating/domain/models/rating_models.dart';
import 'package:taqseem/features/rating/domain/providers/rating_provider.dart';
import 'package:taqseem/features/rating/presentation/screens/rating_rules_screen.dart';
import 'package:taqseem/features/rating/presentation/screens/rating_screen.dart';
import 'package:taqseem/features/rating/presentation/screens/rating_settings_screen.dart';
import 'package:taqseem/features/rating/presentation/widgets/rating_award_dialog.dart';

const _shop = ShopModel(
  id: 's1',
  name: 'Mening nonim',
  slug: 'mening-nonim',
  userType: 'owner',
);

class _Shop extends ShopNotifier {
  @override
  ShopState build() => const ShopState(selected: _shop);
}

class _Locale extends LocaleNotifier {
  @override
  Future<AppLocale> build() async => AppLocale.uz;
}

RatingOverview overview({bool premium = false}) => RatingOverview(
  me: RatingMe(
    shopId: 's1',
    name: 'Mening nonim',
    points: 12,
    isPremium: premium,
    rank: premium ? 4 : null,
    total: 5,
  ),
  leaders: [
    const RatingLeader(rank: 1, shopId: 'a', name: 'Oltin non', points: 64),
    const RatingLeader(rank: 2, shopId: 'b', name: 'Kumush tandir', points: 51),
    const RatingLeader(rank: 3, shopId: 'c', name: 'Bronza patir', points: 40),
    RatingLeader(
      rank: 4,
      shopId: premium ? 's1' : 'd',
      name: premium ? 'Mening nonim' : 'Somsa uyi',
      points: 12,
      isMe: premium,
    ),
    const RatingLeader(rank: 5, shopId: 'e', name: 'Lochira', points: 9),
  ],
  rules: const RatingRules(),
);

class _Rating extends RatingNotifier {
  _Rating(this.value);

  final RatingOverview value;

  @override
  Future<RatingOverview?> build() async => value;

  @override
  Future<void> refresh() async {}
}

class _Repo implements RatingRepository {
  _Repo(this.st);

  final RatingSettings st;

  @override
  Future<RatingSettings> settings(String shopId) async => st;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  RatingOverview? data,
  RatingRepository? repo,
  List<dynamic> extra = const [],
  ThemeData? theme,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 1100);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        shopProvider.overrideWith(_Shop.new),
        localeProvider.overrideWith(_Locale.new),
        ratingProvider.overrideWith(() => _Rating(data ?? overview())),
        if (repo != null) ratingRepositoryProvider.overrideWithValue(repo),
        ...extra.cast(),
      ],
      child: MaterialApp(theme: theme, home: home),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('leaders are ordered top to bottom with medals for top 3', (
    tester,
  ) async {
    await _pump(tester, const RatingScreen());

    expect(find.text('Reyting'), findsOneWidget);
    final ys = [
      'Oltin non',
      'Kumush tandir',
      'Bronza patir',
      'Somsa uyi',
      'Lochira',
    ].map((n) => tester.getTopLeft(find.text(n)).dy).toList();
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]));
    }
    // Tasdiqlanmagan — o'rni yo'q, qayerda bo'lishi aytiladi.
    expect(find.text('—'), findsOneWidget);
    expect(
      find.text("Hisobingiz tasdiqlansa, hozir 5-o'rinda bo'lardingiz"),
      findsOneWidget,
    );
  });

  testWidgets('listed shop sees points needed for the next place', (
    tester,
  ) async {
    await _pump(tester, const RatingScreen(), data: overview(premium: true));

    expect(find.text("3-o'ringa chiqish uchun yana 29 ball"), findsOneWidget);
    expect(find.text('siz'), findsOneWidget);
  });

  testWidgets('phone toggle without linked phone offers to link one', (
    tester,
  ) async {
    await _pump(
      tester,
      const RatingSettingsScreen(),
      repo: _Repo(const RatingSettings()),
    );

    expect(find.text('Telefon raqam ulanmagan'), findsOneWidget);
    await tester.tap(find.text("Telefon raqam ko'rinsin"));
    await tester.pumpAndSettle();
    expect(find.text('Raqam ulash'), findsOneWidget);
    expect(find.textContaining('email orqali'), findsOneWidget);
  });

  testWidgets('linked phone is shown and can be enabled', (tester) async {
    await _pump(
      tester,
      const RatingSettingsScreen(),
      repo: _Repo(const RatingSettings(phone: '+998901112233')),
    );

    expect(find.text('+998901112233'), findsOneWidget);
    await tester.tap(find.text("Telefon raqam ko'rinsin"));
    await tester.pumpAndSettle();
    expect(find.text('Raqam ulash'), findsNothing);
  });

  testWidgets('rules show points from the server', (tester) async {
    await _pump(tester, const RatingRulesScreen());

    expect(find.text('+30'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
  });

  testWidgets('award dialog counts up and explains every reason', (
    tester,
  ) async {
    await _pump(
      tester,
      const Scaffold(
        body: RatingAwardDialog(
          batch: RatingAwardBatch([
            RatingAward(
              id: '1',
              type: RatingAwardType.production,
              points: 1,
              ref: '2026-11-27',
            ),
            RatingAward(
              id: '2',
              type: RatingAwardType.setup,
              points: 3,
              ref: 'setup',
            ),
          ], 46),
        ),
      ),
    );

    expect(find.text('+4'), findsOneWidget);
    expect(find.text('Ball qo\'shildi!'), findsOneWidget);
    expect(find.text('Mahsulot chiqargan kun uchun'), findsOneWidget);
    expect(find.text('Sozlamalarni to\'liq sozlagani uchun'), findsOneWidget);
    expect(find.text('Jami: 46 ball'), findsOneWidget);
  });

  test('models parse server payloads', () {
    final o = RatingOverview.fromJson({
      'me': {
        'shop_id': 's1',
        'name': 'A',
        'points': 31,
        'rank': 2,
        'is_premium': true,
        'total': 7,
      },
      'leaders': [
        {
          'rank': 1,
          'shop_id': 'x',
          'name': 'X',
          'points': '40',
          'is_me': false,
        },
      ],
      'rules': {'premium': 30, 'production': 1, 'setup': 3},
    });
    expect(o.me.rank, 2);
    expect(o.leaders.single.points, 40);

    final b = RatingBusiness.fromJson({
      'shop_id': 'x',
      'name': 'X',
      'points': 40,
      'rank': 1,
      'phone': '+998901112233',
      'location': {'latitude': '41.31', 'longitude': 69.24, 'address': null},
      'products': [
        {'id': 'p', 'name': 'Non', 'image_url': null},
      ],
    });
    expect(b.location!.latitude, closeTo(41.31, 0.001));
    expect(b.products.single.name, 'Non');

    final a = RatingAward.fromJson({
      'id': '1',
      'type': 'production',
      'points': 1,
      'ref': '2026-11-27',
      'created_at': '2026-11-27T05:00:00Z',
    });
    expect(a.type, RatingAwardType.production);
  });
}
