// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_register_history_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCashRegisterHistoryModelCollection on Isar {
  IsarCollection<CashRegisterHistoryModel> get cashRegisterHistoryModels =>
      this.collection();
}

const CashRegisterHistoryModelSchema = CollectionSchema(
  name: r'CashRegisterHistoryModel',
  id: -2423646103073289581,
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
    r'date': PropertySchema(
      id: 2,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'difference': PropertySchema(
      id: 3,
      name: r'difference',
      type: IsarType.double,
    ),
    r'notes': PropertySchema(
      id: 4,
      name: r'notes',
      type: IsarType.string,
    ),
    r'openTime': PropertySchema(
      id: 5,
      name: r'openTime',
      type: IsarType.dateTime,
    ),
    r'openingBalance': PropertySchema(
      id: 6,
      name: r'openingBalance',
      type: IsarType.double,
    ),
    r'totalExpenses': PropertySchema(
      id: 7,
      name: r'totalExpenses',
      type: IsarType.double,
    ),
    r'totalOrangeMoney': PropertySchema(
      id: 8,
      name: r'totalOrangeMoney',
      type: IsarType.double,
    ),
    r'totalPayments': PropertySchema(
      id: 9,
      name: r'totalPayments',
      type: IsarType.double,
    ),
    r'totalSales': PropertySchema(
      id: 10,
      name: r'totalSales',
      type: IsarType.double,
    )
  },
  estimateSize: _cashRegisterHistoryModelEstimateSize,
  serialize: _cashRegisterHistoryModelSerialize,
  deserialize: _cashRegisterHistoryModelDeserialize,
  deserializeProp: _cashRegisterHistoryModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _cashRegisterHistoryModelGetId,
  getLinks: _cashRegisterHistoryModelGetLinks,
  attach: _cashRegisterHistoryModelAttach,
  version: '3.1.0+1',
);

int _cashRegisterHistoryModelEstimateSize(
  CashRegisterHistoryModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _cashRegisterHistoryModelSerialize(
  CashRegisterHistoryModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.closeTime);
  writer.writeDouble(offsets[1], object.closingBalance);
  writer.writeDateTime(offsets[2], object.date);
  writer.writeDouble(offsets[3], object.difference);
  writer.writeString(offsets[4], object.notes);
  writer.writeDateTime(offsets[5], object.openTime);
  writer.writeDouble(offsets[6], object.openingBalance);
  writer.writeDouble(offsets[7], object.totalExpenses);
  writer.writeDouble(offsets[8], object.totalOrangeMoney);
  writer.writeDouble(offsets[9], object.totalPayments);
  writer.writeDouble(offsets[10], object.totalSales);
}

CashRegisterHistoryModel _cashRegisterHistoryModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CashRegisterHistoryModel();
  object.closeTime = reader.readDateTimeOrNull(offsets[0]);
  object.closingBalance = reader.readDouble(offsets[1]);
  object.date = reader.readDateTime(offsets[2]);
  object.difference = reader.readDouble(offsets[3]);
  object.id = id;
  object.notes = reader.readStringOrNull(offsets[4]);
  object.openTime = reader.readDateTime(offsets[5]);
  object.openingBalance = reader.readDouble(offsets[6]);
  object.totalExpenses = reader.readDouble(offsets[7]);
  object.totalOrangeMoney = reader.readDouble(offsets[8]);
  object.totalPayments = reader.readDouble(offsets[9]);
  object.totalSales = reader.readDouble(offsets[10]);
  return object;
}

