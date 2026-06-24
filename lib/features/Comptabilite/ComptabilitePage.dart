import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/isar/invoice_item_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ComptabilitePage extends StatefulWidget {
  const ComptabilitePage({super.key});

  @override
  State<ComptabilitePage> createState() => _ComptabilitePageState();
}

class _ComptabilitePageState extends State<ComptabilitePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Initialisation immediate pour eviter l'erreur de type Null
  DateTime _selectedDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<InvoiceProvider>().loadInvoices());
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<DateTime, List<InvoiceModel>> _groupInvoicesByDay(List<InvoiceModel> invoices) {
    final Map<DateTime, List<InvoiceModel>> groups = {};

    // On s'assure que la date selectionnee est toujours presente dans la liste des onglets
    // même s'il n'y a pas encore de factures pour aujourd'hui
    groups[_selectedDate] = [];

    final filtered = invoices.where((invoice) {
      final matchesSearch = _searchQuery.isEmpty ||
          invoice.invoiceNumber.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();

    for (var invoice in filtered) {
      final date = DateTime(invoice.createdAt.year, invoice.createdAt.month, invoice.createdAt.day);
      if (groups[date] == null) groups[date] = [];
      groups[date]!.add(invoice);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            Expanded(
              child: Consumer<InvoiceProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final groupedData = _groupInvoicesByDay(provider.invoices);
                  // Tri des dates par ordre decroissant
                  final sortedDates = groupedData.keys.toList()..sort((a, b) => b.compareTo(a));

                  return Column(
                    children: [
                      _buildDateSelector(sortedDates),
                      const SizedBox(height: 10),
                      Expanded(
                        child: _buildMainContent(groupedData[_selectedDate] ?? []),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(List<DateTime> dates) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final date = dates[index];
          final isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;

          final dayName = DateFormat('E', 'fr_FR').format(date).replaceAll('.', '');
          final dayNum = date.day.toString();

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 70,
              margin: const EdgeInsets.only(right: 15),
              decoration: isSelected
                  ? BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(35),
                    )
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Colors.white.withOpacity(0.5)
                            : Colors.grey.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      dayNum,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainContent(List<InvoiceModel> invoices) {
    if (invoices.isEmpty) return _buildEmptyState();

    return ShadCard(
      width: double.infinity,
      padding: EdgeInsets.zero,
      child: _buildInvoicesList(invoices),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Comptabilite',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.slate900,
                    ),
              ),
              // Utilisation securisee de _selectedDate
              Text(DateFormat('MMMM yyyy', 'fr_FR').format(_selectedDate),
                  style: const TextStyle(color: AppColors.slate500, fontSize: 16)),
            ],
          ),
        ),
        SizedBox(
          width: 350,
          child: ShadInput(
            controller: _searchController,
            placeholder: const Text('Rechercher une facture...'),
            leading: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(LucideIcons.search, size: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoicesList(List<InvoiceModel> invoices) {
    return ListView.separated(
      shrinkWrap: true,
      itemCount: invoices.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.slate100),
      itemBuilder: (context, index) {
        final invoice = invoices[index];
        return ExpansionTile(
          shape: const Border(),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: invoice.isCancelled
                  ? Colors.red.withOpacity(0.1)
                  : AppColors.primary600.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              invoice.isCancelled ? LucideIcons.fileX : LucideIcons.fileCheck,
              color: invoice.isCancelled ? Colors.red : AppColors.primary600,
              size: 20,
            ),
          ),
          title: Text("Facture #${invoice.invoiceNumber}",
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(DateFormat('HH:mm').format(invoice.createdAt)),
          trailing: Text(
            "${invoice.total.toInt()} F",
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.slate900),
          ),
          children: [_buildInvoiceItems(invoice)],
        );
      },
    );
  }

  Widget _buildInvoiceItems(InvoiceModel invoice) {
    return FutureBuilder<List<InvoiceItemModel>>(
      future: InvoiceItemService().getItems(invoice.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return const LinearProgressIndicator();
        final items = snapshot.data ?? [];
        return Container(
          padding: const EdgeInsets.all(20),
          color: AppColors.slate50.withOpacity(0.5),
          child: Column(
            children: [
              ...items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text("${item.quantity}x",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: AppColors.primary600)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(item.productName)),
                        Text("${item.total.toInt()} F"),
                      ],
                    ),
                  )),
              const Divider(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Facture", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("${invoice.total.toInt()} F",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.calendarX, size: 48, color: AppColors.slate300),
          const SizedBox(height: 16),
          const Text("Aucune activite pour ce jour",
              style: TextStyle(color: AppColors.slate500, fontSize: 16)),
        ],
      ),
    );
  }
}
