import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:isar_community/isar.dart';

import '../domain/reports.dart';
import 'rows.dart';

class ReportCipher {
  ReportCipher(this.key);
  final SecretKey key;
  static final algorithm = AesGcm.with256bits();

  Future<String> encrypt(List<int> bytes, String context) async => base64Encode(
    (await algorithm.encrypt(
      bytes,
      secretKey: key,
      aad: utf8.encode(context),
    )).concatenation(),
  );

  Future<Uint8List> decrypt(String value, String context) async =>
      Uint8List.fromList(
        await algorithm.decrypt(
          SecretBox.fromConcatenation(
            base64Decode(value),
            nonceLength: 12,
            macLength: 16,
          ),
          secretKey: key,
          aad: utf8.encode(context),
        ),
      );
}

class IsarReportStore implements ReportStore {
  IsarReportStore(this.isar, this.cipher);
  final Isar isar;
  final ReportCipher cipher;

  Future<void> close() async {
    await isar.close();
  }

  @override
  Future<List<Report>> all() async {
    final rows = await isar.draftRows.where().findAll();
    final reports = await Future.wait(
      rows.map(
        (row) async => Report.fromJson(
          object(
            jsonDecode(
              utf8.decode(
                await cipher.decrypt(
                  row.encrypted,
                  'report-v1:${row.reportId}',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return reports..sort((a, b) => b.observedAt.compareTo(a.observedAt));
  }

  @override
  Future<Uint8List?> photo(String id) async {
    final row = await isar.evidenceRows.getByReportId(id);
    return row == null ? null : cipher.decrypt(row.encrypted, 'photo-v1:$id');
  }

  @override
  Future<void> save(Report report, {Uint8List? photo}) async {
    final id = report.id;
    final metadata = await cipher.encrypt(
      utf8.encode(jsonEncode(report.toJson())),
      'report-v1:$id',
    );
    final evidence = photo == null
        ? null
        : await cipher.encrypt(photo, 'photo-v1:$id');
    await isar.writeTxn(() async {
      if (evidence != null) {
        await isar.evidenceRows.putByReportId(
          EvidenceRow()
            ..reportId = id
            ..encrypted = evidence,
        );
      }
      await isar.draftRows.putByReportId(
        DraftRow()
          ..reportId = id
          ..encrypted = metadata,
      );
    });
  }

  @override
  Future<void> discard(String id) => isar.writeTxn(() async {
    await isar.evidenceRows.deleteByReportId(id);
    await isar.draftRows.deleteByReportId(id);
  });
}

class SecureAccessStore implements AccessStore {
  SecureAccessStore(this.storage, this.scope);
  final FlutterSecureStorage storage;
  final String scope;

  @override
  Future<String?> read() => storage.read(key: '$scope.team');

  @override
  Future<void> write(String? key) =>
      storage.write(key: '$scope.team', value: key);

  Future<ReportCipher> cipher() async {
    final current = await storage.read(key: '$scope.vault');
    if (current != null) return ReportCipher(SecretKey(base64Decode(current)));
    final key = await ReportCipher.algorithm.newSecretKey();
    await storage.write(
      key: '$scope.vault',
      value: base64Encode(await key.extractBytes()),
    );
    return ReportCipher(key);
  }
}
