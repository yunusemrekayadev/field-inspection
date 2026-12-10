import 'dart:io';

import 'package:field_inspection/core/preferences.dart';
import 'package:field_inspection/features/inspection/data/gateway.dart';
import 'package:field_inspection/features/inspection/presentation/inspection_app.dart';
import 'package:field_inspection/features/inspection/presentation/reports_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  final jpeg = File('backend/fixtures/evidence.jpg').readAsBytesSync();
  final store = MemoryReports();
  final gateway = DemoInspectionGateway();
  InspectionApp demo() => InspectionApp(
    preferences: const Preferences(null),
    createReports: () => ReportsCubit(
      store,
      MemoryAccess(),
      gateway,
      SamplePicker(jpeg),
      onDemoConnection: (online) => gateway.online = online,
    ),
  );

  Finder id(String name) => find.byKey(ValueKey(name));
  Future<void> press(WidgetTester tester, Finder target) async {
    if (target.hitTestable().evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        target,
        165,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.tap(target.hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets(
    'changes language and dark or light theme and shows the empty queue',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(500, 830);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(demo());
      await tester.pumpAndSettle();
      expect(find.text('Site reports'), findsOneWidget);
      await press(tester, id('nav-/settings'));
      await press(tester, find.text('System'));
      await press(tester, find.text('Dark').last);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await press(tester, find.text('English'));
      await press(tester, find.text('Türkçe').last);
      expect(find.text('Saha Denetimi'), findsOneWidget);
      await press(tester, find.text('Koyu'));
      await press(tester, find.text('Açık').last);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
      await press(tester, id('nav-/queue'));
      expect(find.text('Gönderilmeyi bekleyen rapor yok.'), findsOneWidget);
    },
  );

  testWidgets(
    'validates a draft, attaches a sample and reveals a receipt after sync',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(500, 830);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(demo());
      await tester.pumpAndSettle();
      await press(tester, id('new-report'));
      await press(tester, id('enqueue'));
      expect(
        find.text(
          'Enter a site, an observation, and one photo before sending.',
        ),
        findsOneWidget,
      );
      await press(tester, id('sample'));
      await tester.pumpAndSettle();
      await press(tester, id('save'));
      expect(find.text('Draft saved on this device.'), findsOneWidget);
      await press(tester, id('enqueue'));
      expect(find.text('Pump room · West wing'), findsOneWidget);
      await press(tester, id('send-queue'));
      expect(find.text('No reports waiting to be sent.'), findsOneWidget);
      await press(tester, id('nav-/'));
      await press(tester, find.text('Pump room · West wing'));
      expect(id('evidence-image'), findsOneWidget);
      await tester.scrollUntilVisible(
        id('receipt'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Submission receipt'), findsOneWidget);
    },
  );

  testWidgets('displays a localized configuration error', (tester) async {
    await tester.pumpWidget(
      const InspectionApp(preferences: Preferences(null, language: 'tr')),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Denetim bağlantısı veya şifreli depolama başlatılamadı.'),
      findsOneWidget,
    );
  });
}
