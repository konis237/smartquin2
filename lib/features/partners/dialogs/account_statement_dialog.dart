import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentService.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// ═══════════════════════════════════════════════════════════════════
// MODeLE INTERNE : Ligne de mouvement calculee dynamiquement
// ═══════════════════════════════════════════════════════════════════

enum _MouvementType { achat, versement }

class _MouvementLigne {
  final DateTime date;
  final _MouvementType type;
  final String reference;
  final double montant;
  double soldeApres; // calcule au moment du tri

  _MouvementLigne({
    required this.date,
    required this.type,
    required this.reference,
    required this.montant,
    this.soldeApres = 0,
  });
}

// ═══════════════════════════════════════════════════════════════════
// DIALOG PRINCIPAL
// ═══════════════════════════════════════════════════════════════════

class AccountStatementDialog extends StatefulWidget {
  final PartnerModel partner;

  const AccountStatementDialog({super.key, required this.partner});

  @override
  State<AccountStatementDialog> createState() => _AccountStatementDialogState();
}

class _AccountStatementDialogState extends State<AccountStatementDialog> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _isLoading = false;

  // Donnees brutes
  List<PartnerCreditSaleModel> _allSales = [];
  List<PartnerPaymentModel> _allPayments = [];

  // ─── Formatters ──────────────────────────────────────────────────
  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  final _dateShort = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  // ═══════════════════════════════════════════════════════════════════
  // CHARGEMENT DES DONNeES BRUTES
  // ═══════════════════════════════════════════════════════════════════

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final salesProvider = context.read<PartnerCreditSaleProvider>();
      final paymentProvider = context.read<PartnerPaymentProvider>();

      // Charger toutes les ventes et paiements du partenaire (sans filtre date)
      await salesProvider.loadPartnerSales(widget.partner.id);
      await paymentProvider.loadPartnerPayments(widget.partner.id);

      if (mounted) {
        setState(() {
          _allSales = salesProvider.sales.where((s) => s.partnerId == widget.partner.id).toList();
          _allPayments =
              paymentProvider.payments.where((p) => p.partnerId == widget.partner.id).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnack('Erreur: $e', Colors.red);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // CALCULS DYNAMIQUES
  // Le solde = totalAchats - totalVersements (ALL TIME)
  // La liste filtree = uniquement la periode choisie
  // ═══════════════════════════════════════════════════════════════════

  /// Solde global (toute l'historique, pas limite à la periode)
  double get _soldeGlobal {
    final totalAchats = _allSales.fold<double>(0, (s, v) => s + v.montantTotal);
    final totalVersements = _allPayments.fold<double>(0, (s, v) => s + v.montant);
    return totalAchats - totalVersements;
  }

  /// Mouvements filtres sur la periode, tries chronologiquement,
  /// avec le solde courant recalcule ligne par ligne
  List<_MouvementLigne> get _mouvementsFiltres {
    final debut = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final fin = DateTime(_endDate.year, _endDate.month, _endDate.day, 23, 59, 59);

    final lignes = <_MouvementLigne>[];

    for (final sale in _allSales) {
      if (sale.date.isAfter(debut.subtract(const Duration(seconds: 1))) &&
          sale.date.isBefore(fin.add(const Duration(seconds: 1)))) {
        lignes.add(_MouvementLigne(
          date: sale.date,
          type: _MouvementType.achat,
          reference: sale.numeroFacture,
          montant: sale.montantTotal,
        ));
      }
    }

    for (final payment in _allPayments) {
      if (payment.date.isAfter(debut.subtract(const Duration(seconds: 1))) &&
          payment.date.isBefore(fin.add(const Duration(seconds: 1)))) {
        lignes.add(_MouvementLigne(
          date: payment.date,
          type: _MouvementType.versement,
          reference: payment.numeroRecu,
          montant: payment.montant,
        ));
      }
    }

    // Trier chronologiquement
    lignes.sort((a, b) => a.date.compareTo(b.date));

    // Calculer le solde cumule ligne par ligne
    // Solde de depart = solde avant la periode (achats - versements hors periode)
    double solde = _soldAvantPeriode(debut);
    for (final ligne in lignes) {
      if (ligne.type == _MouvementType.achat) {
        solde += ligne.montant;
      } else {
        solde -= ligne.montant;
      }
      ligne.soldeApres = solde;
    }

    return lignes;
  }

  /// Solde accumule AVANT le debut de la periode (pour le running balance)
  double _soldAvantPeriode(DateTime debut) {
    double solde = 0;
    for (final sale in _allSales) {
      if (sale.date.isBefore(debut)) solde += sale.montantTotal;
    }
    for (final payment in _allPayments) {
      if (payment.date.isBefore(debut)) solde -= payment.montant;
    }
    return solde;
  }

  // Stats de la periode filtree
  double get _totalAchatsPeriode {
    final mvts = _mouvementsFiltres;
    return mvts.where((m) => m.type == _MouvementType.achat).fold(0, (s, m) => s + m.montant);
  }

  double get _totalVersementsPeriode {
    final mvts = _mouvementsFiltres;
    return mvts.where((m) => m.type == _MouvementType.versement).fold(0, (s, m) => s + m.montant);
  }

  int get _nbAchatsPeriode =>
      _mouvementsFiltres.where((m) => m.type == _MouvementType.achat).length;

  int get _nbVersementsPeriode =>
      _mouvementsFiltres.where((m) => m.type == _MouvementType.versement).length;

  VoidCallback? get _exportToPdf => null;

  // ═══════════════════════════════════════════════════════════════════
  // SUPPRESSION D'UN VERSEMENT
  // ═══════════════════════════════════════════════════════════════════

  Future<void> _confirmDeletePayment(_MouvementLigne ligne) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Confirmer l\'annulation'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Voulez-vous annuler ce versement ?'),
            const SizedBox(height: 8),
            Text('Ref : ${ligne.reference}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Montant : ${_currency.format(ligne.montant)}'),
            const SizedBox(height: 8),
            const Text(
              '⚠️ Le solde sera recalcule automatiquement.',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoading = true);

    try {
      final paymentService = PartnerPaymentService();
      final allPayments = await paymentService.getPartnerPayments(widget.partner.id);
      final payment = allPayments.firstWhere(
        (p) => p.numeroRecu == ligne.reference,
        orElse: () => throw Exception('Versement introuvable'),
      );

      await paymentService.deletePayment(payment.id);

      // Recharger les donnees
      await _loadData();

      // Rafraîchir le partenaire dans le provider principal
      if (mounted) {
        final partnerProvider = context.read<PartnerProvider>();
        await partnerProvider.loadPartners();
        final updated = partnerProvider.partners.firstWhere(
          (p) => p.id == widget.partner.id,
          orElse: () => widget.partner,
        );
        partnerProvider.selectPartner(updated);
        _showSnack('Versement annule avec succes', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnack('Erreur : $e', Colors.red);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final mouvements = _mouvementsFiltres;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.82,
        height: MediaQuery.of(context).size.height * 0.88,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            _buildHeader(),
            _buildSoldeGlobalBanner(),
            _buildPeriodSelector(),
            if (!_isLoading) _buildStatCards(),
            const Divider(height: 1),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : mouvements.isEmpty
                      ? _buildEmpty()
                      : _buildTable(mouvements),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // ── En-tête ───────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined,
                color: Color(0xFF2563EB), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'etat de compte',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
                Text(
                  widget.partner.nom,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF64748B)),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // ── Banniere solde global (ALL TIME) ─────────────────────────────
  Widget _buildSoldeGlobalBanner() {
    final solde = _soldeGlobal;
    final isDebiteur = solde > 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDebiteur
              ? [const Color(0xFF7F1D1D), const Color(0xFFDC2626)]
              : [const Color(0xFF14532D), const Color(0xFF16A34A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                (isDebiteur ? const Color(0xFFDC2626) : const Color(0xFF16A34A)).withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isDebiteur ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            color: Colors.white.withOpacity(0.9),
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solde global du partenaire',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.75),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _currency.format(solde.abs()),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isDebiteur ? 'DeBITEUR' : 'À JOUR',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Selecteur de periode ──────────────────────────────────────────
  Widget _buildPeriodSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.date_range_outlined, size: 16, color: Color(0xFF64748B)),
          const SizedBox(width: 8),
          const Text('Periode :',
              style:
                  TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          _datePicker(
            label: 'Du',
            date: _startDate,
            onTap: () => _selectDate(true),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('→', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          _datePicker(
            label: 'Au',
            date: _endDate,
            onTap: () => _selectDate(false),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh, size: 15),
            label: const Text('Actualiser', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Text(
          '$label : ${_dateShort.format(date)}',
          style:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
        ),
      ),
    );
  }

  // ── Cartes statistiques de la periode ────────────────────────────
  Widget _buildStatCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        children: [
          _statCard(
            label: 'Achats (periode)',
            value: _currency.format(_totalAchatsPeriode),
            sub: '$_nbAchatsPeriode facture${_nbAchatsPeriode > 1 ? 's' : ''}',
            icon: Icons.shopping_cart_outlined,
            color: const Color(0xFFDC2626),
            bg: const Color(0xFFFEF2F2),
          ),
          const SizedBox(width: 12),
          _statCard(
            label: 'Versements (periode)',
            value: _currency.format(_totalVersementsPeriode),
            sub: '$_nbVersementsPeriode versement${_nbVersementsPeriode > 1 ? 's' : ''}',
            icon: Icons.payments_outlined,
            color: const Color(0xFF16A34A),
            bg: const Color(0xFFF0FDF4),
          ),
          const SizedBox(width: 12),
          _statCard(
            label: 'Variation (periode)',
            value: _currency.format((_totalAchatsPeriode - _totalVersementsPeriode).abs()),
            sub: _totalAchatsPeriode >= _totalVersementsPeriode
                ? 'Augmentation dette'
                : 'Reduction dette',
            icon: Icons.trending_up_outlined,
            color: const Color(0xFF2563EB),
            bg: const Color(0xFFEFF6FF),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required String sub,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 10,
                          color: color.withOpacity(0.8),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
                  Text(sub, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tableau des mouvements ────────────────────────────────────────
  Widget _buildTable(List<_MouvementLigne> mouvements) {
    return Column(
      children: [
        // En-tête du tableau
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          color: const Color(0xFFF1F5F9),
          child: Row(
            children: const [
              Expanded(flex: 2, child: _ColHeader('Date')),
              Expanded(flex: 1, child: _ColHeader('Type')),
              Expanded(flex: 2, child: _ColHeader('Reference')),
              Expanded(flex: 2, child: _ColHeader('Debit (Achat)', right: true)),
              Expanded(flex: 2, child: _ColHeader('Credit (Versement)', right: true)),
              Expanded(flex: 2, child: _ColHeader('Solde courant', right: true)),
              SizedBox(width: 36),
            ],
          ),
        ),
        // Lignes
        Expanded(
          child: ListView.separated(
            itemCount: mouvements.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
            itemBuilder: (context, i) => _buildRow(mouvements[i], i.isEven),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(_MouvementLigne ligne, bool isEven) {
    final isAchat = ligne.type == _MouvementType.achat;
    final soldePositif = ligne.soldeApres > 0;

    return Container(
      color: isEven ? Colors.white : const Color(0xFFFAFBFC),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Date
          Expanded(
            flex: 2,
            child: Text(
              _dateFormat.format(ligne.date),
              style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
            ),
          ),
          // Type badge
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isAchat ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isAchat ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 10,
                    color: isAchat ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAchat ? 'Achat' : 'Versement',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isAchat ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Reference
          Expanded(
            flex: 2,
            child: Text(
              ligne.reference,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
            ),
          ),
          // Debit
          Expanded(
            flex: 2,
            child: Text(
              isAchat ? _currency.format(ligne.montant) : '—',
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFDC2626)),
            ),
          ),
          // Credit
          Expanded(
            flex: 2,
            child: Text(
              !isAchat ? _currency.format(ligne.montant) : '—',
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF16A34A)),
            ),
          ),
          // Solde courant
          Expanded(
            flex: 2,
            child: Text(
              _currency.format(ligne.soldeApres),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: soldePositif ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
              ),
            ),
          ),
          // Bouton suppression versement
          SizedBox(
            width: 36,
            child: !isAchat
                ? IconButton(
                    icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFDC2626)),
                    padding: EdgeInsets.zero,
                    tooltip: 'Annuler ce versement',
                    onPressed: () => _confirmDeletePayment(ligne),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  // ── etat vide ─────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.inbox_outlined, size: 48, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun mouvement sur cette periode',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          const Text(
            'Modifiez la periode pour voir les mouvements',
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }

  // ── Pied de page ──────────────────────────────────────────────────
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${_mouvementsFiltres.length} mouvement(s) · '
            'Periode : ${_dateShort.format(_startDate)} → ${_dateShort.format(_endDate)}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: _exportToPdf,
            icon: const Icon(Icons.picture_as_pdf, size: 16),
            label: const Text('Exporter PDF', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _exportToPdf,
            icon: const Icon(Icons.print, size: 16),
            label: const Text('Imprimer', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Future<void> _selectDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) {
      setState(() {
        if (isStart) {
          _startDate = date;
        } else {
          _endDate = date;
        }
      });
    }
  }

  // Future<void> _exportToPdf() async {
  //   if (_statement == null) return;

  //   try {
  //     final company = context.read<CompanyProvider>().company;

  //     await PartnerAccountStatementPrintService.saveAndOpenStatement(
  //       partner: widget.partner,
  //       company: company,
  //       movements: _statement!['movements'] as List<PartnerAccountMovementModel>,
  //       startDate: _startDate,
  //       endDate: _endDate,
  //       totalAchats: _statement!['totalAchats'] as double,
  //       totalVersements: _statement!['totalVersements'] as double,
  //       soldeActuel: _statement!['soldeActuel'] as double,
  //       nombreAchats: _statement!['nombreAchats'] as int,
  //       nombreVersements: _statement!['nombreVersements'] as int,
  //     );

  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('etat de compte prêt pour l\'impression'),
  //           backgroundColor: Colors.green,
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Erreur d\'export: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }
}

// ── Widget en-tête colonne tableau ───────────────────────────────────
class _ColHeader extends StatelessWidget {
  final String text;
  final bool right;
  const _ColHeader(this.text, {this.right = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: right ? TextAlign.right : TextAlign.left,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Color(0xFF475569),
        letterSpacing: 0.3,
      ),
    );
  }
}
