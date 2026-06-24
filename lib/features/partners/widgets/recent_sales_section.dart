import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/services/pdf/partner_credit_sale_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class RecentSalesSection extends StatefulWidget {
  final int partnerId;

  const RecentSalesSection({
    super.key,
    required this.partnerId,
  });

  @override
  State<RecentSalesSection> createState() => _RecentSalesSectionState();
}

class _RecentSalesSectionState extends State<RecentSalesSection> {
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  // ⭐ AJOUTEZ CETTE MeTHODE
  @override
  void didUpdateWidget(RecentSalesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recharger si le partnerId a change
    if (oldWidget.partnerId != widget.partnerId) {
      _loadSales();
    }
  }

  Future<void> _loadSales() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PartnerCreditSaleProvider>().loadPartnerSales(widget.partnerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final salesProvider = context.watch<PartnerCreditSaleProvider>();
    final sales = salesProvider.sales;
    final displaySales = _showAll ? sales : sales.take(5).toList();

    return ShadCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Achats à credit',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (sales.length > 5)
                  TextButton(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    child: Text(_showAll ? 'Voir moins' : 'Voir tout (${sales.length})'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (salesProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (sales.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displaySales.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final sale = displaySales[index];
                  return _buildSaleItem(sale, salesProvider);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleItem(PartnerCreditSaleModel sale, PartnerCreditSaleProvider provider) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: IconButton(
        icon: const Icon(Icons.visibility, size: 16),
        onPressed: () => _showSaleDetails(sale, provider),
        tooltip: 'Voir details',
      ),
      title: Text(
        sale.numeroFacture,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dateFormat.format(sale.date)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _getStatusColor(sale.status).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getStatusLabel(sale.status),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _getStatusColor(sale.status),
              ),
            ),
          ),
        ],
      ),
      trailing: Text(
        currencyFormat.format(sale.montantTotal),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Aucun achat à credit',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(SaleStatus status) {
    switch (status) {
      case SaleStatus.impayee:
        return Colors.red;
      case SaleStatus.partiellementPayee:
        return Colors.orange;
      case SaleStatus.soldee:
        return Colors.green;
    }
  }

  String _getStatusLabel(SaleStatus status) {
    switch (status) {
      case SaleStatus.impayee:
        return 'IMPAYeE';
      case SaleStatus.partiellementPayee:
        return 'PARTIELLE';
      case SaleStatus.soldee:
        return 'SOLDeE';
    }
  }

  void _showSaleDetails(PartnerCreditSaleModel sale, PartnerCreditSaleProvider provider) async {
    final items = await provider.getSaleItems(sale.id);
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Facture ${sale.numeroFacture}'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Date: ${dateFormat.format(sale.date)}'),
              Text('Vendeur: ${sale.userName ?? 'N/A'}'),
              const Divider(),
              const Text(
                'Articles:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      dense: true,
                      title: Text(item.productName),
                      subtitle:
                          Text('${item.quantite} x ${currencyFormat.format(item.prixUnitaire)}'),
                      trailing: Text(
                        currencyFormat.format(item.total),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    currencyFormat.format(sale.montantTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);

              try {
                final partenaire =
                    await context.read<PartnerProvider>().getPartnerById(sale.partnerId);
                final company = context.read<CompanyProvider>().company;
                final networkService = context.read<NetworkService>();
                await PartnerCreditSalePrintService.saveAndOpenInvoice(
                  sale: sale,
                  items: items,
                  company: company,
                  partner: partenaire!,
                  networkService: networkService,
                  vendorName: sale.userName,
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Facture prête pour l\'impression'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur d\'impression: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.print),
            label: const Text('Imprimer'),
          ),
        ],
      ),
    );
  }
}
