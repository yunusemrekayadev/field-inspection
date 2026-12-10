// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rows.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetDraftRowCollection on Isar {
  IsarCollection<DraftRow> get draftRows => this.collection();
}

const DraftRowSchema = CollectionSchema(
  name: r'DraftRow',
  id: -4933972288631196586,
  properties: {
    r'encrypted': PropertySchema(
      id: 0,
      name: r'encrypted',
      type: IsarType.string,
    ),
    r'reportId': PropertySchema(
      id: 1,
      name: r'reportId',
      type: IsarType.string,
    ),
  },

  estimateSize: _draftRowEstimateSize,
  serialize: _draftRowSerialize,
  deserialize: _draftRowDeserialize,
  deserializeProp: _draftRowDeserializeProp,
  idName: r'id',
  indexes: {
    r'reportId': IndexSchema(
      id: 1732854644896652467,
      name: r'reportId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'reportId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _draftRowGetId,
  getLinks: _draftRowGetLinks,
  attach: _draftRowAttach,
  version: '3.4.1',
);

int _draftRowEstimateSize(
  DraftRow object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.encrypted.length * 3;
  bytesCount += 3 + object.reportId.length * 3;
  return bytesCount;
}

void _draftRowSerialize(
  DraftRow object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.encrypted);
  writer.writeString(offsets[1], object.reportId);
}

DraftRow _draftRowDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DraftRow();
  object.encrypted = reader.readString(offsets[0]);
  object.id = id;
  object.reportId = reader.readString(offsets[1]);
  return object;
}

P _draftRowDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _draftRowGetId(DraftRow object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _draftRowGetLinks(DraftRow object) {
  return [];
}

void _draftRowAttach(IsarCollection<dynamic> col, Id id, DraftRow object) {
  object.id = id;
}

extension DraftRowByIndex on IsarCollection<DraftRow> {
  Future<DraftRow?> getByReportId(String reportId) {
    return getByIndex(r'reportId', [reportId]);
  }

  DraftRow? getByReportIdSync(String reportId) {
    return getByIndexSync(r'reportId', [reportId]);
  }

  Future<bool> deleteByReportId(String reportId) {
    return deleteByIndex(r'reportId', [reportId]);
  }

  bool deleteByReportIdSync(String reportId) {
    return deleteByIndexSync(r'reportId', [reportId]);
  }

  Future<List<DraftRow?>> getAllByReportId(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'reportId', values);
  }

  List<DraftRow?> getAllByReportIdSync(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'reportId', values);
  }

  Future<int> deleteAllByReportId(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'reportId', values);
  }

  int deleteAllByReportIdSync(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'reportId', values);
  }

  Future<Id> putByReportId(DraftRow object) {
    return putByIndex(r'reportId', object);
  }

  Id putByReportIdSync(DraftRow object, {bool saveLinks = true}) {
    return putByIndexSync(r'reportId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByReportId(List<DraftRow> objects) {
    return putAllByIndex(r'reportId', objects);
  }

  List<Id> putAllByReportIdSync(
    List<DraftRow> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'reportId', objects, saveLinks: saveLinks);
  }
}

extension DraftRowQueryWhereSort on QueryBuilder<DraftRow, DraftRow, QWhere> {
  QueryBuilder<DraftRow, DraftRow, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DraftRowQueryWhere on QueryBuilder<DraftRow, DraftRow, QWhereClause> {
  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> reportIdEqualTo(
    String reportId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'reportId', value: [reportId]),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterWhereClause> reportIdNotEqualTo(
    String reportId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [],
                upper: [reportId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [reportId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [reportId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [],
                upper: [reportId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension DraftRowQueryFilter
    on QueryBuilder<DraftRow, DraftRow, QFilterCondition> {
  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'encrypted',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'encrypted',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> encryptedIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'encrypted', value: ''),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition>
  encryptedIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'encrypted', value: ''),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reportId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'reportId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reportId', value: ''),
      );
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterFilterCondition> reportIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'reportId', value: ''),
      );
    });
  }
}

extension DraftRowQueryObject
    on QueryBuilder<DraftRow, DraftRow, QFilterCondition> {}

extension DraftRowQueryLinks
    on QueryBuilder<DraftRow, DraftRow, QFilterCondition> {}

extension DraftRowQuerySortBy on QueryBuilder<DraftRow, DraftRow, QSortBy> {
  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> sortByEncrypted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.asc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> sortByEncryptedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.desc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> sortByReportId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.asc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> sortByReportIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.desc);
    });
  }
}

extension DraftRowQuerySortThenBy
    on QueryBuilder<DraftRow, DraftRow, QSortThenBy> {
  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenByEncrypted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.asc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenByEncryptedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.desc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenByReportId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.asc);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QAfterSortBy> thenByReportIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.desc);
    });
  }
}

extension DraftRowQueryWhereDistinct
    on QueryBuilder<DraftRow, DraftRow, QDistinct> {
  QueryBuilder<DraftRow, DraftRow, QDistinct> distinctByEncrypted({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encrypted', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DraftRow, DraftRow, QDistinct> distinctByReportId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reportId', caseSensitive: caseSensitive);
    });
  }
}

extension DraftRowQueryProperty
    on QueryBuilder<DraftRow, DraftRow, QQueryProperty> {
  QueryBuilder<DraftRow, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DraftRow, String, QQueryOperations> encryptedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encrypted');
    });
  }

  QueryBuilder<DraftRow, String, QQueryOperations> reportIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reportId');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetEvidenceRowCollection on Isar {
  IsarCollection<EvidenceRow> get evidenceRows => this.collection();
}

