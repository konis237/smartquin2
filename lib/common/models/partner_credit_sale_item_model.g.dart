// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner_credit_sale_item_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPartnerCreditSaleItemModelCollection on Isar {
  IsarCollection<PartnerCreditSaleItemModel> get partnerCreditSaleItemModels =>
      this.collection();
}

const PartnerCreditSaleItemModelSchema = CollectionSchema(
  name: r'PartnerCreditSaleItemModel',
  id: 5682430652454962535,
  properties: {
    r'creditSaleId': PropertySchema(
      id: 0,
      name: r'creditSaleId',
      type: IsarType.long,
    ),
    r'prixUnitaire': PropertySchema(
      id: 1,
      name: r'prixUnitaire',
      type: IsarType.double,
    ),
    r'productId': PropertySchema(
      id: 2,
      name: r'productId',
      type: IsarType.long,
    ),
    r'productName': PropertySchema(
      id: 3,
      name: r'productName',
      type: IsarType.string,
    ),
    r'productReference': PropertySchema(
      id: 4,
      name: r'productReference',
      type: IsarType.string,
    ),
    r'quantite': PropertySchema(
      id: 5,
      name: r'quantite',
      type: IsarType.double,
    ),
    r'total': PropertySchema(
      id: 6,
      name: r'total',
      type: IsarType.double,
    )
  },
  estimateSize: _partnerCreditSaleItemModelEstimateSize,
  serialize: _partnerCreditSaleItemModelSerialize,
  deserialize: _partnerCreditSaleItemModelDeserialize,
  deserializeProp: _partnerCreditSaleItemModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'creditSaleId': IndexSchema(
      id: -5431097836096347734,
      name: r'creditSaleId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'creditSaleId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _partnerCreditSaleItemModelGetId,
  getLinks: _partnerCreditSaleItemModelGetLinks,
  attach: _partnerCreditSaleItemModelAttach,
  version: '3.1.0+1',
);

int _partnerCreditSaleItemModelEstimateSize(
  PartnerCreditSaleItemModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.productName.length * 3;
  {
    final value = object.productReference;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _partnerCreditSaleItemModelSerialize(
  PartnerCreditSaleItemModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.creditSaleId);
  writer.writeDouble(offsets[1], object.prixUnitaire);
  writer.writeLong(offsets[2], object.productId);
  writer.writeString(offsets[3], object.productName);
  writer.writeString(offsets[4], object.productReference);
  writer.writeDouble(offsets[5], object.quantite);
  writer.writeDouble(offsets[6], object.total);
}

PartnerCreditSaleItemModel _partnerCreditSaleItemModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PartnerCreditSaleItemModel();
  object.creditSaleId = reader.readLong(offsets[0]);
  object.id = id;
  object.prixUnitaire = reader.readDouble(offsets[1]);
  object.productId = reader.readLong(offsets[2]);
  object.productName = reader.readString(offsets[3]);
  object.productReference = reader.readStringOrNull(offsets[4]);
  object.quantite = reader.readDouble(offsets[5]);
  object.total = reader.readDouble(offsets[6]);
  return object;
}

P _partnerCreditSaleItemModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _partnerCreditSaleItemModelGetId(PartnerCreditSaleItemModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _partnerCreditSaleItemModelGetLinks(
    PartnerCreditSaleItemModel object) {
  return [];
}

void _partnerCreditSaleItemModelAttach(
    IsarCollection<dynamic> col, Id id, PartnerCreditSaleItemModel object) {
  object.id = id;
}

extension PartnerCreditSaleItemModelQueryWhereSort on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QWhere> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhere> anyCreditSaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'creditSaleId'),
      );
    });
  }
}

