import 'package:isar_community/isar.dart';

part 'rows.g.dart';

@collection
class DraftRow {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String reportId;

  late String encrypted;
}

@collection
class EvidenceRow {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String reportId;

  late String encrypted;
}
