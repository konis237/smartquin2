// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_credit_sale_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPartnerCreditSaleModelCollection on Isar {
  IsarCollection<PartnerCreditSaleModel> get partnerCreditSaleModels =>
      this.collection();
}

const PartnerCreditSaleModelSchema = CollectionSchema(
  name: r'PartnerCreditSaleModel',
  id: -3027218885247391057,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'montantTotal': PropertySchema(
      id: 1,
      name: r'montantTotal',
      type: IsarType.double,
    ),
    r'numeroFacture': PropertySchema(
      id: 2,
      name: r'numeroFacture',
      type: IsarType.string,
    ),
    r'partnerId': PropertySchema(
      id: 3,
      name: r'partnerId',
      type: IsarType.long,
    ),
    r'partnerName': PropertySchema(
      id: 4,
      name: r'partnerName',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 5,
      name: r'status',
      type: IsarType.string,
      enumMap: _PartnerCreditSaleModelstatusEnumValueMap,
    ),
    r'userId': PropertySchema(
      id: 6,
      name: r'userId',
      type: IsarType.long,
    ),
    r'userName': PropertySchema(
      id: 7,
      name: r'userName',
      type: IsarType.string,
    )
  },
  estimateSize: _partnerCreditSaleModelEstimateSize,
  serialize: _partnerCreditSaleModelSerialize,
  deserialize: _partnerCreditSaleModelDeserialize,
  deserializeProp: _partnerCreditSaleModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'partnerId': IndexSchema(
      id: 7309125563364222884,
      name: r'partnerId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'partnerId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'numeroFacture': IndexSchema(
      id: -2166596150674176752,
      name: r'numeroFacture',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'numeroFacture',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'date': IndexSchema(
      id: -7552997827385218417,
      name: r'date',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'date',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'status': IndexSchema(
      id: -107785170620420283,
      name: r'status',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'status',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _partnerCreditSaleModelGetId,
  getLinks: _partnerCreditSaleModelGetLinks,
  attach: _partnerCreditSaleModelAttach,
  version: '3.1.0+1',
);

int _partnerCreditSaleModelEstimateSize(
  PartnerCreditSaleModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.numeroFacture.length * 3;
  bytesCount += 3 + object.partnerName.length * 3;
  bytesCount += 3 + object.status.name.length * 3;
  {
    final value = object.userName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _partnerCreditSaleModelSerialize(
  PartnerCreditSaleModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeDouble(offsets[1], object.montantTotal);
  writer.writeString(offsets[2], object.numeroFacture);
  writer.writeLong(offsets[3], object.partnerId);
  writer.writeString(offsets[4], object.partnerName);
  writer.writeString(offsets[5], object.status.name);
  writer.writeLong(offsets[6], object.userId);
  writer.writeString(offsets[7], object.userName);
}

PartnerCreditSaleModel _partnerCreditSaleModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PartnerCreditSaleModel();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.montantTotal = reader.readDouble(offsets[1]);
  object.numeroFacture = reader.readString(offsets[2]);
  object.partnerId = reader.readLong(offsets[3]);
  object.partnerName = reader.readString(offsets[4]);
  object.status = _PartnerCreditSaleModelstatusValueEnumMap[
          reader.readStringOrNull(offsets[5])] ??
      SaleStatus.impayee;
  object.userId = reader.readLong(offsets[6]);
  object.userName = reader.readStringOrNull(offsets[7]);
  return object;
}

P _partnerCreditSaleModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (_PartnerCreditSaleModelstatusValueEnumMap[
              reader.readStringOrNull(offset)] ??
          SaleStatus.impayee) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PartnerCreditSaleModelstatusEnumValueMap = {
  r'impayee': r'impayee',
  r'partiellementPayee': r'partiellementPayee',
  r'soldee': r'soldee',
};
const _PartnerCreditSaleModelstatusValueEnumMap = {
  r'impayee': SaleStatus.impayee,
  r'partiellementPayee': SaleStatus.partiellementPayee,
  r'soldee': SaleStatus.soldee,
};

Id _partnerCreditSaleModelGetId(PartnerCreditSaleModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _partnerCreditSaleModelGetLinks(
    PartnerCreditSaleModel object) {
  return [];
}

void _partnerCreditSaleModelAttach(
    IsarCollection<dynamic> col, Id id, PartnerCreditSaleModel object) {
  object.id = id;
}

extension PartnerCreditSaleModelQueryWhereSort
    on QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QWhere> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterWhere>
      anyPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'partnerId'),
      );
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterWhere>
      anyDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'date'),
      );
    });
  }
}

