import 'dart:typed_data';

import 'package:field_inspection/core/preferences.dart';
import 'package:field_inspection/core/services.dart';
import 'package:field_inspection/features/inspection/data/evidence_picker.dart';
import 'package:field_inspection/features/inspection/domain/reports.dart';
import 'package:field_inspection/features/inspection/presentation/inspection_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:integration_test/integration_test.dart';

class FixturePicker implements EvidencePicker {
  @override
  Future<Result<Uint8List?>> pick(String id, PhotoKind kind) async =>
      Success(await DeviceEvidencePicker.sample());

  @override
  Future<RecoveredPhoto?> recover() async => null;

  @override
  Future<void> clearRecovery() async {}
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const live = String.fromEnvironment('INSPECTION_BACKEND') == 'aws';
  const teamKey = String.fromEnvironment('INSPECTION_TEST_KEY');
  Finder id(String key) => find.byKey(ValueKey(key));

  Future<void> waitFor(WidgetTester tester, Finder target) async {
    for (var attempt = 0; attempt < 160; attempt++) {
      if (target.evaluate().isNotEmpty) return;
      final error = find.byType(SnackBar).evaluate().firstOrNull?.widget;
      if (error case SnackBar(content: Text(data: final String message))) {
        fail('The app showed: $message');
      }
      await tester.pump(const Duration(milliseconds: 125));
    }
    expect(target, findsOneWidget);
  }

  Future<void> tap(
    WidgetTester tester,
    Finder target, {
    bool scroll = false,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final visible = target.hitTestable();
    if (scroll) {
      final scrollable = find.byType(Scrollable).first;
      for (
        var attempt = 0;
        attempt < 18 && visible.evaluate().isEmpty;
        attempt++
      ) {
        await tester.drag(scrollable, const Offset(0, -120));
        await tester.pumpAndSettle();
      }
    }
    expect(visible, findsOneWidget);
    await tester.tap(visible);
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 50),
    );
  }

  testWidgets(
    'reopens the encrypted Isar queue and uploads the evidence once',
    (tester) async {
      final scope = newReportId();
      Future<GetIt> open() async => buildServices(
        workspace: scope,
        picker: live ? FixturePicker() : null,
      );
      var services = await open();
      addTearDown(() => services.reset());
      Future<void> show() async {
        await tester.pumpWidget(
          InspectionApp(
            preferences: const Preferences(null),
            createReports: services.call,
          ),
        );
        await tester.pumpAndSettle();
      }

      await show();
      if (live) {
        expect(teamKey, hasLength(64));
        await tap(tester, id('nav-/settings'));
        await tester.enterText(id('team-key'), teamKey);
        await tap(tester, id('connect'));
        await waitFor(tester, find.text('Connected'));
        await tap(tester, id('nav-/'));
      }
      await tap(tester, id('new-report'));
      await tester.enterText(id('site'), 'North valve gallery');
      await tester.enterText(
        id('notes'),
        'Isolation valve flange shows surface corrosion.',
      );
      await tap(tester, id(live ? 'gallery' : 'sample'), scroll: true);
      await tap(tester, id('enqueue'), scroll: true);
      expect(find.text('North valve gallery'), findsOneWidget);

      if (!live) {
        await tap(tester, id('nav-/settings'));
        await tap(tester, id('demo-offline'));
        await tap(tester, id('nav-/queue'));
        await tap(tester, id('send-queue'));
        expect(find.text('North valve gallery'), findsOneWidget);
        expect(
          find.text(
            'Could not reach the submission service. The report stays in the queue.',
          ),
          findsWidgets,
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await services.reset();
      services = await open();
      await show();

      await tap(tester, id('nav-/queue'));
      expect(find.text('North valve gallery'), findsOneWidget);
      await tap(tester, id('send-queue'));
      await waitFor(tester, find.text('No reports waiting to be sent.'));
      await tap(tester, id('nav-/'));
      expect(find.text('Submitted'), findsOneWidget);
      await tap(tester, find.text('North valve gallery'));
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        id('receipt'),
        130,
        scrollable: scrollable,
      );
      expect(find.text('Submission receipt'), findsOneWidget);
      final saved = (await services<ReportStore>().all()).single;
      expect(saved.receipt?.id, saved.id);
      expect(await services<ReportStore>().photo(saved.id), isNotEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