P _cashRegisterHistoryModelDeserializeProp<P>(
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
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readDouble(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readDouble(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cashRegisterHistoryModelGetId(CashRegisterHistoryModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cashRegisterHistoryModelGetLinks(
    CashRegisterHistoryModel object) {
  return [];
}

void _cashRegisterHistoryModelAttach(
    IsarCollection<dynamic> col, Id id, CashRegisterHistoryModel object) {
  object.id = id;
}

extension CashRegisterHistoryModelQueryWhereSort on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QWhere> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CashRegisterHistoryModelQueryWhere on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QWhereClause> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterWhereClause> idBetween(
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

extension CashRegisterHistoryModelQueryFilter on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QFilterCondition> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'closeTime',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'closeTime',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'closeTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closeTimeBetween(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closingBalanceEqualTo(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closingBalanceGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closingBalanceLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> closingBalanceBetween(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> dateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> dateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> differenceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> differenceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> differenceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> differenceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'difference',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'notes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
          QAfterFilterCondition>
      notesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'notes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
          QAfterFilterCondition>
      notesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'notes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> notesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'notes',
        value: '',
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'openTime',
        value: value,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openTimeGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openTimeLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openTimeBetween(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openingBalanceEqualTo(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openingBalanceGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openingBalanceLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> openingBalanceBetween(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalExpensesEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalExpenses',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalExpensesGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalExpenses',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalExpensesLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalExpenses',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalExpensesBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalExpenses',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalOrangeMoneyEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalOrangeMoney',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalOrangeMoneyGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalOrangeMoney',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalOrangeMoneyLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalOrangeMoney',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalOrangeMoneyBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalOrangeMoney',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalPaymentsEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalPayments',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalPaymentsGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalPayments',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalPaymentsLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalPayments',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalPaymentsBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalPayments',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalSalesEqualTo(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalSalesGreaterThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalSalesLessThan(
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

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel,
      QAfterFilterCondition> totalSalesBetween(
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

extension CashRegisterHistoryModelQueryObject on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QFilterCondition> {}

extension CashRegisterHistoryModelQueryLinks on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QFilterCondition> {}

extension CashRegisterHistoryModelQuerySortBy on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QSortBy> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByCloseTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByClosingBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByDifferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByOpenTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByOpeningBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalExpenses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalExpenses', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalExpensesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalExpenses', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalOrangeMoney() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOrangeMoney', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalOrangeMoneyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOrangeMoney', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalPayments() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalPayments', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalPaymentsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalPayments', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      sortByTotalSalesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.desc);
    });
  }
}

extension CashRegisterHistoryModelQuerySortThenBy on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QSortThenBy> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByCloseTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closeTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByClosingBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'closingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByDifferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notes', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByOpenTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openTime', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByOpeningBalanceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingBalance', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalExpenses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalExpenses', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalExpensesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalExpenses', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalOrangeMoney() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOrangeMoney', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalOrangeMoneyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOrangeMoney', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalPayments() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalPayments', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalPaymentsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalPayments', Sort.desc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.asc);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QAfterSortBy>
      thenByTotalSalesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalSales', Sort.desc);
    });
  }
}

extension CashRegisterHistoryModelQueryWhereDistinct on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct> {
  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByCloseTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'closeTime');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByClosingBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'closingBalance');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difference');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByNotes({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notes', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByOpenTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'openTime');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByOpeningBalance() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'openingBalance');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByTotalExpenses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalExpenses');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByTotalOrangeMoney() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalOrangeMoney');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByTotalPayments() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalPayments');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, CashRegisterHistoryModel, QDistinct>
      distinctByTotalSales() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalSales');
    });
  }
}

extension CashRegisterHistoryModelQueryProperty on QueryBuilder<
    CashRegisterHistoryModel, CashRegisterHistoryModel, QQueryProperty> {
  QueryBuilder<CashRegisterHistoryModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, DateTime?, QQueryOperations>
      closeTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'closeTime');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      closingBalanceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'closingBalance');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, DateTime, QQueryOperations>
      dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      differenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difference');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, String?, QQueryOperations>
      notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, DateTime, QQueryOperations>
      openTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'openTime');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      openingBalanceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'openingBalance');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      totalExpensesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalExpenses');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      totalOrangeMoneyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalOrangeMoney');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      totalPaymentsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalPayments');
    });
  }

  QueryBuilder<CashRegisterHistoryModel, double, QQueryOperations>
      totalSalesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalSales');
    });
  }
}