extension PartnerCreditSaleModelQueryWhere on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QWhereClause> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> partnerIdEqualTo(int partnerId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'partnerId',
        value: [partnerId],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> partnerIdNotEqualTo(int partnerId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'partnerId',
              lower: [],
              upper: [partnerId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'partnerId',
              lower: [partnerId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'partnerId',
              lower: [partnerId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'partnerId',
              lower: [],
              upper: [partnerId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> partnerIdGreaterThan(
    int partnerId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'partnerId',
        lower: [partnerId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> partnerIdLessThan(
    int partnerId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'partnerId',
        lower: [],
        upper: [partnerId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> partnerIdBetween(
    int lowerPartnerId,
    int upperPartnerId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'partnerId',
        lower: [lowerPartnerId],
        includeLower: includeLower,
        upper: [upperPartnerId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> numeroFactureEqualTo(String numeroFacture) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'numeroFacture',
        value: [numeroFacture],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> numeroFactureNotEqualTo(String numeroFacture) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroFacture',
              lower: [],
              upper: [numeroFacture],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroFacture',
              lower: [numeroFacture],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroFacture',
              lower: [numeroFacture],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroFacture',
              lower: [],
              upper: [numeroFacture],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> dateEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'date',
        value: [date],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> dateNotEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [],
              upper: [date],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [date],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [date],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'date',
              lower: [],
              upper: [date],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> dateGreaterThan(
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [date],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> dateLessThan(
    DateTime date, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [],
        upper: [date],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> dateBetween(
    DateTime lowerDate,
    DateTime upperDate, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'date',
        lower: [lowerDate],
        includeLower: includeLower,
        upper: [upperDate],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> statusEqualTo(SaleStatus status) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'status',
        value: [status],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterWhereClause> statusNotEqualTo(SaleStatus status) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [],
              upper: [status],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [status],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [status],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [],
              upper: [status],
              includeUpper: false,
            ));
      }
    });
  }
}

extension PartnerCreditSaleModelQueryFilter on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QFilterCondition> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> montantTotalEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'montantTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> montantTotalGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'montantTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> montantTotalLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'montantTotal',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> montantTotalBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'montantTotal',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'numeroFacture',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      numeroFactureContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'numeroFacture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      numeroFactureMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'numeroFacture',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numeroFacture',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> numeroFactureIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'numeroFacture',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'partnerId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'partnerId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'partnerId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'partnerName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      partnerNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      partnerNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'partnerName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> partnerNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'partnerName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusEqualTo(
    SaleStatus value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusGreaterThan(
    SaleStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusLessThan(
    SaleStatus value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusBetween(
    SaleStatus lower,
    SaleStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userIdGreaterThan(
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userIdLessThan(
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userIdBetween(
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userName',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userName',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameEqualTo(
    String? value, {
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameGreaterThan(
    String? value, {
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameLessThan(
    String? value, {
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameBetween(
    String? lower,
    String? upper, {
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameStartsWith(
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameEndsWith(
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

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      userNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
          QAfterFilterCondition>
      userNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel,
      QAfterFilterCondition> userNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userName',
        value: '',
      ));
    });
  }
}

extension PartnerCreditSaleModelQueryObject on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QFilterCondition> {}

extension PartnerCreditSaleModelQueryLinks on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QFilterCondition> {}

extension PartnerCreditSaleModelQuerySortBy
    on QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QSortBy> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByMontantTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montantTotal', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByMontantTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montantTotal', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByNumeroFacture() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroFacture', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByNumeroFactureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroFacture', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByPartnerName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByPartnerNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      sortByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }
}

extension PartnerCreditSaleModelQuerySortThenBy on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QSortThenBy> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByMontantTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montantTotal', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByMontantTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montantTotal', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByNumeroFacture() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroFacture', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByNumeroFactureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroFacture', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByPartnerName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByPartnerNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QAfterSortBy>
      thenByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }
}

extension PartnerCreditSaleModelQueryWhereDistinct
    on QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct> {
  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByMontantTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'montantTotal');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByNumeroFacture({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'numeroFacture',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'partnerId');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByPartnerName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'partnerName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userId');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, PartnerCreditSaleModel, QDistinct>
      distinctByUserName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userName', caseSensitive: caseSensitive);
    });
  }
}

extension PartnerCreditSaleModelQueryProperty on QueryBuilder<
    PartnerCreditSaleModel, PartnerCreditSaleModel, QQueryProperty> {
  QueryBuilder<PartnerCreditSaleModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, DateTime, QQueryOperations>
      dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, double, QQueryOperations>
      montantTotalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'montantTotal');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, String, QQueryOperations>
      numeroFactureProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'numeroFacture');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, int, QQueryOperations>
      partnerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'partnerId');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, String, QQueryOperations>
      partnerNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'partnerName');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, SaleStatus, QQueryOperations>
      statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, int, QQueryOperations> userIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userId');
    });
  }

  QueryBuilder<PartnerCreditSaleModel, String?, QQueryOperations>
      userNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userName');
    });
  }
}
