import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:field_inspection/features/inspection/data/evidence_picker.dart';
import 'package:field_inspection/features/inspection/data/gateway.dart';
import 'package:field_inspection/features/inspection/data/local_store.dart';
import 'package:field_inspection/features/inspection/domain/reports.dart';
import 'package:field_inspection/features/inspection/presentation/reports_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as image;

import 'support/fakes.dart';

void main() {
  final jpeg = File('backend/fixtures/evidence.jpg').readAsBytesSync();
  final now = DateTime.utc(2026, 12, 10);
  final key = 'a' * 64;

  test(
    'authenticated encryption binds each ciphertext to its record and purpose',
    () async {
      final cipher = ReportCipher(SecretKey(List.filled(32, 7)));
      final first = await cipher.encrypt(jpeg, 'photo-v1:a');
      final second = await cipher.encrypt(jpeg, 'photo-v1:a');
      expect(first, isNot(second));
      expect(await cipher.decrypt(first, 'photo-v1:a'), jpeg);
      await expectLater(
        cipher.decrypt(first, 'photo-v1:b'),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
      final changed = base64Decode(first)..[16] ^= 1;
      await expectLater(
        cipher.decrypt(base64Encode(changed), 'photo-v1:a'),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test('image normalization resizes limits and writes JPEG', () {
    final encoded = image.encodePng(image.Image(width: 1460, height: 18));
    final jpeg = normalizePhoto(encoded)!;
    expect(image.decodeJpg(jpeg)?.width, 1280);
    expect(jpeg.length, lessThanOrEqualTo(maxEvidenceBytes));
    expect(normalizePhoto(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('retains the original queued report across restart and retry', () async {
    final store = MemoryReports();
    final access = MemoryAccess();
    final gateway = DemoInspectionGateway();
    final picker = SamplePicker(jpeg);
    var cubit = ReportsCubit(
      store,
      access,
      gateway,
      picker,
      onDemoConnection: (online) => gateway.online = online,
    );
    await cubit.start();
    final draft = (await cubit.createDraft() as Success<Report>).value;
    expect(await cubit.enqueue(draft), isA<Failure<Report>>());
    final updated = draft.revise(
      site: ' Valve Room ',
      notes: 'Inspect flange.',
    );
    await cubit.saveDraft(updated);
    final complete = (await cubit.attach(
      updated,
      PhotoKind.gallery,
    ) as Success<Report>).value;
    expect(await cubit.photo(draft.id), jpeg);
    await cubit.enqueue(complete);
    expect(await cubit.discard(draft.id), isA<Failure<void>>());
    cubit.setDemoOnline(false);
    expect(
      (await cubit.sync() as Failure<void>).issue,
      InspectionIssue.unavailable,
    );
    expect(store.reports[draft.id]?.issue, InspectionIssue.unavailable);
    expect(cubit.state.queued.single.id, draft.id);
    await cubit.close();

    cubit = ReportsCubit(
      store,
      access,
      gateway,
      picker,
      onDemoConnection: (online) => gateway.online = online,
    );
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.queued.single.id, draft.id);
    cubit.setDemoOnline(true);
    expect(await cubit.sync(), isA<Success<void>>());
    expect(cubit.state.queued, isEmpty);
    final saved = cubit.state.report(draft.id)!;
    expect(saved.status, ReportStatus.submitted);
    expect(Report.fromJson(saved.toJson()).receipt?.id, draft.id);
    expect(saved.request()['site'], 'Valve Room');
    expect(saved.issue, isNull);
  });

  test(
    'recovers a pending picker result and discards both draft and photo',
    () async {
      final store = MemoryReports();
      final picker = SamplePicker(jpeg)..pending = (id: 'local', bytes: jpeg);
      await store.save(Report(id: 'local', observedAt: now));
      final cubit = ReportsCubit(
        store,
        MemoryAccess(),
        DemoInspectionGateway(),
        picker,
      );
      addTearDown(cubit.close);
      await cubit.start();
      expect(cubit.state.report('local')?.evidence?.bytes, jpeg.length);
      expect(picker.pending, isNull);
      expect(await cubit.discard('local'), isA<Success<void>>());
      expect(await cubit.photo('local'), isNull);
      expect(cubit.state.reports, isEmpty);
    },
  );

  final endpoint = Uri.parse('https://inspection.example/');
  const upload = 'https://bucket.example/one.jpg?signature=fixture';

  test(
    'submits signed headers without leaking the team key to the bucket',
    () async {
      final evidence = Evidence(
        jpeg.length,
        base64Encode((await Sha256().hash(jpeg)).bytes),
      );
      final signed = {
        'content-type': 'image/jpeg',
        'content-length': '${jpeg.length}',
        'if-none-match': '*',
        'x-amz-checksum-sha256': evidence.sha256,
      };
      final report = Report(
        id: 'sample',
        observedAt: now,
        evidence: evidence,
        site: 'Valve room',
        notes: 'Corrosion',
      );
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add(request.url.path);
        expect(request.followRedirects, isFalse);
        if (request.method == 'PUT') {
          expect(request.url.toString(), upload);
          expect(request.headers['authorization'], isNull);
          expect(request.bodyBytes, jpeg);
          signed.forEach((name, value) => expect(request.headers[name], value));
          return http.Response('', 412);
        }
        expect(request.headers['authorization'], 'Bearer $key');
        final doc = switch (request.url.path) {
          '/v1/session' => {'ok': true},
          '/v1/prepare' => {
            'stage': 'upload',
            'url': upload,
            'headers': signed,
          },
          '/v1/complete' => {'receipt': Receipt(report.id, now).toJson()},
          _ => throw StateError('Unexpected route'),
        };
        return http.Response(jsonEncode(doc), 200);
      });
      final gateway = RestInspectionGateway(
        client,
        endpoint,
        allowLocal: false,
      );
      expect(await gateway.connect(key), isA<Success<void>>());
      final receipt =
          await gateway.submit(report, jpeg, key) as Success<Receipt>;
      expect(receipt.value.id, report.id);
      expect(requests, [
        '/v1/session',
        '/v1/prepare',
        '/one.jpg',
        '/v1/complete',
      ]);
    },
  );

  test(
    'rejects an untrusted upload origin and preserves typed network errors',
    () async {
      final report = Report(
        id: 'sample',
        observedAt: now,
        evidence: Evidence(jpeg.length, 'checksum'),
      );
      final denied = RestInspectionGateway(
        MockClient((_) async => http.Response('{}', 401)),
        endpoint,
        allowLocal: false,
      );
      expect(
        (await denied.connect(key) as Failure<void>).issue,
        InspectionIssue.unauthorized,
      );
      expect(
        (await denied.submit(report, jpeg, null) as Failure<Receipt>).issue,
        InspectionIssue.unauthorized,
      );
      final unsafe = RestInspectionGateway(
        MockClient((request) async {
          expect(request.method, 'POST');
          return http.Response(
            '{"stage":"upload","url":"http://other.example/x"}',
            200,
          );
        }),
        endpoint,
        allowLocal: false,
      );
      expect(
        (await unsafe.submit(report, jpeg, key) as Failure<Receipt>).issue,
        InspectionIssue.unavailable,
      );
      expect(
        allowedEndpoint(Uri.parse('http://10.0.2.2:8080/'), allowLocal: true),
        isTrue,
      );
      expect(
        allowedEndpoint(
          Uri.parse('https://user@storage.example/'),
          allowLocal: false,
        ),
        isFalse,
      );
    },
  );
}
