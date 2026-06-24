// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commande.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCommandeCollection on Isar {
  IsarCollection<Commande> get commandes => this.collection();
}

const CommandeSchema = CollectionSchema(
  name: r'Commande',
  id: -688734561904518230,
  properties: {
    r'bonLivraison': PropertySchema(
      id: 0,
      name: r'bonLivraison',
      type: IsarType.string,
    ),
    r'clientId': PropertySchema(
      id: 1,
      name: r'clientId',
      type: IsarType.long,
    ),
    r'date': PropertySchema(
      id: 2,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'designation': PropertySchema(
      id: 3,
      name: r'designation',
      type: IsarType.string,
    ),
    r'fournisseurId': PropertySchema(
      id: 4,
      name: r'fournisseurId',
      type: IsarType.long,
    ),
    r'prixClient': PropertySchema(
      id: 5,
      name: r'prixClient',
      type: IsarType.double,
    ),
    r'prixFournisseur': PropertySchema(
      id: 6,
      name: r'prixFournisseur',
      type: IsarType.double,
    ),
    r'quantite': PropertySchema(
      id: 7,
      name: r'quantite',
      type: IsarType.double,
    ),
    r'reference': PropertySchema(
      id: 8,
      name: r'reference',
      type: IsarType.string,
    ),
    r'statut': PropertySchema(
      id: 9,
      name: r'statut',
      type: IsarType.string,
      enumMap: _CommandestatutEnumValueMap,
    ),
    r'transport': PropertySchema(
      id: 10,
      name: r'transport',
      type: IsarType.double,
    ),
    r'vendeur': PropertySchema(
      id: 11,
      name: r'vendeur',
      type: IsarType.string,
    )
  },
  estimateSize: _commandeEstimateSize,
  serialize: _commandeSerialize,
  deserialize: _commandeDeserialize,
  deserializeProp: _commandeDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _commandeGetId,
  getLinks: _commandeGetLinks,
  attach: _commandeAttach,
  version: '3.1.0+1',
);

int _commandeEstimateSize(
  Commande object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.bonLivraison;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.designation.length * 3;
  bytesCount += 3 + object.reference.length * 3;
  bytesCount += 3 + object.statut.name.length * 3;
  {
    final value = object.vendeur;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _commandeSerialize(
  Commande object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.bonLivraison);
  writer.writeLong(offsets[1], object.clientId);
  writer.writeDateTime(offsets[2], object.date);
  writer.writeString(offsets[3], object.designation);
  writer.writeLong(offsets[4], object.fournisseurId);
  writer.writeDouble(offsets[5], object.prixClient);
  writer.writeDouble(offsets[6], object.prixFournisseur);
  writer.writeDouble(offsets[7], object.quantite);
  writer.writeString(offsets[8], object.reference);
  writer.writeString(offsets[9], object.statut.name);
  writer.writeDouble(offsets[10], object.transport);
  writer.writeString(offsets[11], object.vendeur);
}

Commande _commandeDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Commande();
  object.bonLivraison = reader.readStringOrNull(offsets[0]);
  object.clientId = reader.readLong(offsets[1]);
  object.date = reader.readDateTime(offsets[2]);
  object.designation = reader.readString(offsets[3]);
  object.fournisseurId = reader.readLong(offsets[4]);
  object.id = id;
  object.prixClient = reader.readDouble(offsets[5]);
  object.prixFournisseur = reader.readDouble(offsets[6]);
  object.quantite = reader.readDouble(offsets[7]);
  object.reference = reader.readString(offsets[8]);
  object.statut =
      _CommandestatutValueEnumMap[reader.readStringOrNull(offsets[9])] ??
          StatutCommande.nonPaye;
  object.transport = reader.readDouble(offsets[10]);
  object.vendeur = reader.readStringOrNull(offsets[11]);
  return object;
}

P _commandeDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readDouble(offset)) as P;
    case 7:
      return (reader.readDouble(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (_CommandestatutValueEnumMap[reader.readStringOrNull(offset)] ??
          StatutCommande.nonPaye) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _CommandestatutEnumValueMap = {
  r'nonPaye': r'nonPaye',
  r'partielPaye': r'partielPaye',
  r'paye': r'paye',
};
const _CommandestatutValueEnumMap = {
  r'nonPaye': StatutCommande.nonPaye,
  r'partielPaye': StatutCommande.partielPaye,
  r'paye': StatutCommande.paye,
};

Id _commandeGetId(Commande object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _commandeGetLinks(Commande object) {
  return [];
}

void _commandeAttach(IsarCollection<dynamic> col, Id id, Commande object) {
  object.id = id;
}

extension CommandeQueryWhereSort on QueryBuilder<Commande, Commande, QWhere> {
  QueryBuilder<Commande, Commande, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CommandeQueryWhere on QueryBuilder<Commande, Commande, QWhereClause> {
  QueryBuilder<Commande, Commande, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Commande, Commande, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Commande, Commande, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Commande, Commande, QAfterWhereClause> idBetween(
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

extension CommandeQueryFilter
    on QueryBuilder<Commande, Commande, QFilterCondition> {
  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'bonLivraison',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      bonLivraisonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'bonLivraison',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      bonLivraisonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'bonLivraison',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      bonLivraisonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'bonLivraison',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> bonLivraisonMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'bonLivraison',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      bonLivraisonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bonLivraison',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      bonLivraisonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'bonLivraison',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> clientIdEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clientId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> clientIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clientId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> clientIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clientId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> clientIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clientId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> dateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> dateGreaterThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> dateLessThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> dateBetween(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      designationGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'designation',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'designation',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'designation',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> designationIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'designation',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      designationIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'designation',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> fournisseurIdEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fournisseurId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      fournisseurIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fournisseurId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> fournisseurIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fournisseurId',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> fournisseurIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fournisseurId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> prixClientEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prixClient',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> prixClientGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'prixClient',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> prixClientLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'prixClient',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> prixClientBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'prixClient',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      prixFournisseurEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prixFournisseur',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      prixFournisseurGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'prixFournisseur',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      prixFournisseurLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'prixFournisseur',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      prixFournisseurBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'prixFournisseur',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> quantiteEqualTo(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> quantiteGreaterThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> quantiteLessThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> quantiteBetween(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceEqualTo(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceGreaterThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceLessThan(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceBetween(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceStartsWith(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceEndsWith(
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

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'reference',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'reference',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> referenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition>
      referenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'reference',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutEqualTo(
    StatutCommande value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutGreaterThan(
    StatutCommande value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutLessThan(
    StatutCommande value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutBetween(
    StatutCommande lower,
    StatutCommande upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'statut',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'statut',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'statut',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'statut',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> statutIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'statut',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> transportEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'transport',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> transportGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'transport',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> transportLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'transport',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> transportBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'transport',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'vendeur',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'vendeur',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'vendeur',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'vendeur',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'vendeur',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vendeur',
        value: '',
      ));
    });
  }

  QueryBuilder<Commande, Commande, QAfterFilterCondition> vendeurIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'vendeur',
        value: '',
      ));
    });
  }
}

extension CommandeQueryObject
    on QueryBuilder<Commande, Commande, QFilterCondition> {}

extension CommandeQueryLinks
    on QueryBuilder<Commande, Commande, QFilterCondition> {}

extension CommandeQuerySortBy on QueryBuilder<Commande, Commande, QSortBy> {
  QueryBuilder<Commande, Commande, QAfterSortBy> sortByBonLivraison() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonLivraison', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByBonLivraisonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonLivraison', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByDesignation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'designation', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByDesignationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'designation', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByFournisseurId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fournisseurId', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByFournisseurIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fournisseurId', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByPrixClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixClient', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByPrixClientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixClient', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByPrixFournisseur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixFournisseur', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByPrixFournisseurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixFournisseur', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByQuantiteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByStatut() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statut', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByStatutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statut', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByTransportDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByVendeur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendeur', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> sortByVendeurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendeur', Sort.desc);
    });
  }
}

extension CommandeQuerySortThenBy
    on QueryBuilder<Commande, Commande, QSortThenBy> {
  QueryBuilder<Commande, Commande, QAfterSortBy> thenByBonLivraison() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonLivraison', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByBonLivraisonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bonLivraison', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByDesignation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'designation', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByDesignationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'designation', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByFournisseurId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fournisseurId', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByFournisseurIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fournisseurId', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByPrixClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixClient', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByPrixClientDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixClient', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByPrixFournisseur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixFournisseur', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByPrixFournisseurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'prixFournisseur', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByQuantiteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'quantite', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByReference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByReferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reference', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByStatut() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statut', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByStatutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statut', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByTransportDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.desc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByVendeur() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendeur', Sort.asc);
    });
  }

  QueryBuilder<Commande, Commande, QAfterSortBy> thenByVendeurDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vendeur', Sort.desc);
    });
  }
}