const EvidenceRowSchema = CollectionSchema(
  name: r'EvidenceRow',
  id: -6105725819186843517,
  properties: {
    r'encrypted': PropertySchema(
      id: 0,
      name: r'encrypted',
      type: IsarType.string,
    ),
    r'reportId': PropertySchema(
      id: 1,
      name: r'reportId',
      type: IsarType.string,
    ),
  },

  estimateSize: _evidenceRowEstimateSize,
  serialize: _evidenceRowSerialize,
  deserialize: _evidenceRowDeserialize,
  deserializeProp: _evidenceRowDeserializeProp,
  idName: r'id',
  indexes: {
    r'reportId': IndexSchema(
      id: 1732854644896652467,
      name: r'reportId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'reportId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _evidenceRowGetId,
  getLinks: _evidenceRowGetLinks,
  attach: _evidenceRowAttach,
  version: '3.4.1',
);

int _evidenceRowEstimateSize(
  EvidenceRow object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.encrypted.length * 3;
  bytesCount += 3 + object.reportId.length * 3;
  return bytesCount;
}

void _evidenceRowSerialize(
  EvidenceRow object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.encrypted);
  writer.writeString(offsets[1], object.reportId);
}

EvidenceRow _evidenceRowDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EvidenceRow();
  object.encrypted = reader.readString(offsets[0]);
  object.id = id;
  object.reportId = reader.readString(offsets[1]);
  return object;
}

P _evidenceRowDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _evidenceRowGetId(EvidenceRow object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _evidenceRowGetLinks(EvidenceRow object) {
  return [];
}

void _evidenceRowAttach(
  IsarCollection<dynamic> col,
  Id id,
  EvidenceRow object,
) {
  object.id = id;
}

extension EvidenceRowByIndex on IsarCollection<EvidenceRow> {
  Future<EvidenceRow?> getByReportId(String reportId) {
    return getByIndex(r'reportId', [reportId]);
  }

  EvidenceRow? getByReportIdSync(String reportId) {
    return getByIndexSync(r'reportId', [reportId]);
  }

  Future<bool> deleteByReportId(String reportId) {
    return deleteByIndex(r'reportId', [reportId]);
  }

  bool deleteByReportIdSync(String reportId) {
    return deleteByIndexSync(r'reportId', [reportId]);
  }

  Future<List<EvidenceRow?>> getAllByReportId(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'reportId', values);
  }

  List<EvidenceRow?> getAllByReportIdSync(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'reportId', values);
  }

  Future<int> deleteAllByReportId(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'reportId', values);
  }

  int deleteAllByReportIdSync(List<String> reportIdValues) {
    final values = reportIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'reportId', values);
  }

  Future<Id> putByReportId(EvidenceRow object) {
    return putByIndex(r'reportId', object);
  }

  Id putByReportIdSync(EvidenceRow object, {bool saveLinks = true}) {
    return putByIndexSync(r'reportId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByReportId(List<EvidenceRow> objects) {
    return putAllByIndex(r'reportId', objects);
  }

  List<Id> putAllByReportIdSync(
    List<EvidenceRow> objects, {
    bool saveLinks = true,
  }) {
    return putAllByIndexSync(r'reportId', objects, saveLinks: saveLinks);
  }
}

extension EvidenceRowQueryWhereSort
    on QueryBuilder<EvidenceRow, EvidenceRow, QWhere> {
  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension EvidenceRowQueryWhere
    on QueryBuilder<EvidenceRow, EvidenceRow, QWhereClause> {
  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> reportIdEqualTo(
    String reportId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'reportId', value: [reportId]),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterWhereClause> reportIdNotEqualTo(
    String reportId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [],
                upper: [reportId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [reportId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [reportId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'reportId',
                lower: [],
                upper: [reportId],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension EvidenceRowQueryFilter
    on QueryBuilder<EvidenceRow, EvidenceRow, QFilterCondition> {
  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'encrypted',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'encrypted',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'encrypted',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'encrypted', value: ''),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  encryptedIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'encrypted', value: ''),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> reportIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> reportIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reportId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'reportId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition> reportIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'reportId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reportId', value: ''),
      );
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterFilterCondition>
  reportIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'reportId', value: ''),
      );
    });
  }
}

extension EvidenceRowQueryObject
    on QueryBuilder<EvidenceRow, EvidenceRow, QFilterCondition> {}

extension EvidenceRowQueryLinks
    on QueryBuilder<EvidenceRow, EvidenceRow, QFilterCondition> {}

extension EvidenceRowQuerySortBy
    on QueryBuilder<EvidenceRow, EvidenceRow, QSortBy> {
  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> sortByEncrypted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.asc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> sortByEncryptedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.desc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> sortByReportId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.asc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> sortByReportIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.desc);
    });
  }
}

extension EvidenceRowQuerySortThenBy
    on QueryBuilder<EvidenceRow, EvidenceRow, QSortThenBy> {
  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenByEncrypted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.asc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenByEncryptedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encrypted', Sort.desc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenByReportId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.asc);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QAfterSortBy> thenByReportIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reportId', Sort.desc);
    });
  }
}

extension EvidenceRowQueryWhereDistinct
    on QueryBuilder<EvidenceRow, EvidenceRow, QDistinct> {
  QueryBuilder<EvidenceRow, EvidenceRow, QDistinct> distinctByEncrypted({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encrypted', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EvidenceRow, EvidenceRow, QDistinct> distinctByReportId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reportId', caseSensitive: caseSensitive);
    });
  }
}

extension EvidenceRowQueryProperty
    on QueryBuilder<EvidenceRow, EvidenceRow, QQueryProperty> {
  QueryBuilder<EvidenceRow, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EvidenceRow, String, QQueryOperations> encryptedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encrypted');
    });
  }

  QueryBuilder<EvidenceRow, String, QQueryOperations> reportIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reportId');
    });
  }
}
