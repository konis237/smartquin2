// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proforma_settings_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetProformaSettingsModelCollection on Isar {
  IsarCollection<ProformaSettingsModel> get proformaSettingsModels =>
      this.collection();
}

const ProformaSettingsModelSchema = CollectionSchema(
  name: r'ProformaSettingsModel',
  id: -4803897583947162967,
  properties: {
    r'borderWidth': PropertySchema(
      id: 0,
      name: r'borderWidth',
      type: IsarType.double,
    ),
    r'documentTitle': PropertySchema(
      id: 1,
      name: r'documentTitle',
      type: IsarType.string,
    ),
    r'fontSizeBody': PropertySchema(
      id: 2,
      name: r'fontSizeBody',
      type: IsarType.double,
    ),
    r'fontSizeSmall': PropertySchema(
      id: 3,
      name: r'fontSizeSmall',
      type: IsarType.double,
    ),
    r'fontSizeTitle': PropertySchema(
      id: 4,
      name: r'fontSizeTitle',
      type: IsarType.double,
    ),
    r'marginBottom': PropertySchema(
      id: 5,
      name: r'marginBottom',
      type: IsarType.double,
    ),
    r'marginLeft': PropertySchema(
      id: 6,
      name: r'marginLeft',
      type: IsarType.double,
    ),
    r'marginRight': PropertySchema(
      id: 7,
      name: r'marginRight',
      type: IsarType.double,
    ),
    r'marginTop': PropertySchema(
      id: 8,
      name: r'marginTop',
      type: IsarType.double,
    ),
    r'mentionLegale1': PropertySchema(
      id: 9,
      name: r'mentionLegale1',
      type: IsarType.string,
    ),
    r'mentionLegale2': PropertySchema(
      id: 10,
      name: r'mentionLegale2',
      type: IsarType.string,
    ),
    r'showBorders': PropertySchema(
      id: 11,
      name: r'showBorders',
      type: IsarType.bool,
    ),
    r'showCompanyAddress': PropertySchema(
      id: 12,
      name: r'showCompanyAddress',
      type: IsarType.bool,
    ),
    r'showCompanyPhone': PropertySchema(
      id: 13,
      name: r'showCompanyPhone',
      type: IsarType.bool,
    ),
    r'showCompanyRC': PropertySchema(
      id: 14,
      name: r'showCompanyRC',
      type: IsarType.bool,
    ),
    r'showCompanySubtitle': PropertySchema(
      id: 15,
      name: r'showCompanySubtitle',
      type: IsarType.bool,
    ),
    r'showHorizontalLines': PropertySchema(
      id: 16,
      name: r'showHorizontalLines',
      type: IsarType.bool,
    ),
    r'showQuantity': PropertySchema(
      id: 17,
      name: r'showQuantity',
      type: IsarType.bool,
    ),
    r'showReference': PropertySchema(
      id: 18,
      name: r'showReference',
      type: IsarType.bool,
    ),
    r'showSignatureClient': PropertySchema(
      id: 19,
      name: r'showSignatureClient',
      type: IsarType.bool,
    ),
    r'showSignatureVendeur': PropertySchema(
      id: 20,
      name: r'showSignatureVendeur',
      type: IsarType.bool,
    ),
    r'showTotal': PropertySchema(
      id: 21,
      name: r'showTotal',
      type: IsarType.bool,
    ),
    r'showUnitPrice': PropertySchema(
      id: 22,
      name: r'showUnitPrice',
      type: IsarType.bool,
    ),
    r'showVerticalLines': PropertySchema(
      id: 23,
      name: r'showVerticalLines',
      type: IsarType.bool,
    ),
    r'signatureClientLabel': PropertySchema(
      id: 24,
      name: r'signatureClientLabel',
      type: IsarType.string,
    ),
    r'signatureVendeurLabel': PropertySchema(
      id: 25,
      name: r'signatureVendeurLabel',
      type: IsarType.string,
    )
  },
  estimateSize: _proformaSettingsModelEstimateSize,
  serialize: _proformaSettingsModelSerialize,
  deserialize: _proformaSettingsModelDeserialize,
  deserializeProp: _proformaSettingsModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _proformaSettingsModelGetId,
  getLinks: _proformaSettingsModelGetLinks,
  attach: _proformaSettingsModelAttach,
  version: '3.1.0+1',
);

