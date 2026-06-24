// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_payment_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPartnerPaymentModelCollection on Isar {
  IsarCollection<PartnerPaymentModel> get partnerPaymentModels =>
      this.collection();
}

const PartnerPaymentModelSchema = CollectionSchema(
  name: r'PartnerPaymentModel',
  id: -1256430057768978283,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'modePaiement': PropertySchema(
      id: 1,
      name: r'modePaiement',
      type: IsarType.string,
      enumMap: _PartnerPaymentModelmodePaiementEnumValueMap,
    ),
    r'montant': PropertySchema(
      id: 2,
      name: r'montant',
      type: IsarType.double,
    ),
    r'numeroRecu': PropertySchema(
      id: 3,
      name: r'numeroRecu',
      type: IsarType.string,
    ),
    r'partnerId': PropertySchema(
      id: 4,
      name: r'partnerId',
      type: IsarType.long,
    ),
    r'partnerName': PropertySchema(
      id: 5,
      name: r'partnerName',
      type: IsarType.string,
    ),
    r'reference': PropertySchema(
      id: 6,
      name: r'reference',
      type: IsarType.string,
    ),
    r'soldeApres': PropertySchema(
      id: 7,
      name: r'soldeApres',
      type: IsarType.double,
    ),
    r'soldeAvant': PropertySchema(
      id: 8,
      name: r'soldeAvant',
      type: IsarType.double,
    ),
    r'userId': PropertySchema(
      id: 9,
      name: r'userId',
      type: IsarType.long,
    ),
    r'userName': PropertySchema(
      id: 10,
      name: r'userName',
      type: IsarType.string,
    )
  },
  estimateSize: _partnerPaymentModelEstimateSize,
  serialize: _partnerPaymentModelSerialize,
  deserialize: _partnerPaymentModelDeserialize,
  deserializeProp: _partnerPaymentModelDeserializeProp,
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
    r'numeroRecu': IndexSchema(
      id: 2220027198785827339,
      name: r'numeroRecu',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'numeroRecu',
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
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _partnerPaymentModelGetId,
  getLinks: _partnerPaymentModelGetLinks,
  attach: _partnerPaymentModelAttach,
  version: '3.1.0+1',
);

int _partnerPaymentModelEstimateSize(
  PartnerPaymentModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.modePaiement.name.length * 3;
  bytesCount += 3 + object.numeroRecu.length * 3;
  bytesCount += 3 + object.partnerName.length * 3;
  {
    final value = object.reference;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.userName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _partnerPaymentModelSerialize(
  PartnerPaymentModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeString(offsets[1], object.modePaiement.name);
  writer.writeDouble(offsets[2], object.montant);
  writer.writeString(offsets[3], object.numeroRecu);
  writer.writeLong(offsets[4], object.partnerId);
  writer.writeString(offsets[5], object.partnerName);
  writer.writeString(offsets[6], object.reference);
  writer.writeDouble(offsets[7], object.soldeApres);
  writer.writeDouble(offsets[8], object.soldeAvant);
  writer.writeLong(offsets[9], object.userId);
  writer.writeString(offsets[10], object.userName);
}

PartnerPaymentModel _partnerPaymentModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PartnerPaymentModel();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.modePaiement = _PartnerPaymentModelmodePaiementValueEnumMap[
          reader.readStringOrNull(offsets[1])] ??
      PaymentMode.especes;
  object.montant = reader.readDouble(offsets[2]);
  object.numeroRecu = reader.readString(offsets[3]);
  object.partnerId = reader.readLong(offsets[4]);
  object.partnerName = reader.readString(offsets[5]);
  object.reference = reader.readStringOrNull(offsets[6]);
  object.soldeApres = reader.readDouble(offsets[7]);
  object.soldeAvant = reader.readDouble(offsets[8]);
  object.userId = reader.readLong(offsets[9]);
  object.userName = reader.readStringOrNull(offsets[10]);
  return object;
}

P _partnerPaymentModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (_PartnerPaymentModelmodePaiementValueEnumMap[
              reader.readStringOrNull(offset)] ??
          PaymentMode.especes) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PartnerPaymentModelmodePaiementEnumValueMap = {
  r'especes': r'especes',
  r'cheque': r'cheque',
  r'virement': r'virement',
  r'mobileMoney': r'mobileMoney',
};
const _PartnerPaymentModelmodePaiementValueEnumMap = {
  r'especes': PaymentMode.especes,
  r'cheque': PaymentMode.cheque,
  r'virement': PaymentMode.virement,
  r'mobileMoney': PaymentMode.mobileMoney,
};

Id _partnerPaymentModelGetId(PartnerPaymentModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _partnerPaymentModelGetLinks(
    PartnerPaymentModel object) {
  return [];
}

void _partnerPaymentModelAttach(
    IsarCollection<dynamic> col, Id id, PartnerPaymentModel object) {
  object.id = id;
}

extension PartnerPaymentModelQueryWhereSort
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QWhere> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhere>
      anyPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'partnerId'),
      );
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhere>
      anyDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'date'),
      );
    });
  }
}

