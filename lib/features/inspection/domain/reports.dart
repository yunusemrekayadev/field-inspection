import 'dart:math';
import 'dart:typed_data';

const maxEvidenceBytes = 1200000;

enum Category { maintenance, safety, quality }

enum Severity { low, medium, high }

enum ReportStatus { draft, queued, submitted }

enum InspectionIssue {
  invalid,
  invalidPhoto,
  unavailable,
  unauthorized,
  expired,
  conflict,
  storage,
}

enum PhotoKind { gallery, camera, sample }

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.issue);
  final InspectionIssue issue;
}

Map<String, Object?> object(Object? json) {
  if (json is Map<String, Object?>) return json;
  throw const FormatException('Expected object');
}

T field<T>(Map<String, Object?> json, String name) {
  if (json[name] case final T value) return value;
  throw FormatException('Invalid field: $name');
}

T enumValue<T extends Enum>(List<T> values, Object? name) =>
    values.where((item) => item.name == name).firstOrNull ??
    (throw const FormatException('Invalid enum'));

String newReportId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

bool validTeamKey(String key) => RegExp(r'^[a-f0-9]{64}$').hasMatch(key);

class Evidence {
  const Evidence(this.bytes, this.sha256);
  factory Evidence.fromJson(Map<String, Object?> json) =>
      Evidence(field(json, 'bytes'), field(json, 'sha256'));
  final int bytes;
  final String sha256;
  Map<String, Object> toJson() => {'bytes': bytes, 'sha256': sha256};
}

class Receipt {
  const Receipt(this.id, this.submittedAt);
  factory Receipt.fromJson(Map<String, Object?> json) => Receipt(
    field(json, 'id'),
    DateTime.parse(field(json, 'submittedAt')).toUtc(),
  );
  final String id;
  final DateTime submittedAt;
  Map<String, Object> toJson() => {
    'id': id,
    'submittedAt': submittedAt.toIso8601String(),
  };
}

class Report {
  const Report({
    required this.id,
    required this.observedAt,
    this.site = '',
    this.notes = '',
    this.category = Category.maintenance,
    this.severity = Severity.medium,
    this.status = ReportStatus.draft,
    this.evidence,
    this.receipt,
    this.issue,
  });

  factory Report.fromJson(Map<String, Object?> json) {
    final evidence = json['photo'];
    final receipt = json['receipt'];
    final issue = json['issue'];
    return Report(
      id: field(json, 'id'),
      observedAt: DateTime.parse(field(json, 'observedAt')).toUtc(),
      site: field(json, 'site'),
      notes: field(json, 'notes'),
      category: enumValue(Category.values, json['category']),
      severity: enumValue(Severity.values, json['severity']),
      status: enumValue(ReportStatus.values, json['status']),
      evidence: evidence == null ? null : Evidence.fromJson(object(evidence)),
      receipt: receipt == null ? null : Receipt.fromJson(object(receipt)),
      issue: issue == null ? null : enumValue(InspectionIssue.values, issue),
    );
  }
  final String id;
  final DateTime observedAt;
  final String site;
  final String notes;
  final Category category;
  final Severity severity;
  final ReportStatus status;
  final Evidence? evidence;
  final Receipt? receipt;
  final InspectionIssue? issue;

  bool get ready =>
      site.trim().isNotEmpty &&
      site.trim().length <= 80 &&
      notes.trim().isNotEmpty &&
      notes.trim().length <= 1500 &&
      evidence != null;

  Report revise({
    String? site,
    String? notes,
    Category? category,
    Severity? severity,
    Evidence? evidence,
    ReportStatus? status,
    Receipt? receipt,
    InspectionIssue? issue,
  }) => Report(
    id: id,
    observedAt: observedAt,
    site: site ?? this.site,
    notes: notes ?? this.notes,
    category: category ?? this.category,
    severity: severity ?? this.severity,
    evidence: evidence ?? this.evidence,
    status: status ?? this.status,
    receipt: receipt ?? this.receipt,
    issue: issue,
  );

  Map<String, Object?> request() => {
    'id': id,
    'site': site.trim(),
    'notes': notes.trim(),
    'category': category.name,
    'severity': severity.name,
    'observedAt': observedAt.toUtc().toIso8601String(),
    'photo': evidence?.toJson(),
  };

  Map<String, Object?> toJson() => {
    ...request(),
    'site': site,
    'notes': notes,
    'status': status.name,
    'receipt': receipt?.toJson(),
    'issue': issue?.name,
  };
}

abstract interface class ReportStore {
  Future<List<Report>> all();
  Future<void> save(Report report, {Uint8List? photo});
  Future<Uint8List?> photo(String id);
  Future<void> discard(String id);
}

abstract interface class AccessStore {
  Future<String?> read();
  Future<void> write(String? key);
}

abstract interface class InspectionGateway {
  bool get demo;
  Future<Result<void>> connect(String key);
  Future<Result<Receipt>> submit(Report report, Uint8List photo, String? key);
}

typedef RecoveredPhoto = ({String id, Uint8List bytes});

abstract interface class EvidencePicker {
  Future<Result<Uint8List?>> pick(String id, PhotoKind kind);
  Future<RecoveredPhoto?> recover();
  Future<void> clearRecovery();
}
