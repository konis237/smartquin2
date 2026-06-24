import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/partners/widgets/partner_card.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:provider/provider.dart';

class PartnerListSection extends StatefulWidget {
  final Function(PartnerModel) onPartnerTap;

  const PartnerListSection({
    super.key,
    required this.onPartnerTap,
  });

  @override
  State<PartnerListSection> createState() => _PartnerListSectionState();
}

class _PartnerListSectionState extends State<PartnerListSection> {
  final TextEditingController _searchController = TextEditingController();
  String _filterType = 'tous'; // tous, actifs, debiteurs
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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final partnerProvider = context.watch<PartnerProvider>();

    return Column(
      children: [
        // Barre de recherche et filtres
        Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  fillColor: AppColors.slate500,
                  border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                  enabledBorder:
                      OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.slate200, width: 2)),
                  labelStyle: TextStyle(color: AppColors.slate500),
                  hintText: 'Rechercher un partenaire...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.slate500),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            partnerProvider.loadPartners();
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: (value) {
                  if (value.isEmpty) {
                    partnerProvider.loadPartners();
                  } else {
                    partnerProvider.searchPartner(value);
                  }
                },
              ),
              const SizedBox(height: 10),
              // Filtres
              Row(
                children: [
                  Expanded(
                    child: _buildFilterChip(
                      label: 'Tous',
                      isSelected: _filterType == 'tous',
                      onTap: () {
                        setState(() => _filterType = 'tous');
                        partnerProvider.loadPartners();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterChip(
                      label: 'Actifs',
                      isSelected: _filterType == 'actifs',
                      onTap: () {
                        setState(() => _filterType = 'actifs');
                        partnerProvider.loadActivePartners();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterChip(
                      label: 'Debiteurs',
                      isSelected: _filterType == 'debiteurs',
                      onTap: () {
                        setState(() => _filterType = 'debiteurs');
                        partnerProvider.loadDebtorPartners();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Liste des partenaires
        Expanded(
          child: partnerProvider.partners.isEmpty
              ? _buildEmptyList()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: partnerProvider.partners.length,
                  itemBuilder: (context, index) {
                    final partner = partnerProvider.partners[index];
                    final isSelected = partnerProvider.selectedPartner?.id == partner.id;

                    return Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: PartnerCard(
                        partner: partner,
                        isSelected: isSelected,
                        onTap: () => widget.onPartnerTap(partner),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary500 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyList() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun partenaire trouve',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
