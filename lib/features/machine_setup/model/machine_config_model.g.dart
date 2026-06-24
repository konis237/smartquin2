// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'machine_config_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetMachineConfigModelCollection on Isar {
  IsarCollection<MachineConfigModel> get machineConfigModels =>
      this.collection();
}

const MachineConfigModelSchema = CollectionSchema(
  name: r'MachineConfigModel',
  id: 6702255458081170233,
  properties: {
    r'canAccessReports': PropertySchema(
      id: 0,
      name: r'canAccessReports',
      type: IsarType.bool,
    ),
    r'canAccessSettings': PropertySchema(
      id: 1,
      name: r'canAccessSettings',
      type: IsarType.bool,
    ),
    r'canManageCash': PropertySchema(
      id: 2,
      name: r'canManageCash',
      type: IsarType.bool,
    ),
    r'canManageStock': PropertySchema(
      id: 3,
      name: r'canManageStock',
      type: IsarType.bool,
    ),
    r'canSell': PropertySchema(
      id: 4,
      name: r'canSell',
      type: IsarType.bool,
    ),
    r'configuredAt': PropertySchema(
      id: 5,
      name: r'configuredAt',
      type: IsarType.dateTime,
    ),
    r'isConfigured': PropertySchema(
      id: 6,
      name: r'isConfigured',
      type: IsarType.bool,
    ),
    r'isConnectedToSupabase': PropertySchema(
      id: 7,
      name: r'isConnectedToSupabase',
      type: IsarType.bool,
    ),
    r'lastSyncAt': PropertySchema(
      id: 8,
      name: r'lastSyncAt',
      type: IsarType.dateTime,
    ),
    r'machineId': PropertySchema(
      id: 9,
      name: r'machineId',
      type: IsarType.string,
    ),
    r'machineType': PropertySchema(
      id: 10,
      name: r'machineType',
      type: IsarType.byte,
      enumMap: _MachineConfigModelmachineTypeEnumValueMap,
    ),
    r'printerEnabled': PropertySchema(
      id: 11,
      name: r'printerEnabled',
      type: IsarType.bool,
    ),
    r'printerName': PropertySchema(
      id: 12,
      name: r'printerName',
      type: IsarType.string,
    ),
    r'shopAddress': PropertySchema(
      id: 13,
      name: r'shopAddress',
      type: IsarType.string,
    ),
    r'shopName': PropertySchema(
      id: 14,
      name: r'shopName',
      type: IsarType.string,
    ),
    r'shopPhone': PropertySchema(
      id: 15,
      name: r'shopPhone',
      type: IsarType.string,
    ),
    r'supabaseAnonKey': PropertySchema(
      id: 16,
      name: r'supabaseAnonKey',
      type: IsarType.string,
    ),
    r'supabaseUrl': PropertySchema(
      id: 17,
      name: r'supabaseUrl',
      type: IsarType.string,
    )
  },
  estimateSize: _machineConfigModelEstimateSize,
  serialize: _machineConfigModelSerialize,
  deserialize: _machineConfigModelDeserialize,
  deserializeProp: _machineConfigModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _machineConfigModelGetId,
  getLinks: _machineConfigModelGetLinks,
  attach: _machineConfigModelAttach,
  version: '3.1.0+1',
);