int _proformaSettingsModelEstimateSize(
  ProformaSettingsModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.documentTitle.length * 3;
  bytesCount += 3 + object.mentionLegale1.length * 3;
  bytesCount += 3 + object.mentionLegale2.length * 3;
  bytesCount += 3 + object.signatureClientLabel.length * 3;
  bytesCount += 3 + object.signatureVendeurLabel.length * 3;
  return bytesCount;
}

void _proformaSettingsModelSerialize(
  ProformaSettingsModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.borderWidth);
  writer.writeString(offsets[1], object.documentTitle);
  writer.writeDouble(offsets[2], object.fontSizeBody);
  writer.writeDouble(offsets[3], object.fontSizeSmall);
  writer.writeDouble(offsets[4], object.fontSizeTitle);
  writer.writeDouble(offsets[5], object.marginBottom);
  writer.writeDouble(offsets[6], object.marginLeft);
  writer.writeDouble(offsets[7], object.marginRight);
  writer.writeDouble(offsets[8], object.marginTop);
  writer.writeString(offsets[9], object.mentionLegale1);
  writer.writeString(offsets[10], object.mentionLegale2);
  writer.writeBool(offsets[11], object.showBorders);
  writer.writeBool(offsets[12], object.showCompanyAddress);
  writer.writeBool(offsets[13], object.showCompanyPhone);
  writer.writeBool(offsets[14], object.showCompanyRC);
  writer.writeBool(offsets[15], object.showCompanySubtitle);
  writer.writeBool(offsets[16], object.showHorizontalLines);
  writer.writeBool(offsets[17], object.showQuantity);
  writer.writeBool(offsets[18], object.showReference);
  writer.writeBool(offsets[19], object.showSignatureClient);
  writer.writeBool(offsets[20], object.showSignatureVendeur);
  writer.writeBool(offsets[21], object.showTotal);
  writer.writeBool(offsets[22], object.showUnitPrice);
  writer.writeBool(offsets[23], object.showVerticalLines);
  writer.writeString(offsets[24], object.signatureClientLabel);
  writer.writeString(offsets[25], object.signatureVendeurLabel);
}

ProformaSettingsModel _proformaSettingsModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ProformaSettingsModel();
  object.borderWidth = reader.readDouble(offsets[0]);
  object.documentTitle = reader.readString(offsets[1]);
  object.fontSizeBody = reader.readDouble(offsets[2]);
  object.fontSizeSmall = reader.readDouble(offsets[3]);
  object.fontSizeTitle = reader.readDouble(offsets[4]);
  object.id = id;
  object.marginBottom = reader.readDouble(offsets[5]);
  object.marginLeft = reader.readDouble(offsets[6]);
  object.marginRight = reader.readDouble(offsets[7]);
  object.marginTop = reader.readDouble(offsets[8]);
  object.mentionLegale1 = reader.readString(offsets[9]);
  object.mentionLegale2 = reader.readString(offsets[10]);
  object.showBorders = reader.readBool(offsets[11]);
  object.showCompanyAddress = reader.readBool(offsets[12]);
  object.showCompanyPhone = reader.readBool(offsets[13]);
  object.showCompanyRC = reader.readBool(offsets[14]);
  object.showCompanySubtitle = reader.readBool(offsets[15]);
  object.showHorizontalLines = reader.readBool(offsets[16]);
  object.showQuantity = reader.readBool(offsets[17]);
  object.showReference = reader.readBool(offsets[18]);
  object.showSignatureClient = reader.readBool(offsets[19]);
  object.showSignatureVendeur = reader.readBool(offsets[20]);
  object.showTotal = reader.readBool(offsets[21]);
  object.showUnitPrice = reader.readBool(offsets[22]);
  object.showVerticalLines = reader.readBool(offsets[23]);
  object.signatureClientLabel = reader.readString(offsets[24]);
  object.signatureVendeurLabel = reader.readString(offsets[25]);
  return object;
}

