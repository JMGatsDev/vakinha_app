import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vakinha_app/pages/splash/splash_page.dart';

void main() {
  Future<void> pumpSplash(
      WidgetTester tester, Map<String, String> session) async {
    FlutterSecureStorage.setMockInitialValues(session);
    await tester.pumpWidget(MaterialApp(routes: {
      '/': (_) => const SplashPage(),
      '/home': (_) => const Text('home'),
    }));
    await tester.pumpAndSettle();
  }

  testWidgets('com sessão salva vai direto para a home', (tester) async {
    await pumpSplash(tester, {'accessToken': 'access'});

    expect(find.text('home'), findsOneWidget);
    expect(find.text('Ver cardápio'), findsNothing);
  });

  testWidgets('sem sessão continua na splash', (tester) async {
    await pumpSplash(tester, {});

    expect(find.text('Ver cardápio'), findsOneWidget);
  });
}
