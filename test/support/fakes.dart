import 'dart:typed_data';

import 'package:field_inspection/features/inspection/domain/reports.dart';

class MemoryReports implements ReportStore {
  final reports = <String, Report>{};
  final images = <String, Uint8List>{};
  bool broken = false;

  @override
  Future<List<Report>> all() async {
    if (broken) throw StateError('store is unavailable');
    return reports.values.toList();
  }

  @override
  Future<void> save(Report report, {Uint8List? photo}) async {
    reports[report.id] = report;
    if (photo != null) images[report.id] = photo;
  }

  @override
  Future<Uint8List?> photo(String id) async => images[id];

  @override
  Future<void> discard(String id) async {
    reports.remove(id);
    images.remove(id);
  }
}

class MemoryAccess implements AccessStore {
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String? key) async {
    this.key = key;
  }
}

class SamplePicker implements EvidencePicker {
  SamplePicker(this.bytes);
  final Uint8List bytes;
  RecoveredPhoto? pending;

  @override
  Future<void> clearRecovery() async {
    pending = null;
  }

  @override
  Future<Result<Uint8List?>> pick(String id, PhotoKind kind) async =>
      Success(bytes);

  @override
  Future<RecoveredPhoto?> recover() async => pending;
}
