// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_note_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDeliveryNoteModelCollection on Isar {
  IsarCollection<DeliveryNoteModel> get deliveryNoteModels => this.collection();
}

const DeliveryNoteModelSchema = CollectionSchema(
  name: r'DeliveryNoteModel',
  id: 3506819364575583646,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'deliveredTo': PropertySchema(
      id: 1,
      name: r'deliveredTo',
      type: IsarType.string,
    ),
    r'deliveryAddress': PropertySchema(
      id: 2,
      name: r'deliveryAddress',
      type: IsarType.string,
    ),
    r'deliveryNumber': PropertySchema(
      id: 3,
      name: r'deliveryNumber',
      type: IsarType.string,
    ),
    r'linkedToId': PropertySchema(
      id: 4,
      name: r'linkedToId',
      type: IsarType.long,
    ),
    r'status': PropertySchema(
      id: 5,
      name: r'status',
      type: IsarType.string,
      enumMap: _DeliveryNoteModelstatusEnumValueMap,
    )
  },
  estimateSize: _deliveryNoteModelEstimateSize,
  serialize: _deliveryNoteModelSerialize,
  deserialize: _deliveryNoteModelDeserialize,
  deserializeProp: _deliveryNoteModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'deliveryNumber': IndexSchema(
      id: -1342714412316749093,
      name: r'deliveryNumber',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deliveryNumber',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'linkedToId': IndexSchema(
      id: 3112190468823872690,
      name: r'linkedToId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'linkedToId',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _deliveryNoteModelGetId,
  getLinks: _deliveryNoteModelGetLinks,
  attach: _deliveryNoteModelAttach,
  version: '3.1.0+1',
);

int _deliveryNoteModelEstimateSize(
  DeliveryNoteModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deliveredTo.length * 3;
  {
    final value = object.deliveryAddress;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.deliveryNumber.length * 3;
  bytesCount += 3 + object.status.name.length * 3;
  return bytesCount;
}

void _deliveryNoteModelSerialize(
  DeliveryNoteModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeString(offsets[1], object.deliveredTo);
  writer.writeString(offsets[2], object.deliveryAddress);
  writer.writeString(offsets[3], object.deliveryNumber);
  writer.writeLong(offsets[4], object.linkedToId);
  writer.writeString(offsets[5], object.status.name);
}

DeliveryNoteModel _deliveryNoteModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DeliveryNoteModel();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.deliveredTo = reader.readString(offsets[1]);
  object.deliveryAddress = reader.readStringOrNull(offsets[2]);
  object.deliveryNumber = reader.readString(offsets[3]);
  object.id = id;
  object.linkedToId = reader.readLong(offsets[4]);
  object.status = _DeliveryNoteModelstatusValueEnumMap[
          reader.readStringOrNull(offsets[5])] ??
      DeliveryStatus.pending;
  return object;
}

P _deliveryNoteModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (_DeliveryNoteModelstatusValueEnumMap[
              reader.readStringOrNull(offset)] ??
          DeliveryStatus.pending) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _DeliveryNoteModelstatusEnumValueMap = {
  r'pending': r'pending',
  r'delivered': r'delivered',
  r'cancelled': r'cancelled',
};
const _DeliveryNoteModelstatusValueEnumMap = {
  r'pending': DeliveryStatus.pending,
  r'delivered': DeliveryStatus.delivered,
  r'cancelled': DeliveryStatus.cancelled,
};

Id _deliveryNoteModelGetId(DeliveryNoteModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _deliveryNoteModelGetLinks(
    DeliveryNoteModel object) {
  return [];
}

void _deliveryNoteModelAttach(
    IsarCollection<dynamic> col, Id id, DeliveryNoteModel object) {
  object.id = id;
}

extension DeliveryNoteModelByIndex on IsarCollection<DeliveryNoteModel> {
  Future<DeliveryNoteModel?> getByDeliveryNumber(String deliveryNumber) {
    return getByIndex(r'deliveryNumber', [deliveryNumber]);
  }

  DeliveryNoteModel? getByDeliveryNumberSync(String deliveryNumber) {
    return getByIndexSync(r'deliveryNumber', [deliveryNumber]);
  }

  Future<bool> deleteByDeliveryNumber(String deliveryNumber) {
    return deleteByIndex(r'deliveryNumber', [deliveryNumber]);
  }

  bool deleteByDeliveryNumberSync(String deliveryNumber) {
    return deleteByIndexSync(r'deliveryNumber', [deliveryNumber]);
  }

  Future<List<DeliveryNoteModel?>> getAllByDeliveryNumber(
      List<String> deliveryNumberValues) {
    final values = deliveryNumberValues.map((e) => [e]).toList();
    return getAllByIndex(r'deliveryNumber', values);
  }

  List<DeliveryNoteModel?> getAllByDeliveryNumberSync(
      List<String> deliveryNumberValues) {
    final values = deliveryNumberValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'deliveryNumber', values);
  }

  Future<int> deleteAllByDeliveryNumber(List<String> deliveryNumberValues) {
    final values = deliveryNumberValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'deliveryNumber', values);
  }

  int deleteAllByDeliveryNumberSync(List<String> deliveryNumberValues) {
    final values = deliveryNumberValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'deliveryNumber', values);
  }

  Future<Id> putByDeliveryNumber(DeliveryNoteModel object) {
    return putByIndex(r'deliveryNumber', object);
  }

  Id putByDeliveryNumberSync(DeliveryNoteModel object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'deliveryNumber', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDeliveryNumber(List<DeliveryNoteModel> objects) {
    return putAllByIndex(r'deliveryNumber', objects);
  }

  List<Id> putAllByDeliveryNumberSync(List<DeliveryNoteModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'deliveryNumber', objects, saveLinks: saveLinks);
  }
}