extension PartnerPaymentModelQueryWhere
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QWhereClause> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      partnerIdEqualTo(int partnerId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'partnerId',
        value: [partnerId],
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      partnerIdNotEqualTo(int partnerId) {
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      partnerIdGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      partnerIdLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      partnerIdBetween(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      numeroRecuEqualTo(String numeroRecu) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'numeroRecu',
        value: [numeroRecu],
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      numeroRecuNotEqualTo(String numeroRecu) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroRecu',
              lower: [],
              upper: [numeroRecu],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroRecu',
              lower: [numeroRecu],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroRecu',
              lower: [numeroRecu],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'numeroRecu',
              lower: [],
              upper: [numeroRecu],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      dateEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'date',
        value: [date],
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      dateNotEqualTo(DateTime date) {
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      dateGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      dateLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterWhereClause>
      dateBetween(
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
}

extension PartnerPaymentModelQueryFilter on QueryBuilder<PartnerPaymentModel,
    PartnerPaymentModel, QFilterCondition> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      dateGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      dateLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      dateBetween(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementEqualTo(
    PaymentMode value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementGreaterThan(
    PaymentMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementLessThan(
    PaymentMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementBetween(
    PaymentMode lower,
    PaymentMode upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'modePaiement',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'modePaiement',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'modePaiement',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'modePaiement',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      modePaiementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'modePaiement',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      montantEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'montant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      montantGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'montant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      montantLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'montant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      montantBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'montant',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'numeroRecu',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'numeroRecu',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'numeroRecu',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'numeroRecu',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      numeroRecuIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'numeroRecu',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerIdGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerIdLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerIdBetween(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameEqualTo(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameBetween(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameStartsWith(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameEndsWith(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'partnerName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'partnerName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      partnerNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'partnerName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'reference',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'reference',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'reference',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'reference',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      referenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeApresEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'soldeApres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeApresGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'soldeApres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeApresLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'soldeApres',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeApresBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'soldeApres',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeAvantEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'soldeAvant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeAvantGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'soldeAvant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeAvantLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'soldeAvant',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      soldeAvantBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'soldeAvant',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userName',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userName',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameEqualTo(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameGreaterThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameLessThan(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameBetween(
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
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

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterFilterCondition>
      userNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userName',
        value: '',
      ));
    });
  }
}

extension PartnerPaymentModelQueryObject on QueryBuilder<PartnerPaymentModel,
    PartnerPaymentModel, QFilterCondition> {}

extension PartnerPaymentModelQueryLinks on QueryBuilder<PartnerPaymentModel,
    PartnerPaymentModel, QFilterCondition> {}

extension PartnerPaymentModelQuerySortBy
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QSortBy> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByModePaiement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modePaiement', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByModePaiementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modePaiement', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByMontantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByNumeroRecu() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroRecu', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByNumeroRecuDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroRecu', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByPartnerName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByPartnerNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortBySoldeApresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortBySoldeAvantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      sortByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }
}

extension PartnerPaymentModelQuerySortThenBy
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QSortThenBy> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByModePaiement() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modePaiement', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByModePaiementDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'modePaiement', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByMontantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByNumeroRecu() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroRecu', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByNumeroRecuDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'numeroRecu', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByPartnerName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByPartnerNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerName', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenBySoldeApresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenBySoldeAvantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByUserIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userId', Sort.desc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByUserName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.asc);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QAfterSortBy>
      thenByUserNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userName', Sort.desc);
    });
  }
}

extension PartnerPaymentModelQueryWhereDistinct
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct> {
  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByModePaiement({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'modePaiement', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'montant');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByNumeroRecu({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'numeroRecu', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'partnerId');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByPartnerName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'partnerName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByReference({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reference', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'soldeApres');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'soldeAvant');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByUserId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userId');
    });
  }

  QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QDistinct>
      distinctByUserName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userName', caseSensitive: caseSensitive);
    });
  }
}

extension PartnerPaymentModelQueryProperty
    on QueryBuilder<PartnerPaymentModel, PartnerPaymentModel, QQueryProperty> {
  QueryBuilder<PartnerPaymentModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PartnerPaymentModel, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<PartnerPaymentModel, PaymentMode, QQueryOperations>
      modePaiementProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'modePaiement');
    });
  }

  QueryBuilder<PartnerPaymentModel, double, QQueryOperations>
      montantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'montant');
    });
  }

  QueryBuilder<PartnerPaymentModel, String, QQueryOperations>
      numeroRecuProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'numeroRecu');
    });
  }

  QueryBuilder<PartnerPaymentModel, int, QQueryOperations> partnerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'partnerId');
    });
  }

  QueryBuilder<PartnerPaymentModel, String, QQueryOperations>
      partnerNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'partnerName');
    });
  }

  QueryBuilder<PartnerPaymentModel, String?, QQueryOperations>
      referenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reference');
    });
  }

  QueryBuilder<PartnerPaymentModel, double, QQueryOperations>
      soldeApresProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'soldeApres');
    });
  }

  QueryBuilder<PartnerPaymentModel, double, QQueryOperations>
      soldeAvantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'soldeAvant');
    });
  }

  QueryBuilder<PartnerPaymentModel, int, QQueryOperations> userIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userId');
    });
  }

  QueryBuilder<PartnerPaymentModel, String?, QQueryOperations>
      userNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userName');
    });
  }
}
