// ─── client_provider.dart ─────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/services/isar/vente_ext_services.dart';

class ClientProvider2 extends ChangeNotifier {
  final ClientService2 _service;
  final TransactionService _transactionService;

  ClientProvider2(this._service, this._transactionService);

  // ── State ──────────────────────────────────────────────
  List<Client> _allClients = [];
  List<Client> _clients = [];
  Client? _selectedClient;
  String _searchQuery = '';

  // Stats
  double _solde = 0;
  double _totalCommandes = 0;
  double _totalPaiements = 0;
  double _dernierPaiement = 0;
  double _derniereCommande = 0;
  int _nombreCommandes = 0;

  // Donnees des onglets
  List<LigneRapport> _rapport = [];
  List<LigneGlobal> _lignesGlobal = [];
  List<LignePaiement> _paiements = [];
  List<LigneTransport> _transports = [];

  bool _isLoading = false;
  String? _error;

  // ── Getters ────────────────────────────────────────────
  List<Client> get clients => _clients;
  Client? get selectedClient => _selectedClient;
  int? get selectedClientId => _selectedClient?.id;

  double get solde => _solde;
  double get totalCommandes => _totalCommandes;
  double get totalPaiements => _totalPaiements;
  double get dernierPaiement => _dernierPaiement;
  double get derniereCommande => _derniereCommande;
  int get nombreCommandes => _nombreCommandes;