extension PartnerCreditSaleItemModelQueryWhere on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QWhereClause> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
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

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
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

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> creditSaleIdEqualTo(int creditSaleId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'creditSaleId',
        value: [creditSaleId],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> creditSaleIdNotEqualTo(int creditSaleId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'creditSaleId',
              lower: [],
              upper: [creditSaleId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'creditSaleId',
              lower: [creditSaleId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'creditSaleId',
              lower: [creditSaleId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'creditSaleId',
              lower: [],
              upper: [creditSaleId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> creditSaleIdGreaterThan(
    int creditSaleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'creditSaleId',
        lower: [creditSaleId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> creditSaleIdLessThan(
    int creditSaleId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'creditSaleId',
        lower: [],
        upper: [creditSaleId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterWhereClause> creditSaleIdBetween(
    int lowerCreditSaleId,
    int upperCreditSaleId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'creditSaleId',
        lower: [lowerCreditSaleId],
        includeLower: includeLower,
        upper: [upperCreditSaleId],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PartnerCreditSaleItemModelQueryFilter on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QFilterCondition> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> creditSaleIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'creditSaleId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> creditSaleIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'creditSaleId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> creditSaleIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'creditSaleId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> creditSaleIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'creditSaleId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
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

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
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

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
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

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> prixUnitaireEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prixUnitaire',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> prixUnitaireGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'prixUnitaire',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> prixUnitaireLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'prixUnitaire',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> prixUnitaireBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'prixUnitaire',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'productId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'productId',
        value: value,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'productId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'productName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
          QAfterFilterCondition>
      productNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'productName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
          QAfterFilterCondition>
      productNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'productName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'productName',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'productReference',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'productReference',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'productReference',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
          QAfterFilterCondition>
      productReferenceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'productReference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
          QAfterFilterCondition>
      productReferenceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'productReference',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productReference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> productReferenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'productReference',
        value: '',
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> quantiteEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'quantite',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> quantiteGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'quantite',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> quantiteLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'quantite',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> quantiteBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'quantite',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> totalEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'total',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> totalGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'total',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> totalLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'total',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterFilterCondition> totalBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'total',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }
}

extension PartnerCreditSaleItemModelQueryObject on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QFilterCondition> {}

extension PartnerCreditSaleItemModelQueryLinks on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QFilterCondition> {}

extension PartnerCreditSaleItemModelQuerySortBy on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QSortBy> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByCreditSaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creditSaleId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByCreditSaleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creditSaleId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByPrixUnitaire() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixUnitaire', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByPrixUnitaireDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixUnitaire', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productName', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productReference', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByProductReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productReference', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByQuantiteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> sortByTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.desc);
    });
  }
}

extension PartnerCreditSaleItemModelQuerySortThenBy on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QSortThenBy> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByCreditSaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creditSaleId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByCreditSaleIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'creditSaleId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByPrixUnitaire() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixUnitaire', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByPrixUnitaireDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixUnitaire', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productId', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productName', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productName', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productReference', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByProductReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productReference', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByQuantiteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.desc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.asc);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QAfterSortBy> thenByTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.desc);
    });
  }
}

extension PartnerCreditSaleItemModelQueryWhereDistinct on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QDistinct> {
  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByCreditSaleId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'creditSaleId');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByPrixUnitaire() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'prixUnitaire');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByProductId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productId');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByProductName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByProductReference({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productReference',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantite');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, PartnerCreditSaleItemModel,
      QDistinct> distinctByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'total');
    });
  }
}

extension PartnerCreditSaleItemModelQueryProperty on QueryBuilder<
    PartnerCreditSaleItemModel, PartnerCreditSaleItemModel, QQueryProperty> {
  QueryBuilder<PartnerCreditSaleItemModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, int, QQueryOperations>
      creditSaleIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'creditSaleId');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, double, QQueryOperations>
      prixUnitaireProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'prixUnitaire');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, int, QQueryOperations>
      productIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productId');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, String, QQueryOperations>
      productNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productName');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, String?, QQueryOperations>
      productReferenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productReference');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, double, QQueryOperations>
      quantiteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantite');
    });
  }

  QueryBuilder<PartnerCreditSaleItemModel, double, QQueryOperations>
      totalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'total');
    });
  }
}