P _proformaSettingsModelDeserializeProp<P>(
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
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readDouble(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readString(offset)) as P;
    case 11:
      return (reader.readBool(offset)) as P;
    case 12:
      return (reader.readBool(offset)) as P;
    case 13:
      return (reader.readBool(offset)) as P;
    case 14:
      return (reader.readBool(offset)) as P;
    case 15:
      return (reader.readBool(offset)) as P;
    case 16:
      return (reader.readBool(offset)) as P;
    case 17:
      return (reader.readBool(offset)) as P;
    case 18:
      return (reader.readBool(offset)) as P;
    case 19:
      return (reader.readBool(offset)) as P;
    case 20:
      return (reader.readBool(offset)) as P;
    case 21:
      return (reader.readBool(offset)) as P;
    case 22:
      return (reader.readBool(offset)) as P;
    case 23:
      return (reader.readBool(offset)) as P;
    case 24:
      return (reader.readString(offset)) as P;
    case 25:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _proformaSettingsModelGetId(ProformaSettingsModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _proformaSettingsModelGetLinks(
    ProformaSettingsModel object) {
  return [];
}

void _proformaSettingsModelAttach(
    IsarCollection<dynamic> col, Id id, ProformaSettingsModel object) {
  object.id = id;
}

extension ProformaSettingsModelQueryWhereSort
    on QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QWhere> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ProformaSettingsModelQueryWhere on QueryBuilder<ProformaSettingsModel,
    ProformaSettingsModel, QWhereClause> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhereClause>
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

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterWhereClause>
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

extension ProformaSettingsModelQueryFilter on QueryBuilder<
    ProformaSettingsModel, ProformaSettingsModel, QFilterCondition> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> borderWidthEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'borderWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> borderWidthGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'borderWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> borderWidthLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'borderWidth',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> borderWidthBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'borderWidth',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'documentTitle',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      documentTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'documentTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      documentTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'documentTitle',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'documentTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> documentTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'documentTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeBodyEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fontSizeBody',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeBodyGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fontSizeBody',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeBodyLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fontSizeBody',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeBodyBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fontSizeBody',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeSmallEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fontSizeSmall',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeSmallGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fontSizeSmall',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeSmallLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fontSizeSmall',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeSmallBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fontSizeSmall',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeTitleEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fontSizeTitle',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeTitleGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fontSizeTitle',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeTitleLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fontSizeTitle',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> fontSizeTitleBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fontSizeTitle',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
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

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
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

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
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

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginBottomEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'marginBottom',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginBottomGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'marginBottom',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginBottomLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'marginBottom',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginBottomBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'marginBottom',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginLeftEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'marginLeft',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginLeftGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'marginLeft',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginLeftLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'marginLeft',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginLeftBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'marginLeft',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginRightEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'marginRight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginRightGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'marginRight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginRightLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'marginRight',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginRightBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'marginRight',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginTopEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'marginTop',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginTopGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'marginTop',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginTopLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'marginTop',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> marginTopBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'marginTop',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1EqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mentionLegale1',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1StartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1EndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      mentionLegale1Contains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mentionLegale1',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      mentionLegale1Matches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mentionLegale1',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mentionLegale1',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale1IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mentionLegale1',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2EqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mentionLegale2',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2StartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2EndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      mentionLegale2Contains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mentionLegale2',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      mentionLegale2Matches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mentionLegale2',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mentionLegale2',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> mentionLegale2IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mentionLegale2',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showBordersEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showBorders',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showCompanyAddressEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showCompanyAddress',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showCompanyPhoneEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showCompanyPhone',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showCompanyRCEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showCompanyRC',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showCompanySubtitleEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showCompanySubtitle',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showHorizontalLinesEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showHorizontalLines',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showQuantityEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showQuantity',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showReferenceEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showReference',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showSignatureClientEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showSignatureClient',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showSignatureVendeurEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showSignatureVendeur',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showTotalEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showTotal',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showUnitPriceEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showUnitPrice',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> showVerticalLinesEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'showVerticalLines',
        value: value,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'signatureClientLabel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      signatureClientLabelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'signatureClientLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      signatureClientLabelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'signatureClientLabel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'signatureClientLabel',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureClientLabelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'signatureClientLabel',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'signatureVendeurLabel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      signatureVendeurLabelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'signatureVendeurLabel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
          QAfterFilterCondition>
      signatureVendeurLabelMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'signatureVendeurLabel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'signatureVendeurLabel',
        value: '',
      ));
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel,
      QAfterFilterCondition> signatureVendeurLabelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'signatureVendeurLabel',
        value: '',
      ));
    });
  }
}