int _machineConfigModelEstimateSize(
  MachineConfigModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.machineId.length * 3;
  {
    final value = object.printerName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.shopAddress.length * 3;
  bytesCount += 3 + object.shopName.length * 3;
  bytesCount += 3 + object.shopPhone.length * 3;
  {
    final value = object.supabaseAnonKey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.supabaseUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _machineConfigModelSerialize(
  MachineConfigModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.canAccessReports);
  writer.writeBool(offsets[1], object.canAccessSettings);
  writer.writeBool(offsets[2], object.canManageCash);
  writer.writeBool(offsets[3], object.canManageStock);
  writer.writeBool(offsets[4], object.canSell);
  writer.writeDateTime(offsets[5], object.configuredAt);
  writer.writeBool(offsets[6], object.isConfigured);
  writer.writeBool(offsets[7], object.isConnectedToSupabase);
  writer.writeDateTime(offsets[8], object.lastSyncAt);
  writer.writeString(offsets[9], object.machineId);
  writer.writeByte(offsets[10], object.machineType.index);
  writer.writeBool(offsets[11], object.printerEnabled);
  writer.writeString(offsets[12], object.printerName);
  writer.writeString(offsets[13], object.shopAddress);
  writer.writeString(offsets[14], object.shopName);
  writer.writeString(offsets[15], object.shopPhone);
  writer.writeString(offsets[16], object.supabaseAnonKey);
  writer.writeString(offsets[17], object.supabaseUrl);
}

MachineConfigModel _machineConfigModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MachineConfigModel();
  object.configuredAt = reader.readDateTimeOrNull(offsets[5]);
  object.id = id;
  object.isConfigured = reader.readBool(offsets[6]);
  object.isConnectedToSupabase = reader.readBool(offsets[7]);
  object.lastSyncAt = reader.readDateTimeOrNull(offsets[8]);
  object.machineId = reader.readString(offsets[9]);
  object.machineType = _MachineConfigModelmachineTypeValueEnumMap[
          reader.readByteOrNull(offsets[10])] ??
      MachineType.pos;
  object.printerEnabled = reader.readBool(offsets[11]);
  object.printerName = reader.readStringOrNull(offsets[12]);
  object.shopAddress = reader.readString(offsets[13]);
  object.shopName = reader.readString(offsets[14]);
  object.shopPhone = reader.readString(offsets[15]);
  object.supabaseAnonKey = reader.readStringOrNull(offsets[16]);
  object.supabaseUrl = reader.readStringOrNull(offsets[17]);
  return object;
}

P _machineConfigModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (_MachineConfigModelmachineTypeValueEnumMap[
              reader.readByteOrNull(offset)] ??
          MachineType.pos) as P;
    case 11:
      return (reader.readBool(offset)) as P;
    case 12:
      return (reader.readStringOrNull(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    case 14:
      return (reader.readString(offset)) as P;
    case 15:
      return (reader.readString(offset)) as P;
    case 16:
      return (reader.readStringOrNull(offset)) as P;
    case 17:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _MachineConfigModelmachineTypeEnumValueMap = {
  'pos': 0,
  'comptabilite': 1,
  'unique': 2,
};
const _MachineConfigModelmachineTypeValueEnumMap = {
  0: MachineType.pos,
  1: MachineType.comptabilite,
  2: MachineType.unique,
};

Id _machineConfigModelGetId(MachineConfigModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _machineConfigModelGetLinks(
    MachineConfigModel object) {
  return [];
}

void _machineConfigModelAttach(
    IsarCollection<dynamic> col, Id id, MachineConfigModel object) {
  object.id = id;
}

extension MachineConfigModelQueryWhereSort
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QWhere> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension MachineConfigModelQueryWhere
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QWhereClause> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhereClause>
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

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterWhereClause>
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
}

extension MachineConfigModelQueryFilter
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QFilterCondition> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      canAccessReportsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canAccessReports',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      canAccessSettingsEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canAccessSettings',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      canManageCashEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canManageCash',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      canManageStockEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canManageStock',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      canSellEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'canSell',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'configuredAt',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'configuredAt',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'configuredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'configuredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'configuredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      configuredAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'configuredAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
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

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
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

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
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

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      isConfiguredEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isConfigured',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      isConnectedToSupabaseEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isConnectedToSupabase',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastSyncAt',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastSyncAt',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastSyncAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastSyncAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastSyncAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      lastSyncAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastSyncAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'machineId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'machineId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'machineId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'machineId',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'machineId',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineTypeEqualTo(MachineType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'machineType',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineTypeGreaterThan(
    MachineType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'machineType',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineTypeLessThan(
    MachineType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'machineType',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      machineTypeBetween(
    MachineType lower,
    MachineType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'machineType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'printerEnabled',
        value: value,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'printerName',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'printerName',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'printerName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'printerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'printerName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'printerName',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      printerNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'printerName',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'shopAddress',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'shopAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'shopAddress',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopAddress',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopAddressIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'shopAddress',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'shopName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'shopName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'shopName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopName',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'shopName',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'shopPhone',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'shopPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'shopPhone',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shopPhone',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      shopPhoneIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'shopPhone',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'supabaseAnonKey',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'supabaseAnonKey',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'supabaseAnonKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'supabaseAnonKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'supabaseAnonKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseAnonKey',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseAnonKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'supabaseAnonKey',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'supabaseUrl',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'supabaseUrl',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'supabaseUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'supabaseUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'supabaseUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'supabaseUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterFilterCondition>
      supabaseUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'supabaseUrl',
        value: '',
      ));
    });
  }
}

extension MachineConfigModelQueryObject
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QFilterCondition> {}

extension MachineConfigModelQueryLinks
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QFilterCondition> {}

extension MachineConfigModelQuerySortBy
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QSortBy> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanAccessReports() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessReports', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanAccessReportsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessReports', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanAccessSettings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessSettings', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanAccessSettingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessSettings', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanManageCash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageCash', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanManageCashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageCash', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanManageStock() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageStock', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanManageStockDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageStock', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanSell() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canSell', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByCanSellDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canSell', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByConfiguredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'configuredAt', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByConfiguredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'configuredAt', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByIsConfigured() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConfigured', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByIsConfiguredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConfigured', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByIsConnectedToSupabase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConnectedToSupabase', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByIsConnectedToSupabaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConnectedToSupabase', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByLastSyncAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByMachineId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineId', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByMachineIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineId', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByMachineType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineType', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByMachineTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineType', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByPrinterEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerEnabled', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByPrinterEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerEnabled', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByPrinterName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerName', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByPrinterNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerName', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopAddress', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopAddress', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopName', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopName', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopPhone', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortByShopPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopPhone', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortBySupabaseAnonKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseAnonKey', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortBySupabaseAnonKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseAnonKey', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortBySupabaseUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseUrl', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      sortBySupabaseUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseUrl', Sort.desc);
    });
  }
}

