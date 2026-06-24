import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/repositories/client_debt_provider.dart';
import 'package:provider/provider.dart';

class ClientDebtReportPage extends StatefulWidget {
  const ClientDebtReportPage({super.key});

  @override
  State<ClientDebtReportPage> createState() => _ClientDebtReportPageState();
}

class _ClientDebtReportPageState extends State<ClientDebtReportPage> {
  DebtStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    context.read<ClientDebtProvider>().loadActiveDebts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Creances Clients'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFilters,
          ),
          IconButton(
            icon: Icon(Icons.file_download),
            onPressed: _exportExcel,
          ),
        ],
      ),
      body: Column(
        children: [
          // Cards statistiques
          Consumer<ClientDebtProvider>(
            builder: (context, provider, _) {
              return Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(Icons.trending_up, size: 32, color: Colors.green),
                              SizedBox(height: 8),
                              Text(
                                _formatMoney(provider.totalActiveDebts),
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              Text('Total À Recevoir', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(Icons.people, size: 32, color: Colors.orange),
                              SizedBox(height: 8),
                              Text(
                                '${provider.activeDebtsCount}',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              Text('Clients', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(Icons.account_balance_wallet, size: 32, color: Colors.blue),
                              SizedBox(height: 8),
                              Text(
                                provider.debts.isNotEmpty
                                    ? _formatMoney(
                                        provider.totalActiveDebts / provider.activeDebtsCount)
                                    : '0 F',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              Text('Creance Moyenne', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Tableau des creances
          Expanded(
            child: Consumer<ClientDebtProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                final debts = provider.debts.where((d) => d.status != DebtStatus.settled).toList();

                if (debts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, size: 64, color: Colors.green),
                        SizedBox(height: 16),
                        Text('Aucune creance client active'),
                      ],
                    ),
                  );
                }

                return Card(
                  margin: EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey[200]),
                      columns: [
                        DataColumn(
                            label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label:
                                Text('Reference', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Reçu', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Restant', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('echeance', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Statut', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(
                            label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: debts.map((debt) {
                        return DataRow(
                          cells: [
                            DataCell(Text(debt.clientName)),
                            DataCell(Text(debt.sourceReference ?? '-')),
                            DataCell(Text(_formatMoney(debt.totalAmount))),
                            DataCell(Text(_formatMoney(debt.paidAmount))),
                            DataCell(
                              Text(
                                _formatMoney(debt.remainingAmount),
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(
                              debt.dueDate != null
                                  ? Text(
                                      _formatDate(debt.dueDate!),
                                      style: TextStyle(
                                        color: debt.dueDate!.isBefore(DateTime.now())
                                            ? Colors.red
                                            : Colors.black,
                                      ),
                                    )
                                  : Text('-'),
                            ),
                            DataCell(_buildStatusChip(debt.status)),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.attach_money, color: Colors.green, size: 20),
                                    onPressed: () => _receivePayment(debt),
                                    tooltip: 'Encaisser',
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.phone, color: Colors.blue, size: 20),
                                    onPressed: () => _callClient(debt),
                                    tooltip: 'Appeler',
                                  ),
                                  IconButton(
                                    icon:
                                        Icon(Icons.account_balance, color: Colors.orange, size: 20),
                                    onPressed: () => _viewAccount(debt.clientId),
                                    tooltip: 'Compte',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(DebtStatus status) {
    Color color;
    String label;

    switch (status) {
      case DebtStatus.active:
        color = Colors.red;
        label = 'Active';
        break;
      case DebtStatus.partial:
        color = Colors.orange;
        label = 'Partielle';
        break;
      case DebtStatus.settled:
        color = Colors.green;
        label = 'Reglee';
        break;
      case DebtStatus.overdue:
        color = Colors.red[900]!;
        label = 'En retard';
        break;
    }

    return Chip(
      label: Text(label, style: TextStyle(color: Colors.white, fontSize: 10)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filtres', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            DropdownButtonFormField<DebtStatus?>(
              decoration: InputDecoration(labelText: 'Statut', border: OutlineInputBorder()),
              initialValue: _filterStatus,
              items: [
                DropdownMenuItem(value: null, child: Text('Tous')),
                DropdownMenuItem(value: DebtStatus.active, child: Text('Active')),
                DropdownMenuItem(value: DebtStatus.partial, child: Text('Partielle')),
                DropdownMenuItem(value: DebtStatus.overdue, child: Text('En retard')),
              ],
              onChanged: (value) {
                setState(() => _filterStatus = value);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _receivePayment(ClientDebtModel debt) {
    Navigator.pushNamed(context, '/clients/${debt.clientId}');
  }

  void _callClient(ClientDebtModel debt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Appel client: ${debt.clientName}')),
    );
  }

  void _viewAccount(int clientId) {
    Navigator.pushNamed(context, '/clients/$clientId/account-report');
  }

  void _exportExcel() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Export Excel à implementer')),
    );
  }

  String _formatMoney(double amount) => '${amount.toStringAsFixed(0)} F';
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
