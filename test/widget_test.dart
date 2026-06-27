import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:doni/data/repositories/app_repository.dart';
import 'package:doni/main.dart';
import 'package:doni/state/app_state.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Client home screen loads', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppState(AppRepository());
    await appState.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const FasoTuumaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Artisans proches'), findsOneWidget);
    expect(find.text('Garage Abdou'), findsOneWidget);
    expect(find.text('Ajouter mon commerce'), findsNothing);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Ajouter mon commerce'), findsOneWidget);
  });

  testWidgets('Navigate to artisan dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppState(AppRepository());
    await appState.init();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: const FasoTuumaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Ajouter mon commerce'));
    await tester.tap(find.text('Ajouter mon commerce'));
    await tester.pumpAndSettle();

    expect(find.text('Tableau de bord artisan'), findsOneWidget);
    expect(find.text('Bonjour Abdou'), findsOneWidget);
    expect(find.text('Ajouter un commerce'), findsOneWidget);
    expect(find.text('Mes commerces'), findsWidgets);
    expect(find.text('Avis récents'), findsOneWidget);
  });
}