extension MachineConfigModelQuerySortThenBy
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QSortThenBy> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanAccessReports() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessReports', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanAccessReportsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessReports', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanAccessSettings() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessSettings', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanAccessSettingsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canAccessSettings', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanManageCash() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageCash', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanManageCashDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageCash', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanManageStock() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageStock', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanManageStockDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canManageStock', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanSell() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canSell', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByCanSellDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'canSell', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByConfiguredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'configuredAt', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByConfiguredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'configuredAt', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByIsConfigured() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConfigured', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByIsConfiguredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConfigured', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByIsConnectedToSupabase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConnectedToSupabase', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByIsConnectedToSupabaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isConnectedToSupabase', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByLastSyncAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByMachineId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineId', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByMachineIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineId', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByMachineType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineType', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByMachineTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'machineType', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByPrinterEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerEnabled', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByPrinterEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerEnabled', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByPrinterName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerName', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByPrinterNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printerName', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopAddress', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopAddress', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopName', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopName', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopPhone', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenByShopPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'shopPhone', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenBySupabaseAnonKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseAnonKey', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenBySupabaseAnonKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseAnonKey', Sort.desc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenBySupabaseUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseUrl', Sort.asc);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QAfterSortBy>
      thenBySupabaseUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'supabaseUrl', Sort.desc);
    });
  }
}

extension MachineConfigModelQueryWhereDistinct
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct> {
  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByCanAccessReports() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canAccessReports');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByCanAccessSettings() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canAccessSettings');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByCanManageCash() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canManageCash');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByCanManageStock() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canManageStock');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByCanSell() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'canSell');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByConfiguredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'configuredAt');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByIsConfigured() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isConfigured');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByIsConnectedToSupabase() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isConnectedToSupabase');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSyncAt');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByMachineId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'machineId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByMachineType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'machineType');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByPrinterEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'printerEnabled');
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByPrinterName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'printerName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByShopAddress({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'shopAddress', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByShopName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'shopName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctByShopPhone({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'shopPhone', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctBySupabaseAnonKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supabaseAnonKey',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MachineConfigModel, MachineConfigModel, QDistinct>
      distinctBySupabaseUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'supabaseUrl', caseSensitive: caseSensitive);
    });
  }
}

extension MachineConfigModelQueryProperty
    on QueryBuilder<MachineConfigModel, MachineConfigModel, QQueryProperty> {
  QueryBuilder<MachineConfigModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      canAccessReportsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canAccessReports');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      canAccessSettingsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canAccessSettings');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      canManageCashProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canManageCash');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      canManageStockProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canManageStock');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations> canSellProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'canSell');
    });
  }

  QueryBuilder<MachineConfigModel, DateTime?, QQueryOperations>
      configuredAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'configuredAt');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      isConfiguredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isConfigured');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      isConnectedToSupabaseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isConnectedToSupabase');
    });
  }

  QueryBuilder<MachineConfigModel, DateTime?, QQueryOperations>
      lastSyncAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSyncAt');
    });
  }

  QueryBuilder<MachineConfigModel, String, QQueryOperations>
      machineIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'machineId');
    });
  }

  QueryBuilder<MachineConfigModel, MachineType, QQueryOperations>
      machineTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'machineType');
    });
  }

  QueryBuilder<MachineConfigModel, bool, QQueryOperations>
      printerEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'printerEnabled');
    });
  }

  QueryBuilder<MachineConfigModel, String?, QQueryOperations>
      printerNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'printerName');
    });
  }

  QueryBuilder<MachineConfigModel, String, QQueryOperations>
      shopAddressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'shopAddress');
    });
  }

  QueryBuilder<MachineConfigModel, String, QQueryOperations>
      shopNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'shopName');
    });
  }

  QueryBuilder<MachineConfigModel, String, QQueryOperations>
      shopPhoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'shopPhone');
    });
  }

  QueryBuilder<MachineConfigModel, String?, QQueryOperations>
      supabaseAnonKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supabaseAnonKey');
    });
  }

  QueryBuilder<MachineConfigModel, String?, QQueryOperations>
      supabaseUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'supabaseUrl');
    });
  }
}
