// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_register_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCashRegisterModelCollection on Isar {
  IsarCollection<CashRegisterModel> get cashRegisterModels => this.collection();
}

const CashRegisterModelSchema = CollectionSchema(
  name: r'CashRegisterModel',
  id: 1752370675473812627,
  properties: {
    r'closeTime': PropertySchema(
      id: 0,
      name: r'closeTime',
      type: IsarType.dateTime,
    ),
    r'closingBalance': PropertySchema(
      id: 1,
      name: r'closingBalance',
      type: IsarType.double,
    ),
    r'openTime': PropertySchema(
      id: 2,
      name: r'openTime',
      type: IsarType.dateTime,
    ),
    r'openingBalance': PropertySchema(
      id: 3,
      name: r'openingBalance',
      type: IsarType.double,
    ),
    r'status': PropertySchema(
      id: 4,
      name: r'status',
      type: IsarType.byte,
      enumMap: _CashRegisterModelstatusEnumValueMap,
    ),
    r'totalSales': PropertySchema(
      id: 5,
      name: r'totalSales',
      type: IsarType.double,
    )
  },
  estimateSize: _cashRegisterModelEstimateSize,
  serialize: _cashRegisterModelSerialize,
  deserialize: _cashRegisterModelDeserialize,
  deserializeProp: _cashRegisterModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _cashRegisterModelGetId,
  getLinks: _cashRegisterModelGetLinks,
  attach: _cashRegisterModelAttach,
  version: '3.1.0+1',
);

int _cashRegisterModelEstimateSize(
  CashRegisterModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _cashRegisterModelSerialize(
  CashRegisterModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.closeTime);
  writer.writeDouble(offsets[1], object.closingBalance);
  writer.writeDateTime(offsets[2], object.openTime);
  writer.writeDouble(offsets[3], object.openingBalance);
  writer.writeByte(offsets[4], object.status.index);
  writer.writeDouble(offsets[5], object.totalSales);
}

CashRegisterModel _cashRegisterModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CashRegisterModel();
  object.closeTime = reader.readDateTimeOrNull(offsets[0]);
  object.closingBalance = reader.readDouble(offsets[1]);
  object.id = id;
  object.openTime = reader.readDateTime(offsets[2]);
  object.openingBalance = reader.readDouble(offsets[3]);
  object.status =
      _CashRegisterModelstatusValueEnumMap[reader.readByteOrNull(offsets[4])] ??
          CashRegisterStatus.open;
  object.totalSales = reader.readDouble(offsets[5]);
  return object;
}

P _cashRegisterModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (_CashRegisterModelstatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          CashRegisterStatus.open) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _CashRegisterModelstatusEnumValueMap = {
  'open': 0,
  'closed': 1,
};
const _CashRegisterModelstatusValueEnumMap = {
  0: CashRegisterStatus.open,
  1: CashRegisterStatus.closed,
};

Id _cashRegisterModelGetId(CashRegisterModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cashRegisterModelGetLinks(
    CashRegisterModel object) {
  return [];
}

void _cashRegisterModelAttach(
    IsarCollection<dynamic> col, Id id, CashRegisterModel object) {
  object.id = id;
}

extension CashRegisterModelQueryWhereSort
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QWhere> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CashRegisterModelQueryWhere
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QWhereClause> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhereClause>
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

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterWhereClause>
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

extension CashRegisterModelQueryFilter
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QFilterCondition> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'closeTime',
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'closeTime',
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'closeTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'closeTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'closeTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closeTimeBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'closeTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closingBalanceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'closingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closingBalanceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'closingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closingBalanceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'closingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      closingBalanceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'closingBalance',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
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

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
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

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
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

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'openTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openTimeGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'openTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openTimeLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'openTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'openTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openingBalanceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'openingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openingBalanceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'openingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openingBalanceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'openingBalance',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      openingBalanceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'openingBalance',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      statusEqualTo(CashRegisterStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      statusGreaterThan(
    CashRegisterStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      statusLessThan(
    CashRegisterStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      statusBetween(
    CashRegisterStatus lower,
    CashRegisterStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      totalSalesEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalSales',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      totalSalesGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalSales',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      totalSalesLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalSales',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterFilterCondition>
      totalSalesBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalSales',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension CashRegisterModelQueryObject
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QFilterCondition> {}

extension CashRegisterModelQueryLinks
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QFilterCondition> {}

extension CashRegisterModelQuerySortBy
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QSortBy> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByCloseTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByClosingBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByOpenTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByOpeningBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      sortByTotalSalesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.desc);
    });
  }
}

extension CashRegisterModelQuerySortThenBy
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QSortThenBy> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByCloseTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByClosingBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByOpenTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByOpeningBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QAfterSortBy>
      thenByTotalSalesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.desc);
    });
  }
}

extension CashRegisterModelQueryWhereDistinct
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct> {
  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'closeTime');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'closingBalance');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'openTime');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'openingBalance');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterModel, QDistinct>
      distinctByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalSales');
    });
  }
}

extension CashRegisterModelQueryProperty
    on QueryBuilder<CashRegisterModel, CashRegisterModel, QQueryProperty> {
  QueryBuilder<CashRegisterModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CashRegisterModel, DateTime?, QQueryOperations>
      closeTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'closeTime');
    });
  }

  QueryBuilder<CashRegisterModel, double, QQueryOperations>
      closingBalanceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'closingBalance');
    });
  }

  QueryBuilder<CashRegisterModel, DateTime, QQueryOperations>
      openTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'openTime');
    });
  }

  QueryBuilder<CashRegisterModel, double, QQueryOperations>
      openingBalanceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'openingBalance');
    });
  }

  QueryBuilder<CashRegisterModel, CashRegisterStatus, QQueryOperations>
      statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<CashRegisterModel, double, QQueryOperations>
      totalSalesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalSales');
    });
  }
}