extension ProformaSettingsModelQueryObject on QueryBuilder<
    ProformaSettingsModel, ProformaSettingsModel, QFilterCondition> {}

extension ProformaSettingsModelQueryLinks on QueryBuilder<ProformaSettingsModel,
    ProformaSettingsModel, QFilterCondition> {}

extension ProformaSettingsModelQuerySortBy
    on QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QSortBy> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByBorderWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'borderWidth', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByBorderWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'borderWidth', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByDocumentTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'documentTitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByDocumentTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'documentTitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeBody', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeBody', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeSmall() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeSmall', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeSmallDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeSmall', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeTitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByFontSizeTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeTitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginBottom() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginBottom', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginBottomDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginBottom', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginLeft', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginLeft', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginRight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginRight', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginRightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginRight', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginTop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginTop', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMarginTopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginTop', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMentionLegale1() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale1', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMentionLegale1Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale1', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMentionLegale2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale2', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByMentionLegale2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale2', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowBorders() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showBorders', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowBordersDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showBorders', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyAddress', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyAddress', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyPhone', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyPhone', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyRC() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyRC', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanyRCDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyRC', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanySubtitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanySubtitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowCompanySubtitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanySubtitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowHorizontalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHorizontalLines', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowHorizontalLinesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHorizontalLines', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQuantity', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQuantity', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showReference', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showReference', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowSignatureClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureClient', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowSignatureClientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureClient', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowSignatureVendeur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureVendeur', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowSignatureVendeurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureVendeur', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showTotal', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showTotal', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowUnitPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showUnitPrice', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowUnitPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showUnitPrice', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowVerticalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showVerticalLines', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortByShowVerticalLinesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showVerticalLines', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortBySignatureClientLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureClientLabel', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortBySignatureClientLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureClientLabel', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortBySignatureVendeurLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureVendeurLabel', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      sortBySignatureVendeurLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureVendeurLabel', Sort.desc);
    });
  }
}

extension ProformaSettingsModelQuerySortThenBy
    on QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QSortThenBy> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByBorderWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'borderWidth', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByBorderWidthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'borderWidth', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByDocumentTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'documentTitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByDocumentTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'documentTitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeBody', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeBodyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeBody', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeSmall() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeSmall', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeSmallDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeSmall', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeTitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByFontSizeTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fontSizeTitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginBottom() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginBottom', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginBottomDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginBottom', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginLeft', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginLeftDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginLeft', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginRight() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginRight', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginRightDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginRight', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginTop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginTop', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMarginTopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'marginTop', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMentionLegale1() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale1', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMentionLegale1Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale1', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMentionLegale2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale2', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByMentionLegale2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mentionLegale2', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowBorders() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showBorders', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowBordersDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showBorders', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyAddress', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyAddress', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyPhone', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyPhone', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyRC() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyRC', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanyRCDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanyRC', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanySubtitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanySubtitle', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowCompanySubtitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showCompanySubtitle', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowHorizontalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHorizontalLines', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowHorizontalLinesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showHorizontalLines', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQuantity', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowQuantityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showQuantity', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showReference', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showReference', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowSignatureClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureClient', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowSignatureClientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureClient', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowSignatureVendeur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureVendeur', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowSignatureVendeurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showSignatureVendeur', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showTotal', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showTotal', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowUnitPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showUnitPrice', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowUnitPriceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showUnitPrice', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowVerticalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showVerticalLines', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenByShowVerticalLinesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'showVerticalLines', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenBySignatureClientLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureClientLabel', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenBySignatureClientLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureClientLabel', Sort.desc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenBySignatureVendeurLabel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureVendeurLabel', Sort.asc);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QAfterSortBy>
      thenBySignatureVendeurLabelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'signatureVendeurLabel', Sort.desc);
    });
  }
}

