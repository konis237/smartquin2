import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class GestionTransactionsPage extends StatefulWidget {
  const GestionTransactionsPage({super.key});

  @override
  State<GestionTransactionsPage> createState() => _GestionTransactionsPageState();
}

class _GestionTransactionsPageState extends State<GestionTransactionsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedTab = "Toutes"; // Filtre par type

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionProvider>().getAllTransactions();
      context.read<ClientProvider2>().loadClients();
      context.read<FournisseurProvider>().loadFournisseurs();
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _DialogTransactionForm(
        onSaved: () {
          context.read<TransactionProvider>().getAllTransactions();
        },
      ),
    );
  }

  void _showEditDialog(BuildContext context, Transaction t) {
    showDialog(
      context: context,
      builder: (ctx) => _DialogTransactionForm(
        transaction: t,
        onSaved: () {
          context.read<TransactionProvider>().getAllTransactions();
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Transaction t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title:
            const Text('Confirmer la suppression', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'Voulez-vous vraiment supprimer la transaction ${t.reference} ?\n'
          'Montant: ${NumberFormat('#,###').format(t.montant)} FG\n'
          'Cette action est irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await context.read<TransactionProvider>().deleteTransaction(t.id);
              if (context.mounted && ok) {
                Navigator.pop(ctx);
                context.read<TransactionProvider>().getAllTransactions();
                _snack(context, 'Transaction supprimee ✓', isSuccess: true);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer3<TransactionProvider, ClientProvider2, FournisseurProvider>(
        builder: (context, txnP, clientP, frsP, _) {
          if (txnP.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final allTxns = txnP.transactions;

          // Maps pour les noms des tiers
          final tierMap = <int?, String>{
            for (var c in clientP.clients) c.id: c.nom,
            for (var f in frsP.fournisseurs) f.id: f.nom,
          };

          // Filtrage par type de transaction
          List<Transaction> filteredByType = allTxns;
          if (_selectedTab == "Entrees") {
            filteredByType = allTxns.where((t) => !t.isDebit).toList();
          } else if (_selectedTab == "Sorties") {
            filteredByType = allTxns.where((t) => t.isDebit).toList();
          }

          // Filtrage par recherche
          final filteredTxns = filteredByType.where((t) {
            if (_searchQuery.isEmpty) return true;
            return t.libelle.toLowerCase().contains(_searchQuery) ||
                t.reference.toLowerCase().contains(_searchQuery);
          }).toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                // En-tête
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Liste des Transactions',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey[900],
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Toutes les operations liees aux ventes, achats, reglements et encaissements.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          // ElevatedButton.icon(
                          //   onPressed: () async {
                          //     final isar = Isar.getInstance();
                          //     if (isar != null) {
                          //       await isar.writeTxn(() async {
                          //         isar.transactions.clear();
                          //       });
                          //     }
                          //   },
                          //   icon: const Icon(Icons.add),
                          //   label: const Text('supprimer toutes les transactions'),
                          //   style: ElevatedButton.styleFrom(
                          //     backgroundColor: Colors.white,
                          //     foregroundColor: AppColors.primary500,
                          //     side: BorderSide(color: Colors.grey[300]!),
                          //     elevation: 0,
                          //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(6),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // Tabs de filtrage
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildTabButton('Toutes', _selectedTab == 'Toutes'),
                            const SizedBox(width: 12),
                            _buildTabButton('Entrees', _selectedTab == 'Entrees'),
                            const SizedBox(width: 12),
                            _buildTabButton('Sorties', _selectedTab == 'Sorties'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Tableau

                Container(
                  color: AppColors.backgroundColor,
                  margin: const EdgeInsets.all(24),
                  child: buildTransactionTable(
                    transactions: filteredTxns,
                    tierMap: tierMap,
                    onEdit: (txn) => () => _showEditDialog(context, txn),
                    onDelete: (txn) => () => _confirmDelete(context, txn),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabButton(String label, bool isActive) {
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue[50] : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isActive ? AppColors.primary500 : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isActive ? AppColors.primary500 : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String label, double widthFactor) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * widthFactor,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
        ),
      ),
    );
  }
}

// ============= DIALOGUE DE FORMULAIRE =============
class _DialogTransactionForm extends StatefulWidget {
  final Transaction? transaction;
  final VoidCallback onSaved;

  const _DialogTransactionForm({
    this.transaction,
    required this.onSaved,
  });

  @override
  State<_DialogTransactionForm> createState() => _DialogTransactionFormState();
}

class _DialogTransactionFormState extends State<_DialogTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _montantController;
  late TextEditingController _libelleController;
  late bool _isDebit;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.transaction != null;
    _montantController = TextEditingController(
      text: _isEditing ? widget.transaction!.montant.toString() : '',
    );
    _libelleController = TextEditingController(
      text: _isEditing ? widget.transaction!.libelle : '',
    );
    _isDebit = _isEditing ? widget.transaction!.isDebit : false;
  }

  @override
  void dispose() {
    _montantController.dispose();
    _libelleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TransactionProvider>();
    final montant = double.parse(_montantController.text.trim());
    final libelle = StringSanitizer.sanitize(_libelleController.text.trim())!;

    try {
      bool success = false;

      if (_isEditing) {
        success = await provider.updateTransaction(
          widget.transaction!.id,
          montant,
          libelle,
          widget.transaction!.date,
          _isDebit,
        );
      } else {
        _snack(
          context,
          'Methode creation simple non implementee',
          isSuccess: false,
        );
        return;
      }

      if (context.mounted && success) {
        Navigator.pop(context);
        _snack(
          context,
          _isEditing ? 'Transaction modifiee ✓' : 'Transaction creee ✓',
          isSuccess: true,
        );
        widget.onSaved();
      }
    } catch (e) {
      _snack(context, 'Erreur: $e', isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Modifier la transaction' : 'Nouvelle transaction',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 500,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isEditing) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Text(
                      'Reference: ${widget.transaction!.reference}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[900],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // Champ Montant
                Text(
                  'Montant *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _montantController,
                  decoration: InputDecoration(
                    hintText: '0,00',
                    suffixText: 'FG',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Montant requis';
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return 'Montant invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Champ Libelle
                Text(
                  'Libelle / Description *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _libelleController,
                  decoration: InputDecoration(
                    hintText: 'Ex: Achat de fournitures',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  maxLines: 2,
                  validator: (v) => (v == null || v.isEmpty) ? 'Libelle requis' : null,
                ),
                const SizedBox(height: 16),

                // Selecteur Type
                Text(
                  'Type de mouvement *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<bool>(
                  isExpanded: true,
                  initialValue: _isDebit,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: false,
                      child: Row(
                        children: [
                          Icon(Icons.arrow_downward, color: Colors.green[700], size: 18),
                          const SizedBox(width: 8),
                          const Text('Entree d\'argent (Encaissement)'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: true,
                      child: Row(
                        children: [
                          Icon(Icons.arrow_upward, color: Colors.red[700], size: 18),
                          const SizedBox(width: 8),
                          const Text('Sortie d\'argent (Decaissement)'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _isDebit = v!),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary500,
            foregroundColor: Colors.white,
          ),
          child: Text(_isEditing ? 'Enregistrer' : 'Creer'),
        ),
      ],
    );
  }
}

// ============= TABLEAU HEADER =============
Widget _buildTransactionTableHeader() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      border: Border(
        top: BorderSide(color: Colors.grey[200]!),
        bottom: BorderSide(color: Colors.grey[200]!),
      ),
    ),
    child: Row(
      children: [
        _TH('Date', 2),
        _TH('Reference', 2),
        _TH('Libelle', 3),
        _TH('Type', 1.5),
        _TH('Montant', 2),
        _TH('Actions', 1.5),
      ],
    ),
  );
}

// Header Cell Helper
Widget _TH(String label, double flex) => Expanded(
      flex: (flex * 10).toInt(),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.3,
        ),
      ),
    );

// ============= TRANSACTION ROW =============
class _TransactionRow extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TransactionRow({
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  String _fmtDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);

  String _fmtMontant(double montant) => '${NumberFormat('#,###', 'fr_FR').format(montant)} F';

  @override
  Widget build(BuildContext context) {
    final isCredit = !transaction.isDebit;
    final typeLabel = isCredit ? 'Encaissement' : 'Decaissement';
    final typeColor = isCredit ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[100]!)),
      ),
      child: Row(
        children: [
          // Date
          Expanded(
            flex: 20,
            child: _cell(_fmtDate(transaction.date)),
          ),
          // Reference
          Expanded(
            flex: 20,
            child: _cell(
              transaction.reference,
              bold: true,
              color: Colors.blue[600],
            ),
          ),

          // Libelle
          Expanded(
            flex: 30,
            child: _cell(transaction.libelle, maxLines: 2),
          ),
          // Type (Badge)
          Expanded(
            flex: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 12,
                    color: typeColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    typeLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: typeColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Montant
          Expanded(
            flex: 20,
            child: _cell(
              _fmtMontant(transaction.montant),
              bold: true,
              color: Colors.grey[900],
            ),
          ),
          // Actions
          Expanded(
            flex: 15,
            child: Row(
              children: [
                // Bouton editer
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: Colors.blue[600],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Bouton Supprimer
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      size: 14,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============= HELPER: Cell Widget =============
Widget _cell(
  String text, {
  bool bold = false,
  Color? color,
  int maxLines = 1,
}) {
  return Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      color: color ?? Colors.grey[700],
    ),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
  );
}

// ============= MAIN TABLE BUILDER =============
Widget buildTransactionTable({
  required List<Transaction> transactions,
  required Map<int?, String> tierMap,
  required VoidCallback Function(Transaction) onEdit,
  required VoidCallback Function(Transaction) onDelete,
}) {
  if (transactions.isEmpty) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'Aucune transaction trouvee',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  return SingleChildScrollView(
    child: Column(
      children: [
        _buildTransactionTableHeader(),
        ...transactions.map((txn) {
          return _TransactionRow(
            transaction: txn,
            onEdit: onEdit(txn),
            onDelete: onDelete(txn),
          );
        }),
      ],
    ),
  );
}

// ============= HELPER SNACKBAR =============
void _snack(BuildContext context, String msg, {bool isSuccess = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.info_outline,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(msg)),
        ],
      ),
      backgroundColor: isSuccess ? Colors.green[600] : Colors.orange[600],
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
    ),
  );
}
