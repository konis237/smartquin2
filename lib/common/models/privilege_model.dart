import 'package:isar/isar.dart';

part 'privilege_model.g.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enum de toutes les pages/fonctionnalites de l'app
// ─────────────────────────────────────────────────────────────────────────────

enum AppPrivilege {
  // ── VENTES (tous les rôles de base) ──────────────────────────────────────
  pointDeVente,
  factures,
  caisse,
  orangeMoney,
  partenaires,

  // ── GESTION (gestionnaire+) ───────────────────────────────────────────────
  dashboard,
  produits,
  stock,
  depenses,
  bonsLivraison,
  commandesFournisseur,

  // ── COMPTABILITe ──────────────────────────────────────────────────────────
  rapports,
  balance,
  proforma,

  // ── PARTENAIRES ───────────────────────────────────────────────────────────
  gestionClients,
  gestionFournisseurs,
  etatAchats,
  transactions,
  cliFour,

  // ── SYNCHRONISATION ───────────────────────────────────────────────────────
  syncReseau,
  syncPartenaires,
  paiementsLogs,

  // ── PARAMeTRES (admin) ────────────────────────────────────────────────────
  utilisateurs,
  compagnie,
  exportImport,
  designFacture,
}

// ─────────────────────────────────────────────────────────────────────────────
// Modele Isar
// ─────────────────────────────────────────────────────────────────────────────

@collection
class UserPrivilegeModel {
  Id id = Isar.autoIncrement;

  /// ID de l'utilisateur (reference à UserModel)
  @Index(unique: true)
  late int userId;

  /// Nom de l'utilisateur (denormalise pour affichage rapide)
  late String userName;

  /// Rôle de base de l'utilisateur
  late String userRole;

  /// Liste des privileges accordes (stockee comme liste de strings)
  List<String> grantedPrivileges = [];

  /// Date de derniere modification
  late DateTime updatedAt;

  /// Modifie par (userId de l'admin)
  late int updatedBy;

  // ── Helpers ────────────────────────────────────────────────────────────────

  bool hasPrivilege(AppPrivilege privilege) {
    return grantedPrivileges.contains(privilege.name);
  }

  void grantPrivilege(AppPrivilege privilege) {
    if (!grantedPrivileges.contains(privilege.name)) {
      grantedPrivileges.add(privilege.name);
    }
  }

  void revokePrivilege(AppPrivilege privilege) {
    grantedPrivileges.remove(privilege.name);
  }

  void setPrivileges(List<AppPrivilege> privileges) {
    grantedPrivileges = privileges.map((p) => p.name).toList();
  }

