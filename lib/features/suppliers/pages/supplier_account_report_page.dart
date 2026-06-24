import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_account_pdf_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SupplierAccountReportPage extends StatefulWidget {
  final int supplierId;

  const SupplierAccountReportPage({super.key, required this.supplierId});

  @override
  State<SupplierAccountReportPage> createState() => _SupplierAccountReportPageState();
}

class _SupplierAccountReportPageState extends State<SupplierAccountReportPage> {
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _generateReport());
  }

  void _generateReport() {
    context.read<ReportProvider>().generateSupplierAccountReport(
          widget.supplierId,
          _startDate,
          _endDate,
        );
  }

  void _exportToPdf() async {
    final pdfProvider = context.read<SupplierAccountPdfProvider>();

    final pdfPath = await pdfProvider.generateSupplierAccountPdf(
      supplierId: widget.supplierId,
      startDate: _startDate,
      endDate: _endDate,
      company: context.read<CompanyProvider>().company,
    );

    if (!mounted) return;

    if (pdfPath != null) {
      ShadToaster.of(context).show(
        ShadToast(
          title: const Text(
            'Pdf genere avec succes',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.blue600,
        ),
      );
    } else {
      debugPrint('Erreur lors de la generation du PDF: ${pdfProvider.error}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${pdfProvider.error ?? "Erreur inconnue"}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 800,
      height: 500,
      child: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          final report = provider.supplierAccountReport;
          if (report == null || report.transactions.isEmpty) {
            return Center(child: Text('Aucun rapport disponible'));
          }

          return Column(
            children: [
              // En-tête
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(LucideIcons.calendar),
                        onPressed: _selectPeriod,
                      ),
                      Icon(LucideIcons.moveLeft),
                      SizedBox(width: 16),
                      Text('Periode: ${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                          style: TextStyle(color: Colors.grey[600])),
                      SizedBox(height: 16),
                    ],
                  ),
                  ShadButton.outline(
                    onPressed: _exportToPdf,
                    leading: Icon(LucideIcons.printer),
                    child: Text('Exporter PDF'),
                  ),
                ],
              ),
              Expanded(
                child: ShadTable.list(
                  header: const [
                    ShadTableCell.header(child: Text('Date')),
                    ShadTableCell.header(child: Text('Reference')),
                    ShadTableCell.header(child: Text('LIbelle')),
                    ShadTableCell.header(child: Center(child: Text('Debit'))),
                    ShadTableCell.header(child: Center(child: Text('Credit'))),
                    ShadTableCell.header(child: Center(child: Text('Solde'))),
                  ],
                  columnSpanExtent: (index) {
                    if (index == 0) return const FixedTableSpanExtent(110);
                    if (index == 1) return const FixedTableSpanExtent(130);
                    if (index == 2) return const FixedTableSpanExtent(130);
                    if (index == 3) return const FixedTableSpanExtent(130);
                    if (index == 4) return const FixedTableSpanExtent(130);
                    if (index == 5) return const FixedTableSpanExtent(130);

                    return null;
                  },
                  children: report.transactions.map(
                    (transaction) => [
                      ShadTableCell(
                          child: Text(_formatDate(transaction.date),
                              style: TextStyle(color: AppColors.slate500, fontSize: 12))),
                      ShadTableCell(
                          child: Text(transaction.reference,
                              style: TextStyle(color: AppColors.slate800, fontSize: 12))),
                      ShadTableCell(
                          child: Text(transaction.label,
                              style: TextStyle(color: AppColors.slate800, fontSize: 12))),
                      ShadTableCell(
                          child: transaction.debit != null
                              ? Center(
                                  child: Text(_formatMoney(transaction.debit!),
                                      style: TextStyle(color: Colors.red, fontSize: 12)),
                                )
                              : Center(child: Text('-'))),
                      ShadTableCell(
                          child: transaction.credit != null
                              ? Center(
                                  child: Text(_formatMoney(transaction.credit!),
                                      style: TextStyle(color: Colors.green, fontSize: 12)),
                                )
                              : Center(child: Text('-'))),
                      ShadTableCell(
                          child: Center(
                        child: Center(
                          child: Text(_formatMoney(transaction.balance),
                              style: TextStyle(
                                  color: transaction.balance > 0 ? Colors.red : Colors.green,
                                  fontSize: 12)),
                        ),
                      ))
                    ],
                  ),
                ),
              ),
              // Tableau des transactions
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }

  void _selectPeriod() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _generateReport();
    }
  }

  String _formatMoney(double amount) => '${amount.toStringAsFixed(0)} F';
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
