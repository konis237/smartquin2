import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/expense_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String _selectedPeriod = 'Mois';
  final DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadData());
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<InvoiceProvider>().loadInvoices(),
      context.read<ExpenseProvider>().loadExpensesForMonth(_selectedDate),
      context.read<ProductProvider>().loadProducts(),
    ]);
  }

  // Donnees fictives pour le graphique (à remplacer par vos vraies donnees)
  List<double> _getMonthlyRevenues() {
    return [4000, 3000, 2000, 2500, 2000, 2500]; // Jan à Juin
  }

  List<double> _getMonthlyExpenses() {
    return [2500, 1500, 10000, 4000, 5000, 4000]; // Jan à Juin
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analyse Financiere',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              'Aperçu des performances de la boutique',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.normal,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 72,
        actions: [
          // Selecteur de periode
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                _PeriodButton(
                  label: 'Annee',
                  isSelected: _selectedPeriod == 'Annee',
                  onTap: () => setState(() => _selectedPeriod = 'Annee'),
                ),
                _PeriodButton(
                  label: 'Mois',
                  isSelected: _selectedPeriod == 'Mois',
                  onTap: () => setState(() => _selectedPeriod = 'Mois'),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Graphiques principaux
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Graphique Revenus vs Depenses
                Expanded(
                  flex: 2,
                  child: _buildRevenueExpenseChart(),
                ),

                const SizedBox(width: 20),

                // Graphique Repartition Depenses
                Expanded(
                  child: _buildExpenseDistributionChart(),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Bilan comptable simplifie
            _buildSimplifiedBalanceSheet(),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // GRAPHIQUE REVENUS VS DePENSES
  // ==========================================

  Widget _buildRevenueExpenseChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
            'evolution Revenus vs Depenses',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),

          const SizedBox(height: 32),

          // Graphique
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 12000,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.grey.shade800,
                    tooltipPadding: const EdgeInsets.all(8),
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final isRevenue = rodIndex == 0;
                      final label = isRevenue ? 'Revenus' : 'Depenses';
                      return BarTooltipItem(
                        '$label\n${NumberFormat('#,###').format(rod.toY)} F',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const months = ['Jan', 'Fev', 'Mar', 'Avr', 'Mai', 'Juin'];
                        if (value.toInt() >= 0 && value.toInt() < months.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              months[value.toInt()],
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      interval: 2500,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${(value / 1000).toInt()}000',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 2500,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey.shade200,
                      strokeWidth: 1,
                    );
                  },
                ),
                barGroups: List.generate(6, (index) {
                  final revenues = _getMonthlyRevenues();
                  final expenses = _getMonthlyExpenses();

                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      // Revenus (bleu)
                      BarChartRodData(
                        toY: revenues[index],
                        color: const Color(0xFF0EA5E9),
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      // Depenses (rouge)
                      BarChartRodData(
                        toY: expenses[index],
                        color: const Color(0xFFEF4444),
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Legende
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(
                color: const Color(0xFFEF4444),
                label: 'Depenses',
              ),
              const SizedBox(width: 24),
              _LegendItem(
                color: const Color(0xFF0EA5E9),
                label: 'Revenus',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GRAPHIQUE RePARTITION DePENSES
  // ==========================================

  Widget _buildExpenseDistributionChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
            'Repartition Depenses',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),

          const SizedBox(height: 32),

          // Graphique circulaire
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 60,
                sections: [
                  PieChartSectionData(
                    value: 45,
                    title: '45%',
                    color: const Color(0xFF0EA5E9),
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 30,
                    title: '30%',
                    color: const Color(0xFF8B5CF6),
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 25,
                    title: '25%',
                    color: const Color(0xFFF59E0B),
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Legende
          Column(
            children: [
              _ExpenseCategoryItem(
                color: const Color(0xFF0EA5E9),
                label: 'Achats Marchandises',
                percentage: '45%',
              ),
              const SizedBox(height: 12),
              _ExpenseCategoryItem(
                color: const Color(0xFF8B5CF6),
                label: 'Loyer & Charges',
                percentage: '30%',
              ),
              const SizedBox(height: 12),
              _ExpenseCategoryItem(
                color: const Color(0xFFF59E0B),
                label: 'Salaires',
                percentage: '25%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BILAN COMPTABLE SIMPLIFIe
  // ==========================================

  Widget _buildSimplifiedBalanceSheet() {
    return Consumer3<InvoiceProvider, ExpenseProvider, ProductProvider>(
      builder: (context, invoiceProvider, expenseProvider, productProvider, child) {
        // Calculs
        final revenue = 8450000.0; // invoiceProvider.totalSalesMonth
        final costOfGoodsSold = 4200000.0;
        final grossMargin = revenue - costOfGoodsSold;

        final salaries = 800000.0;
        final rent = 150000.0;
        final transport = 50000.0;
        final otherExpenses = 25000.0;

        final totalExpenses = salaries + rent + transport + otherExpenses + costOfGoodsSold;
        final netProfit = revenue - totalExpenses;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bilan Comptable Simplifie',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Periode: ${DateFormat('MM/yyyy').format(_selectedDate)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      // Export Excel
                    },
                    icon: Icon(Icons.download, size: 16, color: Colors.grey.shade700),
                    label: Text(
                      'Exporter Excel',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Chiffre d'affaires (Ventes)
              _buildBalanceSheetItem(
                'Chiffre d\'Affaires (Ventes)',
                revenue,
                isPositive: true,
                isHeader: true,
              ),

              const SizedBox(height: 8),

              // Coût d'achat
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: _buildBalanceSheetItem(
                  'Coût d\'achat des marchandises vendues',
                  costOfGoodsSold,
                  isPositive: false,
                  isSubItem: true,
                ),
              ),

              const SizedBox(height: 8),

              // Marge Brute
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _buildBalanceSheetItem(
                  'Marge Brute Commerciale',
                  grossMargin,
                  isPositive: true,
                  isBold: true,
                ),
              ),

              const SizedBox(height: 16),

              // Charges d'exploitation
              Text(
                'Charges d\'exploitation',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Column(
                  children: [
                    _buildBalanceSheetItem(
                      'Salaires et personnel',
                      salaries,
                      isPositive: false,
                      isSubItem: true,
                    ),
                    const SizedBox(height: 8),
                    _buildBalanceSheetItem(
                      'Loyer et charges locatives',
                      rent,
                      isPositive: false,
                      isSubItem: true,
                    ),
                    const SizedBox(height: 8),
                    _buildBalanceSheetItem(
                      'Transport et logistique',
                      transport,
                      isPositive: false,
                      isSubItem: true,
                    ),
                    const SizedBox(height: 8),
                    _buildBalanceSheetItem(
                      'Autres charges externes',
                      otherExpenses,
                      isPositive: false,
                      isSubItem: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              const Divider(height: 32),

              // Resultat Net
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: netProfit >= 0 ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: netProfit >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Resultat Net',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: netProfit >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      ),
                    ),
                    Text(
                      '${netProfit >= 0 ? '+' : ''} ${NumberFormat('#,###').format(netProfit)} F',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: netProfit >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBalanceSheetItem(
    String label,
    double amount, {
    required bool isPositive,
    bool isHeader = false,
    bool isSubItem = false,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isHeader ? 16 : 14,
              fontWeight: isBold || isHeader ? FontWeight.bold : FontWeight.w500,
              color: isSubItem ? Colors.grey.shade600 : const Color(0xFF0F172A),
            ),
          ),
          Text(
            '${isPositive ? '+' : '-'} ${NumberFormat('#,###').format(amount)} F',
            style: TextStyle(
              fontSize: isHeader ? 16 : 14,
              fontWeight: isBold || isHeader ? FontWeight.bold : FontWeight.w600,
              color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// WIDGETS HELPERS
// ==========================================

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF0F172A) : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}

class _ExpenseCategoryItem extends StatelessWidget {
  final Color color;
  final String label;
  final String percentage;

  const _ExpenseCategoryItem({
    required this.color,
    required this.label,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
        Text(
          percentage,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class AnimatedAdaptiveContainer extends StatefulWidget {
  const AnimatedAdaptiveContainer({super.key});

  @override
  _AnimatedAdaptiveContainerState createState() => _AnimatedAdaptiveContainerState();
}

class _AnimatedAdaptiveContainerState extends State<AnimatedAdaptiveContainer> {
  // 1. Largeur de base pour le Container.
  // Sera mise à jour dans la methode build.
  double _containerWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    // A. Obtention de la largeur de l'ecran
    final double screenWidth = MediaQuery.of(context).size.width;

    // B. Logique pour definir la largeur cible en fonction de l'ecran
    // Exemple : si c'est un grand ecran (> 600px), 30%; sinon 80%.
    if (screenWidth > 600) {
      _containerWidth = screenWidth * 0.30;
    } else {
      _containerWidth = screenWidth * 0.80;
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Conteneur Adaptatif Anime'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Largeur de l\'ecran: ${screenWidth.toStringAsFixed(1)} px'),
            SizedBox(height: 20),

            // C. Utilisation de AnimatedContainer pour la transition
            AnimatedContainer(
              // Largeur qui change en fonction de l'ecran
              width: _containerWidth,
              height: 150, // Hauteur fixe pour l'exemple

              // Duree et courbe de la transition (animation)
              duration: Duration(milliseconds: 500),
              curve: Curves.easeInOut,

              margin: EdgeInsets.only(right: 2),
              decoration: BoxDecoration(
                color: Colors.blueAccent, // Change la couleur pour la visibilite
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    // J'ai remplace AppColors.slate200 par Colors.grey pour l'exemple
                    color: Colors.grey.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(2, 0),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'Largeur: ${_containerWidth.toStringAsFixed(1)} px',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