  /// @ignore force Isar à ne pas essayer de lier ce getter à la base de donnees
  @ignore
  List<AppPrivilege> get privileges {
    return grantedPrivileges
        .map((name) {
          try {
            return AppPrivilege.values.byName(name);
          } catch (_) {
            return null; // Si l'enum change dans le futur et qu'une vieille string reste en DB
          }
        })
        .whereType<AppPrivilege>()
        .toList();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Definition des groupes de privileges pour l'UI
// ─────────────────────────────────────────────────────────────────────────────

class PrivilegeGroup {
  final String label;
  final List<AppPrivilege> privileges;

  const PrivilegeGroup({required this.label, required this.privileges});
}

const List<PrivilegeGroup> kPrivilegeGroups = [
  PrivilegeGroup(
    label: 'Ventes',
    privileges: [
      AppPrivilege.pointDeVente,
      AppPrivilege.factures,
      AppPrivilege.caisse,
      AppPrivilege.orangeMoney,
      AppPrivilege.partenaires,
    ],
  ),
  PrivilegeGroup(
    label: 'Gestion',
    privileges: [
      AppPrivilege.dashboard,
      AppPrivilege.produits,
      AppPrivilege.stock,
      AppPrivilege.depenses,
      AppPrivilege.bonsLivraison,
      AppPrivilege.commandesFournisseur,
    ],
  ),
  PrivilegeGroup(
    label: 'Comptabilite',
    privileges: [
      AppPrivilege.rapports,
      AppPrivilege.balance,
      AppPrivilege.proforma,
    ],
  ),
  PrivilegeGroup(
    label: 'Partenaires',
    privileges: [
      AppPrivilege.gestionClients,
      AppPrivilege.gestionFournisseurs,
      AppPrivilege.etatAchats,
      AppPrivilege.transactions,
      AppPrivilege.cliFour,
    ],
  ),
  PrivilegeGroup(
    label: 'Synchronisation',
    privileges: [
      AppPrivilege.syncReseau,
      AppPrivilege.syncPartenaires,
      AppPrivilege.paiementsLogs,
    ],
  ),
  PrivilegeGroup(
    label: 'Parametres',
    privileges: [
      AppPrivilege.utilisateurs,
      AppPrivilege.compagnie,
      AppPrivilege.exportImport,
      AppPrivilege.designFacture,
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Labels lisibles pour chaque privilege
// ─────────────────────────────────────────────────────────────────────────────

extension AppPrivilegeLabel on AppPrivilege {
  String get label {
    switch (this) {
      case AppPrivilege.pointDeVente:
        return 'Point de Vente';
      case AppPrivilege.factures:
        return 'Factures';
      case AppPrivilege.caisse:
        return 'Caisse';
      case AppPrivilege.orangeMoney:
        return 'Orange Money';
      case AppPrivilege.partenaires:
        return 'Partenaires';
      case AppPrivilege.dashboard:
        return 'Dashboard';
      case AppPrivilege.produits:
        return 'Produits';
      case AppPrivilege.stock:
        return 'Stock';
      case AppPrivilege.depenses:
        return 'Depenses';
      case AppPrivilege.bonsLivraison:
        return 'Bons de livraison';
      case AppPrivilege.commandesFournisseur:
        return 'Commandes fournisseur';
      case AppPrivilege.rapports:
        return 'Rapports';
      case AppPrivilege.balance:
        return 'Balance';
      case AppPrivilege.proforma:
        return 'Proforma';
      case AppPrivilege.gestionClients:
        return 'Gestion Clients';
      case AppPrivilege.gestionFournisseurs:
        return 'Gestion Fournisseurs';
      case AppPrivilege.etatAchats:
        return 'etat des achats';
      case AppPrivilege.transactions:
        return 'Transactions';
      case AppPrivilege.cliFour:
        return 'Clients / Fournisseurs';
      case AppPrivilege.syncReseau:
        return 'Sync reseau';
      case AppPrivilege.syncPartenaires:
        return 'Sync partenaires';
      case AppPrivilege.paiementsLogs:
        return 'Logs paiements';
      case AppPrivilege.utilisateurs:
        return 'Utilisateurs';
      case AppPrivilege.compagnie:
        return 'Compagnie';
      case AppPrivilege.exportImport:
        return 'Export / Import';
      case AppPrivilege.designFacture:
        return 'Design facture';
    }
  }

  /// Privileges accordes par defaut selon le rôle
  static List<AppPrivilege> defaultsForRole(String role) {
    switch (role) {
      case 'cashier':
        return [
          AppPrivilege.pointDeVente,
          AppPrivilege.factures,
          AppPrivilege.caisse,
          AppPrivilege.orangeMoney,
          AppPrivilege.partenaires,
          AppPrivilege.syncReseau,
        ];
      case 'manager':
        return [
          AppPrivilege.pointDeVente,
          AppPrivilege.factures,
          AppPrivilege.caisse,
          AppPrivilege.orangeMoney,
          AppPrivilege.partenaires,
          AppPrivilege.syncReseau,
          AppPrivilege.dashboard,
          AppPrivilege.produits,
          AppPrivilege.stock,
          AppPrivilege.depenses,
          AppPrivilege.bonsLivraison,
          AppPrivilege.commandesFournisseur,
          AppPrivilege.rapports,
          AppPrivilege.balance,
          AppPrivilege.proforma,
          AppPrivilege.gestionClients,
          AppPrivilege.gestionFournisseurs,
          AppPrivilege.etatAchats,
          AppPrivilege.transactions,
          AppPrivilege.cliFour,
        ];
      case 'admin':
        return AppPrivilege.values.toList();
      default:
        return [AppPrivilege.pointDeVente];
    }
  }
}
