// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_settings_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPrintSettingsModelCollection on Isar {
  IsarCollection<PrintSettingsModel> get printSettingsModels =>
      this.collection();
}

const PrintSettingsModelSchema = CollectionSchema(
  name: r'PrintSettingsModel',
  id: 7810274081332910767,
  properties: {
    r'defaultPrinterId': PropertySchema(
      id: 0,
      name: r'defaultPrinterId',
      type: IsarType.string,
    ),
    r'defaultPrinterName': PropertySchema(
      id: 1,
      name: r'defaultPrinterName',
      type: IsarType.string,
    ),
    r'printViaServer': PropertySchema(
      id: 2,
      name: r'printViaServer',
      type: IsarType.bool,
    ),
    r'updatedAt': PropertySchema(
      id: 3,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _printSettingsModelEstimateSize,
  serialize: _printSettingsModelSerialize,
  deserialize: _printSettingsModelDeserialize,
  deserializeProp: _printSettingsModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _printSettingsModelGetId,
  getLinks: _printSettingsModelGetLinks,
  attach: _printSettingsModelAttach,
  version: '3.1.0+1',
);

int _printSettingsModelEstimateSize(
  PrintSettingsModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.defaultPrinterId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.defaultPrinterName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _printSettingsModelSerialize(
  PrintSettingsModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.defaultPrinterId);
  writer.writeString(offsets[1], object.defaultPrinterName);
  writer.writeBool(offsets[2], object.printViaServer);
  writer.writeDateTime(offsets[3], object.updatedAt);
}

PrintSettingsModel _printSettingsModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PrintSettingsModel();
  object.defaultPrinterId = reader.readStringOrNull(offsets[0]);
  object.defaultPrinterName = reader.readStringOrNull(offsets[1]);
  object.id = id;
  object.printViaServer = reader.readBool(offsets[2]);
  object.updatedAt = reader.readDateTime(offsets[3]);
  return object;
}

P _printSettingsModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _printSettingsModelGetId(PrintSettingsModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _printSettingsModelGetLinks(
    PrintSettingsModel object) {
  return [];
}

void _printSettingsModelAttach(
    IsarCollection<dynamic> col, Id id, PrintSettingsModel object) {
  object.id = id;
}

extension PrintSettingsModelQueryWhereSort
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QWhere> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PrintSettingsModelQueryWhere
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QWhereClause> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhereClause>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterWhereClause>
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

extension PrintSettingsModelQueryFilter
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QFilterCondition> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'defaultPrinterId',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'defaultPrinterId',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'defaultPrinterId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'defaultPrinterId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'defaultPrinterId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'defaultPrinterId',
        value: '',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'defaultPrinterId',
        value: '',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'defaultPrinterName',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'defaultPrinterName',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'defaultPrinterName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'defaultPrinterName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'defaultPrinterName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'defaultPrinterName',
        value: '',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      defaultPrinterNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'defaultPrinterName',
        value: '',
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      printViaServerEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'printViaServer',
        value: value,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterFilterCondition>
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
}

extension PrintSettingsModelQueryObject
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QFilterCondition> {}

extension PrintSettingsModelQueryLinks
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QFilterCondition> {}

extension PrintSettingsModelQuerySortBy
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QSortBy> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByDefaultPrinterId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterId', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByDefaultPrinterIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterId', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByDefaultPrinterName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterName', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByDefaultPrinterNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterName', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByPrintViaServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printViaServer', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByPrintViaServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printViaServer', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension PrintSettingsModelQuerySortThenBy
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QSortThenBy> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByDefaultPrinterId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterId', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByDefaultPrinterIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterId', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByDefaultPrinterName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterName', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByDefaultPrinterNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'defaultPrinterName', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByPrintViaServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printViaServer', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByPrintViaServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'printViaServer', Sort.desc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension PrintSettingsModelQueryWhereDistinct
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QDistinct> {
  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QDistinct>
      distinctByDefaultPrinterId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'defaultPrinterId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QDistinct>
      distinctByDefaultPrinterName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'defaultPrinterName',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QDistinct>
      distinctByPrintViaServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'printViaServer');
    });
  }

  QueryBuilder<PrintSettingsModel, PrintSettingsModel, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension PrintSettingsModelQueryProperty
    on QueryBuilder<PrintSettingsModel, PrintSettingsModel, QQueryProperty> {
  QueryBuilder<PrintSettingsModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PrintSettingsModel, String?, QQueryOperations>
      defaultPrinterIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defaultPrinterId');
    });
  }

  QueryBuilder<PrintSettingsModel, String?, QQueryOperations>
      defaultPrinterNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'defaultPrinterName');
    });
  }

  QueryBuilder<PrintSettingsModel, bool, QQueryOperations>
      printViaServerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'printViaServer');
    });
  }

  QueryBuilder<PrintSettingsModel, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