extension DeliveryNoteModelQueryWhereSort
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QWhere> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhere>
      anyLinkedToId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'linkedToId'),
      );
    });
  }
}

extension DeliveryNoteModelQueryWhere
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QWhereClause> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      deliveryNumberEqualTo(String deliveryNumber) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deliveryNumber',
        value: [deliveryNumber],
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      deliveryNumberNotEqualTo(String deliveryNumber) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deliveryNumber',
              lower: [],
              upper: [deliveryNumber],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deliveryNumber',
              lower: [deliveryNumber],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deliveryNumber',
              lower: [deliveryNumber],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deliveryNumber',
              lower: [],
              upper: [deliveryNumber],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      linkedToIdEqualTo(int linkedToId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'linkedToId',
        value: [linkedToId],
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      linkedToIdNotEqualTo(int linkedToId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'linkedToId',
              lower: [],
              upper: [linkedToId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'linkedToId',
              lower: [linkedToId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'linkedToId',
              lower: [linkedToId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'linkedToId',
              lower: [],
              upper: [linkedToId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      linkedToIdGreaterThan(
    int linkedToId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'linkedToId',
        lower: [linkedToId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      linkedToIdLessThan(
    int linkedToId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'linkedToId',
        lower: [],
        upper: [linkedToId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterWhereClause>
      linkedToIdBetween(
    int lowerLinkedToId,
    int upperLinkedToId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'linkedToId',
        lower: [lowerLinkedToId],
        includeLower: includeLower,
        upper: [upperLinkedToId],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DeliveryNoteModelQueryFilter
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QFilterCondition> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      createdAtGreaterThan(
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      createdAtLessThan(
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      createdAtBetween(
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deliveredTo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deliveredTo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveredTo',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveredToIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deliveredTo',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'deliveryAddress',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'deliveryAddress',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deliveryAddress',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deliveryAddress',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deliveryAddress',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveryAddress',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryAddressIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deliveryAddress',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deliveryNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deliveryNumber',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deliveryNumber',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveryNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      deliveryNumberIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deliveryNumber',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      linkedToIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'linkedToId',
        value: value,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      linkedToIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'linkedToId',
        value: value,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      linkedToIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'linkedToId',
        value: value,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      linkedToIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'linkedToId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusEqualTo(
    DeliveryStatus value, {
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusGreaterThan(
    DeliveryStatus value, {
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusLessThan(
    DeliveryStatus value, {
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusBetween(
    DeliveryStatus lower,
    DeliveryStatus upper, {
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusStartsWith(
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusEndsWith(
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

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }
}

extension DeliveryNoteModelQueryObject
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QFilterCondition> {}

extension DeliveryNoteModelQueryLinks
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QFilterCondition> {}

extension DeliveryNoteModelQuerySortBy
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QSortBy> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveredTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveredTo', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveredToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveredTo', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveryAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryAddress', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveryAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryAddress', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveryNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryNumber', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByDeliveryNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryNumber', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByLinkedToId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'linkedToId', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByLinkedToIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'linkedToId', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension DeliveryNoteModelQuerySortThenBy
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QSortThenBy> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveredTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveredTo', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveredToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveredTo', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveryAddress() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryAddress', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveryAddressDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryAddress', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveryNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryNumber', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByDeliveryNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryNumber', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByLinkedToId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'linkedToId', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByLinkedToIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'linkedToId', Sort.desc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension DeliveryNoteModelQueryWhereDistinct
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct> {
  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByDeliveredTo({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deliveredTo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByDeliveryAddress({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deliveryAddress',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByDeliveryNumber({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deliveryNumber',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByLinkedToId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'linkedToId');
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QDistinct>
      distinctByStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }
}

extension DeliveryNoteModelQueryProperty
    on QueryBuilder<DeliveryNoteModel, DeliveryNoteModel, QQueryProperty> {
  QueryBuilder<DeliveryNoteModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DeliveryNoteModel, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<DeliveryNoteModel, String, QQueryOperations>
      deliveredToProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deliveredTo');
    });
  }

  QueryBuilder<DeliveryNoteModel, String?, QQueryOperations>
      deliveryAddressProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deliveryAddress');
    });
  }

  QueryBuilder<DeliveryNoteModel, String, QQueryOperations>
      deliveryNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deliveryNumber');
    });
  }

  QueryBuilder<DeliveryNoteModel, int, QQueryOperations> linkedToIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'linkedToId');
    });
  }

  QueryBuilder<DeliveryNoteModel, DeliveryStatus, QQueryOperations>
      statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }
}
