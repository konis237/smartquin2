// // Import manquant pour ExpenseModel
// // (dejà en haut du fichier)
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/cash_register_provider.dart';
import 'package:flutter_application_1/common/repositories/expense_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/repositories/orange_money_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/features/cash/pages/cash_history_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/models/cash_register_model.dart';
import '../../../common/models/expense_model.dart';
import '../../../core/theme/theme.dart';

class CashPage extends StatefulWidget {
  const CashPage({super.key});

  @override
  State<CashPage> createState() => _CashPageState();
}

class _CashPageState extends State<CashPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CashRegisterProvider>().loadOpenRegister();
      context.read<InvoiceProvider>().calculateTotalSalesToday();
      context.read<InvoiceProvider>().loadTodayInvoices();
      context.read<ExpenseProvider>().loadTodayExpenses();
      context.read<ExpenseProvider>().loadAllTotals();
      context.read<ExpenseProvider>().loadAllExpenses();
      context.read<OrangeMoneyProvider>().loadTodayInvoices(); // ✅ ajouter
    });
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

  void _showOpenCashDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Ouvrir la Caisse'),
        description: const Text('Saisissez le fond de caisse initial'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount == null || amount < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Montant invalide')),
                );
                return;
              }

              await context.read<CashRegisterProvider>().openRegister(amount);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Caisse ouverte avec succes'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            backgroundColor: Colors.green,
            child: const Text('Ouvrir'),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadInput(
                controller: controller,
                keyboardType: TextInputType.number,
                placeholder: const Text('Montant en FCFA'),
                decoration: ShadDecoration(
                  color: AppColors.slate50,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCloseCashDialog() {
    final controller = TextEditingController();
    final cashProvider = context.read<CashRegisterProvider>();
    final currentRegister = cashProvider.currentRegister;

    if (currentRegister == null) return;

    showDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Fermer la Caisse'),
        description: const Text('Comptez l\'argent dans la caisse et saisissez le montant'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount == null || amount < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Montant invalide')),
                );
                return;
              }

              await cashProvider.closeRegister(amount);

              if (context.mounted) {
                Navigator.pop(context);

                // Calculer l'ecart
                final invoiceProvider = context.read<InvoiceProvider>();
                final expenseProvider = context.read<ExpenseProvider>();
                final expected = currentRegister.openingBalance +
                    context.read<OrangeMoneyProvider>().totalOmToday +
                    invoiceProvider.totalSalesToday -
                    expenseProvider.totalExpensesToday;
                final difference = amount - expected;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      difference == 0
                          ? '✅ Caisse fermee - Pas d\'ecart'
                          : '⚠️ Caisse fermee - ecart: ${difference.abs().toStringAsFixed(0)} FCFA ${difference > 0 ? "(excedent)" : "(manquant)"}',
                    ),
                    backgroundColor: difference == 0 ? Colors.green : Colors.orange,
                  ),
                );
              }
            },
            backgroundColor: Colors.red,
            child: const Text('Fermer la Caisse'),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resume de la journee
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resume de la journee',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.slate700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SummaryRow(
                      label: 'Fond de depart',
                      value: currentRegister.openingBalance,
                    ),
                    Consumer<InvoiceProvider>(
                      builder: (context, invoiceProvider, child) {
                        return _SummaryRow(
                          label: 'Ventes du jour',
                          value: invoiceProvider.totalSalesToday,
                          color: Colors.green,
                        );
                      },
                    ),
                    Consumer<OrangeMoneyProvider>(
                      builder: (context, omProvider, child) {
                        return _SummaryRow(
                          label: 'Orange Money',
                          value: omProvider.totalOmToday,
                          color: const Color(0xFFF77F00),
                        );
                      },
                    ),
                    Consumer<ExpenseProvider>(
                      builder: (context, expenseProvider, child) {
                        return _SummaryRow(
                          label: 'Depenses',
                          value: expenseProvider.totalExpensesToday,
                          color: Colors.red,
                        );
                      },
                    ),
                    const Divider(height: 24),
                    Consumer2<InvoiceProvider, ExpenseProvider>(
                      builder: (context, invoiceProvider, expenseProvider, child) {
                        final expected = currentRegister.openingBalance +
                            invoiceProvider.totalSalesToday -
                            expenseProvider.totalExpensesToday;
                        return _SummaryRow(
                          label: 'Montant theorique',
                          value: expected,
                          isBold: true,
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Saisie du montant reel
              Text(
                'Montant reel compte *',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate700,
                ),
              ),
              const SizedBox(height: 8),
              ShadInput(
                controller: controller,
                keyboardType: TextInputType.number,
                placeholder: const Text('Montant en FCFA'),
                decoration: ShadDecoration(
                  color: AppColors.slate50,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddExpenseDialog() {
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Nouvelle Depense'),
        description: const Text('Enregistrer une depense'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () async {
              final description = StringSanitizer.sanitize(descriptionController.text)!.trim();
              final amount = double.tryParse(amountController.text);

              if (description.isEmpty || amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Donnees invalides')),
                );
                return;
              }

              final expense = ExpenseModel()
                ..label = description
                ..amount = amount
                ..category = 'depense'
                ..date = DateTime.now();

              await context.read<ExpenseProvider>().addExpense(expense);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Depense enregistree'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            backgroundColor: AppColors.primary600,
            child: const Text('Enregistrer'),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadInput(
                controller: descriptionController,
                placeholder: const Text('Description'),
                decoration: ShadDecoration(color: AppColors.slate50),
              ),
              const SizedBox(height: 16),
              ShadInput(
                controller: amountController,
                keyboardType: TextInputType.number,
                placeholder: const Text('Montant en FCFA'),
                decoration: ShadDecoration(color: AppColors.slate50),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      'Gestion de Caisse',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textHeading,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(DateTime.now()),
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                Consumer<CashRegisterProvider>(
                  builder: (context, cashProvider, child) {
                    if (cashProvider.isRegisterOpen) {
                      return Row(
                        children: [
                          ShadButton.outline(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CashHistoryPage(),
                                ),
                              );
                            },
                            leading: Icon(LucideIcons.history, size: 18),
                            child: const Text('etat de Caisse'),
                          ),
                          const SizedBox(width: 12),
                          ShadButton.outline(
                            onPressed: _showAddExpenseDialog,
                            leading: Icon(LucideIcons.circleMinus, size: 18),
                            child: const Text('Nouvelle Depense'),
                          ),
                          const SizedBox(width: 12),
                          ShadButton(
                            onPressed: _showCloseCashDialog,
                            backgroundColor: Colors.red,
                            leading: Icon(LucideIcons.lock, size: 18),
                            child: const Text('Fermer la Caisse'),
                          ),
                        ],
                      );
                    } else {
                      return ShadButton(
                        onPressed: _showOpenCashDialog,
                        backgroundColor: Colors.green,
                        leading: Icon(LucideIcons.lockOpen, size: 18),
                        child: const Text('Ouvrir la Caisse'),
                      );
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Contenu principal
            Expanded(
              child: Consumer<CashRegisterProvider>(
                builder: (context, cashProvider, child) {
                  if (cashProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!cashProvider.isRegisterOpen) {
                    return _CashClosedView(onOpenCash: _showOpenCashDialog);
                  }

                  return _CashOpenView(
                    register: cashProvider.currentRegister!,
                    onAddExpense: _showAddExpenseDialog,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== VUE CAISSE FERMeE ==========
class _CashClosedView extends StatelessWidget {
  final VoidCallback onOpenCash;

  const _CashClosedView({required this.onOpenCash});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.lock,
              size: 80,
              color: Colors.red.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Caisse Fermee',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.slate700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ouvrez la caisse pour commencer la journee',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.slate500,
            ),
          ),
          const SizedBox(height: 32),
          ShadButton(
            onPressed: onOpenCash,
            backgroundColor: Colors.green,
            size: ShadButtonSize.lg,
            leading: Icon(LucideIcons.lockOpen, size: 20),
            child: const Text('Ouvrir la Caisse'),
          ),
        ],
      ),
    );
  }
}

// ========== VUE CAISSE OUVERTE ==========
class _CashOpenView extends StatelessWidget {
  final CashRegisterModel register;
  final VoidCallback onAddExpense;

  const _CashOpenView({
    required this.register,
    required this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Cartes statistiques
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Fond de Depart',
                  value: register.openingBalance,
                  icon: LucideIcons.wallet,
                  color: Colors.blue,
                ),
              ),
              Expanded(
                child: Consumer<InvoiceProvider>(
                  builder: (context, provider, child) {
                    return _StatCard(
                      title: 'Ventes du Jour',
                      value: provider.totalSalesToday,
                      icon: LucideIcons.trendingUp,
                      color: Colors.green,
                    );
                  },
                ),
              ),
              Expanded(
                child: Consumer<InvoiceProvider>(
                  builder: (context, provider, child) {
                    return _StatCard(
                      title: 'Versement du Jour',
                      value: provider.totalSalesTodayPayement,
                      icon: LucideIcons.trendingUpDown200,
                      color: Colors.orange,
                    );
                  },
                ),
              ),
              Expanded(
                child: Consumer<OrangeMoneyProvider>(
                  builder: (context, provider, child) {
                    return _StatCard(
                      title: 'OM du Jour',
                      value: provider.totalOmToday,
                      icon: LucideIcons.trendingUpDown200,
                      color: Colors.deepOrange,
                    );
                  },
                ),
              ),
              Expanded(
                child: Consumer<ExpenseProvider>(
                  builder: (context, provider, child) {
                    return _StatCard(
                      title: 'Depenses',
                      value: provider.totalExpensesToday,
                      icon: LucideIcons.trendingDown,
                      color: Colors.red,
                    );
                  },
                ),
              ),
              Expanded(
                child: Consumer3<InvoiceProvider, ExpenseProvider, OrangeMoneyProvider>(
                  builder: (context, invoiceProvider, expenseProvider, omProvider, child) {
                    final balance = register.openingBalance +
                        invoiceProvider.totalSalesToday -
                        expenseProvider.totalExpensesToday +
                        invoiceProvider.totalSalesTodayPayement;
                    return _StatCard(
                      title: 'Solde Theorique',
                      value: balance,
                      icon: LucideIcons.chartPie,
                      color: Colors.purple,
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Tableaux detailles
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tableau des factures
              Expanded(
                flex: 2,
                child: _InvoicesTable(),
              ),
              const SizedBox(width: 6),

              // Colonne droite avec resume
              Expanded(
                child: Column(
                  children: [
                    _CashSummaryCard(register: register),
                    const SizedBox(height: 16),
                    _ExpensesTable(),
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

// ========== TABLEAU DES FACTURES ==========
// ========== TABLEAU DES FACTURES ==========
// ========== TABLEAU DES FACTURES AVEC COCHAGE ==========
class _InvoicesTable extends StatefulWidget {
  @override
  State<_InvoicesTable> createState() => _InvoicesTableState();
}

class _InvoicesTableState extends State<_InvoicesTable> {
  final Set<int> _checkedInvoices = {};
  double _runningTotal = 0;

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(width: 1, color: AppColors.slate300),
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.receipt, size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    const Text(
                      'Factures du jour',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // Boutons de contrôle
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _checkedInvoices.clear();
                          _runningTotal = 0;
                        });
                      },
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text('Tout decocher'),
                    ),
                    const SizedBox(width: 8),
                    Consumer<InvoiceProvider>(
                      builder: (context, provider, child) {
                        return TextButton.icon(
                          onPressed: () {
                            final invoices = provider.todayInvoices ?? [];
                            setState(() {
                              _checkedInvoices.clear();
                              _checkedInvoices.addAll(invoices.map((e) => e.id));
                              _runningTotal = invoices.fold(0.0, (sum, inv) => sum + inv.total);
                            });
                          },
                          icon: const Icon(Icons.check_box, size: 16),
                          label: const Text('Tout cocher'),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Consumer<InvoiceProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final invoices = provider.todayInvoices ?? [];

              if (invoices.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Aucune facture aujourd\'hui',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  // En-tête du tableau
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 40), // Espace pour checkbox
                        const Expanded(
                          flex: 2,
                          child: Text(
                            'N° Facture',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Heure',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const Expanded(
                          flex: 2,
                          child: Text(
                            'Montant',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Liste des factures (scrollable)
                  SizedBox(
                    height: 400,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(0),
                      itemCount: invoices.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final invoice = invoices[index];
                        final isChecked = _checkedInvoices.contains(invoice.id);

                        return Container(
                          color: isChecked ? Colors.green[50] : null,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (isChecked) {
                                  _checkedInvoices.remove(invoice.id);
                                  _runningTotal -= invoice.total;
                                } else {
                                  _checkedInvoices.add(invoice.id);
                                  _runningTotal += invoice.total;
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              child: Row(
                                children: [
                                  // Checkbox
                                  SizedBox(
                                    width: 40,
                                    child: Checkbox(
                                      value: isChecked,
                                      onChanged: (value) {
                                        setState(() {
                                          if (value == true) {
                                            _checkedInvoices.add(invoice.id);
                                            _runningTotal += invoice.total;
                                          } else {
                                            _checkedInvoices.remove(invoice.id);
                                            _runningTotal -= invoice.total;
                                          }
                                        });
                                      },
                                      activeColor: Colors.green,
                                    ),
                                  ),

                                  // N° Facture
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      invoice.invoiceNumber,
                                      style: TextStyle(
                                        fontWeight: isChecked ? FontWeight.bold : FontWeight.w500,
                                        fontSize: 13,
                                        decoration: isChecked ? TextDecoration.lineThrough : null,
                                        decorationColor: Colors.green,
                                      ),
                                    ),
                                  ),

                                  // Heure
                                  Expanded(
                                    child: Text(
                                      timeFormat.format(invoice.createdAt ?? DateTime.now()),
                                      style: TextStyle(
                                        color: isChecked ? Colors.green[700] : Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),

                                  // Montant
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      currencyFormat.format(invoice.total),
                                      style: TextStyle(
                                        fontWeight: isChecked ? FontWeight.bold : FontWeight.w600,
                                        fontSize: 13,
                                        color: isChecked ? Colors.green[700] : Colors.green,
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Barre de separation
                  const Divider(height: 1, thickness: 2),

                  // Section totaux
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                    ),
                    child: Column(
                      children: [
                        // Total compte (factures cochees)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.calculate, size: 18, color: Colors.blue[700]),
                                const SizedBox(width: 8),
                                const Text(
                                  'TOTAL COMPTe',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[700],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${_checkedInvoices.length} / ${invoices.length}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              currencyFormat.format(_runningTotal),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                                color: Colors.blue[700],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),

                        // Total theorique (toutes les factures)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.receipt_long, size: 18, color: Colors.green[700]),
                                const SizedBox(width: 8),
                                const Text(
                                  'TOTAL THeORIQUE',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              currencyFormat.format(provider.totalSalesToday),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),

                        // ecart si difference
                        if ((_runningTotal - provider.totalSalesToday).abs() > 0.01) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.orange[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange[300]!),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.warning, size: 18, color: Colors.orange[800]),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'eCART',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  currencyFormat
                                      .format((_runningTotal - provider.totalSalesToday).abs()),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.orange[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ========== CARTE ReSUMe CAISSE ==========
class _CashSummaryCard extends StatelessWidget {
  final CashRegisterModel register;

  const _CashSummaryCard({required this.register});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: AppColors.slate300),
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(5),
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
              Icon(LucideIcons.calculator, size: 20, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                'Resume de Caisse',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SummaryDetailRow(
            label: 'Fond de depart',
            value: register.openingBalance,
            icon: Icons.account_balance_wallet,
            color: Colors.blue,
          ),
          Consumer<InvoiceProvider>(
            builder: (context, provider, child) {
              return _SummaryDetailRow(
                label: 'Versement',
                value: provider.totalSalesTodayPayement,
                icon: Icons.add_circle,
                color: Colors.orange,
                isPositive: true,
              );
            },
          ),
          Consumer<InvoiceProvider>(
            builder: (context, provider, child) {
              return _SummaryDetailRow(
                label: 'Ventes',
                value: provider.totalSalesToday,
                icon: Icons.add_circle,
                color: Colors.green,
                isPositive: true,
              );
            },
          ),
          Consumer<ExpenseProvider>(
            builder: (context, provider, child) {
              return _SummaryDetailRow(
                label: 'Depenses',
                value: provider.totalExpensesToday,
                icon: Icons.remove_circle,
                color: Colors.red,
                isNegative: true,
              );
            },
          ),
          const Divider(height: 32),
          Consumer3<InvoiceProvider, ExpenseProvider, OrangeMoneyProvider>(
            builder: (context, invoiceProvider, expenseProvider, omProvider, child) {
              final balance = register.openingBalance +
                  invoiceProvider.totalSalesToday +
                  invoiceProvider.totalSalesTodayPayement -
                  omProvider.totalOmToday - // ✅ ajouter
                  expenseProvider.totalExpensesToday;

              return Container(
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
                      'SOLDE THeORIQUE',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      currencyFormat.format(balance),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Ouvert depuis: ${_getDuration(register.openTime)}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  String _getDuration(DateTime start) {
    final duration = DateTime.now().difference(start);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}min';
  }
}

// ========== TABLEAU DES DePENSES ==========
class _ExpensesTable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);
    final timeFormat = DateFormat('HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        border: Border.all(width: 1, color: AppColors.slate300),
        borderRadius: BorderRadius.circular(5),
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(LucideIcons.circleMinus, size: 20, color: Colors.red),
                const SizedBox(width: 8),
                const Text(
                  'Depenses du jour',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Consumer<ExpenseProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final expenses = provider.todayExpenses ?? [];

              if (expenses.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.check_circle_outline, size: 40, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Aucune depense',
                          style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(0),
                      itemCount: expenses.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final expense = expenses[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      expense.label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      timeFormat.format(expense.date),
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                currencyFormat.format(expense.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, thickness: 2),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'TOTAL',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${expenses.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          currencyFormat.format(provider.totalExpensesToday),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ========== WIDGETS AUXILIAIRES ==========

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
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(width: 1, color: AppColors.slate300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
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
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 15),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.slate500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            currencyFormat.format(value),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.slate800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryDetailRow extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;
  final bool isPositive;
  final bool isNegative;

  const _SummaryDetailRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isPositive = false,
    this.isNegative = false,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'F', decimalDigits: 0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
              ),
            ),
          ),
          Text(
            '${isPositive ? '+' : isNegative ? '-' : ''} ${currencyFormat.format(value)}',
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final Color? color;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.slate600,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '${value.toStringAsFixed(0)} FCFA',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color ?? AppColors.slate700,
            ),
          ),
        ],
      ),
    );
  }
}
