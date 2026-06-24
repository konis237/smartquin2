import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/client_account_pdf_provider.dart';
import 'package:flutter_application_1/common/repositories/client_payment_provider.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ClientAccountReportPage extends StatefulWidget {
  final int clientId;

  const ClientAccountReportPage({super.key, required this.clientId});

  @override
  State<ClientAccountReportPage> createState() => _ClientAccountReportPageState();
}

class _ClientAccountReportPageState extends State<ClientAccountReportPage> {
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _generateReport());
  }

  void _generateReport() {
    context.read<ReportProvider>().generateClientAccountReport(
          widget.clientId,
          _startDate,
          _endDate,
        );
  }

  void _exportToPdf() async {
    final pdfProvider = context.read<ClientAccountPdfProvider>();

    final pdfPath = await pdfProvider.generateClientAccountPdf(
      clientId: widget.clientId,
      startDate: _startDate,
      endDate: _endDate,
    );

    if (!mounted) return;

    if (pdfPath != null) {
      // Succes - Proposer d'ouvrir le PDF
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
      debugPrint(pdfProvider.error);
      ShadToaster.of(context).show(
        ShadToast.destructive(
          description: Text('Erreur: ${pdfProvider.error ?? "Erreur inconnue"}'),
          title: const Text(
            'Erreur lors de la generation du PDF',
          ),
        ),
      );
      // Erreur
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 800,
      height: 500,
      child: Consumer2<ReportProvider, ClientPaymentProvider>(
        builder: (context, reportProvider, paymentProvider, _) {
          if (reportProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          final report = reportProvider.clientAccountReport;

          if (report == null) {
            return Center(child: Text('Aucun rapport disponible'));
          }
          return Column(
            children: [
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
                  Consumer<ClientAccountPdfProvider>(
                    builder: (context, pdfProvider, _) {
                      if (pdfProvider.isGenerating) {
                        return CircularProgressIndicator();
                      }

                      return ShadButton.outline(
                        onPressed: _exportToPdf,
                        leading: Icon(LucideIcons.printer),
                        child: Text('Exporter PDF'),
                      );
                    },
                  ),
                ],
              ),

              // Tableau des transactions

              Expanded(
                child: report.transactions.isEmpty
                    ? Center(child: Text('Aucun rapport disponible changer de date'))
                    : ShadTable.list(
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
                          if (index == 2) return const FixedTableSpanExtent(160);
                          if (index == 3) return const FixedTableSpanExtent(130);
                          if (index == 4) return const FixedTableSpanExtent(130);
                          if (index == 5) return const FixedTableSpanExtent(130);

                          return null;
                        },
                        children: report.transactions.map(
                          (transaction) => [
                            ShadTableCell(
                                child: InkWell(
                              onTap: () {
                                // todo voir les details
                              },
                              child: Text(_formatDate(transaction.date),
                                  style: TextStyle(color: AppColors.slate500, fontSize: 12)),
                            )),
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

              // Pied
            ],
          );
        },
      ),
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