  List<LigneRapport> get rapport => _rapport;
  List<LigneGlobal> get lignesGlobal => _lignesGlobal;
  List<LignePaiement> get paiements => _paiements;
  List<LigneTransport> get transports => _transports;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Prives ─────────────────────────────────────────────
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? val) {
    _error = val;
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.trim().isEmpty) {
      _clients = List.from(_allClients);
    } else {
      _clients = _allClients
          .where((c) => c.nom.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
  }

  // ── CRUD Clients ───────────────────────────────────────

  Future<void> loadClients() async {
    debugPrint('[ClientProvider] loadClients → start');
    _setLoading(true);
    try {
      _allClients = await _service.getAllClients();
      debugPrint('les clients');
      debugPrint(_allClients.length.toString());
      _applySearch();
      _setError(null);
      debugPrint('[ClientProvider] loadClients → success (${_allClients.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[ClientProvider] loadClients → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  void search(String query) {
    debugPrint('[ClientProvider] search → query=$query');
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  Future<void> selectClient(int clientId, {DateTime? debut, DateTime? fin}) async {
    debugPrint('[ClientProvider] selectClient → start id=$clientId');
    _setLoading(true);
    try {
      final now = DateTime.now();
      final periodeDebut = debut ?? DateTime(now.year, now.month - 1, now.day);
      final periodeFin = fin ?? now;

      // Chargement parallele pour la perf
      final results = await Future.wait([
        _service.getClient(clientId),
        _service.getSoldeClient(clientId),
        _service.getTotalCommandesClient(clientId),
        _service.getTotalPaiementsClient(clientId),
        _transactionService.getRapportClient(clientId, periodeDebut, periodeFin),
        _transactionService.getTransactionsByClient(clientId),
        _transactionService.getPaiementsClient(clientId, periodeDebut, periodeFin),
        _transactionService.getTransportsClient(clientId, periodeDebut, periodeFin),
      ]);

      _selectedClient = results[0] as Client?;
      _solde = results[1] as double;
      _totalCommandes = results[2] as double;
      _totalPaiements = results[3] as double;
      _rapport = results[4] as List<LigneRapport>;
      _lignesGlobal = _buildLignesGlobal(results[5] as List<Transaction>);
      _paiements = results[6] as List<LignePaiement>;
      _transports = results[7] as List<LigneTransport>;
      debugPrint(
          'Transactions globales: ${_lignesGlobal.length}, Paiements: ${_paiements.length}, Transports: ${_transports.length}');
      // Stats complementaires
      _nombreCommandes = _lignesGlobal.where((l) => l.type == TypeTransaction.commande).length;

      _derniereCommande = _lignesGlobal
          .where((l) => l.type == TypeTransaction.commande)
          .fold(0.0, (max, l) => l.montant > max ? l.montant : max);

      _dernierPaiement = _paiements.isNotEmpty
          ? _paiements.first.montant // tries par date desc
          : 0;

      _setError(null);
      debugPrint(
          '[ClientProvider] selectClient → success solde=$_solde commandes=$_nombreCommandes');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[ClientProvider] selectClient → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Recharge les donnees du client selectionne (apres paiement ou commande)
  Future<void> refreshSelected({DateTime? debut, DateTime? fin}) async {
    if (_selectedClient == null) return;
    debugPrint('[ClientProvider] refreshSelected → id=${_selectedClient!.id}');
    await selectClient(_selectedClient!.id, debut: debut, fin: fin);
  }

  Future<bool> createClient({
    required String nom,
    String? telephone,
    String? adresse,
  }) async {
    debugPrint('[ClientProvider] createClient → start nom=$nom');
    _setLoading(true);
    try {
      await _service.createClient(nom: nom, telephone: telephone, adresse: adresse);
      await loadClients();
      _setError(null);
      debugPrint('[ClientProvider] createClient → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[ClientProvider] createClient → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateClient(Client client) async {
    debugPrint('[ClientProvider] updateClient → start id=${client.id}');
    _setLoading(true);
    try {
      await _service.updateClient(client);
      await loadClients();
      // Rafraîchir si c'est le client selectionne
      if (_selectedClient?.id == client.id) {
        await refreshSelected();
      }
      _setError(null);
      debugPrint('[ClientProvider] updateClient → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[ClientProvider] updateClient → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteClient(int id) async {
    debugPrint('[ClientProvider] deleteClient → start id=$id');
    _setLoading(true);
    try {
      await _service.deleteClient(id);
      if (_selectedClient?.id == id) {
        _selectedClient = null;
        _resetStats();
      }
      await loadClients();
      _setError(null);
      debugPrint('[ClientProvider] deleteClient → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[ClientProvider] deleteClient → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Helpers prives ─────────────────────────────────────

  void _resetStats() {
    debugPrint('[ClientProvider] _resetStats → clearing stats');
    _solde = 0;
    _totalCommandes = 0;
    _totalPaiements = 0;
    _dernierPaiement = 0;
    _derniereCommande = 0;
    _nombreCommandes = 0;
    _rapport = [];
    _lignesGlobal = [];
    _transports = [];

    _paiements = [];
    notifyListeners();
  }

  // Construit la liste mixte commandes + paiements pour l'onglet Global
  List<LigneGlobal> _buildLignesGlobal(List<Transaction> transactions) {
    debugPrint('[ClientProvider] _buildLignesGlobal → ${transactions.length} transactions');
    return transactions.map((t) {
      return LigneGlobal(
        reference: t.reference,
        date: t.date,
        libelle: t.libelle,
        montant: t.montant,
        type: t.type,
        etat: t.isDebit ? _getStatutCommande(t) : StatutCommande.paye,
      );
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // plus recent en premier
  }

  // Determine le statut d'une commande depuis les transactions
  StatutCommande _getStatutCommande(Transaction t) {
    // Le statut est calcule dynamiquement selon le solde
    if (_solde <= 0) return StatutCommande.paye;
    if (t.montant <= _totalPaiements) return StatutCommande.paye;
    if (_totalPaiements > 0) return StatutCommande.partielPaye;
    return StatutCommande.nonPaye;
  }
}

// ─── fournisseur_provider.dart ────────────────────────────

class FournisseurProvider extends ChangeNotifier {
  final FournisseurService _service;
  final TransactionService _transactionService;

  FournisseurProvider(this._service, this._transactionService);

  // ── State ──────────────────────────────────────────────
  List<Fournisseur> _allFournisseurs = [];
  List<Fournisseur> _fournisseurs = [];
  Fournisseur? _selectedFournisseur;
  String _searchQuery = '';

  // Stats
  double _solde = 0;
  double _totalCommandes = 0;
  double _totalPaiements = 0;
  double _dernierPaiement = 0;
  double _derniereCommande = 0;
  int _nombreCommandes = 0;

  // Donnees des onglets
  List<LigneRapport> _rapport = [];
  List<LigneGlobal> _lignesGlobal = [];
  List<LignePaiement> _paiements = [];
  List<LigneTransport> _transports = [];

  bool _isLoading = false;
  String? _error;

  // ── Getters ────────────────────────────────────────────
  List<Fournisseur> get fournisseurs => _fournisseurs;
  Fournisseur? get selectedFournisseur => _selectedFournisseur;
  int? get selectedFournisseurId => _selectedFournisseur?.id;

  double get solde => _solde;
  double get totalCommandes => _totalCommandes;
  double get totalPaiements => _totalPaiements;
  double get dernierPaiement => _dernierPaiement;
  double get derniereCommande => _derniereCommande;
  int get nombreCommandes => _nombreCommandes;

  List<LigneRapport> get rapport => _rapport;
  List<LigneGlobal> get lignesGlobal => _lignesGlobal;
  List<LignePaiement> get paiements => _paiements;
  List<LigneTransport> get transports => _transports;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ── Prives ─────────────────────────────────────────────
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? val) {
    _error = val;
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.trim().isEmpty) {
      _fournisseurs = List.from(_allFournisseurs);
    } else {
      _fournisseurs = _allFournisseurs
          .where((f) => f.nom.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }
  }

  // ── CRUD Fournisseurs ──────────────────────────────────

  Future<void> loadFournisseurs() async {
    debugPrint('[FournisseurProvider] loadFournisseurs → start');
    _setLoading(true);
    try {
      _allFournisseurs = await _service.getAllFournisseurs();
      _applySearch();
      _setError(null);
      debugPrint('[FournisseurProvider] loadFournisseurs → success (${_allFournisseurs.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[FournisseurProvider] loadFournisseurs → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  void search(String query) {
    debugPrint('[FournisseurProvider] search → query=$query');
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  Future<void> selectFournisseur(
    int fournisseurId, {
    DateTime? debut,
    DateTime? fin,
  }) async {
    debugPrint('[FournisseurProvider] selectFournisseur → start id=$fournisseurId');
    _setLoading(true);
    try {
      final now = DateTime.now();
      final periodeDebut = debut ?? DateTime(now.year, now.month - 1, now.day);
      final periodeFin = fin ?? now;
      debugPrint(
          '--------------------------------------------------------------------------------------');

      // Chargement parallele
      final results = await Future.wait([
        _service.getFournisseur(fournisseurId),
        _service.getSoldeFournisseur(fournisseurId),
        _service.getTotalCommandesFournisseur(fournisseurId),
        _service.getTotalPaiementsFournisseur(fournisseurId),
        _transactionService.getRapportFournisseur(fournisseurId, periodeDebut, periodeFin),
        _transactionService.getLignesGlobalFournisseur(fournisseurId, periodeDebut, periodeFin),
        _transactionService.getPaiementsFournisseur(fournisseurId, periodeDebut, periodeFin),
        _transactionService.getTransportsFournisseur(fournisseurId, periodeDebut, periodeFin),
      ]);
      debugPrint(
          '--------------------------------------------------------------------------------------');

      _selectedFournisseur = results[0] as Fournisseur?;
      _solde = results[1] as double;
      _totalCommandes = results[2] as double;
      _totalPaiements = results[3] as double;
      _rapport = results[4] as List<LigneRapport>;
      _lignesGlobal = _buildLignesGlobal(results[5] as List<Transaction>);
      debugPrint('ligne global ${_lignesGlobal.length}');
      _paiements = results[6] as List<LignePaiement>;
      _transports = results[7] as List<LigneTransport>;

      debugPrint(
          'Transactions globales: ${_lignesGlobal.length}, Paiements: ${_paiements.length}, Transports: ${_transports.length}');

      // Stats complementaires
      _nombreCommandes = _lignesGlobal.where((l) => l.type == TypeTransaction.commande).length;

      _derniereCommande = _lignesGlobal
          .where((l) => l.type == TypeTransaction.commande)
          .fold(0.0, (max, l) => l.montant > max ? l.montant : max);

      _dernierPaiement = _paiements.isNotEmpty ? _paiements.first.montant : 0;

      _setError(null);
      debugPrint('[FournisseurProvider] selectFournisseur → success '
          'solde=$_solde commandes=$_nombreCommandes');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[FournisseurProvider] selectFournisseur → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  List<LigneGlobal> _buildLignesGlobal(List<Transaction> transactions) {
    debugPrint('[FournisseurProvider] _buildLignesGlobal → ${transactions.length} transactions');
    return transactions.map((t) {
      return LigneGlobal(
        reference: t.reference,
        date: t.date,
        libelle: t.libelle,
        montant: t.montant,
        type: t.type,
        etat: t.isDebit ? _getStatutCommande(t) : StatutCommande.paye,
      );
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // plus recent en premier
  }

  StatutCommande _getStatutCommande(Transaction t) {
    // Le statut est calcule dynamiquement selon le solde
    if (_solde <= 0) return StatutCommande.paye;
    if (t.montant <= _totalPaiements) return StatutCommande.paye;
    if (_totalPaiements > 0) return StatutCommande.partielPaye;
    return StatutCommande.nonPaye;
  }

  Future<void> refreshSelected({DateTime? debut, DateTime? fin}) async {
    if (_selectedFournisseur == null) return;
    debugPrint('[FournisseurProvider] refreshSelected → id=${_selectedFournisseur!.id}');
    await selectFournisseur(
      _selectedFournisseur!.id,
      debut: debut,
      fin: fin,
    );
  }

  Future<bool> createFournisseur({
    required String nom,
    String? telephone,
    String? adresse,
  }) async {
    debugPrint('[FournisseurProvider] createFournisseur → start nom=$nom');
    _setLoading(true);
    try {
      await _service.createFournisseur(nom: nom, telephone: telephone, adresse: adresse);
      await loadFournisseurs();
      _setError(null);
      debugPrint('[FournisseurProvider] createFournisseur → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[FournisseurProvider] createFournisseur → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateFournisseur(Fournisseur fournisseur) async {
    debugPrint('[FournisseurProvider] updateFournisseur → start id=${fournisseur.id}');
    _setLoading(true);
    try {
      await _service.updateFournisseur(fournisseur);
      await loadFournisseurs();
      if (_selectedFournisseur?.id == fournisseur.id) {
        await refreshSelected();
      }
      _setError(null);
      debugPrint('[FournisseurProvider] updateFournisseur → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[FournisseurProvider] updateFournisseur → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteFournisseur(int id) async {
    debugPrint('[FournisseurProvider] deleteFournisseur → start id=$id');
    _setLoading(true);
    try {
      await _service.deleteFournisseur(id);
      if (_selectedFournisseur?.id == id) {
        _selectedFournisseur = null;
        _resetStats();
      }
      await loadFournisseurs();
      _setError(null);
      debugPrint('[FournisseurProvider] deleteFournisseur → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[FournisseurProvider] deleteFournisseur → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Helpers prives ─────────────────────────────────────

  void _resetStats() {
    debugPrint('[FournisseurProvider] _resetStats → clearing stats');
    _solde = 0;
    _totalCommandes = 0;
    _totalPaiements = 0;
    _dernierPaiement = 0;
    _derniereCommande = 0;
    _nombreCommandes = 0;
    _rapport = [];
    _lignesGlobal = [];
    _paiements = [];
    notifyListeners();
  }
}

// ─── commande_provider.dart ───────────────────────────────

class CommandeProvider extends ChangeNotifier {
  final CommandeService _service;
  CommandeProvider(this._service);

  List<Commande> _commandes = [];
  bool _isLoading = false;
  String? _error;

  List<Commande> get commandes => _commandes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? val) {
    _error = val;
    notifyListeners();
  }

  Future<void> loadCommandes() async {
    debugPrint('[CommandeProvider] loadCommandes → start');
    _setLoading(true);
    try {
      _commandes = await _service.getAllCommandes();
      _setError(null);
      debugPrint('[CommandeProvider] loadCommandes → success (${_commandes.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] loadCommandes → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<Commande?> loadReferenceCommandes(String reference) async {
    debugPrint('[CommandeProvider] loadCommandes → start');
    _setLoading(true);
    try {
      Commande? commandesReference = await _service.getCommandeReference(reference);
      _setError(null);
      debugPrint('[CommandeProvider] loadReferenceCommandes → success ($commandesReference)');
      return commandesReference;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] loadCommandes → error: $e');
    } finally {
      _setLoading(false);
    }
    return null;
  }

  Future<void> loadCommandesByClient(int clientId) async {
    debugPrint('[CommandeProvider] loadCommandesByClient → start id=$clientId');
    _setLoading(true);
    try {
      _commandes = await _service.getCommandesByClient(clientId);
      _setError(null);
      debugPrint('[CommandeProvider] loadCommandesByClient → success (${_commandes.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] loadCommandesByClient → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCommandesByFournisseur(int fournisseurId) async {
    debugPrint('[CommandeProvider] loadCommandesByFournisseur → start id=$fournisseurId');
    _setLoading(true);
    try {
      _commandes = await _service.getCommandesByFournisseur(fournisseurId);
      _setError(null);
      debugPrint('[CommandeProvider] loadCommandesByFournisseur → success (${_commandes.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] loadCommandesByFournisseur → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCommandesByPeriode(DateTime debut, DateTime fin) async {
    debugPrint('[CommandeProvider] loadCommandesByPeriode → start $debut → $fin');
    _setLoading(true);
    try {
      _commandes = await _service.getCommandesByPeriode(debut, fin);
      _setError(null);
      debugPrint('[CommandeProvider] loadCommandesByPeriode → success (${_commandes.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] loadCommandesByPeriode → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createCommande({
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
    debugPrint('[CommandeProvider] createCommande → start designation=$designation');
    _setLoading(true);
    try {
      await _service.createCommande(
        designation: designation,
        quantite: quantite,
        prixFournisseur: prixFournisseur,
        prixClient: prixClient,
        transport: transport,
        clientId: clientId,
        fournisseurId: fournisseurId,
        bonLivraison: bonLivraison,
        vendeur: vendeur,
      );
      await loadCommandes();
      _setError(null);
      debugPrint('[CommandeProvider] createCommande → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] createCommande → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateCommande(Commande commande) async {
    debugPrint('[CommandeProvider] updateCommande → start id=${commande.id}');
    _setLoading(true);
    try {
      await _service.updateCommande(
        id: commande.id,
        designation: commande.designation,
        quantite: commande.quantite,
        prixFournisseur: commande.prixFournisseur,
        prixClient: commande.prixClient,
        transport: commande.transport,
        clientId: commande.clientId,
        fournisseurId: commande.fournisseurId,
        statut: commande.statut,
        bonLivraison: commande.bonLivraison,
        vendeur: commande.vendeur,
      );

      await loadCommandes(); // Recharge la liste
      _setError(null);
      debugPrint('[CommandeProvider] updateCommande → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] updateCommande → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteCommande(int id) async {
    debugPrint('[CommandeProvider] deleteCommande → start id=$id');
    _setLoading(true);
    try {
      await _service.deleteCommande(id);
      await loadCommandes();
      _setError(null);
      debugPrint('[CommandeProvider] deleteCommande → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[CommandeProvider] deleteCommande → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
// ─── transaction_provider.dart ────────────────────────────

class TransactionProvider extends ChangeNotifier {
  final TransactionService _service;
  TransactionProvider(this._service);

  List<Transaction> _transactions = [];
  List<LigneRapport> _rapport = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  List<LigneRapport> get rapport => _rapport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? val) {
    _error = val;
    notifyListeners();
  }

  Future<void> loadTransactionsByClient(int clientId) async {
    debugPrint('[TransactionProvider] loadTransactionsByClient → start id=$clientId');
    _setLoading(true);
    try {
      _transactions = await _service.getTransactionsByClient(clientId);
      _setError(null);
      debugPrint(
          '[TransactionProvider] loadTransactionsByClient → success (${_transactions.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] loadTransactionsByClient → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTransactionsByFournisseur(int fournisseurId) async {
    debugPrint('[TransactionProvider] loadTransactionsByFournisseur → start id=$fournisseurId');
    _setLoading(true);
    try {
      _transactions = await _service.getTransactionsByFournisseur(fournisseurId);
      _setError(null);
      debugPrint(
          '[TransactionProvider] loadTransactionsByFournisseur → success (${_transactions.length})');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] loadTransactionsByFournisseur → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRapportClient(int clientId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionProvider] loadRapportClient → start id=$clientId');
    _setLoading(true);
    try {
      _rapport = await _service.getRapportClient(clientId, debut, fin);
      _setError(null);
      debugPrint('[TransactionProvider] loadRapportClient → success (${_rapport.length} lignes)');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] loadRapportClient → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<Transaction> getTransactionReference(String reference) async {
    debugPrint('[TransactionProvider] getTransactionReference → start reference=$reference');
    _setLoading(true);
    Transaction transactionGet;
    try {
      transactionGet = await _service.getTransactionReference(reference);
      _setError(null);
      debugPrint('[TransactionProvider] loadRapportClient → success (${_rapport.length} lignes)');
      return transactionGet;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] loadRapportClient → error: $e');
      return Transaction();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRapportFournisseur(int fournisseurId, DateTime debut, DateTime fin) async {
    debugPrint('[TransactionProvider] loadRapportFournisseur → start id=$fournisseurId');
    _setLoading(true);
    try {
      _rapport = await _service.getRapportFournisseur(fournisseurId, debut, fin);
      _setError(null);
      debugPrint(
          '[TransactionProvider] loadRapportFournisseur → success (${_rapport.length} lignes)');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] loadRapportFournisseur → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getAllTransactions() async {
    debugPrint('[TransactionProvider] loadTransactions');
    _setLoading(true);
    try {
      _transactions = await _service.getAllTransactions();
      _setError(null);
      debugPrint(
          '[TransactionProvider] getAllTransactions → success (${_transactions.length} lignes)');
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] getAllTransactions → error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> payerClient({
    required int clientId,
    required double montant,
    required String libelle,
    bool istransport = false,
  }) async {
    debugPrint('[TransactionProvider] payerClient → start id=$clientId montant=$montant');
    _setLoading(true);
    try {
      await _service.payerClient(
        clientId: clientId,
        montant: montant,
        libelle: libelle,
        istransport: istransport,
      );
      await loadTransactionsByClient(clientId);
      _setError(null);
      debugPrint('[TransactionProvider] payerClient → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] payerClient → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> payerFournisseur({
    required int fournisseurId,
    required double montant,
    required String libelle,
    bool istransport = false,
  }) async {
    debugPrint('[TransactionProvider] payerFournisseur → start id=$fournisseurId montant=$montant');
    _setLoading(true);
    try {
      await _service.payerFournisseur(
        fournisseurId: fournisseurId,
        montant: montant,
        libelle: libelle,
        istransport: istransport,
      );
      await loadTransactionsByFournisseur(fournisseurId);
      _setError(null);
      debugPrint('[TransactionProvider] payerFournisseur → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] payerFournisseur → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTransaction(int id) async {
    debugPrint('[TransactionProvider] deleteTransaction → start id=$id');
    _setLoading(true);
    try {
      await _service.deleteTransaction(id);
      _transactions.removeWhere((t) => t.id == id);
      _setError(null);
      notifyListeners();
      debugPrint('[TransactionProvider] deleteTransaction → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] deleteTransaction → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTransaction(
      int id, double montant, String libelle, DateTime date, bool isDebit) async {
    debugPrint(
        '[TransactionProvider] updateTransaction → start id=$id montant=$montant libelle=$libelle');
    _setLoading(true);
    try {
      await _service.updateTransaction(
          id: id, date: date, montant: montant, libelle: libelle, isDebit: isDebit);
      // Recharge la transaction modifiee
      await getAllTransactions();
      _setError(null);
      debugPrint('[TransactionProvider] updateTransaction → success');
      return true;
    } catch (e) {
      _setError(e.toString());
      debugPrint('[TransactionProvider] updateTransaction → error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