extension CommandeQueryWhereDistinct
    on QueryBuilder<Commande, Commande, QDistinct> {
  QueryBuilder<Commande, Commande, QDistinct> distinctByBonLivraison(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bonLivraison', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clientId');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByDesignation(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'designation', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByFournisseurId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fournisseurId');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByPrixClient() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'prixClient');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByPrixFournisseur() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'prixFournisseur');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByQuantite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'quantite');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByReference(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reference', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByStatut(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'statut', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'transport');
    });
  }

  QueryBuilder<Commande, Commande, QDistinct> distinctByVendeur(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vendeur', caseSensitive: caseSensitive);
    });
  }
}

extension CommandeQueryProperty
    on QueryBuilder<Commande, Commande, QQueryProperty> {
  QueryBuilder<Commande, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Commande, String?, QQueryOperations> bonLivraisonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bonLivraison');
    });
  }

  QueryBuilder<Commande, int, QQueryOperations> clientIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clientId');
    });
  }

  QueryBuilder<Commande, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<Commande, String, QQueryOperations> designationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'designation');
    });
  }

  QueryBuilder<Commande, int, QQueryOperations> fournisseurIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fournisseurId');
    });
  }

  QueryBuilder<Commande, double, QQueryOperations> prixClientProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'prixClient');
    });
  }

  QueryBuilder<Commande, double, QQueryOperations> prixFournisseurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'prixFournisseur');
    });
  }

  QueryBuilder<Commande, double, QQueryOperations> quantiteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'quantite');
    });
  }

  QueryBuilder<Commande, String, QQueryOperations> referenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reference');
    });
  }

  QueryBuilder<Commande, StatutCommande, QQueryOperations> statutProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'statut');
    });
  }

  QueryBuilder<Commande, double, QQueryOperations> transportProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'transport');
    });
  }

  QueryBuilder<Commande, String?, QQueryOperations> vendeurProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vendeur');
    });
  }
}
