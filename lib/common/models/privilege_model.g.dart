// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privilege_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetUserPrivilegeModelCollection on Isar {
  IsarCollection<UserPrivilegeModel> get userPrivilegeModels =>
      this.collection();
}

const UserPrivilegeModelSchema = CollectionSchema(
  name: r'UserPrivilegeModel',
  id: 8873970380373798117,
  properties: {
    r'grantedPrivileges': PropertySchema(
      id: 0,
      name: r'grantedPrivileges',
      type: IsarType.stringList,
    ),
    r'updatedAt': PropertySchema(
      id: 1,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'updatedBy': PropertySchema(
      id: 2,
      name: r'updatedBy',
      type: IsarType.long,
    ),
    r'userId': PropertySchema(
      id: 3,
      name: r'userId',
      type: IsarType.long,
    ),
    r'userName': PropertySchema(
      id: 4,
      name: r'userName',
      type: IsarType.string,
    ),
    r'userRole': PropertySchema(
      id: 5,
      name: r'userRole',
      type: IsarType.string,
    )
  },
  estimateSize: _userPrivilegeModelEstimateSize,
  serialize: _userPrivilegeModelSerialize,
  deserialize: _userPrivilegeModelDeserialize,
  deserializeProp: _userPrivilegeModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'userId': IndexSchema(
      id: -2005826577402374815,
      name: r'userId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'userId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _userPrivilegeModelGetId,
  getLinks: _userPrivilegeModelGetLinks,
  attach: _userPrivilegeModelAttach,
  version: '3.1.0+1',
);

int _userPrivilegeModelEstimateSize(
  UserPrivilegeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.grantedPrivileges.length * 3;
  {
    for (var i = 0; i < object.grantedPrivileges.length; i++) {
      final value = object.grantedPrivileges[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.userName.length * 3;
  bytesCount += 3 + object.userRole.length * 3;
  return bytesCount;
}

void _userPrivilegeModelSerialize(
  UserPrivilegeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeStringList(offsets[0], object.grantedPrivileges);
  writer.writeDateTime(offsets[1], object.updatedAt);
  writer.writeLong(offsets[2], object.updatedBy);
  writer.writeLong(offsets[3], object.userId);
  writer.writeString(offsets[4], object.userName);
  writer.writeString(offsets[5], object.userRole);
}

UserPrivilegeModel _userPrivilegeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserPrivilegeModel();
  object.grantedPrivileges = reader.readStringList(offsets[0]) ?? [];
  object.id = id;
  object.updatedAt = reader.readDateTime(offsets[1]);
  object.updatedBy = reader.readLong(offsets[2]);
  object.userId = reader.readLong(offsets[3]);
  object.userName = reader.readString(offsets[4]);
  object.userRole = reader.readString(offsets[5]);
  return object;
}

P _userPrivilegeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringList(offset) ?? []) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userPrivilegeModelGetId(UserPrivilegeModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userPrivilegeModelGetLinks(
    UserPrivilegeModel object) {
  return [];
}

void _userPrivilegeModelAttach(
    IsarCollection<dynamic> col, Id id, UserPrivilegeModel object) {
  object.id = id;
}

extension UserPrivilegeModelByIndex on IsarCollection<UserPrivilegeModel> {
  Future<UserPrivilegeModel?> getByUserId(int userId) {
    return getByIndex(r'userId', [userId]);
  }

  UserPrivilegeModel? getByUserIdSync(int userId) {
    return getByIndexSync(r'userId', [userId]);
  }

  Future<bool> deleteByUserId(int userId) {
    return deleteByIndex(r'userId', [userId]);
  }

  bool deleteByUserIdSync(int userId) {
    return deleteByIndexSync(r'userId', [userId]);
  }

  Future<List<UserPrivilegeModel?>> getAllByUserId(List<int> userIdValues) {
    final values = userIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'userId', values);
  }

  List<UserPrivilegeModel?> getAllByUserIdSync(List<int> userIdValues) {
    final values = userIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'userId', values);
  }

  Future<int> deleteAllByUserId(List<int> userIdValues) {
    final values = userIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'userId', values);
  }

  int deleteAllByUserIdSync(List<int> userIdValues) {
    final values = userIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'userId', values);
  }

  Future<Id> putByUserId(UserPrivilegeModel object) {
    return putByIndex(r'userId', object);
  }

  Id putByUserIdSync(UserPrivilegeModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'userId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUserId(List<UserPrivilegeModel> objects) {
    return putAllByIndex(r'userId', objects);
  }

  List<Id> putAllByUserIdSync(List<UserPrivilegeModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'userId', objects, saveLinks: saveLinks);
  }
}

extension UserPrivilegeModelQueryWhereSort
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QWhere> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhere>
      anyUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'userId'),
      );
    });
  }
}

extension UserPrivilegeModelQueryWhere
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QWhereClause> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      idBetween(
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      userIdEqualTo(int userId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'userId',
        value: [userId],
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      userIdNotEqualTo(int userId) {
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      userIdGreaterThan(
    int userId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'userId',
        lower: [userId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      userIdLessThan(
    int userId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'userId',
        lower: [],
        upper: [userId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterWhereClause>
      userIdBetween(
    int lowerUserId,
    int upperUserId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'userId',
        lower: [lowerUserId],
        includeLower: includeLower,
        upper: [upperUserId],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension UserPrivilegeModelQueryFilter
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QFilterCondition> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'grantedPrivileges',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'grantedPrivileges',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'grantedPrivileges',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'grantedPrivileges',
        value: '',
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'grantedPrivileges',
        value: '',
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      grantedPrivilegesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'grantedPrivileges',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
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

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedByEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedBy',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedByGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedBy',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedByLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedBy',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      updatedByBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedBy',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userId',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userId',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userId',
        value: value,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userName',
        value: '',
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userRole',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userRole',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userRole',
        value: '',
      ));
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterFilterCondition>
      userRoleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userRole',
        value: '',
      ));
    });
  }
}

extension UserPrivilegeModelQueryObject
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QFilterCondition> {}

extension UserPrivilegeModelQueryLinks
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QFilterCondition> {}

extension UserPrivilegeModelQuerySortBy
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QSortBy> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRole', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      sortByUserRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRole', Sort.desc);
    });
  }
}

extension UserPrivilegeModelQuerySortThenBy
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QSortThenBy> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRole', Sort.asc);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QAfterSortBy>
      thenByUserRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRole', Sort.desc);
    });
  }
}

extension UserPrivilegeModelQueryWhereDistinct
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct> {
  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByGrantedPrivileges() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'grantedPrivileges');
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedBy');
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userId');
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByUserName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QDistinct>
      distinctByUserRole({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userRole', caseSensitive: caseSensitive);
    });
  }
}

extension UserPrivilegeModelQueryProperty
    on QueryBuilder<UserPrivilegeModel, UserPrivilegeModel, QQueryProperty> {
  QueryBuilder<UserPrivilegeModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserPrivilegeModel, List<String>, QQueryOperations>
      grantedPrivilegesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'grantedPrivileges');
    });
  }

  QueryBuilder<UserPrivilegeModel, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<UserPrivilegeModel, int, QQueryOperations> updatedByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedBy');
    });
  }

  QueryBuilder<UserPrivilegeModel, int, QQueryOperations> userIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userId');
    });
  }

  QueryBuilder<UserPrivilegeModel, String, QQueryOperations>
      userNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userName');
    });
  }

  QueryBuilder<UserPrivilegeModel, String, QQueryOperations>
      userRoleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userRole');
    });
  }
}
