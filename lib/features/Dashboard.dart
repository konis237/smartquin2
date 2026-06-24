import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/cash_register_provider.dart';
import 'package:flutter_application_1/common/repositories/expense_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final String _selectedPeriod = 'Cette semaine';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadDashboardData());
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    await Future.wait([
      context.read<InvoiceProvider>().calculateTotalSalesForMonth(),
      context.read<InvoiceProvider>().calculateTotalSalesToday(),
      context.read<ProductProvider>().loadProducts(),
      context.read<CashRegisterProvider>().loadOpenRegister(),
      context.read<InvoiceProvider>().calculateMonthlyStats(),
      context.read<InvoiceProvider>().loadWeeklySalesAmount(),
      context.read<InvoiceProvider>().loadWeeklySales(),
      context.read<InvoiceProvider>().loadAllProductStats(),
    ]);

    setState(() => _isLoading = false);
  }

  // Calculer le benefice approximatif (28% de marge par defaut)
  double _calculateProfit(double sales) {
    return sales * 0.28;
  }

  // Obtenir les produits avec stock critique
  List<dynamic> _getCriticalStockProducts(List<dynamic> products) {
    return products.where((p) => p.stock <= p.minStockLevel).take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tableau de bord',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              'Aperçu general de votre quincaillerie',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.normal,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.slate50,
        toolbarHeight: 72,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cartes statistiques principales
                    _buildStatsCards(),

                    const SizedBox(height: 14),

                    // Graphique et alertes
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Graphique ventes
                        Expanded(
                          flex: 2,
                          child: _buildSalesChart(),
                        ),

                        const SizedBox(width: 10),

                        // Alertes importantes
                        Expanded(
                          child: _buildAlerts(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),
                    _buildProductStatsSection(),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProductStatsSection() {
    return Consumer<InvoiceProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Produits Performants',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Produit le plus vendu (quantite)
                Expanded(
                  child: _buildTopProductCard(
                    title: 'Plus Vendu (Semaine)',
                    icon: Icons.trending_up,
                    color: Colors.blue,
                    product: provider.mostSoldProductWeek,
                    metric: 'quantite',
                  ),
                ),
                const SizedBox(width: 16),

                // Produit le plus rentable
                Expanded(
                  child: _buildTopProductCard(
                    title: 'Plus Rentable (Semaine)',
                    icon: Icons.attach_money,
                    color: Colors.green,
                    product: provider.mostProfitableProductWeek,
                    metric: 'revenu',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                // Produit le plus vendu du mois
                Expanded(
                  child: _buildTopProductCard(
                    title: 'Plus Vendu (Mois)',
                    icon: Icons.shopping_cart,
                    color: Colors.orange,
                    product: provider.mostSoldProductMonth,
                    metric: 'quantite',
                  ),
                ),
                const SizedBox(width: 16),

                // Produit le plus rentable du mois
                Expanded(
                  child: _buildTopProductCard(
                    title: 'Plus Rentable (Mois)',
                    icon: Icons.account_balance_wallet,
                    color: Colors.purple,
                    product: provider.mostProfitableProductMonth,
                    metric: 'revenu',
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTopProductCard({
    required String title,
    required IconData icon,
    required Color color,
    required Map<String, dynamic>? product,
    required String metric,
  }) {
    final currencyFormat = NumberFormat('#,###', 'fr_FR');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (product == null)
            Center(
              child: Text(
                'Aucune donnee',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            )
          else ...[
            Text(
              product['productName'] ?? 'N/A',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (product['reference'] != null) ...[
              const SizedBox(height: 4),
              Text(
                'Ref: ${product['reference']}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (metric == 'quantite') ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quantite:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    currencyFormat.format(product['totalQuantity']),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Revenus:',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    '${currencyFormat.format(product['totalRevenue'])} FCFA',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Revenus:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    '${currencyFormat.format(product['totalRevenue'])} FCFA',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quantite:',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  Text(
                    currencyFormat.format(product['totalQuantity']),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Text(
              '${product['salesCount']} ventes',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ],
      ),
    );
  }
  // ==========================================
  // CARTES STATISTIQUES
  // ==========================================

  Widget _buildStatsCards() {
    return Consumer4<InvoiceProvider, ExpenseProvider, ProductProvider, CashRegisterProvider>(
      builder: (context, invoiceProvider, expenseProvider, productProvider, cashProvider, child) {
        final totalSales = invoiceProvider.totalSalesToday;
        final totalSalesMonth = invoiceProvider.totalSalesMonth;
        final profit = _calculateProfit(totalSales);
        final criticalStock = _getCriticalStockProducts(productProvider.products);
        final invoiceCount = invoiceProvider.invoices.length;

        return Row(
          children: [
            // Ventes du jour
            Expanded(
              child: _StatCard(
                icon: Icons.attach_money,
                iconColor: const Color(0xFF0EA5E9),
                title: 'Ventes du jour',
                value: '${NumberFormat('#,###', 'fr_FR').format(totalSales)} FCFA',
                subtitle: '$invoiceCount factures generees',
                trend: '+12%',
                trendPositive: true,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(child: MonthlyStatCard()),

            const SizedBox(width: 16),

            // Alertes Stock
            Expanded(
              child: _StatCard(
                icon: Icons.warning_amber_outlined,
                iconColor: const Color(0xFFEF4444),
                title: 'Alertes Stock',
                value: '${criticalStock.length}',
                subtitle: 'Articles critiques',
                trend: '-5%',
                trendPositive: false,
              ),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // GRAPHIQUE eVOLUTION DES VENTES
  // ==========================================
  List<FlSpot> _buildWeeklySpots(List<int> data) {
    return List.generate(
      data.length,
      (i) => FlSpot(i.toDouble(), data[i].toDouble()),
    );
  }

  Widget _buildSalesChart() {
    // On recupere le provider pour acceder aux ventes hebdomadaires
    final provider = context.watch<InvoiceProvider>();

    // Transformation des ventes (List<int>) en points du graphique (List<FlSpot>)
    final spots = _buildWeeklySpots(provider.weeklySalesAmount);
    final maxY = provider.maxWeeklySalesAmount == 0
        ? 1
        : provider.maxWeeklySalesAmount + (provider.maxWeeklySalesAmount * 0.2).toInt();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade500),
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// -------------------------
          /// 🧭 Titre + Selecteur periode
          /// -------------------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Evolution Des Vsentes',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: Color(0xFF0F172A)),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// -------------------------
          /// 📈 Zone du graphique
          /// -------------------------
          SizedBox(
            height: 280,
            child: LineChart(
              LineChartData(
                /// Grille horizontale en fond
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4, // decoupe verticale dynamique
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
                  },
                ),

                /// Gestion des titres (axes)
                titlesData: FlTitlesData(
                  /// Axe gauche (valeurs)
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${(value / 1000).toInt()} k',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                        );
                      },
                    ),
                  ),

                  /// Axe bas (jours)
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1, // ⬅️ empêche la repetition des jours
                      getTitlesWidget: (value, meta) {
                        const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
                        final index = value.toInt();
                        if (index >= 0 && index < days.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              days[index],
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),

                  /// On cache les axes inutiles
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),

                /// Suppression du cadre du graphique
                borderData: FlBorderData(show: false),

                /// Limites des axes
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxY.toDouble(),

                /// Donnees de la courbe
                lineBarsData: [
                  LineChartBarData(
                    spots: spots, // points calcules
                    isCurved: true,
                    color: const Color(0xFF0EA5E9),
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF0EA5E9).withOpacity(0.3),
                          const Color(0xFF0EA5E9).withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ALERTES IMPORTANTES
  // ==========================================

  Widget _buildAlerts() {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        final criticalProducts = _getCriticalStockProducts(
          productProvider.products,
        );

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey.shade500),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alertes Importantes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 16),

              // Liste des alertes
              if (criticalProducts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 48,
                          color: Colors.green.shade300,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Aucune alerte',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          'Tout va bien !',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...criticalProducts.map((product) {
                  final isOutOfStock = product.stock == 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isOutOfStock ? const Color(0xFFFEE2E2) : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isOutOfStock ? const Color(0xFFFECACA) : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: isOutOfStock ? const Color(0xFFDC2626) : const Color(0xFFF59E0B),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOutOfStock ? 'Rupture de Stock' : 'Stock Faible',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isOutOfStock
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFFF59E0B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${product.name} - ${isOutOfStock ? 'Stock à 0' : 'Reste ${product.stock.toInt()}'}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

              // Lien voir tout
            ],
          ),
        );
      },
    );
  }
}

// ==========================================
// WIDGET CARTE STATISTIQUE
// ==========================================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;
  final String? trend;
  final bool trendPositive;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
    this.trend,
    this.trendPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey.shade500),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              if (trend != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: trendPositive ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        trendPositive ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: trendPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trend!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: trendPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class MonthlyStatCard extends StatelessWidget {
  const MonthlyStatCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InvoiceProvider>();

    final trend = provider.monthTrendPercent;
    final isPositive = provider.isMonthTrendPositive;

    return _StatCard(
      icon: Icons.calendar_month,
      iconColor: const Color(0xFF8B5CF6),
      title: 'Total du mois',
      value: '${provider.totalSalesMonth.toStringAsFixed(0)} FCFA',
      subtitle: 'Mois precedent: ${provider.totalSalesPreviousMonth.toStringAsFixed(0)} FCFA',
      trend: '${trend.abs().toStringAsFixed(1)}%',
      trendPositive: isPositive,
    );
  }
}

class MonthlyHistoryList extends StatelessWidget {
  const MonthlyHistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InvoiceProvider>();

    return ListView(
      children: provider.totalsByMonth.entries.map((entry) {
        return ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text(entry.key),
          trailing: Text('${entry.value.toStringAsFixed(0)} FCFA'),
        );
      }).toList(),
    );
  }
}
