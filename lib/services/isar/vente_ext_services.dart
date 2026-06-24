// ─── client_service.dart ──────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

// ─── client_service.dart ─────────────────────────────────
// ─── client_service.dart ─────────────────────────────────

class ClientService2 {
  final Isar isar;
  final SyncTrackingService _syncTracking = SyncTrackingService();
  ClientService2(this.isar);

  // ── CREATE ─────────────────────────────────────────────
  Future<Client> createClient({
    required String nom,
    String? telephone,
    String? adresse,
  }) async {
    final client = Client()
      ..nom = nom
      ..telephone = telephone
      ..adresse = adresse
      ..createdAt = DateTime.now();

    await isar.writeTxn(() async {
      await isar.clients.put(client);
    });

    // Logger APReS la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.Client,
          action: SyncAction.insert,
          recordId: client.id,
          data: client,
        )
        .catchError((e) => debugPrint('[ClientService] log error: $e'));

    return client;
  }

  // ── READ ───────────────────────────────────────────────
  Future<Client?> getClient(int id) async => await isar.clients.get(id);

  Future<List<Client>> getAllClients() async => await isar.clients.where().sortByNom().findAll();

  // ── UPDATE ─────────────────────────────────────────────
  Future<Client> updateClient(Client client) async {
    await isar.writeTxn(() async {
      await isar.clients.put(client);
    });

    // Logger APReS la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.Client,
          action: SyncAction.update,
          recordId: client.id,
          data: client,
        )
        .catchError((e) => debugPrint('[ClientService] log error: $e'));

    return client;
  }

  // ── DELETE ─────────────────────────────────────────────
  Future<void> deleteClient(int id) async {
    Client? clientToLog;

    await isar.writeTxn(() async {
      clientToLog = await isar.clients.get(id);
      if (clientToLog == null) return;

      // Supprimer transactions liees
      final txns = await isar.transactions.filter().clientIdEqualTo(id).findAll();
      await isar.transactions.deleteAll(txns.map((t) => t.id).toList());

      // Supprimer commandes liees
      final cmds = await isar.commandes.filter().clientIdEqualTo(id).findAll();
      await isar.commandes.deleteAll(cmds.map((c) => c.id).toList());

      await isar.clients.delete(id);
    });

    // Logger APReS la transaction
    if (clientToLog != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking.logChange(
        table: SyncTable.Client,
        action: SyncAction.delete,
        recordId: id,
        data: clientToLog!,
      );
    }
  }

  // ── CALCULS SOLDE ──────────────────────────────────────

  Future<double> getSoldeClient(int clientId) async {
    debugPrint('[ClientService] getSoldeClient → start id=$clientId');
    try {
      final transactions = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .istransportEqualTo(null)
          .findAll();
      double solde = 0;
      for (final t in transactions) {
        solde += t.isDebit ? t.montant : -t.montant;
      }
      debugPrint('[ClientService] getSoldeClient → solde=$solde');
      return solde;
    } catch (e) {
      debugPrint('[ClientService] getSoldeClient → error: $e');
      rethrow;
    }
  }

  Future<double> getTotalCommandesClient(int clientId) async {
    debugPrint('[ClientService] getTotalCommandesClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .typeEqualTo(TypeTransaction.commande)
          .isDebitEqualTo(true)
          .findAll();
      final total = txns.fold<double>(0, (s, t) => s + t.montant);
      debugPrint('[ClientService] getTotalCommandesClient → total=$total');
      return total;
    } catch (e) {
      debugPrint('[ClientService] getTotalCommandesClient → error: $e');
      rethrow;
    }
  }

  Future<double> getTotalPaiementsClient(int clientId) async {
    debugPrint('[ClientService] getTotalPaiementsClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .typeEqualTo(TypeTransaction.paiement)
          .isDebitEqualTo(false)
          .findAll();
      final total = txns.fold<double>(0, (s, t) => s + t.montant);
      debugPrint('[ClientService] getTotalPaiementsClient → total=$total');
      return total;
    } catch (e) {
      debugPrint('[ClientService] getTotalPaiementsClient → error: $e');
      rethrow;
    }
  }
}

// ─── commande_service.dart ────────────────────────────────

class CommandeService {
  final Isar isar;
  final SyncTrackingService _syncTracking = SyncTrackingService();
  CommandeService(this.isar);

  Future<String> _generateReference() async {
    final count = await isar.commandes.count();
    return 'CMD-${(count + 1).toString().padLeft(6, '0')}';
  }

  // ── CREATE ─────────────────────────────────────────────

