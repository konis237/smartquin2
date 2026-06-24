import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/widgets/invocesDate.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/models/orange_money_sale_model.dart';
import '../../../common/repositories/orange_money_provider.dart';
import '../../../core/theme/theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PAGE PRINCIPALE — PAIEMENTS ORANGE MONEY
// ─────────────────────────────────────────────────────────────────────────────
class OrangeMoneyPage extends StatefulWidget {
  const OrangeMoneyPage({super.key});

  @override
  State<OrangeMoneyPage> createState() => _OrangeMoneyPageState();
}

class _OrangeMoneyPageState extends State<OrangeMoneyPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTime? _selectedDate;
  PaymentType? _selectedType; // null = tous

  static const _omOrange = Color(0xFFF77F00);
  static const _omOrangeLight = Color(0xFFFFF3E0);
  static const _omOrangeMid = Color(0xFFFFB74D);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<OrangeMoneyProvider>().loadTodayInvoices());
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── Filtrage ───────────────────────────────────────────────────────────────

  Map<DateTime, List<OrangeMoneyInvoiceModel>> _groupByDay(List<OrangeMoneyInvoiceModel> list) {
    final Map<DateTime, List<OrangeMoneyInvoiceModel>> groups = {};
    for (var inv in list) {
      final d = DateTime(inv.createdAt.year, inv.createdAt.month, inv.createdAt.day);
      groups.putIfAbsent(d, () => []).add(inv);
    }
    return groups;
  }

  List<OrangeMoneyInvoiceModel> _filter(List<OrangeMoneyInvoiceModel> list) {
    return list.where((inv) {
      final matchSearch = _searchQuery.isEmpty ||
          inv.invoiceNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (inv.omPhoneNumber ?? '').contains(_searchQuery) ||
          inv.clientName.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchDate = true;
      if (_selectedDate != null) {
        final d = DateTime(inv.createdAt.year, inv.createdAt.month, inv.createdAt.day);
        final sel = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day);
        matchDate = d == sel;
      }

      final matchType = _selectedType == null || inv.paymentType == _selectedType;

      return matchSearch && matchDate && matchType;
    }).toList();
  }

  void _resetDate() => setState(() => _selectedDate = null);

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildStatCards(),
            const SizedBox(height: 24),
            _buildFiltersRow(),
            const SizedBox(height: 16),
            _buildDateCarousel(),
            const SizedBox(height: 8),
            Expanded(child: _buildTable()),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _omOrangeLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(LucideIcons.smartphone, color: _omOrange, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Orange Money',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHeading,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Consumer<OrangeMoneyProvider>(
              builder: (_, p, __) {
                final all = p.todayInvoices;
                final active = all.where((i) => !i.isCancelled).length;
                final cancelled = all.where((i) => i.isCancelled).length;
                return Text(
                  '$active transactions actives • $cancelled annulees aujourd\'hui',
                  style: const TextStyle(fontSize: 14, color: AppColors.slate400),
                );
              },
            ),
          ],
        ),
        const SizedBox(width: 80),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slate200),
            ),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Rechercher par numero, client, telephone...',
                hintStyle: TextStyle(color: AppColors.slate400),
                prefixIcon: Icon(LucideIcons.search, color: AppColors.slate400),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Stat cards ─────────────────────────────────────────────────────────────

  Widget _buildStatCards() {
    return Consumer<OrangeMoneyProvider>(
      builder: (_, p, __) {
        final all = p.todayInvoices.where((i) => !i.isCancelled).toList();
        final totalOM = all.fold(0.0, (s, i) => s + i.orangeMoneyAmount);
        final totalCash = all.fold(0.0, (s, i) => s + i.cashAmount);
        final mixed = all.where((i) => i.paymentType == PaymentType.mixed).length;
        final omOnly = all.where((i) => i.paymentType == PaymentType.orangeMoney).length;

        return Row(
          children: [
            _StatCard(
              label: 'Total OM aujourd\'hui',
              value: '${totalOM.toStringAsFixed(0)} F',
              icon: LucideIcons.smartphone,
              color: _omOrange,
              bgColor: _omOrangeLight,
            ),
            const SizedBox(width: 16),
            _StatCard(
              label: 'Especes associees',
              value: '${totalCash.toStringAsFixed(0)} F',
              icon: LucideIcons.banknote,
              color: AppColors.green500,
              bgColor: const Color(0xFFE8F5E9),
            ),
            const SizedBox(width: 16),
            _StatCard(
              label: 'OM pur',
              value: '$omOnly',
              icon: LucideIcons.circleCheck,
              color: _omOrange,
              bgColor: _omOrangeLight,
            ),
            const SizedBox(width: 16),
            _StatCard(
              label: 'Paiements mixtes',
              value: '$mixed',
              icon: LucideIcons.arrowRightLeft,
              color: AppColors.primary600,
              bgColor: AppColors.primary100,
            ),
          ],
        );
      },
    );
  }

  // ── Filtres type de paiement ───────────────────────────────────────────────

  Widget _buildFiltersRow() {
    final types = <PaymentType?, String>{
      null: 'Tous',
      PaymentType.orangeMoney: 'OM pur',
      PaymentType.mixed: 'Mixte',
      PaymentType.cash: 'Especes',
    };

    return Row(
      children: types.entries.map((e) {
        final selected = _selectedType == e.key;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _selectedType = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? _omOrange : AppColors.slate100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? _omOrange : AppColors.slate200,
                ),
              ),
              child: Text(
                e.value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? Colors.white : AppColors.slate600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Carrousel de dates ─────────────────────────────────────────────────────

  Widget _buildDateCarousel() {
    return Consumer<OrangeMoneyProvider>(
      builder: (_, p, __) {
        final grouped = _groupByDay(p.todayInvoices);
        final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Filtrer par date',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate700,
                  ),
                ),
                if (_selectedDate != null) ...[
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _resetDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _omOrangeLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Filtre actif',
                            style: TextStyle(
                              fontSize: 12,
                              color: _omOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(LucideIcons.x, size: 14, color: _omOrange),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Row(
                children: [
                  // "Toutes" button
                  _buildAllDatesBtn(),
                  Container(
                    width: 1,
                    height: 60,
                    color: AppColors.slate200,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  Expanded(
                    child: dates.isEmpty
                        ? Center(
                            child: Text(
                              'Aucune transaction disponible',
                              style: TextStyle(color: AppColors.slate400, fontSize: 14),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                            itemCount: dates.length,
                            itemBuilder: (_, i) {
                              final date = dates[i];
                              final count = grouped[date]!.length;
                              final isSelected = _selectedDate != null &&
                                  date.year == _selectedDate!.year &&
                                  date.month == _selectedDate!.month &&
                                  date.day == _selectedDate!.day;
                              return _buildDateCard(date, count, isSelected);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAllDatesBtn() {
    final isSelected = _selectedDate == null;
    return GestureDetector(
      onTap: _resetDate,
      child: Container(
        width: 100,
        height: double.infinity,
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? _omOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.calendar,
                color: isSelected ? Colors.white : AppColors.slate400, size: 20),
            const SizedBox(width: 6),
            Text(
              'Toutes',
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.slate600,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateCard(DateTime date, int count, bool isSelected) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Avr',
      'Mai',
      'Juin',
      'Juil',
      'Août',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return GestureDetector(
      onTap: () => setState(() => _selectedDate = date),
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? _omOrange : AppColors.slate50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? _omOrange : AppColors.slate200,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.slate900,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              months[date.month - 1],
              style: TextStyle(
                color: isSelected ? Colors.white.withOpacity(0.9) : AppColors.slate500,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : _omOrangeLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: isSelected ? Colors.white : _omOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Table ──────────────────────────────────────────────────────────────────

  Widget _buildTable() {
    return Consumer<OrangeMoneyProvider>(
      builder: (_, p, __) {
        if (p.isLoading) return const Center(child: CircularProgressIndicator());

        final filtered = _filter(p.todayInvoices).reversed.toList();

        if (filtered.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.smartphone, size: 64, color: AppColors.slate300),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Aucune transaction trouvee'
                      : _selectedDate != null
                          ? 'Aucune transaction pour cette date'
                          : 'Aucune transaction Orange Money',
                  style: const TextStyle(fontSize: 18, color: AppColors.slate600),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          itemCount: filtered.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.slate100),
          itemBuilder: (_, i) => _OmTransactionTile(invoice: filtered[i]),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STAT CARD
// ─────────────────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Icon(icon, color: color, size: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.slate500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TILE TRANSACTION ORANGE MONEY
// ─────────────────────────────────────────────────────────────────────────────
class _OmTransactionTile extends StatelessWidget {
  final OrangeMoneyInvoiceModel invoice;

  static const _omOrange = Color(0xFFF77F00);
  static const _omOrangeLight = Color(0xFFFFF3E0);

  const _OmTransactionTile({required this.invoice});

  Color get _typeColor {
    switch (invoice.paymentType) {
      case PaymentType.orangeMoney:
        return _omOrange;
      case PaymentType.mixed:
        return AppColors.primary600;
      case PaymentType.cash:
        return AppColors.green500;
    }
  }

  String get _typeLabel {
    switch (invoice.paymentType) {
      case PaymentType.orangeMoney:
        return 'OM pur';
      case PaymentType.mixed:
        return 'Mixte';
      case PaymentType.cash:
        return 'Especes';
    }
  }

  IconData get _typeIcon {
    switch (invoice.paymentType) {
      case PaymentType.orangeMoney:
        return LucideIcons.smartphone;
      case PaymentType.mixed:
        return LucideIcons.arrowRightLeft;
      case PaymentType.cash:
        return LucideIcons.banknote;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      shape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      childrenPadding: EdgeInsets.zero,

      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: invoice.isCancelled ? Colors.red.withOpacity(0.1) : _omOrangeLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          invoice.isCancelled ? LucideIcons.fileX : LucideIcons.smartphone,
          color: invoice.isCancelled ? Colors.red : _omOrange,
          size: 20,
        ),
      ),

      title: Row(
        children: [
          Text(
            'Facture #${invoice.invoiceNumber}',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
          const SizedBox(width: 10),
          // Badge type paiement
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _typeColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_typeIcon, size: 10, color: _typeColor),
                const SizedBox(width: 4),
                Text(
                  _typeLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _typeColor,
                  ),
                ),
              ],
            ),
          ),
          if (invoice.isCancelled) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ANNULeE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ],
      ),

      subtitle: Text(
        '${invoice.clientName} • ${DateFormatter.formatTimeAgo(invoice.createdAt)}',
        style: const TextStyle(color: AppColors.slate500, fontSize: 12),
      ),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${invoice.totalAmount.toStringAsFixed(0)} F',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(LucideIcons.chevronDown, size: 20),
        ],
      ),

      // ── Detail etendu ────────────────────────────────────────────────────
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          color: AppColors.slate50.withOpacity(0.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ligne montants
              Row(
                children: [
                  Expanded(
                    child: _DetailCard(
                      label: 'Total facture',
                      value: '${invoice.totalAmount.toStringAsFixed(0)} F',
                      icon: LucideIcons.fileText,
                      color: AppColors.slate700,
                      bgColor: AppColors.slate100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DetailCard(
                      label: 'Orange Money',
                      value: '${invoice.orangeMoneyAmount.toStringAsFixed(0)} F',
                      icon: LucideIcons.smartphone,
                      color: _omOrange,
                      bgColor: _omOrangeLight,
                    ),
                  ),
                  if (invoice.cashAmount > 0) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailCard(
                        label: 'Especes',
                        value: '${invoice.cashAmount.toStringAsFixed(0)} F',
                        icon: LucideIcons.banknote,
                        color: AppColors.green500,
                        bgColor: const Color(0xFFE8F5E9),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Infos OM
              if (invoice.omPhoneNumber != null || invoice.omReference != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _omOrangeLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _omOrange.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(LucideIcons.smartphone, size: 14, color: _omOrange),
                          const SizedBox(width: 6),
                          Text(
                            'Informations Orange Money',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _omOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (invoice.omPhoneNumber != null)
                        _InfoLine(
                          label: 'Numero',
                          value: invoice.omPhoneNumber!,
                          icon: LucideIcons.phone,
                        ),
                      if (invoice.omReference != null)
                        _InfoLine(
                          label: 'Reference',
                          value: invoice.omReference!,
                          icon: LucideIcons.hash,
                        ),
                    ],
                  ),
                ),

              // Client
              const SizedBox(height: 12),
              _InfoLine(
                label: 'Client',
                value: invoice.clientName,
                icon: LucideIcons.user,
              ),

              // Actions
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!invoice.isCancelled)
                    ShadButton.outline(
                      size: ShadButtonSize.sm,
                      onPressed: () => _confirmCancel(context),
                      child: Row(
                        children: [
                          Icon(LucideIcons.x, size: 14, color: Colors.red.shade600),
                          const SizedBox(width: 6),
                          Text(
                            'Annuler',
                            style: TextStyle(color: Colors.red.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ShadDialog(
        title: const Text('Annuler la transaction'),
        description: const Text('Cette action est irreversible.'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          ShadButton(
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: Colors.red,
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<OrangeMoneyProvider>().cancelInvoice(invoice.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Transaction annulee'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Erreur: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS AUXILIAIRES
// ─────────────────────────────────────────────────────────────────────────────

class _DetailCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _DetailCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: color.withOpacity(0.7)),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color,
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

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoLine({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.slate400),
          const SizedBox(width: 6),
          Text(
            '$label : ',
            style: const TextStyle(fontSize: 12, color: AppColors.slate500),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.slate700,
            ),
          ),
        ],
      ),
    );
  }
}