extension ProformaSettingsModelQueryWhereDistinct
    on QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct> {
  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByBorderWidth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'borderWidth');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByDocumentTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'documentTitle',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByFontSizeBody() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fontSizeBody');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByFontSizeSmall() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fontSizeSmall');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByFontSizeTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fontSizeTitle');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMarginBottom() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marginBottom');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMarginLeft() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marginLeft');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMarginRight() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marginRight');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMarginTop() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'marginTop');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMentionLegale1({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mentionLegale1',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByMentionLegale2({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mentionLegale2',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowBorders() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showBorders');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowCompanyAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showCompanyAddress');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowCompanyPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showCompanyPhone');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowCompanyRC() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showCompanyRC');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowCompanySubtitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showCompanySubtitle');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowHorizontalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showHorizontalLines');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowQuantity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showQuantity');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showReference');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowSignatureClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showSignatureClient');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowSignatureVendeur() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showSignatureVendeur');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showTotal');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowUnitPrice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showUnitPrice');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctByShowVerticalLines() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'showVerticalLines');
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctBySignatureClientLabel({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'signatureClientLabel',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProformaSettingsModel, ProformaSettingsModel, QDistinct>
      distinctBySignatureVendeurLabel({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'signatureVendeurLabel',
          caseSensitive: caseSensitive);
    });
  }
}

extension ProformaSettingsModelQueryProperty on QueryBuilder<
    ProformaSettingsModel, ProformaSettingsModel, QQueryProperty> {
  QueryBuilder<ProformaSettingsModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      borderWidthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'borderWidth');
    });
  }

  QueryBuilder<ProformaSettingsModel, String, QQueryOperations>
      documentTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'documentTitle');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      fontSizeBodyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fontSizeBody');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      fontSizeSmallProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fontSizeSmall');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      fontSizeTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fontSizeTitle');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      marginBottomProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marginBottom');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      marginLeftProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marginLeft');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      marginRightProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marginRight');
    });
  }

  QueryBuilder<ProformaSettingsModel, double, QQueryOperations>
      marginTopProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'marginTop');
    });
  }

  QueryBuilder<ProformaSettingsModel, String, QQueryOperations>
      mentionLegale1Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mentionLegale1');
    });
  }

  QueryBuilder<ProformaSettingsModel, String, QQueryOperations>
      mentionLegale2Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mentionLegale2');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showBordersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showBorders');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showCompanyAddressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showCompanyAddress');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showCompanyPhoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showCompanyPhone');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showCompanyRCProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showCompanyRC');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showCompanySubtitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showCompanySubtitle');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showHorizontalLinesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showHorizontalLines');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showQuantityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showQuantity');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showReferenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showReference');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showSignatureClientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showSignatureClient');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showSignatureVendeurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showSignatureVendeur');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showTotalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showTotal');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showUnitPriceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showUnitPrice');
    });
  }

  QueryBuilder<ProformaSettingsModel, bool, QQueryOperations>
      showVerticalLinesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'showVerticalLines');
    });
  }

  QueryBuilder<ProformaSettingsModel, String, QQueryOperations>
      signatureClientLabelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'signatureClientLabel');
    });
  }

  QueryBuilder<ProformaSettingsModel, String, QQueryOperations>
      signatureVendeurLabelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'signatureVendeurLabel');
    });
  }
}
