import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PartnerCard extends StatelessWidget {
  final PartnerModel partner;
  final bool isSelected;
  final VoidCallback onTap;

  const PartnerCard({
    super.key,
    required this.partner,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return ShadCard(
      padding: EdgeInsets.all(0),
      height: 70,
      backgroundColor: isSelected ? Colors.blue[50] : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: _getStatusColor(partner.status),
                child: Text(
                  partner.nom.isNotEmpty ? partner.nom[0].toUpperCase() : 'P',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Informations
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      partner.nom,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      partner.telephone,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Badge statut
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(partner.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getStatusLabel(partner.status),
                  style: TextStyle(
                    color: _getStatusColor(partner.status),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.actif:
        return Colors.green;
      case PartnerStatus.inactif:
        return Colors.grey;
      case PartnerStatus.suspendu:
        return Colors.red;
    }
  }

  String _getStatusLabel(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.actif:
        return 'ACTIF';
      case PartnerStatus.inactif:
        return 'INACTIF';
      case PartnerStatus.suspendu:
        return 'SUSPENDU';
    }
  }
}
