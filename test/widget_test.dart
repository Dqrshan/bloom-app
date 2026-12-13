import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/app.dart';
import 'package:bloom/services/database_service.dart';
import 'package:bloom/services/sync_service.dart';

void main() {
  late String testDbPath;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'bloom_device_id': 'testdevice123',
      'bloom_pairing_code': 'K8Y4B2',
      'bloom_server_url': 'ws://localhost:3000',
      // The tab assertions below run against the app shell, so the first-run
      // tour must already be behind us.
      'bloom_has_launched': true,
    });
    testDbPath =
        '${Directory.systemTemp.path}/test_bloom_widget_${DateTime.now().microsecondsSinceEpoch}.json';
    DatabaseService.setCustomPath(testDbPath);
  });

  tearDown(() async {
    SyncService().disconnect();
    final file = File(testDbPath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  testWidgets(
    'Light dashboard adapts to phone and desktop under dark system settings',
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(360, 800);
      await tester.pumpWidget(const BloomApp());
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('Daily Note'))).brightness,
        Brightness.light,
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Daily check-in'), findsOneWidget);
      tester.view.physicalSize = const Size(1024, 800);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byTooltip('Next month'), findsOneWidget);
    },
  );

  testWidgets('App renders clean tabs and navigates smoothly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BloomApp());
    await tester.pumpAndSettle();

    // Verify Home tab has clean time greeting and log period button
    expect(find.text('Log Period'), findsOneWidget);
    expect(find.text('Daily Note'), findsOneWidget);

    // Tap Calendar tab
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Calendar'), findsWidgets);
    expect(find.text('Fertile'), findsOneWidget);
    expect(find.text('Period'), findsWidgets);

    // Tap Notes tab
    await tester.tap(find.byIcon(Icons.edit_note_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Daily Notes'), findsOneWidget);

    // Tap Sync tab
    await tester.tap(find.byIcon(Icons.sync_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Partner Sync'), findsOneWidget);
    expect(find.text('My Pairing Code'), findsOneWidget);

    // Tap Settings tab
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('DATA MANAGEMENT'), findsOneWidget);
    expect(find.text('Export PDF Health Report'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('PRIVACY & SECURITY'), findsOneWidget);

    // Clean up active connections and timers
    SyncService().disconnect();
    await tester.pumpAndSettle();
  });
}
