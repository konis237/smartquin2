import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/repositories/cash_history_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CashHistoryPage extends StatefulWidget {
  const CashHistoryPage({super.key});

  @override
  State<CashHistoryPage> createState() => _CashHistoryPageState();
}

class _CashHistoryPageState extends State<CashHistoryPage> {
  DateTime _selectedDate = DateTime.now();
  Map<String, dynamic>? _dayDetails;
  bool _loadingDetails = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CashHistoryProvider>().loadHistory();
      _loadDayDetails();
    });
  }

  Future<void> _loadDayDetails() async {
    setState(() => _loadingDetails = true);

    try {
      final details = await context.read<CashHistoryProvider>().getDayDetails(_selectedDate);
      setState(() => _dayDetails = details);
    } catch (e) {
      debugPrint('Erreur chargement details: $e');
    } finally {
      setState(() => _loadingDetails = false);
    }
  }

  String _formatDate(DateTime date) {
    final days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    final months = [
      'Janvier',
      'Fevrier',
      'Mars',
      'Avril',
      'Mai',
      'Juin',
      'Juillet',
      'Août',
      'Septembre',
      'Octobre',
      'Novembre',
      'Decembre'
    ];
    return '${days[date.weekday - 1]} ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      await _loadDayDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'etat de Caisse',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textHeading,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(_selectedDate),
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    ShadButton.outline(
                      onPressed: _selectDate,
                      leading: Icon(LucideIcons.calendar, size: 18),
                      child: const Text('Changer la date'),
                    ),
                    const SizedBox(width: 12),
                    ShadButton(
                      onPressed: () async {
                        await context.read<CashHistoryProvider>().loadHistory();
                        await _loadDayDetails();
                      },
                      backgroundColor: AppColors.primary600,
                      leading: Icon(LucideIcons.refreshCcw, size: 18),
                      child: const Text('Actualiser'),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 4),

            // Contenu
            Expanded(
              child: _loadingDetails
                  ? const Center(child: CircularProgressIndicator())
                  : _dayDetails == null
                      ? const Center(child: Text('Aucune donnee'))
                      : _buildDayDetails(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetails() {
    final invoices = _dayDetails!['invoices'] as List;
    final expenses = _dayDetails!['expenses'] as List;
    final omInvoices = _dayDetails!['omInvoices'] as List;
    final versements = _dayDetails!['versements'] as List<PartnerPaymentModel>;
    final credit = _dayDetails!['credits'] as List<PartnerCreditSaleModel>;

    final totalCredit = credit.fold<double>(0, (sum, inv) => sum + inv.montantTotal);
    final totalVersement = versements.fold<double>(0, (sum, inv) => sum + inv.montant);
    final totalSales = invoices.fold<double>(0, (sum, inv) => sum + inv.total);
    final totalExpenses = expenses.fold<double>(0, (sum, exp) => sum + exp.amount);
    final totalOm = omInvoices.fold<double>(0, (sum, om) => sum + om.orangeMoneyAmount);
    final totalCash = omInvoices.fold<double>(0, (sum, om) => sum + om.cashAmount);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Cartes statistiques
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Ventes Especes',
                  value: totalSales,
                  icon: LucideIcons.banknote,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Orange Money',
                  value: totalOm,
                  icon: LucideIcons.smartphone,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Versements',
                  value: totalVersement,
                  icon: LucideIcons.smartphone,
                  color: Colors.pink,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Credits',
                  value: totalCredit,
                  icon: LucideIcons.creditCard,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Especes OM',
                  value: totalCash,
                  icon: LucideIcons.wallet,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  title: 'Depenses',
                  value: totalExpenses,
                  icon: LucideIcons.trendingDown,
                  color: Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Details
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Colonne gauche - Factures et OM
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    _InvoicesSection(invoices: invoices),
                    const SizedBox(height: 4),
                    _OrangeMoneySection(omInvoices: omInvoices),
                    const SizedBox(height: 4),
                    _PartenaireSection(versements: versements),
                    const SizedBox(height: 4),
                    _CreditSection(invoices: credit),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Colonne droite - Depenses et Resume
              Expanded(
                child: Column(
                  children: [
                    _ExpensesSection(expenses: expenses),
                    const SizedBox(height: 16),
                    _SummaryCard(
                      totalSales: totalSales,
                      totalOm: totalOm,
                      totalCash: totalCash,
                      totalExpenses: totalExpenses,
                      totalVersement: totalVersement,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ========== CARTE STATISTIQUE ==========
class _StatCard extends StatelessWidget {
  final String title;
  final double value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.slate600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            currencyFormat.format(value),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.slate800,
            ),
          ),
        ],
      ),
    );
  }
}

// ========== SECTION FACTURES ==========
class _InvoicesSection extends StatelessWidget {
  final List invoices;

  const _InvoicesSection({required this.invoices});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(LucideIcons.receipt, size: 20, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Factures Especes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${invoices.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (invoices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucune facture'),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: invoices.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                invoice.invoiceNumber,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                timeFormat.format(invoice.createdAt),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currencyFormat.format(invoice.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ========== SECTION FACTURES ==========
class _CreditSection extends StatelessWidget {
  final List<PartnerCreditSaleModel> invoices;

  const _CreditSection({required this.invoices});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(LucideIcons.receipt, size: 20, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Factures Credits',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${invoices.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (invoices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucune facture'),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: invoices.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                invoice.numeroFacture,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    invoice.partnerName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 12,
                                  ),
                                  Text(
                                    timeFormat.format(invoice.date),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currencyFormat.format(invoice.montantTotal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ========== SECTION ORANGE MONEY ==========
class _OrangeMoneySection extends StatelessWidget {
  final List omInvoices;

  const _OrangeMoneySection({required this.omInvoices});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(LucideIcons.smartphone, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Paiements Orange Money',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${omInvoices.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (omInvoices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucun paiement OM'),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: omInvoices.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final om = omInvoices[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    om.invoiceNumber,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${om.clientName} • ${timeFormat.format(om.createdAt)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  currencyFormat.format(om.totalAmount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Row(
                                  children: [
                                    if (om.cashAmount > 0)
                                      Text(
                                        'Cash: ${currencyFormat.format(om.cashAmount)}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    if (om.cashAmount > 0 && om.orangeMoneyAmount > 0)
                                      const Text(' • ', style: TextStyle(fontSize: 10)),
                                    if (om.orangeMoneyAmount > 0)
                                      Text(
                                        'OM: ${currencyFormat.format(om.orangeMoneyAmount)}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.orange[700],
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (om.omReference != null && om.omReference!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Ref: ${om.omReference}',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.slate400,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ========== SECTION ORANGE MONEY ==========
class _PartenaireSection extends StatelessWidget {
  final List<PartnerPaymentModel> versements;

  const _PartenaireSection({required this.versements});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(LucideIcons.smartphone, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Tout les versements',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${versements.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (versements.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucun Versment '),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: versements.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final versement = versements[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    versement.numeroRecu.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${versement.partnerName} • ${timeFormat.format(versement.date)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  currencyFormat.format(versement.montant),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  "Pris par :  ${versement.userName}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ========== SECTION DePENSES ==========
class _ExpensesSection extends StatelessWidget {
  final List expenses;

  const _ExpensesSection({required this.expenses});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(LucideIcons.circleMinus, size: 20, color: Colors.red),
                const SizedBox(width: 8),
                const Text(
                  'Depenses',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${expenses.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (expenses.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text('Aucune depense'),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: expenses.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final expense = expenses[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                expense.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                timeFormat.format(expense.date),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currencyFormat.format(expense.amount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// ========== CARTE ReSUMe ==========
class _SummaryCard extends StatelessWidget {
  final double totalSales;
  final double totalOm;
  final double totalCash;
  final double totalExpenses;
  final double totalVersement;

  const _SummaryCard({
    required this.totalSales,
    required this.totalOm,
    required this.totalCash,
    required this.totalExpenses,
    required this.totalVersement,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final netCash = totalSales + totalCash - totalExpenses + totalVersement;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.calculator, size: 20, color: Colors.purple),
              const SizedBox(width: 8),
              const Text(
                'Resume de la journee',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SummaryRow('Ventes especes', totalSales, Colors.green),
          _SummaryRow('Especes des ventes OM', totalCash, Colors.blue),
          _SummaryRow('Orange Money', totalOm, Colors.orange),
          _SummaryRow('Depenses', totalExpenses, Colors.red, isNegative: true),
          _SummaryRow(
            'Versements',
            totalVersement,
            Colors.indigo,
          ),
          const Divider(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple[200]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'ESPeCES EN CAISSE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  currencyFormat.format(netCash),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _SummaryRow(String label, double value, Color color, {bool isNegative = false}) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            '${isNegative ? '-' : '+'} ${currencyFormat.format(value)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
