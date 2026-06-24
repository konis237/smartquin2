// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_account_movement_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPartnerAccountMovementModelCollection on Isar {
  IsarCollection<PartnerAccountMovementModel>
      get partnerAccountMovementModels => this.collection();
}

const PartnerAccountMovementModelSchema = CollectionSchema(
  name: r'PartnerAccountMovementModel',
  id: 2659695451154294168,
  properties: {
    r'date': PropertySchema(
      id: 0,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'montant': PropertySchema(
      id: 1,
      name: r'montant',
      type: IsarType.double,
    ),
    r'partnerId': PropertySchema(
      id: 2,
      name: r'partnerId',
      type: IsarType.long,
    ),
    r'reference': PropertySchema(
      id: 3,
      name: r'reference',
      type: IsarType.string,
    ),
    r'soldeApres': PropertySchema(
      id: 4,
      name: r'soldeApres',
      type: IsarType.double,
    ),
    r'soldeAvant': PropertySchema(
      id: 5,
      name: r'soldeAvant',
      type: IsarType.double,
    ),
    r'type': PropertySchema(
      id: 6,
      name: r'type',
      type: IsarType.string,
      enumMap: _PartnerAccountMovementModeltypeEnumValueMap,
    )
  },
  estimateSize: _partnerAccountMovementModelEstimateSize,
  serialize: _partnerAccountMovementModelSerialize,
  deserialize: _partnerAccountMovementModelDeserialize,
  deserializeProp: _partnerAccountMovementModelDeserializeProp,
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
    r'type': IndexSchema(
      id: 5117122708147080838,
      name: r'type',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'type',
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
  getId: _partnerAccountMovementModelGetId,
  getLinks: _partnerAccountMovementModelGetLinks,
  attach: _partnerAccountMovementModelAttach,
  version: '3.1.0+1',
);

int _partnerAccountMovementModelEstimateSize(
  PartnerAccountMovementModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.reference.length * 3;
  bytesCount += 3 + object.type.name.length * 3;
  return bytesCount;
}

void _partnerAccountMovementModelSerialize(
  PartnerAccountMovementModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeDouble(offsets[1], object.montant);
  writer.writeLong(offsets[2], object.partnerId);
  writer.writeString(offsets[3], object.reference);
  writer.writeDouble(offsets[4], object.soldeApres);
  writer.writeDouble(offsets[5], object.soldeAvant);
  writer.writeString(offsets[6], object.type.name);
}

PartnerAccountMovementModel _partnerAccountMovementModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PartnerAccountMovementModel();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.montant = reader.readDouble(offsets[1]);
  object.partnerId = reader.readLong(offsets[2]);
  object.reference = reader.readString(offsets[3]);
  object.soldeApres = reader.readDouble(offsets[4]);
  object.soldeAvant = reader.readDouble(offsets[5]);
  object.type = _PartnerAccountMovementModeltypeValueEnumMap[
          reader.readStringOrNull(offsets[6])] ??
      MovementType.achatCredit;
  return object;
}

P _partnerAccountMovementModelDeserializeProp<P>(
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
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (_PartnerAccountMovementModeltypeValueEnumMap[
              reader.readStringOrNull(offset)] ??
          MovementType.achatCredit) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PartnerAccountMovementModeltypeEnumValueMap = {
  r'achatCredit': r'achatCredit',
  r'versement': r'versement',
  r'annulationVersement': r'annulationVersement',
};
const _PartnerAccountMovementModeltypeValueEnumMap = {
  r'achatCredit': MovementType.achatCredit,
  r'versement': MovementType.versement,
  r'annulationVersement': MovementType.annulationVersement,
};

Id _partnerAccountMovementModelGetId(PartnerAccountMovementModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _partnerAccountMovementModelGetLinks(
    PartnerAccountMovementModel object) {
  return [];
}

void _partnerAccountMovementModelAttach(
    IsarCollection<dynamic> col, Id id, PartnerAccountMovementModel object) {
  object.id = id;
}

extension PartnerAccountMovementModelQueryWhereSort on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QWhere> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhere> anyPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'partnerId'),
      );
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhere> anyDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'date'),
      );
    });
  }
}

