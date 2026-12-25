import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mototrack/core/theme/app_theme.dart';
import 'package:mototrack/features/auth/auth_screen.dart';
import 'package:mototrack/main_navigation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  testWidgets('AuthScreen bisa render dan berpindah ke mode Register', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool loggedIn = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: AuthScreen(onAuthSuccess: () => loggedIn = true),
      ),
    );

    expect(find.text('MotoTrack'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    await tester.ensureVisible(find.textContaining('Daftar sekarang'));
    await tester.tap(find.textContaining('Daftar sekarang'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Buat Akun'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);

    await tester.ensureVisible(find.text('Daftar dengan Google'));
    await tester.tap(find.text('Daftar dengan Google'));
    await tester.pump();
    expect(loggedIn, isTrue);
  });

  testWidgets('MainNavigation menampilkan 4 tab dan bisa berpindah tab', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const MainNavigation(),
      ),
    );

    expect(find.text('Track'), findsOneWidget);
    expect(find.text('Peta'), findsOneWidget);
    expect(find.text('Garasi'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);

   await tester.tap(find.text('Garasi'));
    // Tunggu sampai GarageScreen selesai load SQLite (maks 5 detik)
    for (int i = 0; i < 20; i++) {
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 250));
      });
      await tester.pump();
      if (find.text('Garasi Motor').evaluate().isNotEmpty) break;
    }
    expect(find.text('Garasi Motor'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    for (int i = 0; i < 20; i++) {
      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 250));
      });
      await tester.pump();
      if (find.text('Daftar Perjalanan').evaluate().isNotEmpty) break;
    }
    expect(find.text('Daftar Perjalanan'), findsOneWidget);
});
}