  Future<Commande> createCommande({
    required String designation,
    required double quantite,
    required double prixFournisseur,
    required double prixClient,
    required double transport,
    required int clientId,
    required int fournisseurId,
    String? bonLivraison,
    String? vendeur,
  }) async {
    debugPrint('[CommandeService] createCommande → start designation=$designation');
    try {
      final reference = await _generateReference();
      final now = DateTime.now();
      final montantClient = prixClient * quantite;
      final montantFournisseur = prixFournisseur * quantite;
      final transports = transport * quantite;
      ClientService2 clientService2 = ClientService2(isar);
      Client? client = await clientService2.getClient(clientId);
      FournisseurService fournisseurService = FournisseurService(isar);
      Fournisseur? fournisseur = await fournisseurService.getFournisseur(fournisseurId);

      final commande = Commande()
        ..reference = reference
        ..date = now
        ..designation = designation
        ..quantite = quantite
        ..prixFournisseur = prixFournisseur
        ..prixClient = prixClient
        ..transport = transports
        ..bonLivraison = bonLivraison
        ..vendeur = vendeur
        ..statut = StatutCommande.nonPaye
        ..clientId = clientId
        ..fournisseurId = fournisseurId;

      final txnClient = Transaction()
        ..reference = "${bonLivraison!} ${client!.nom.toUpperCase()}"
        ..date = now
        ..libelle = 'Fact ${client.nom.toUpperCase()}'
        ..montant = montantClient
        ..isDebit = true
        ..type = TypeTransaction.commande
        ..clientId = clientId
        ..commandeId = commande.id;
      final transportTransaction = Transaction()
        ..reference = "$bonLivraison ${fournisseur!.nom.toUpperCase()}"
        ..date = now
        ..libelle = 'Fact ${fournisseur.nom.toUpperCase()} Transport'
        ..montant = transports
        ..istransport = true
        ..isDebit = true
        ..type = TypeTransaction.transport
        ..fournisseurId = fournisseurId
        ..commandeId = commande.id;

      final txnFournisseur = Transaction()
        ..reference = "$bonLivraison ${fournisseur.nom.toUpperCase()}"
        ..date = now
        ..libelle = 'Commande ${fournisseur.nom.toUpperCase()}'
        ..montant = montantFournisseur
        ..isDebit = true
        ..type = TypeTransaction.commande
        ..fournisseurId = fournisseurId
        ..commandeId = commande.id;

      await isar.writeTxn(() async {
        await isar.commandes.put(commande);
        txnClient.commandeId = commande.id;
        txnFournisseur.commandeId = commande.id;
        await isar.transactions.putAll([txnClient, txnFournisseur, transportTransaction]);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      // Logger la commande
      await _syncTracking
          .logChange(
            table: SyncTable.CommandeModel,
            action: SyncAction.insert,
            recordId: commande.id,
            data: commande,
          )
          .catchError((e) => debugPrint('[CommandeService] log commande error: $e'));

      // Logger les 2 transactions generees automatiquement
      await _syncTracking
          .logChange(
            table: SyncTable.TransactionModel,
            action: SyncAction.insert,
            recordId: txnClient.id,
            data: txnClient,
          )
          .catchError((e) => debugPrint('[CommandeService] log txnClient error: $e'));

      await _syncTracking
          .logChange(
            table: SyncTable.TransactionModel,
            action: SyncAction.insert,
            recordId: txnFournisseur.id,
            data: txnFournisseur,
          )
          .catchError((e) => debugPrint('[CommandeService] log txnFournisseur error: $e'));
      await _syncTracking
          .logChange(
            table: SyncTable.TransactionModel,
            action: SyncAction.insert,
            recordId: transportTransaction.id,
            data: transportTransaction,
          )
          .catchError((e) => debugPrint('[CommandeService] log txnTransportClient error: $e'));

      debugPrint('[CommandeService] createCommande → success id=${commande.id} '
          'montantClient=$montantClient montantFrs=$montantFournisseur');
      return commande;
    } catch (e) {
      debugPrint('[CommandeService] createCommande → error: $e');
      rethrow;
    }
  }

  // ── READ ───────────────────────────────────────────────

  Future<Commande?> getCommandeReference(String reference) async {
    debugPrint('[CommandeService] getreferenceCommande → start reference=$reference');
    try {
      final cmd = await isar.commandes.filter().referenceEqualTo(reference).findFirst();
      debugPrint('[CommandeService] getreferenceCommande → ${cmd != null ? "found" : "not found"}');
      return cmd;
    } catch (e) {
      debugPrint('[CommandeService] getCommande → error: $e');
      rethrow;
    }
  }

  Future<Commande?> getCommande(int id) async {
    debugPrint('[CommandeService] getCommande → start id=$id');
    try {
      final cmd = await isar.commandes.get(id);
      debugPrint('[CommandeService] getCommande → ${cmd != null ? "found" : "not found"}');
      return cmd;
    } catch (e) {
      debugPrint('[CommandeService] getCommande → error: $e');
      rethrow;
    }
  }

  Future<List<Commande>> getAllCommandes() async {
    debugPrint('[CommandeService] getAllCommandes → start');
    try {
      final cmds = await isar.commandes.where().sortByDateDesc().findAll();
      debugPrint('[CommandeService] getAllCommandes → success (${cmds.length})');
      return cmds;
    } catch (e) {
      debugPrint('[CommandeService] getAllCommandes → error: $e');
      rethrow;
    }
  }

  Future<List<Commande>> getCommandesByClient(int clientId) async {
    debugPrint('[CommandeService] getCommandesByClient → start id=$clientId');
    try {
      final cmds =
          await isar.commandes.filter().clientIdEqualTo(clientId).sortByDateDesc().findAll();
      debugPrint('[CommandeService] getCommandesByClient → success (${cmds.length})');
      return cmds;
    } catch (e) {
      debugPrint('[CommandeService] getCommandesByClient → error: $e');
      rethrow;
    }
  }

  Future<List<Commande>> getCommandesByFournisseur(int fournisseurId) async {
    debugPrint('[CommandeService] getCommandesByFournisseur → start id=$fournisseurId');
    try {
      final cmds = await isar.commandes
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .sortByDateDesc()
          .findAll();
      debugPrint('[CommandeService] getCommandesByFournisseur → success (${cmds.length})');
      return cmds;
    } catch (e) {
      debugPrint('[CommandeService] getCommandesByFournisseur → error: $e');
      rethrow;
    }
  }

  Future<List<Commande>> getCommandesByPeriode(DateTime debut, DateTime fin) async {
    debugPrint('[CommandeService] getCommandesByPeriode → start $debut → $fin');
    try {
      final cmds = await isar.commandes.where().sortByDateDesc().findAll();
      debugPrint('[CommandeService] getCommandesByPeriode → success (${cmds.length})');
      return cmds;
    } catch (e) {
      debugPrint('[CommandeService] getCommandesByPeriode → error: $e');
      rethrow;
    }
  }

  // ── UPDATE ─────────────────────────────────────────────

  Future<void> updateCommande({
    required int id,
    required String designation,
    required double quantite,
    required double prixFournisseur,
    required double prixClient,
    required double transport,
    required int clientId,
    required int fournisseurId,
    StatutCommande? statut,
    String? bonLivraison,
    String? vendeur,
  }) async {
    debugPrint('[CommandeService] updateCommande → start id=$id');
    try {
      Commande? commandeToLog;
      List<Transaction> transactionsToLog = [];

      await isar.writeTxn(() async {
        final commande = await isar.commandes.get(id);
        if (commande == null) throw Exception("Commande introuvable");

        final nouveauMontantClient = (prixClient * quantite) + transport;
        final nouveauMontantFournisseur = prixFournisseur * quantite;

        commande
          ..designation = designation
          ..quantite = quantite
          ..prixFournisseur = prixFournisseur
          ..prixClient = prixClient
          ..transport = transport
          ..bonLivraison = bonLivraison
          ..vendeur = vendeur
          ..clientId = clientId
          ..fournisseurId = fournisseurId;

        if (statut != null) commande.statut = statut;
        await isar.commandes.put(commande);

        commandeToLog = commande;

        // Mettre à jour les transactions liees
        final transactionsLiees = await isar.transactions.filter().commandeIdEqualTo(id).findAll();

        for (var txn in transactionsLiees) {
          txn.date = commande.date;

          txn.libelle = 'Commande $designation (Modifiee)';

          if (txn.clientId != null) {
            txn.clientId = clientId;
            txn.reference =
                "${bonLivraison!} ${(await isar.clients.get(commande.clientId))?.nom.toUpperCase()}";
            txn.montant = nouveauMontantClient;
          } else if (txn.fournisseurId != null) {
            txn.fournisseurId = fournisseurId;
            txn.reference =
                "${bonLivraison!} ${(await isar.fournisseurs.get(commande.fournisseurId))?.nom.toUpperCase()}";
            txn.montant = nouveauMontantFournisseur;
          }
        }

        if (transactionsLiees.isNotEmpty) {
          await isar.transactions.putAll(transactionsLiees);
          transactionsToLog = transactionsLiees;
        }
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      if (commandeToLog != null) {
        await _syncTracking
            .logChange(
              table: SyncTable.CommandeModel,
              action: SyncAction.update,
              recordId: commandeToLog!.id,
              data: commandeToLog,
            )
            .catchError((e) => debugPrint('[CommandeService] log commande error: $e'));
      }

      for (final txn in transactionsToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.TransactionModel,
              action: SyncAction.update,
              recordId: txn.id,
              data: txn,
            )
            .catchError((e) => debugPrint('[CommandeService] log transaction error: $e'));
      }

      debugPrint('[CommandeService] updateCommande → success (Commande + Transactions)');
    } catch (e) {
      debugPrint('[CommandeService] updateCommande → error: $e');
      rethrow;
    }
  }

  // ── DELETE ─────────────────────────────────────────────

  Future<void> deleteCommande(int id) async {
    debugPrint('[CommandeService] deleteCommande → start id=$id');
    try {
      Commande? commandeToLog;
      List<Transaction> transactionsToLog = [];

      await isar.writeTxn(() async {
        // Recuperer la commande AVANT suppression
        commandeToLog = await isar.commandes.get(id);
        if (commandeToLog == null) return;

        final txns = await isar.transactions.filter().commandeIdEqualTo(id).findAll();
        transactionsToLog = txns;

        await isar.transactions.deleteAll(txns.map((t) => t.id).toList());
        await isar.commandes.delete(id);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      for (final txn in transactionsToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.TransactionModel,
              action: SyncAction.delete,
              recordId: txn.id,
              data: txn,
            )
            .catchError((e) => debugPrint('[CommandeService] log transaction error: $e'));
      }

      if (commandeToLog != null) {
        await _syncTracking
            .logChange(
              table: SyncTable.CommandeModel,
              action: SyncAction.delete,
              recordId: id,
              data: commandeToLog,
            )
            .catchError((e) => debugPrint('[CommandeService] log commande error: $e'));
      }

      debugPrint('[CommandeService] deleteCommande → success');
    } catch (e) {
      debugPrint('[CommandeService] deleteCommande → error: $e');
      rethrow;
    }
  }

  // ── MISE À JOUR STATUTS ────────────────────────────────

  Future<void> recalculerStatutsClient(int clientId) async {
    debugPrint('[CommandeService] recalculerStatutsClient → start id=$clientId');
    try {
      List<Commande> commandesToLog = [];

      final commandes =
          await isar.commandes.filter().clientIdEqualTo(clientId).sortByDate().findAll();

      final paiements = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .typeEqualTo(TypeTransaction.paiement)
          .isDebitEqualTo(false)
          .findAll();

      double restant = paiements.fold(0.0, (s, t) => s + t.montant);

      await isar.writeTxn(() async {
        for (final cmd in commandes) {
          final montant = (cmd.prixClient * cmd.quantite) + cmd.transport;
          if (restant >= montant) {
            cmd.statut = StatutCommande.paye;
            restant -= montant;
          } else if (restant > 0) {
            cmd.statut = StatutCommande.partielPaye;
            restant = 0;
          } else {
            cmd.statut = StatutCommande.nonPaye;
          }
          await isar.commandes.put(cmd);
          commandesToLog.add(cmd);
        }
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      for (final cmd in commandesToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.CommandeModel,
              action: SyncAction.update,
              recordId: cmd.id,
              data: cmd,
            )
            .catchError((e) => debugPrint('[CommandeService] log error: $e'));
      }

      debugPrint('[CommandeService] recalculerStatutsClient → success');
    } catch (e) {
      debugPrint('[CommandeService] recalculerStatutsClient → error: $e');
      rethrow;
    }
  }

  Future<void> recalculerStatutsFournisseur(int fournisseurId) async {
    debugPrint('[CommandeService] recalculerStatutsFournisseur → start id=$fournisseurId');
    try {
      List<Commande> commandesToLog = [];

      final commandes =
          await isar.commandes.filter().fournisseurIdEqualTo(fournisseurId).sortByDate().findAll();

      final paiements = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.paiement)
          .isDebitEqualTo(false)
          .findAll();

      double restant = paiements.fold(0.0, (s, t) => s + t.montant);

      await isar.writeTxn(() async {
        for (final cmd in commandes) {
          final montant = cmd.prixFournisseur * cmd.quantite;
          if (restant >= montant) {
            cmd.statut = StatutCommande.paye;
            restant -= montant;
          } else if (restant > 0) {
            cmd.statut = StatutCommande.partielPaye;
            restant = 0;
          } else {
            cmd.statut = StatutCommande.nonPaye;
          }
          await isar.commandes.put(cmd);
          commandesToLog.add(cmd);
        }
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      for (final cmd in commandesToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.CommandeModel,
              action: SyncAction.update,
              recordId: cmd.id,
              data: cmd,
            )
            .catchError((e) => debugPrint('[CommandeService] log error: $e'));
      }

      debugPrint('[CommandeService] recalculerStatutsFournisseur → success');
    } catch (e) {
      debugPrint('[CommandeService] recalculerStatutsFournisseur → error: $e');
      rethrow;
    }
  }
}

// ─── fournisseur_service.dart ─────────────────────────────

class FournisseurService {
  final Isar isar;
  final SyncTrackingService _syncTracking = SyncTrackingService();
  FournisseurService(this.isar);

  // ── CREATE ─────────────────────────────────────────────

  Future<Fournisseur> createFournisseur({
    required String nom,
    String? telephone,
    String? adresse,
  }) async {
    debugPrint('[FournisseurService] createFournisseur → start nom=$nom');
    try {
      final fournisseur = Fournisseur()
        ..nom = nom
        ..telephone = telephone
        ..adresse = adresse
        ..createdAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.fournisseurs.put(fournisseur);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.Fournisseur,
            action: SyncAction.insert,
            recordId: fournisseur.id,
            data: fournisseur,
          )
          .catchError((e) => debugPrint('[FournisseurService] log error: $e'));

      debugPrint('[FournisseurService] createFournisseur → success id=${fournisseur.id}');
      return fournisseur;
    } catch (e) {
      debugPrint('[FournisseurService] createFournisseur → error: $e');
      rethrow;
    }
  }

  // ── READ ───────────────────────────────────────────────

  Future<Fournisseur?> getFournisseur(int id) async {
    debugPrint('[FournisseurService] getFournisseur → start id=$id');
    try {
      final f = await isar.fournisseurs.get(id);
      debugPrint('[FournisseurService] getFournisseur → ${f != null ? "found" : "not found"}');
      return f;
    } catch (e) {
      debugPrint('[FournisseurService] getFournisseur → error: $e');
      rethrow;
    }
  }

  Future<List<Fournisseur>> getAllFournisseurs() async {
    debugPrint('[FournisseurService] getAllFournisseurs → start');
    try {
      final fournisseurs = await isar.fournisseurs.where().sortByNom().findAll();
      debugPrint('[FournisseurService] getAllFournisseurs → success (${fournisseurs.length})');
      return fournisseurs;
    } catch (e) {
      debugPrint('[FournisseurService] getAllFournisseurs → error: $e');
      rethrow;
    }
  }

  // ── UPDATE ─────────────────────────────────────────────

  Future<Fournisseur> updateFournisseur(Fournisseur fournisseur) async {
    debugPrint('[FournisseurService] updateFournisseur → start id=${fournisseur.id}');
    try {
      await isar.writeTxn(() async {
        await isar.fournisseurs.put(fournisseur);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.Fournisseur,
            action: SyncAction.update,
            recordId: fournisseur.id,
            data: fournisseur,
          )
          .catchError((e) => debugPrint('[FournisseurService] log error: $e'));

      debugPrint('[FournisseurService] updateFournisseur → success');
      return fournisseur;
    } catch (e) {
      debugPrint('[FournisseurService] updateFournisseur → error: $e');
      rethrow;
    }
  }

  // ── DELETE ─────────────────────────────────────────────

  Future<void> deleteFournisseur(int id) async {
    debugPrint('[FournisseurService] deleteFournisseur → start id=$id');
    try {
      Fournisseur? fournisseurToLog;
      List<Transaction> transactionsToLog = [];
      List<Commande> commandesToLog = [];

      await isar.writeTxn(() async {
        fournisseurToLog = await isar.fournisseurs.get(id);
        if (fournisseurToLog == null) return;

        // Recuperer les transactions avant suppression
        final txns = await isar.transactions.filter().fournisseurIdEqualTo(id).findAll();
        transactionsToLog = txns;
        await isar.transactions.deleteAll(txns.map((t) => t.id).toList());

        // Recuperer les commandes avant suppression
        final cmds = await isar.commandes.filter().fournisseurIdEqualTo(id).findAll();
        commandesToLog = cmds;
        await isar.commandes.deleteAll(cmds.map((c) => c.id).toList());

        await isar.fournisseurs.delete(id);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);

      for (final txn in transactionsToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.TransactionModel,
              action: SyncAction.delete,
              recordId: txn.id,
              data: txn,
            )
            .catchError((e) => debugPrint('[FournisseurService] log transaction error: $e'));
      }

      for (final cmd in commandesToLog) {
        await _syncTracking
            .logChange(
              table: SyncTable.CommandeModel,
              action: SyncAction.delete,
              recordId: cmd.id,
              data: cmd,
            )
            .catchError((e) => debugPrint('[FournisseurService] log commande error: $e'));
      }

      if (fournisseurToLog != null) {
        await _syncTracking
            .logChange(
              table: SyncTable.Fournisseur,
              action: SyncAction.delete,
              recordId: id,
              data: fournisseurToLog,
            )
            .catchError((e) => debugPrint('[FournisseurService] log fournisseur error: $e'));
      }

      debugPrint('[FournisseurService] deleteFournisseur → success');
    } catch (e) {
      debugPrint('[FournisseurService] deleteFournisseur → error: $e');
      rethrow;
    }
  }

  // ── CALCULS SOLDE ──────────────────────────────────────

  Future<double> getSoldeFournisseur(int fournisseurId) async {
    debugPrint('[FournisseurService] getSoldeFournisseur → start id=$fournisseurId');
    try {
      final transactions = await isar.transactions
          .filter()
          .istransportEqualTo(null)
          .fournisseurIdEqualTo(fournisseurId)
          .findAll();
      double solde = 0;
      for (final t in transactions) {
        solde += t.isDebit ? t.montant : -t.montant;
      }
      debugPrint('[FournisseurService] getSoldeFournisseur → solde=$solde');
      return solde;
    } catch (e) {
      debugPrint('[FournisseurService] getSoldeFournisseur → error: $e');
      rethrow;
    }
  }

  Future<double> getTotalCommandesFournisseur(int fournisseurId) async {
    debugPrint('[FournisseurService] getTotalCommandesFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.commande)
          .isDebitEqualTo(true)
          .findAll();
      final total = txns.fold<double>(0, (s, t) => s + t.montant);
      debugPrint('[FournisseurService] getTotalCommandesFournisseur → total=$total');
      return total;
    } catch (e) {
      debugPrint('[FournisseurService] getTotalCommandesFournisseur → error: $e');
      rethrow;
    }
  }

  Future<double> getTotalPaiementsFournisseur(int fournisseurId) async {
    debugPrint('[FournisseurService] getTotalPaiementsFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.paiement)
          .isDebitEqualTo(false)
          .findAll();
      final total = txns.fold<double>(0, (s, t) => s + t.montant);
      debugPrint('[FournisseurService] getTotalPaiementsFournisseur → total=$total');
      return total;
    } catch (e) {
      debugPrint('[FournisseurService] getTotalPaiementsFournisseur → error: $e');
      rethrow;
    }
  }
}

// ─── transaction_service.dart ─────────────────────────────

class TransactionService {
  final Isar isar;
  final SyncTrackingService _syncTracking = SyncTrackingService();
  TransactionService(this.isar);

  Future<String> _generateReference() async {
    final count = await isar.transactions.filter().typeEqualTo(TypeTransaction.paiement).count();
    return 'PAY-${(count + 1).toString().padLeft(6, '0')}';
  }

  // ── UPDATE ─────────────────────────────────────────────

  Future<void> updateTransaction({
    required int id,
    required double montant,
    required String libelle,
    DateTime? date,
    required bool isDebit,
  }) async {
    debugPrint('[TransactionService] updateTransaction → start id=$id');
    try {
      Transaction? transactionToLog;

      await isar.writeTxn(() async {
        final txn = await isar.transactions.get(id);
        if (txn == null) throw Exception("Transaction introuvable");

        txn.montant = montant;
        txn.libelle = libelle;
        txn.isDebit = isDebit;
        if (date != null) txn.date = date;

        await isar.transactions.put(txn);
        transactionToLog = txn;
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      if (transactionToLog != null) {
        await _syncTracking
            .logChange(
              table: SyncTable.TransactionModel,
              action: SyncAction.update,
              recordId: transactionToLog!.id,
              data: transactionToLog,
            )
            .catchError((e) => debugPrint('[TransactionService] log error: $e'));
      }

      debugPrint('[TransactionService] updateTransaction → success');
    } catch (e) {
      debugPrint('[TransactionService] updateTransaction → error: $e');
      rethrow;
    }
  }

  // ── PAIEMENTS ──────────────────────────────────────────

  Future<Transaction> payerClient({
    required int clientId,
    required double montant,
    required String libelle,
    bool istransport = false,
  }) async {
    debugPrint('[TransactionService] payerClient → start id=$clientId montant=$montant');
    try {
      final reference = await _generateReference();

      final txn = Transaction()
        ..reference = reference
        ..date = DateTime.now()
        ..libelle = libelle
        ..montant = montant
        ..isDebit = false
        ..type = TypeTransaction.paiement
        ..clientId = clientId;

      if (istransport) {
        txn.istransport = true;
        txn.type = TypeTransaction.transport;
      }

      await isar.writeTxn(() async {
        await isar.transactions.put(txn);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.TransactionModel,
            action: SyncAction.insert,
            recordId: txn.id,
            data: txn,
          )
          .catchError((e) => debugPrint('[TransactionService] log error: $e'));

      debugPrint('[TransactionService] payerClient → success ref=$reference');
      return txn;
    } catch (e) {
      debugPrint('[TransactionService] payerClient → error: $e');
      rethrow;
    }
  }

  Future<Transaction> payerFournisseur({
    required int fournisseurId,
    required double montant,
    required String libelle,
    bool istransport = false,
  }) async {
    debugPrint('[TransactionService] payerFournisseur → start id=$fournisseurId montant=$montant');
    try {
      final reference = await _generateReference();

      final txn = Transaction()
        ..reference = reference
        ..date = DateTime.now()
        ..libelle = libelle
        ..montant = montant
        ..isDebit = false
        ..type = TypeTransaction.paiement
        ..fournisseurId = fournisseurId;
      if (istransport) {
        txn.istransport = true;
        txn.type = TypeTransaction.transport;
      }
      await isar.writeTxn(() async {
        await isar.transactions.put(txn);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.TransactionModel,
            action: SyncAction.insert,
            recordId: txn.id,
            data: txn,
          )
          .catchError((e) => debugPrint('[TransactionService] log error: $e'));

      debugPrint('[TransactionService] payerFournisseur → success ref=$reference');
      return txn;
    } catch (e) {
      debugPrint('[TransactionService] payerFournisseur → error: $e');
      rethrow;
    }
  }

  // ── READ TRANSACTIONS ──────────────────────────────────

  Future<List<Transaction>> getTransactionsByClient(int clientId) async {
    debugPrint('[TransactionService] getTransactionsByClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .typeEqualTo(TypeTransaction.commande)
          .clientIdEqualTo(clientId)
          .sortByDateDesc()
          .findAll();
      debugPrint('[TransactionService] getTransactionsByClient → success (${txns.length})');
      return txns;
    } catch (e) {
      debugPrint('[TransactionService] getTransactionsByClient → error: $e');
      rethrow;
    }
  }

  Future<List<Transaction>> getTransactionsByFournisseur(int fournisseurId) async {
    debugPrint('[TransactionService] getTransactionsByFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .sortByDateDesc()
          .findAll();
      debugPrint('[TransactionService] getTransactionsByFournisseur → success (${txns.length})');
      return txns;
    } catch (e) {
      debugPrint('[TransactionService] getTransactionsByFournisseur → error: $e');
      rethrow;
    }
  }

  // ── RAPPORT ────────────────────────────────────────────

  Future<List<LigneRapport>> getRapportClient(int clientId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getRapportClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .istransportEqualTo(null)
          // .dateBetween(debut, fin)
          .sortByDate()
          .findAll();

      final rapport = _buildRapport(txns);
      debugPrint('[TransactionService] getRapportClient → success (${rapport.length} lignes)');
      return rapport;
    } catch (e) {
      debugPrint('[TransactionService] getRapportClient → error: $e');
      rethrow;
    }
  }

  Future<List<LigneRapport>> getRapportFournisseur(
      int fournisseurId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getRapportFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          // .dateBetween(debut, fin)
          .istransportEqualTo(null)
          .sortByDate()
          .findAll();
      final rapport = _buildRapport(txns);
      debugPrint('[TransactionService] getRapportFournisseur → success (${rapport.length} lignes)');
      return rapport;
    } catch (e) {
      debugPrint('[TransactionService] getRapportFournisseur → error: $e');
      rethrow;
    }
  }

  List<LigneRapport> _buildRapport(List<Transaction> txns) {
    double solde = 0;
    return txns.map((t) {
      solde += t.isDebit ? t.montant : -t.montant;
      return LigneRapport(
        reference: t.reference,
        date: t.date,
        libelle: t.libelle,
        debit: t.isDebit ? t.montant : null,
        credit: !t.isDebit ? t.montant : null,
        solde: solde,
      );
    }).toList();
  }

  // ── TRANSPORT ────────────────────────────────────────────

  Future<List<LigneTransport>> getTransportsClient(
      int clientId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getTransportClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .typeEqualTo(TypeTransaction.transport)
          // .dateBetween(debut, fin)
          .sortByDate()
          .findAll();
      final rapport = _buildTransports(txns);
      debugPrint('[TransactionService] getTransportsClient → success (${rapport.length} lignes)');
      return rapport;
    } catch (e) {
      debugPrint('[TransactionService] getTransportsClient → error: $e');
      rethrow;
    }
  }

  List<LigneTransport> _buildTransports(List<Transaction> txns) {
    double solde = 0;
    return txns.map((t) {
      solde += t.isDebit ? t.montant : -t.montant;
      return LigneTransport(
        reference: t.reference,
        date: t.date,
        libelle: t.libelle,
        debit: t.isDebit ? t.montant : null,
        credit: !t.isDebit ? t.montant : null,
        solde: solde,
      );
    }).toList();
  }

  Future<List<LigneTransport>> getTransportsFournisseur(
      int fournisseurId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getTransportsFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.transport)
          // .dateBetween(debut, fin)
          .sortByDate()
          .findAll();
      final rapport = _buildTransports(txns);
      debugPrint(
          '[TransactionService] getTransportsFournisseur → success (${rapport.length} lignes)');
      return rapport;
    } catch (e) {
      debugPrint('[TransactionService] getTransportsFournisseur → error: $e');
      rethrow;
    }
  }

  // ── PAIEMENTS ─────────────────────────────────────────

  Future<List<LignePaiement>> getPaiementsClient(int clientId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getPaiementsClient → start id=$clientId');
    try {
      final txns = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .typeEqualTo(TypeTransaction.paiement)
          // .dateBetween(debut, fin)
          .sortByDateDesc()
          .findAll();

      final totalDebit = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .isDebitEqualTo(true)
          .findAll()
          .then((l) => l.fold<double>(0, (s, t) => s + t.montant));

      final totalCredit = await isar.transactions
          .filter()
          .clientIdEqualTo(clientId)
          .isDebitEqualTo(false)
          .findAll()
          .then((l) => l.fold<double>(0, (s, t) => s + t.montant));

      double soldeActuel = totalDebit - totalCredit;

      final lignes = txns.map((t) {
        final ligneSolde = soldeActuel + t.montant;
        final ligne = LignePaiement(
          reference: t.reference,
          date: t.date,
          libelle: t.libelle,
          montant: t.montant,
          soldeApres: soldeActuel,
        );
        soldeActuel = ligneSolde;
        return ligne;
      }).toList();

      debugPrint('[TransactionService] getPaiementsClient → success (${lignes.length})');
      return lignes;
    } catch (e) {
      debugPrint('[TransactionService] getPaiementsClient → error: $e');
      rethrow;
    }
  }

  Future<List<Transaction>> getLignesGlobalFournisseur(
      int fournisseurId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getLignesGlobalFournisseur → id=$fournisseurId');
    try {
      return await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.commande)
          // .dateBetween(debut, fin)
          .sortByDateDesc()
          .findAll();
    } catch (e) {
      debugPrint('[TransactionService] getLignesGlobalFournisseur → error: $e');
      rethrow;
    }
  }

  Future<List<LignePaiement>> getPaiementsFournisseur(
      int fournisseurId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionService] getPaiementsFournisseur → start id=$fournisseurId');
    try {
      final txns = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .typeEqualTo(TypeTransaction.paiement)
          // .dateBetween(debut, fin)
          .sortByDateDesc()
          .findAll();

      final totalDebit = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .isDebitEqualTo(true)
          .findAll()
          .then((l) => l.fold<double>(0, (s, t) => s + t.montant));

      final totalCredit = await isar.transactions
          .filter()
          .fournisseurIdEqualTo(fournisseurId)
          .isDebitEqualTo(false)
          .findAll()
          .then((l) => l.fold<double>(0, (s, t) => s + t.montant));

      double soldeActuel = totalDebit - totalCredit;

      final lignes = txns.map((t) {
        final ligneSolde = soldeActuel + t.montant;
        final ligne = LignePaiement(
          reference: t.reference,
          date: t.date,
          libelle: t.libelle,
          montant: t.montant,
          soldeApres: soldeActuel,
        );
        soldeActuel = ligneSolde;
        return ligne;
      }).toList();

      debugPrint('[TransactionService] getPaiementsFournisseur → success (${lignes.length})');
      return lignes;
    } catch (e) {
      debugPrint('[TransactionService] getPaiementsFournisseur → error: $e');
      rethrow;
    }
  }

  // ── DELETE ─────────────────────────────────────────────

  Future<void> deleteTransaction(int id) async {
    debugPrint('[TransactionService] deleteTransaction → start id=$id');
    try {
      Transaction? transactionToLog;

      await isar.writeTxn(() async {
        transactionToLog = await isar.transactions.get(id);
        if (transactionToLog == null) return;

        await isar.transactions.delete(id);
      });

      // Logger APReS la transaction
      await Future.delayed(Duration.zero);
      if (transactionToLog != null) {
        await _syncTracking
            .logChange(
              table: SyncTable.TransactionModel,
              action: SyncAction.delete,
              recordId: id,
              data: transactionToLog,
            )
            .catchError((e) => debugPrint('[TransactionService] log error: $e'));
      }

      debugPrint('[TransactionService] deleteTransaction → success');
    } catch (e) {
      debugPrint('[TransactionService] deleteTransaction → error: $e');
      rethrow;
    }
  }

  // ── ReCUPeRATION GLOBALE ───────────────────────────────

  Future<List<Transaction>> getAllTransactions() async {
    debugPrint('[TransactionService] getAllTransactions → start');
    try {
      final txns = await isar.transactions.where().sortByDateDesc().findAll();
      debugPrint('[TransactionService] getAllTransactions → success (${txns.length} lignes)');
      return txns;
    } catch (e) {
      debugPrint('[TransactionService] getAllTransactions → error: $e');
      rethrow;
    }
  }

  Future<Transaction> getTransactionReference(String reference) async {
    debugPrint('[TransactionService] getTransactionReference → start reference=$reference');
    try {
      final txns = await isar.transactions.filter().referenceEqualTo(reference).findFirst();
      debugPrint('[TransactionService] getTransactionReference → success ($txns )');
      if (txns == null) {
        throw Exception('Transaction not found');
      }
      return txns;
    } catch (e) {
      debugPrint('[TransactionService] getTransactionReference → error: $e');
      rethrow;
    }
  }
}

class LigneRapport {
  final String reference;
  final DateTime date;
  final String libelle;
  final double? debit;
  final double? credit;
  final double solde;

  LigneRapport({
    required this.reference,
    required this.date,
    required this.libelle,
    required this.solde,
    this.debit,
    this.credit,
  });
}

class LigneGlobal {
  final String reference;
  final DateTime date;
  final String libelle;
  final double montant;
  final TypeTransaction type;
  final StatutCommande etat;

  LigneGlobal({
    required this.reference,
    required this.date,
    required this.libelle,
    required this.montant,
    required this.type,
    required this.etat,
  });
}

class LignePaiement {
  final String reference;
  final DateTime date;
  final String libelle;
  final double montant;
  final double soldeApres;

  LignePaiement({
    required this.reference,
    required this.date,
    required this.libelle,
    required this.montant,
    required this.soldeApres,
  });
}

class LigneTransport {
  final String reference;
  final DateTime date;
  final String libelle;
  final double? debit;
  final double? credit;
  final double solde;

  LigneTransport({
    required this.reference,
    required this.date,
    required this.libelle,
    required this.debit,
    required this.solde,
    required this.credit,
  });
}
