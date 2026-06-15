import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lezzet_duraklari_flutter/main.dart';

void main() {
  testWidgets('Lezzet Durakları mobil kabuğu yüklenir', (tester) async {
    await tester.pumpWidget(const LezzetDuraklariApp());
    await tester.pump();

    expect(find.text('Lezzeti Keşfet, Rotanı Kur'), findsOneWidget);
    expect(find.text('Lezzet Durakları Keşif Rehberi'), findsOneWidget);
    expect(find.text('Yakınındaki Lezzetler'), findsOneWidget);
  });

  testWidgets('başarılı giriş dialogu kapatır', (tester) async {
    var loginCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showProfileAuthDialog(
              context: context,
              busy: false,
              error: null,
              onLogin: (username, password) async {
                loginCalled = username == 'cihangir' && password == '123456';
              },
              onRegister:
                  ({
                    required username,
                    required email,
                    required password,
                  }) async => 'ok',
              onForgotPassword: ({required emailOrUsername}) async => 'ok',
            ),
            child: const Text('Giriş dialogunu aç'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Giriş dialogunu aç'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'cihangir');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Giriş Yap'));
    await tester.pumpAndSettle();

    expect(loginCalled, isTrue);
    expect(find.text('Gerçek Hesap Girişi'), findsNothing);
  });

  testWidgets('başarısız giriş hatasını dialogda gösterir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showProfileAuthDialog(
              context: context,
              busy: false,
              error: null,
              onLogin: (_, _) async => throw const ApiException('Hatalı giriş'),
              onRegister:
                  ({
                    required username,
                    required email,
                    required password,
                  }) async => 'ok',
              onForgotPassword: ({required emailOrUsername}) async => 'ok',
            ),
            child: const Text('Giriş dialogunu aç'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Giriş dialogunu aç'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'cihangir');
    await tester.enterText(find.byType(TextFormField).at(1), 'yanlis');
    await tester.tap(find.text('Giriş Yap'));
    await tester.pump();

    expect(find.text('Hatalı giriş'), findsOneWidget);
  });

  testWidgets('glass mekan kartı fotoğrafsız durumda güvenli çizilir', (
    tester,
  ) async {
    final place = Place(
      id: 1,
      name: 'Uzun İsimli Deneme Mekanı',
      category: 'Kebap',
      address: 'Kahramanmaraş merkezde uzun bir deneme adresi',
      description: '',
      imageUrl: '',
      rating: 0,
      workingHours: '',
      isOpen: false,
      phone: '',
      website: '',
      reviewCount: 0,
      mapsUrl: '',
      latitude: 37.5753,
      longitude: 36.9228,
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: PremiumPlaceCard(
              place: place,
              isFavorite: false,
              onFavorite: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yeni'), findsOneWidget);
    expect(find.text('Çalışma saati bilinmiyor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profil sayfası dar ekranda glass tasarımla güvenli çizilir', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ProfilePage(
            places: const [],
            user: null,
            authError: null,
            authBusy: false,
            favoritesCount: 0,
            favoritePlaces: const [],
            reviews: const [],
            onLogin: (_, _) async {},
            onRegister:
                ({
                  required username,
                  required email,
                  required password,
                }) async => 'ok',
            onForgotPassword: ({required emailOrUsername}) async => 'ok',
            onLogout: () {},
            onPlacesChanged: () {},
            themeMode: ThemeMode.system,
            onThemeModeChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Henüz puanlanmadı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
