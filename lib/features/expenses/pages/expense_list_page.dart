import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/repositories/expense_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadExpenses());
  }

  Future<void> _loadExpenses() async {
    await context.read<ExpenseProvider>().loadAllTotals();
    await context.read<ExpenseProvider>().loadAllExpenses();
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'salaire':
        return const Color(0xFF9333EA); // Purple
      case 'transport':
        return const Color(0xFFF59E0B); // Orange
      case 'loyer':
        return const Color(0xFF3B82F6); // Blue
      case 'divers':
        return Colors.grey;
      case 'electricite':
        return const Color(0xFFEAB308); // Yellow
      case 'eau':
        return const Color(0xFF06B6D4); // Cyan
      default:
        return const Color(0xFF10B981); // Green
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'salaire':
        return LucideIcons.wallet;
      case 'transport':
        return LucideIcons.truck;
      case 'loyer':
        return LucideIcons.house;
      case 'divers':
        return Icons.receipt_outlined;
      case 'electricite':
        return Icons.bolt_outlined;
      case 'eau':
        return Icons.water_drop_outlined;
      default:
        return LucideIcons.shoppingCart;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec titre et stats
            Consumer<ExpenseProvider>(
              builder: (context, expenseProvider, _) {
                final totalMonth = expenseProvider.totalExpensesMonth;
                final totalDay = expenseProvider.totalExpensesToday;
                final totalYear = expenseProvider.totalExpensesYear;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Gestion des Depenses",
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textHeading,
                              ),
                        ),
                        ShadButton(
                          leading: const Icon(LucideIcons.plus),
                          onPressed: () => _showAddExpenseDialog(context),
                          child: const Text("Nouvelle Depense"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Cartes de statistiques
                    Row(
                      children: [
                        _buildStatCard(
                          title: 'Depenses Annuelles',
                          amount: totalYear,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          title: 'Depenses (Mois)',
                          amount: totalMonth,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 16),
                        _buildStatCard(
                          title: 'Depenses (Jour)',
                          amount: totalDay,
                          color: Colors.green,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                );
              },
            ),
            // Tableau des depenses
            const Expanded(
              child: _ExpensesTable(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _AddExpenseDialog(),
    );
  }

  Widget _buildStatCard({
    required String title,
    required double amount,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${NumberFormat('#,###', 'fr_FR').format(amount)} F',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============= TABLEAU DES DePENSES =============
class _ExpensesTable extends StatefulWidget {
  const _ExpensesTable();

  @override
  State<_ExpensesTable> createState() => _ExpensesTableState();
}

class _ExpensesTableState extends State<_ExpensesTable> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      backgroundColor: Colors.white,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ShadInput(
                    controller: _searchController,
                    placeholder: const Text("Rechercher une depense..."),
                    leading: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(LucideIcons.search, size: 16),
                    ),
                    trailing: _searchQuery.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: const Icon(LucideIcons.x, size: 16),
                          )
                        : null,
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                  ),
                ),
              ],
            ),
          ),
          // Tableau
          Expanded(
            child: Consumer<ExpenseProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.circleAlert,
                          size: 64,
                          color: Colors.red[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Erreur: ${provider.error}',
                          style: TextStyle(color: Colors.red[700]),
                        ),
                        const SizedBox(height: 16),
                        ShadButton(
                          onPressed: () => provider.loadAllExpenses(),
                          child: const Text('Reessayer'),
                        ),
                      ],
                    ),
                  );
                }

                final allExpenses = provider.expenses;
                final filteredExpenses = _filterExpenses(allExpenses);

                if (filteredExpenses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchQuery.isEmpty ? LucideIcons.receiptText : LucideIcons.search,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty ? 'Aucune depense enregistree' : 'Aucun resultat',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Commencez par ajouter votre premiere depense'
                              : 'Essayez une autre recherche',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                return ClipRRect(
                  borderRadius: BorderRadius.circular(0),
                  child: ShadTable.list(
                    header: [
                      ShadTableCell.header(
                        child: Text(
                          'Date',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Libelle',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Categorie',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Montant',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.center,
                        child: Text(
                          'Actions',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    columnSpanExtent: (index) {
                      if (index == 0) return const FractionalSpanExtent(1 / 8);
                      if (index == 1) return const FractionalSpanExtent(3 / 8);
                      if (index == 2) return const FractionalSpanExtent(1 / 8);
                      if (index == 3) return const FractionalSpanExtent(1.5 / 8);
                      if (index == 4) return const FractionalSpanExtent(1.5 / 8);
                      return null;
                    },
                    children: filteredExpenses.map((expense) {
                      return _buildExpenseRow(context, expense, provider);
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<ExpenseModel> _filterExpenses(List<ExpenseModel> expenses) {
    if (_searchQuery.isEmpty) return expenses;
    return expenses.where((expense) {
      return expense.label.toLowerCase().contains(_searchQuery) ||
          expense.category.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  List<ShadTableCell> _buildExpenseRow(
    BuildContext context,
    ExpenseModel expense,
    ExpenseProvider provider,
  ) {
    final categoryColor = _getCategoryColor(expense.category);
    final categoryIcon = _getCategoryIcon(expense.category);
    final dateStr = DateFormat('dd/MM/yyyy').format(expense.date);
    final montantStr = NumberFormat('#,###', 'fr_FR').format(expense.amount);

    return [
      // Date
      ShadTableCell(
        child: Text(
          dateStr,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
      ),
      // Libelle
      ShadTableCell(
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                categoryIcon,
                color: categoryColor,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                expense.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      // Categorie
      ShadTableCell(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: categoryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            expense.category,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: categoryColor,
            ),
          ),
        ),
      ),
      // Montant
      ShadTableCell(
        alignment: Alignment.centerRight,
        child: Text(
          '$montantStr F',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.red,
          ),
        ),
      ),
      // Actions
      ShadTableCell(
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadButton.ghost(
              onPressed: () => _showEditExpenseDialog(context, expense),
              size: ShadButtonSize.sm,
              leading: Icon(
                LucideIcons.squarePen,
                size: 16,
                color: Colors.blue[600],
              ),
            ),
            const SizedBox(width: 4),
            ShadButton.ghost(
              onPressed: () => _confirmDelete(context, expense, provider),
              size: ShadButtonSize.sm,
              leading: const Icon(
                LucideIcons.trash2,
                size: 16,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    ];
  }

  void _showEditExpenseDialog(BuildContext context, ExpenseModel expense) {
    showDialog(
      context: context,
      builder: (ctx) => _EditExpenseDialog(expense: expense),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ExpenseModel expense,
    ExpenseProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => ShadDialog(
        title: const Text('Supprimer la depense'),
        description: Text(
          'Voulez-vous vraiment supprimer "${expense.label}" (${NumberFormat('#,###', 'fr_FR').format(expense.amount)} F) ?',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await provider.deleteExpense(expense.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Depense supprimee'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Erreur: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            backgroundColor: Colors.red,
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'salaire':
        return const Color(0xFF9333EA);
      case 'transport':
        return const Color(0xFFF59E0B);
      case 'loyer':
        return const Color(0xFF3B82F6);
      case 'divers':
        return Colors.grey;
      case 'electricite':
        return const Color(0xFFEAB308);
      case 'eau':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF10B981);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'salaire':
        return LucideIcons.wallet;
      case 'transport':
        return LucideIcons.truck;
      case 'loyer':
        return LucideIcons.house;
      case 'divers':
        return Icons.receipt_outlined;
      case 'electricite':
        return Icons.bolt_outlined;
      case 'eau':
        return Icons.water_drop_outlined;
      default:
        return LucideIcons.shoppingCart;
    }
  }
}

// ============= DIALOG D'AJOUT DE DePENSE =============
class _AddExpenseDialog extends StatefulWidget {
  const _AddExpenseDialog();

  @override
  State<_AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<_AddExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _amountController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Divers';

  final List<String> _categories = [
    'Salaire',
    'Transport',
    'Loyer',
    'Divers',
    'Electricite',
    'Eau',
    'Internet',
    'Fournitures',
  ];

  bool _isSaving = false;

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final expense = ExpenseModel()
        ..label = StringSanitizer.sanitize(_labelController.text.trim())!
        ..amount = double.parse(_amountController.text)
        ..category = _selectedCategory
        ..date = _selectedDate;

      await context.read<ExpenseProvider>().addExpense(expense);

      if (mounted) {
        Navigator.pop(context);
        await context.read<ExpenseProvider>().loadAllExpenses();
        await context.read<ExpenseProvider>().loadAllTotals();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Depense enregistree avec succes'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 480,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Nouvelle Depense',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // Contenu
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Libelle
                      _buildFieldLabel('Libelle / Description'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _labelController,
                        decoration: _buildInputDecoration(
                          'Ex: Achat produits entretien',
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
                      ),
                      const SizedBox(height: 16),
                      // Montant et Date
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Montant'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration(
                                    '0',
                                    suffix: 'F',
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'Requis';
                                    if (double.tryParse(v) == null) return 'Invalide';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Date'),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: _selectDate,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey[300]!,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Categorie
                      _buildFieldLabel('Categorie'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: _buildInputDecoration(''),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                      ),
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _saveExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary500,
                        foregroundColor: Colors.white,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Text('Enregistrer'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, {String? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      suffixText: suffix,
      suffixStyle: TextStyle(color: Colors.grey[600]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

// ============= DIALOG D'eDITION DE DePENSE =============
class _EditExpenseDialog extends StatefulWidget {
  final ExpenseModel expense;

  const _EditExpenseDialog({required this.expense});

  @override
  State<_EditExpenseDialog> createState() => _EditExpenseDialogState();
}

class _EditExpenseDialogState extends State<_EditExpenseDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _labelController;
  late TextEditingController _amountController;

  late DateTime _selectedDate;
  late String _selectedCategory;
  bool _isSaving = false;

  final List<String> _categories = [
    'Salaire',
    'Transport',
    'Loyer',
    'Divers',
    'Electricite',
    'Eau',
    'Internet',
    'Fournitures',
  ];

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.expense.label);
    _amountController = TextEditingController(text: widget.expense.amount.toString());
    _selectedDate = widget.expense.date;
    _selectedCategory = widget.expense.category;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _updateExpense() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final updated = ExpenseModel()
        ..id = widget.expense.id
        ..label = StringSanitizer.sanitize(_labelController.text.trim())!
        ..amount = double.parse(_amountController.text)
        ..category = _selectedCategory
        ..date = _selectedDate;

      await context.read<ExpenseProvider>().updateExpense(updated);

      if (mounted) {
        Navigator.pop(context);
        await context.read<ExpenseProvider>().loadAllExpenses();
        await context.read<ExpenseProvider>().loadAllTotals();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Depense modifiee avec succes'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 480,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Modifier la Depense',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // Contenu
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Libelle / Description'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _labelController,
                        decoration: _buildInputDecoration('Ex: Achat produits entretien'),
                        validator: (v) => (v == null || v.isEmpty) ? 'Requis' : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Montant'),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _amountController,
                                  keyboardType: TextInputType.number,
                                  decoration: _buildInputDecoration('0', suffix: 'F'),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'Requis';
                                    if (double.tryParse(v) == null) return 'Invalide';
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel('Date'),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: _selectDate,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey[300]!,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Icon(
                                          Icons.calendar_today,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel('Categorie'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: _buildInputDecoration(''),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                      ),
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey[200]!),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _updateExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary500,
                        foregroundColor: Colors.white,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Text('Modifier'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, {String? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      suffixText: suffix,
      suffixStyle: TextStyle(color: Colors.grey[600]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Colors.black87, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