extension PartnerAccountMovementModelQueryWhere on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QWhereClause> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> partnerIdEqualTo(int partnerId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'partnerId',
        value: [partnerId],
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> typeEqualTo(MovementType type) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'type',
        value: [type],
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> typeNotEqualTo(MovementType type) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'type',
              lower: [],
              upper: [type],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'type',
              lower: [type],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'type',
              lower: [type],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'type',
              lower: [],
              upper: [type],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterWhereClause> dateEqualTo(DateTime date) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'date',
        value: [date],
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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
}

extension PartnerAccountMovementModelQueryFilter on QueryBuilder<
    PartnerAccountMovementModel,
    PartnerAccountMovementModel,
    QFilterCondition> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> montantEqualTo(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> montantGreaterThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> montantLessThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> montantBetween(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> partnerIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'partnerId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceEqualTo(
    String value, {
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceGreaterThan(
    String value, {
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceLessThan(
    String value, {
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceBetween(
    String lower,
    String upper, {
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceStartsWith(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceEndsWith(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
          QAfterFilterCondition>
      referenceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
          QAfterFilterCondition>
      referenceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'reference',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> referenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeApresEqualTo(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeApresGreaterThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeApresLessThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeApresBetween(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeAvantEqualTo(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeAvantGreaterThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeAvantLessThan(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> soldeAvantBetween(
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

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeEqualTo(
    MovementType value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeGreaterThan(
    MovementType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeLessThan(
    MovementType value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeBetween(
    MovementType lower,
    MovementType upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'type',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
          QAfterFilterCondition>
      typeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'type',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
          QAfterFilterCondition>
      typeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'type',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'type',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterFilterCondition> typeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'type',
        value: '',
      ));
    });
  }
}

extension PartnerAccountMovementModelQueryObject on QueryBuilder<
    PartnerAccountMovementModel,
    PartnerAccountMovementModel,
    QFilterCondition> {}

extension PartnerAccountMovementModelQueryLinks on QueryBuilder<
    PartnerAccountMovementModel,
    PartnerAccountMovementModel,
    QFilterCondition> {}

extension PartnerAccountMovementModelQuerySortBy on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QSortBy> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByMontantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortBySoldeApresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortBySoldeAvantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension PartnerAccountMovementModelQuerySortThenBy on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QSortThenBy> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByMontantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'montant', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByPartnerIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'partnerId', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenBySoldeApresDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeApres', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenBySoldeAvantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'soldeAvant', Sort.desc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QAfterSortBy> thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }
}

extension PartnerAccountMovementModelQueryWhereDistinct on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QDistinct> {
  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctByMontant() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'montant');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctByPartnerId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'partnerId');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctByReference({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reference', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctBySoldeApres() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'soldeApres');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctBySoldeAvant() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'soldeAvant');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, PartnerAccountMovementModel,
      QDistinct> distinctByType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type', caseSensitive: caseSensitive);
    });
  }
}

extension PartnerAccountMovementModelQueryProperty on QueryBuilder<
    PartnerAccountMovementModel, PartnerAccountMovementModel, QQueryProperty> {
  QueryBuilder<PartnerAccountMovementModel, int, QQueryOperations>
      idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, DateTime, QQueryOperations>
      dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, double, QQueryOperations>
      montantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'montant');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, int, QQueryOperations>
      partnerIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'partnerId');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, String, QQueryOperations>
      referenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reference');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, double, QQueryOperations>
      soldeApresProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'soldeApres');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, double, QQueryOperations>
      soldeAvantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'soldeAvant');
    });
  }

  QueryBuilder<PartnerAccountMovementModel, MovementType, QQueryOperations>
      typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }
}
