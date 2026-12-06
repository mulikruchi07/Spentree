// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_private_flag.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetLocalPrivateFlagCollection on Isar {
  IsarCollection<LocalPrivateFlag> get localPrivateFlags => this.collection();
}

const LocalPrivateFlagSchema = CollectionSchema(
  name: r'LocalPrivateFlag',
  id: 3270396298603153132,
  properties: {
    r'cloudTransactionId': PropertySchema(
      id: 0,
      name: r'cloudTransactionId',
      type: IsarType.string,
    ),
    r'isMarkedPrivate': PropertySchema(
      id: 1,
      name: r'isMarkedPrivate',
      type: IsarType.bool,
    ),
    r'isSynced': PropertySchema(
      id: 2,
      name: r'isSynced',
      type: IsarType.bool,
    ),
    r'localTransactionId': PropertySchema(
      id: 3,
      name: r'localTransactionId',
      type: IsarType.long,
    ),
    r'userId': PropertySchema(
      id: 4,
      name: r'userId',
      type: IsarType.string,
    )
  },
  estimateSize: _localPrivateFlagEstimateSize,
  serialize: _localPrivateFlagSerialize,
  deserialize: _localPrivateFlagDeserialize,
  deserializeProp: _localPrivateFlagDeserializeProp,
  idName: r'id',
  indexes: {
    r'localTransactionId': IndexSchema(
      id: 3443859586313110349,
      name: r'localTransactionId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'localTransactionId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'userId': IndexSchema(
      id: -2005826577402374815,
      name: r'userId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'userId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _localPrivateFlagGetId,
  getLinks: _localPrivateFlagGetLinks,
  attach: _localPrivateFlagAttach,
  version: '3.1.0+1',
);

int _localPrivateFlagEstimateSize(
  LocalPrivateFlag object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.cloudTransactionId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.userId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _localPrivateFlagSerialize(
  LocalPrivateFlag object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.cloudTransactionId);
  writer.writeBool(offsets[1], object.isMarkedPrivate);
  writer.writeBool(offsets[2], object.isSynced);
  writer.writeLong(offsets[3], object.localTransactionId);
  writer.writeString(offsets[4], object.userId);
}

LocalPrivateFlag _localPrivateFlagDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LocalPrivateFlag();
  object.cloudTransactionId = reader.readStringOrNull(offsets[0]);
  object.id = id;
  object.isMarkedPrivate = reader.readBool(offsets[1]);
  object.isSynced = reader.readBool(offsets[2]);
  object.localTransactionId = reader.readLongOrNull(offsets[3]);
  object.userId = reader.readStringOrNull(offsets[4]);
  return object;
}

P _localPrivateFlagDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _localPrivateFlagGetId(LocalPrivateFlag object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _localPrivateFlagGetLinks(LocalPrivateFlag object) {
  return [];
}

void _localPrivateFlagAttach(
    IsarCollection<dynamic> col, Id id, LocalPrivateFlag object) {
  object.id = id;
}

extension LocalPrivateFlagByIndex on IsarCollection<LocalPrivateFlag> {
  Future<LocalPrivateFlag?> getByLocalTransactionId(int? localTransactionId) {
    return getByIndex(r'localTransactionId', [localTransactionId]);
  }

  LocalPrivateFlag? getByLocalTransactionIdSync(int? localTransactionId) {
    return getByIndexSync(r'localTransactionId', [localTransactionId]);
  }

  Future<bool> deleteByLocalTransactionId(int? localTransactionId) {
    return deleteByIndex(r'localTransactionId', [localTransactionId]);
  }

  bool deleteByLocalTransactionIdSync(int? localTransactionId) {
    return deleteByIndexSync(r'localTransactionId', [localTransactionId]);
  }

  Future<List<LocalPrivateFlag?>> getAllByLocalTransactionId(
      List<int?> localTransactionIdValues) {
    final values = localTransactionIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'localTransactionId', values);
  }

  List<LocalPrivateFlag?> getAllByLocalTransactionIdSync(
      List<int?> localTransactionIdValues) {
    final values = localTransactionIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'localTransactionId', values);
  }

  Future<int> deleteAllByLocalTransactionId(
      List<int?> localTransactionIdValues) {
    final values = localTransactionIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'localTransactionId', values);
  }

  int deleteAllByLocalTransactionIdSync(List<int?> localTransactionIdValues) {
    final values = localTransactionIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'localTransactionId', values);
  }

  Future<Id> putByLocalTransactionId(LocalPrivateFlag object) {
    return putByIndex(r'localTransactionId', object);
  }

  Id putByLocalTransactionIdSync(LocalPrivateFlag object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'localTransactionId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByLocalTransactionId(List<LocalPrivateFlag> objects) {
    return putAllByIndex(r'localTransactionId', objects);
  }

  List<Id> putAllByLocalTransactionIdSync(List<LocalPrivateFlag> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'localTransactionId', objects,
        saveLinks: saveLinks);
  }
}

