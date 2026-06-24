import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PartnerHeaderStats extends StatefulWidget {
  const PartnerHeaderStats({super.key});

  @override
  State<PartnerHeaderStats> createState() => _PartnerHeaderStatsState();
}

class _PartnerHeaderStatsState extends State<PartnerHeaderStats> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final partnerProvider = context.read<PartnerProvider>();
    final salesProvider = context.read<PartnerCreditSaleProvider>();
    final paymentProvider = context.read<PartnerPaymentProvider>();

    await Future.wait([
      partnerProvider.loadPartners(),
      salesProvider.loadAllSales(),
      paymentProvider.loadAllPayments(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final partnerProvider = context.watch<PartnerProvider>();
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(6),
      child: FutureBuilder<double>(
        future: partnerProvider.getTotalDebt(),
        builder: (context, snapshot) {
          final totalDebt = snapshot.data ?? 0.0;
          final debtorCount = partnerProvider.partners.where((p) => p.solde > 0).length;

          return Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.people,
                  label: 'Partenaires',
                  value: '${partnerProvider.partners.length}',
                  color: Colors.blue.shade300,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.account_balance_wallet,
                  label: 'Creances',
                  value: currencyFormat.format(totalDebt),
                  color: Colors.orange.shade300,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.warning,
                  label: 'Debiteurs',
                  value: '$debtorCount',
                  color: Colors.red.shade300,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return ShadCard(
      padding: const EdgeInsets.all(12),
      title: Row(
        children: [
          Icon(icon, color: color, size: 14),
          SizedBox(
            width: 12,
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      description: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
