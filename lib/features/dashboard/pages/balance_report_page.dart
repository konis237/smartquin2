import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class BalanceReportPage extends StatefulWidget {
  const BalanceReportPage({super.key});

  @override
  State<BalanceReportPage> createState() => _BalanceReportPageState();
}

class _BalanceReportPageState extends State<BalanceReportPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ReportProvider>().generateBalanceReport());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ReportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Calcul de la balance...', style: TextStyle(color: AppColors.slate500)),
                ],
              ),
            );
          }

          final report = provider.balanceReport;
          if (report == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.circleAlert, size: 64, color: AppColors.slate400),
                  SizedBox(height: 16),
                  Text('Aucune donnee disponible',
                      style: TextStyle(fontSize: 18, color: AppColors.slate400)),
                ],
              ),
            );
          }

          // Calculs
          final netBalance = report.totalClientDebts - report.totalSupplierDebts;
          final balanceColor = netBalance >= 0 ? Colors.green[700] : Colors.red[700];
          final balanceIcon = netBalance >= 0 ? LucideIcons.trendingUp : LucideIcons.trendingDown;

          return SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ═══════════════════════════════════════════════════════
                // EN-TÊTE
                // ═══════════════════════════════════════════════════════
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Balance Generale",
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(LucideIcons.chartBar, size: 16, color: AppColors.slate400),
                            SizedBox(width: 8),
                            Text(
                              'Vue globale sur votre tresorerie',
                              style: TextStyle(fontSize: 16, color: AppColors.slate400),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        ShadButton.outline(
                          onPressed: () => context.read<ReportProvider>().generateBalanceReport(),
                          leading: Icon(LucideIcons.refreshCw, size: 16),
                          child: Text('Actualiser'),
                        ),
                        SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // ═══════════════════════════════════════════════════════
                // CARTE BALANCE NETTE (GRAND ReSUMe)
                // ═══════════════════════════════════════════════════════
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: netBalance >= 0
                          ? [Colors.green[50]!, Colors.green[100]!]
                          : [Colors.red[50]!, Colors.red[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: netBalance >= 0 ? Colors.green[200]! : Colors.red[200]!,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(balanceIcon, size: 48, color: balanceColor),
                      SizedBox(height: 12),
                      Text(
                        'BALANCE NETTE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate600,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _formatMoney(netBalance.abs()),
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: balanceColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: netBalance >= 0 ? Colors.green[700] : Colors.red[700],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          netBalance >= 0
                              ? '✓ Position creditrice favorable'
                              : '⚠ Position debitrice - Action requise',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        netBalance >= 0
                            ? 'Vos clients vous doivent plus que ce que vous devez aux fournisseurs'
                            : 'Vous devez plus aux fournisseurs que ce que vos clients vous doivent',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: AppColors.slate600),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                // ═══════════════════════════════════════════════════════
                // CReANCES CLIENTS (CE QU'ON NOUS DOIT)
                // ═══════════════════════════════════════════════════════
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green[200]!, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(LucideIcons.circleArrowDown,
                                      color: Colors.green[700], size: 28),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CReANCES CLIENTS',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.green[900],
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      Text(
                                        'Ce qu\'on nous doit',
                                        style: TextStyle(fontSize: 11, color: Colors.green[700]),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              _formatMoney(report.totalClientDebts),
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                            SizedBox(height: 12),
                            Divider(color: Colors.green[200]),
                            SizedBox(height: 12),
                            _buildStatRow(
                              icon: LucideIcons.users,
                              label: 'Clients debiteurs',
                              value: '${report.clientsWithDebt}',
                              color: Colors.green[700]!,
                            ),
                            SizedBox(height: 8),
                            _buildStatRow(
                              icon: LucideIcons.fileText,
                              label: 'Factures impayees',
                              value: '${report.clientsWithDebt}', // À adapter selon tes donnees
                              color: Colors.green[700]!,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 16),

                    // ═══════════════════════════════════════════════════════
                    // DETTES FOURNISSEURS (CE QU'ON DOIT)
                    // ═══════════════════════════════════════════════════════
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red[200]!, width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(LucideIcons.circleArrowUp,
                                      color: Colors.red[700], size: 28),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'DETTES FOURNISSEURS',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red[900],
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      Text(
                                        'Ce qu\'on leur doit',
                                        style: TextStyle(fontSize: 11, color: Colors.red[700]),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Text(
                              _formatMoney(report.totalSupplierDebts),
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[700],
                              ),
                            ),
                            SizedBox(height: 12),
                            Divider(color: Colors.red[200]),
                            SizedBox(height: 12),
                            _buildStatRow(
                              icon: LucideIcons.package,
                              label: 'Fournisseurs creanciers',
                              value: '${report.suppliersWithDebt}',
                              color: Colors.red[700]!,
                            ),
                            SizedBox(height: 8),
                            _buildStatRow(
                              icon: LucideIcons.fileText,
                              label: 'Factures à payer',
                              value: '${report.suppliersWithDebt}',
                              color: Colors.red[700]!,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // ═══════════════════════════════════════════════════════
                // INDICATEURS DE PERFORMANCE
                // ═══════════════════════════════════════════════════════
                Text(
                  'INDICATEURS CLeS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate800,
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildKpiCard(
                        icon: LucideIcons.percent,
                        label: 'Ratio Creances/Dettes',
                        value: _calculateRatio(report.totalClientDebts, report.totalSupplierDebts),
                        color: Colors.blue,
                        subtitle: 'equilibre financier',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildKpiCard(
                        icon: LucideIcons.trendingUp,
                        label: 'Marge de Manœuvre',
                        value: _formatMoney(netBalance.abs()),
                        color: netBalance >= 0 ? Colors.green : Colors.orange,
                        subtitle: netBalance >= 0 ? 'Excedent' : 'Deficit',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildKpiCard(
                        icon: LucideIcons.users,
                        label: 'Total Partenaires',
                        value: '${report.clientsWithDebt + report.suppliersWithDebt}',
                        color: Colors.purple,
                        subtitle: 'Clients & Fournisseurs',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // ═══════════════════════════════════════════════════════
                // RECOMMANDATIONS & ALERTES
                // ═══════════════════════════════════════════════════════
                Text(
                  'RECOMMANDATIONS & ACTIONS',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.slate800,
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Column(
                    children: [
                      _buildRecommendationTile(
                        icon: LucideIcons.phone,
                        title: 'Relancer les clients en retard',
                        description:
                            '${report.clientsWithDebt} clients à contacter pour recuperer ${_formatMoney(report.totalClientDebts)}',
                        priority: 'Haute',
                        priorityColor: Colors.red,
                        action: () => _showClientList(context),
                      ),
                      Divider(height: 32),
                      _buildRecommendationTile(
                        icon: LucideIcons.creditCard,
                        title: 'Payer les fournisseurs prioritaires',
                        description:
                            '${report.suppliersWithDebt} factures en attente pour un total de ${_formatMoney(report.totalSupplierDebts)}',
                        priority: 'Moyenne',
                        priorityColor: Colors.orange,
                        action: () => _showSupplierList(context),
                      ),
                      Divider(height: 32),
                      _buildRecommendationTile(
                        icon: LucideIcons.calendar,
                        title: 'Surveiller les echeances',
                        description: 'Verifier les dates de paiement et anticiper la tresorerie',
                        priority: netBalance < 0 ? 'Haute' : 'Basse',
                        priorityColor: netBalance < 0 ? Colors.red : Colors.green,
                        action: () {},
                      ),
                      if (netBalance < 0) ...[
                        Divider(height: 32),
                        _buildRecommendationTile(
                          icon: LucideIcons.triangleAlert,
                          title: 'Position debitrice detectee',
                          description:
                              'Prioriser le recouvrement des creances clients ou negocier des delais avec les fournisseurs',
                          priority: 'Critique',
                          priorityColor: Colors.red[900]!,
                          action: () {},
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 24),

                // ═══════════════════════════════════════════════════════
                // FOOTER INFO
                // ═══════════════════════════════════════════════════════
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.info, color: Colors.blue[700], size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cette balance est calculee en temps reel sur la base de toutes les transactions enregistrees. Actualisee le ${DateFormat('dd/MM/yyyy à HH:mm').format(DateTime.now())}.',
                          style: TextStyle(fontSize: 13, color: Colors.blue[900]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // WIDGETS HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildStatRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        SizedBox(width: 8),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 13, color: AppColors.slate600)),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Spacer(),
            ],
          ),
          SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColors.slate500),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.slate800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationTile({
    required IconData icon,
    required String title,
    required String description,
    required String priority,
    required Color priorityColor,
    required VoidCallback action,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: priorityColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: priorityColor, size: 24),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate800,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: priorityColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: priorityColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      priority,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: priorityColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(fontSize: 13, color: AppColors.slate600),
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        ShadButton.outline(
          onPressed: action,
          leading: Icon(LucideIcons.arrowRight, size: 14),
          child: Text('Voir'),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // MeTHODES
  // ═══════════════════════════════════════════════════════════════════

  String _formatMoney(double amount) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(amount.round())} F';
  }

  String _calculateRatio(double creances, double dettes) {
    if (dettes == 0) return '∞';
    final ratio = (creances / dettes * 100).round();
    return '$ratio%';
  }

  void _showClientList(BuildContext context) {
    // TODO: Naviguer vers la liste des clients debiteurs
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigation vers clients debiteurs')),
    );
  }

  void _showSupplierList(BuildContext context) {
    // TODO: Naviguer vers la liste des fournisseurs creanciers
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Navigation vers fournisseurs creanciers')),
    );
  }
}