extension LocalPrivateFlagQueryWhereSort
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QWhere> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhere>
      anyLocalTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'localTransactionId'),
      );
    });
  }
}

extension LocalPrivateFlagQueryWhere
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QWhereClause> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'localTransactionId',
        value: [null],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'localTransactionId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdEqualTo(int? localTransactionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'localTransactionId',
        value: [localTransactionId],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdNotEqualTo(int? localTransactionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'localTransactionId',
              lower: [],
              upper: [localTransactionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'localTransactionId',
              lower: [localTransactionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'localTransactionId',
              lower: [localTransactionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'localTransactionId',
              lower: [],
              upper: [localTransactionId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdGreaterThan(
    int? localTransactionId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'localTransactionId',
        lower: [localTransactionId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdLessThan(
    int? localTransactionId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'localTransactionId',
        lower: [],
        upper: [localTransactionId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      localTransactionIdBetween(
    int? lowerLocalTransactionId,
    int? upperLocalTransactionId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'localTransactionId',
        lower: [lowerLocalTransactionId],
        includeLower: includeLower,
        upper: [upperLocalTransactionId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      userIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'userId',
        value: [null],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      userIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'userId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      userIdEqualTo(String? userId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'userId',
        value: [userId],
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterWhereClause>
      userIdNotEqualTo(String? userId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'userId',
              lower: [],
              upper: [userId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'userId',
              lower: [userId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'userId',
              lower: [userId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'userId',
              lower: [],
              upper: [userId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension LocalPrivateFlagQueryFilter
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QFilterCondition> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'cloudTransactionId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'cloudTransactionId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cloudTransactionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'cloudTransactionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'cloudTransactionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cloudTransactionId',
        value: '',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      cloudTransactionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'cloudTransactionId',
        value: '',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      isMarkedPrivateEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isMarkedPrivate',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      isSyncedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSynced',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'localTransactionId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'localTransactionId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'localTransactionId',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'localTransactionId',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'localTransactionId',
        value: value,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      localTransactionIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'localTransactionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userId',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userId',
        value: '',
      ));
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterFilterCondition>
      userIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userId',
        value: '',
      ));
    });
  }
}

extension LocalPrivateFlagQueryObject
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QFilterCondition> {}

extension LocalPrivateFlagQueryLinks
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QFilterCondition> {}

extension LocalPrivateFlagQuerySortBy
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QSortBy> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByCloudTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cloudTransactionId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByCloudTransactionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cloudTransactionId', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByIsMarkedPrivate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMarkedPrivate', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByIsMarkedPrivateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMarkedPrivate', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByLocalTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localTransactionId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByLocalTransactionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localTransactionId', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      sortByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }
}

extension LocalPrivateFlagQuerySortThenBy
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QSortThenBy> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByCloudTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cloudTransactionId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByCloudTransactionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cloudTransactionId', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByIsMarkedPrivate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMarkedPrivate', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByIsMarkedPrivateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isMarkedPrivate', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByLocalTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localTransactionId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByLocalTransactionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localTransactionId', Sort.desc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QAfterSortBy>
      thenByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }
}

extension LocalPrivateFlagQueryWhereDistinct
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct> {
  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct>
      distinctByCloudTransactionId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cloudTransactionId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct>
      distinctByIsMarkedPrivate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isMarkedPrivate');
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct>
      distinctByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSynced');
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct>
      distinctByLocalTransactionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'localTransactionId');
    });
  }

  QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QDistinct> distinctByUserId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userId', caseSensitive: caseSensitive);
    });
  }
}

extension LocalPrivateFlagQueryProperty
    on QueryBuilder<LocalPrivateFlag, LocalPrivateFlag, QQueryProperty> {
  QueryBuilder<LocalPrivateFlag, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LocalPrivateFlag, String?, QQueryOperations>
      cloudTransactionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cloudTransactionId');
    });
  }

  QueryBuilder<LocalPrivateFlag, bool, QQueryOperations>
      isMarkedPrivateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isMarkedPrivate');
    });
  }

  QueryBuilder<LocalPrivateFlag, bool, QQueryOperations> isSyncedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSynced');
    });
  }

  QueryBuilder<LocalPrivateFlag, int?, QQueryOperations>
      localTransactionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'localTransactionId');
    });
  }

  QueryBuilder<LocalPrivateFlag, String?, QQueryOperations> userIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userId');
    });
  }
}
