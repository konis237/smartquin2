import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/services/isar/partnerService.dart';

class PartnerProvider extends ChangeNotifier {
  final PartnerService _partnerService = PartnerService();

  List<PartnerModel> _partners = [];
  PartnerModel? _selectedPartner;
  bool _isLoading = false;
  String? _errorMessage;

  List<PartnerModel> get partners => _partners;
  PartnerModel? get selectedPartner => _selectedPartner;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger tous les partenaires
  Future<void> loadPartners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _partners = await _partnerService.getAllPartners();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les partenaires actifs
  Future<void> loadActivePartners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _partners = await _partnerService.getActivePartners();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les partenaires debiteurs
  Future<void> loadDebtorPartners() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _partners = await _partnerService.getDebtorPartners();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Selectionner un partenaire
  void selectPartner(PartnerModel partner) {
    _selectedPartner = partner;
    notifyListeners();
  }

  // Deselectionner
  void clearSelection() {
    _selectedPartner = null;
    notifyListeners();
  }

  // Creer un partenaire
  Future<bool> createPartner(PartnerModel partner) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _partnerService.createPartner(partner);
      _partners.insert(0, created);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la creation: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour un partenaire
  Future<bool> updatePartner(PartnerModel partner) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _partnerService.updatePartner(partner);
      final index = _partners.indexWhere((p) => p.id == partner.id);
      if (index != -1) {
        _partners[index] = partner;
      }
      if (_selectedPartner?.id == partner.id) {
        _selectedPartner = partner;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la mise à jour: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Supprimer un partenaire
  Future<bool> deletePartner(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _partnerService.deletePartner(id);
      if (success) {
        _partners.removeWhere((p) => p.id == id);
        if (_selectedPartner?.id == id) {
          _selectedPartner = null;
        }
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = 'Erreur lors de la suppression: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Rechercher un partenaire
  Future<void> searchPartner(String query) async {
    if (query.isEmpty) {
      await loadPartners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _partners = await _partnerService.searchPartner(query);
    } catch (e) {
      _errorMessage = 'Erreur lors de la recherche: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recuperer les statistiques d'un partenaire
  Future<Map<String, dynamic>?> getPartnerStats(int partnerId) async {
    try {
      return await _partnerService.getPartnerStats(partnerId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des stats: $e';
      notifyListeners();
      return null;
    }
  }

  Future<PartnerModel?> getPartnerById(int id) async {
    return await _partnerService.getPartnerById(id);
  }

  // Calculer le total des creances
  Future<double> getTotalDebt() async {
    try {
      return await _partnerService.getTotalDebt();
    } catch (e) {
      return 0.0;
    }
  }
}
