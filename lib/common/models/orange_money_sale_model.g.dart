// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orange_money_sale_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetOrangeMoneyInvoiceModelCollection on Isar {
  IsarCollection<OrangeMoneyInvoiceModel> get orangeMoneyInvoiceModels =>
      this.collection();
}

const OrangeMoneyInvoiceModelSchema = CollectionSchema(
  name: r'OrangeMoneyInvoiceModel',
  id: 2221590069801169076,
  properties: {
    r'cashAmount': PropertySchema(
      id: 0,
      name: r'cashAmount',
      type: IsarType.double,
    ),
    r'clientName': PropertySchema(
      id: 1,
      name: r'clientName',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 2,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'invoiceNumber': PropertySchema(
      id: 3,
      name: r'invoiceNumber',
      type: IsarType.string,
    ),
    r'isCancelled': PropertySchema(
      id: 4,
      name: r'isCancelled',
      type: IsarType.bool,
    ),
    r'omPhoneNumber': PropertySchema(
      id: 5,
      name: r'omPhoneNumber',
      type: IsarType.string,
    ),
    r'omReference': PropertySchema(
      id: 6,
      name: r'omReference',
      type: IsarType.string,
    ),
    r'orangeMoneyAmount': PropertySchema(
      id: 7,
      name: r'orangeMoneyAmount',
      type: IsarType.double,
    ),
    r'paymentType': PropertySchema(
      id: 8,
      name: r'paymentType',
      type: IsarType.byte,
      enumMap: _OrangeMoneyInvoiceModelpaymentTypeEnumValueMap,
    ),
    r'totalAmount': PropertySchema(
      id: 9,
      name: r'totalAmount',
      type: IsarType.double,
    )
  },
  estimateSize: _orangeMoneyInvoiceModelEstimateSize,
  serialize: _orangeMoneyInvoiceModelSerialize,
  deserialize: _orangeMoneyInvoiceModelDeserialize,
  deserializeProp: _orangeMoneyInvoiceModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _orangeMoneyInvoiceModelGetId,
  getLinks: _orangeMoneyInvoiceModelGetLinks,
  attach: _orangeMoneyInvoiceModelAttach,
  version: '3.1.0+1',
);

int _orangeMoneyInvoiceModelEstimateSize(
  OrangeMoneyInvoiceModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.clientName.length * 3;
  bytesCount += 3 + object.invoiceNumber.length * 3;
  {
    final value = object.omPhoneNumber;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.omReference;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _orangeMoneyInvoiceModelSerialize(
  OrangeMoneyInvoiceModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.cashAmount);
  writer.writeString(offsets[1], object.clientName);
  writer.writeDateTime(offsets[2], object.createdAt);
  writer.writeString(offsets[3], object.invoiceNumber);
  writer.writeBool(offsets[4], object.isCancelled);
  writer.writeString(offsets[5], object.omPhoneNumber);
  writer.writeString(offsets[6], object.omReference);
  writer.writeDouble(offsets[7], object.orangeMoneyAmount);
  writer.writeByte(offsets[8], object.paymentType.index);
  writer.writeDouble(offsets[9], object.totalAmount);
}

OrangeMoneyInvoiceModel _orangeMoneyInvoiceModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = OrangeMoneyInvoiceModel();
  object.cashAmount = reader.readDouble(offsets[0]);
  object.clientName = reader.readString(offsets[1]);
  object.createdAt = reader.readDateTime(offsets[2]);
  object.id = id;
  object.invoiceNumber = reader.readString(offsets[3]);
  object.isCancelled = reader.readBool(offsets[4]);
  object.omPhoneNumber = reader.readStringOrNull(offsets[5]);
  object.omReference = reader.readStringOrNull(offsets[6]);
  object.orangeMoneyAmount = reader.readDouble(offsets[7]);
  object.paymentType = _OrangeMoneyInvoiceModelpaymentTypeValueEnumMap[
          reader.readByteOrNull(offsets[8])] ??
      PaymentType.cash;
  object.totalAmount = reader.readDouble(offsets[9]);
  return object;
}

P _orangeMoneyInvoiceModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (_OrangeMoneyInvoiceModelpaymentTypeValueEnumMap[
              reader.readByteOrNull(offset)] ??
          PaymentType.cash) as P;
    case 9:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _OrangeMoneyInvoiceModelpaymentTypeEnumValueMap = {
  'cash': 0,
  'orangeMoney': 1,
  'mixed': 2,
};
const _OrangeMoneyInvoiceModelpaymentTypeValueEnumMap = {
  0: PaymentType.cash,
  1: PaymentType.orangeMoney,
  2: PaymentType.mixed,
};

Id _orangeMoneyInvoiceModelGetId(OrangeMoneyInvoiceModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _orangeMoneyInvoiceModelGetLinks(
    OrangeMoneyInvoiceModel object) {
  return [];
}

void _orangeMoneyInvoiceModelAttach(
    IsarCollection<dynamic> col, Id id, OrangeMoneyInvoiceModel object) {
  object.id = id;
}

extension OrangeMoneyInvoiceModelQueryWhereSort
    on QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QWhere> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension OrangeMoneyInvoiceModelQueryWhere on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QWhereClause> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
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

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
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

extension OrangeMoneyInvoiceModelQueryFilter on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QFilterCondition> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> cashAmountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cashAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> cashAmountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cashAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> cashAmountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cashAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> cashAmountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cashAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clientName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      clientNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'clientName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      clientNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'clientName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clientName',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> clientNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'clientName',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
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

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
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

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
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

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'invoiceNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      invoiceNumberContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'invoiceNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      invoiceNumberMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'invoiceNumber',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'invoiceNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> invoiceNumberIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'invoiceNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> isCancelledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCancelled',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'omPhoneNumber',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'omPhoneNumber',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'omPhoneNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      omPhoneNumberContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'omPhoneNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      omPhoneNumberMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'omPhoneNumber',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'omPhoneNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omPhoneNumberIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'omPhoneNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'omReference',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'omReference',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'omReference',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      omReferenceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'omReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
          QAfterFilterCondition>
      omReferenceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'omReference',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'omReference',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> omReferenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'omReference',
        value: '',
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> orangeMoneyAmountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'orangeMoneyAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> orangeMoneyAmountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'orangeMoneyAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> orangeMoneyAmountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'orangeMoneyAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> orangeMoneyAmountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'orangeMoneyAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> paymentTypeEqualTo(PaymentType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'paymentType',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> paymentTypeGreaterThan(
    PaymentType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'paymentType',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> paymentTypeLessThan(
    PaymentType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'paymentType',
        value: value,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> paymentTypeBetween(
    PaymentType lower,
    PaymentType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'paymentType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> totalAmountEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> totalAmountGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> totalAmountLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel,
      QAfterFilterCondition> totalAmountBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension OrangeMoneyInvoiceModelQueryObject on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QFilterCondition> {}

extension OrangeMoneyInvoiceModelQueryLinks on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QFilterCondition> {}

extension OrangeMoneyInvoiceModelQuerySortBy
    on QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QSortBy> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByCashAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByCashAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashAmount', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByClientName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientName', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByClientNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientName', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByInvoiceNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'invoiceNumber', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByInvoiceNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'invoiceNumber', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByIsCancelled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCancelled', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByIsCancelledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCancelled', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOmPhoneNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omPhoneNumber', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOmPhoneNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omPhoneNumber', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOmReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omReference', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOmReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omReference', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOrangeMoneyAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orangeMoneyAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByOrangeMoneyAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orangeMoneyAmount', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByPaymentType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentType', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByPaymentTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentType', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      sortByTotalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.desc);
    });
  }
}

extension OrangeMoneyInvoiceModelQuerySortThenBy on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QSortThenBy> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByCashAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByCashAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashAmount', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByClientName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientName', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByClientNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientName', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByInvoiceNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'invoiceNumber', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByInvoiceNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'invoiceNumber', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByIsCancelled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCancelled', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByIsCancelledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCancelled', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOmPhoneNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omPhoneNumber', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOmPhoneNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omPhoneNumber', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOmReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omReference', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOmReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'omReference', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOrangeMoneyAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orangeMoneyAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByOrangeMoneyAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'orangeMoneyAmount', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByPaymentType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentType', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByPaymentTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentType', Sort.desc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.asc);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QAfterSortBy>
      thenByTotalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.desc);
    });
  }
}

