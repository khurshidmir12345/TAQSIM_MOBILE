import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:taqseem/core/api/api_client.dart';
import 'package:taqseem/core/l10n/app_locale.dart';
import 'package:taqseem/core/models/system_link_model.dart';
import 'package:taqseem/core/providers/system_link_provider.dart';
import 'package:taqseem/features/auth/data/auth_repository.dart';
import 'package:taqseem/features/auth/domain/models/user_model.dart';
import 'package:taqseem/features/auth/domain/providers/auth_provider.dart';
import 'package:taqseem/features/auth/presentation/screens/login_screen.dart';

/// Server o'rnida: raqam holati va chaqiruvlar yoziladi.
class _FakeRepo extends AuthRepository {
  _FakeRepo({required this.exists, required this.hasPassword})
    : super(ApiClient(), const FlutterSecureStorage());

  final bool exists;
  final bool hasPassword;
  final calls = <String>[];

  static const _user = UserModel(id: 'u1', phone: '+998901234567');

  @override
  Future<({bool exists, bool hasPassword})> checkPhone(String phone) async {
    calls.add('check:$phone');
    return (exists: exists, hasPassword: hasPassword);
  }

  @override
  Future<SendCodeResult> sendCode(String phone) async {
    calls.add('send:$phone');
    return const SendCodeResult(phoneExists: false, expiresIn: 120);
  }

  @override
  Future<({UserModel user, String token, bool isNew})> verifyCode({
    required String phone,
    required String code,
  }) async {
    calls.add('verify:$code');
    return (user: _user, token: 't', isNew: !exists);
  }

  @override
  Future<({UserModel user, String token})> login({
    required String phone,
    required String password,
  }) async {
    calls.add('login:$password');
    return (user: _user, token: 't');
  }
}

class _NoShops extends ShopNotifier {
  @override
  ShopState build() => const ShopState();

  @override
  Future<void> loadShops() async {
    state = const ShopState(loadedOnce: true);
  }
}

class _NoLinks extends SystemLinksNotifier {
  @override
  Future<List<SystemLinkModel>> build() async => const [];
}

class _Uz extends LocaleNotifier {
  @override
  Future<AppLocale> build() async => AppLocale.uz;
}

void main() {
  late ProviderContainer container;

  Future<_FakeRepo> pump(
    WidgetTester tester, {
    required bool exists,
    required bool hasPassword,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final repo = _FakeRepo(exists: exists, hasPassword: hasPassword);
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(
          path: '/shop-select',
          builder: (_, _) => const Text('SHOP-SELECT'),
        ),
        GoRoute(
          path: '/shop-create',
          builder: (_, _) => const Text('SHOP-CREATE'),
        ),
        GoRoute(path: '/shell', builder: (_, _) => const Text('SHELL')),
      ],
    );

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        shopProvider.overrideWith(_NoShops.new),
        systemLinksProvider.overrideWith(_NoLinks.new),
        localeProvider.overrideWith(_Uz.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    return repo;
  }

  Future<void> enterPhone(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, '901234567');
    await tester.pump();
    await tester.tap(find.text('Davom etish'));
    await tester.pumpAndSettle();
  }

  testWidgets('yangi raqam: SMS kod → darhol kirish → parol ixtiyoriy', (
    tester,
  ) async {
    final repo = await pump(tester, exists: false, hasPassword: false);

    // Tugma raqam to'liq bo'lmaguncha o'chiq.
    await tester.enterText(find.byType(TextFormField).first, '90123');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Davom etish'),
          )
          .onPressed,
      isNull,
    );

    await enterPhone(tester);
    expect(repo.calls, ['check:+998901234567', 'send:+998901234567']);
    expect(find.text('SMS kodni kiriting'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pumpAndSettle();
    expect(repo.calls.last, 'verify:1234');

    // Kod tasdiqlandi — ixtiyoriy parol qadami.
    expect(find.text('Keyinroq'), findsOneWidget);
    expect(
      container.read(authProvider).status,
      isNot(AuthStatus.authenticated),
    );

    await tester.tap(find.text('Keyinroq'));
    await tester.pumpAndSettle();
    expect(container.read(authProvider).status, AuthStatus.authenticated);
    // Biznesi yo'q yangi foydalanuvchi — darhol biznes yaratishga.
    expect(find.text('SHOP-CREATE'), findsOneWidget);
  });

  testWidgets('paroli bor raqam: parol so\'raladi, SMS yuborilmaydi', (
    tester,
  ) async {
    final repo = await pump(tester, exists: true, hasPassword: true);

    await enterPhone(tester);
    expect(repo.calls, ['check:+998901234567']);
    expect(find.text('Parolingizni kiriting'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'parol123');
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Kirish'));
    await tester.pumpAndSettle();

    expect(repo.calls.last, 'login:parol123');
    expect(find.text('SHOP-CREATE'), findsOneWidget);
  });

  testWidgets('parolni unutgan: kod bilan kirish havolasi', (tester) async {
    final repo = await pump(tester, exists: true, hasPassword: true);

    await enterPhone(tester);
    await tester.tap(find.textContaining('SMS kod bilan kiring'));
    await tester.pumpAndSettle();

    expect(repo.calls.last, 'send:+998901234567');
    expect(find.text('SMS kodni kiriting'), findsOneWidget);
  });

  testWidgets('parol 8 belgidan kam bo\'lsa saqlab bo\'lmaydi', (tester) async {
    await pump(tester, exists: false, hasPassword: false);
    await enterPhone(tester);
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '1234567');
    await tester.enterText(fields.at(1), '1234567');
    await tester.pump();
    expect(find.text('Kamida 8 belgi'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Saqlash'),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(fields.at(0), '12345678');
    await tester.enterText(fields.at(1), '12345678');
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Saqlash'),
          )
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('paroli yo\'q eski raqam ham SMS kod bilan kiradi', (
    tester,
  ) async {
    final repo = await pump(tester, exists: true, hasPassword: false);

    await enterPhone(tester);
    expect(repo.calls, ['check:+998901234567', 'send:+998901234567']);
  });
}