extension OrangeMoneyInvoiceModelQueryWhereDistinct on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct> {
  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByCashAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cashAmount');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByClientName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clientName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByInvoiceNumber({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'invoiceNumber',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByIsCancelled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCancelled');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByOmPhoneNumber({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'omPhoneNumber',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByOmReference({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'omReference', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByOrangeMoneyAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'orangeMoneyAmount');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByPaymentType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'paymentType');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QDistinct>
      distinctByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalAmount');
    });
  }
}

extension OrangeMoneyInvoiceModelQueryProperty on QueryBuilder<
    OrangeMoneyInvoiceModel, OrangeMoneyInvoiceModel, QQueryProperty> {
  QueryBuilder<OrangeMoneyInvoiceModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, double, QQueryOperations>
      cashAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cashAmount');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, String, QQueryOperations>
      clientNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clientName');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, String, QQueryOperations>
      invoiceNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'invoiceNumber');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, bool, QQueryOperations>
      isCancelledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCancelled');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, String?, QQueryOperations>
      omPhoneNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'omPhoneNumber');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, String?, QQueryOperations>
      omReferenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'omReference');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, double, QQueryOperations>
      orangeMoneyAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'orangeMoneyAmount');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, PaymentType, QQueryOperations>
      paymentTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'paymentType');
    });
  }

  QueryBuilder<OrangeMoneyInvoiceModel, double, QQueryOperations>
      totalAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalAmount');
    });
  }
}
