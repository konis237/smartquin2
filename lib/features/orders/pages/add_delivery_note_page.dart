import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/repositories/delivery_note_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AddDeliveryNotePage extends StatefulWidget {
  const AddDeliveryNotePage({super.key});

  @override
  State<AddDeliveryNotePage> createState() => _AddDeliveryNotePageState();
}

class _AddDeliveryNotePageState extends State<AddDeliveryNotePage> {
  final _formKey = GlobalKey<FormState>();
  final _deliveredToController = TextEditingController();
  final _addressController = TextEditingController();
  final _linkedOrderIdController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  DeliveryStatus _selectedStatus = DeliveryStatus.pending;
  bool _isLoading = false;

  @override
  void dispose() {
    _deliveredToController.dispose();
    _addressController.dispose();

    _linkedOrderIdController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveDeliveryNote() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final provider = context.read<DeliveryNoteProvider>();
      final deliveryNumber = await provider.generateDeliveryNumber();

      final deliveryNote = DeliveryNoteModel()
        ..deliveryNumber = deliveryNumber
        ..linkedToId = int.tryParse(_linkedOrderIdController.text.trim()) ?? 0
        ..deliveredTo = StringSanitizer.sanitize(_deliveredToController.text.trim())!
        ..deliveryAddress = StringSanitizer.sanitize(_addressController.text.trim())!
        ..status = _selectedStatus
        ..createdAt = DateTime.now();

      await provider.createDeliveryNote(deliveryNote);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Bon de livraison cree avec succes'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      height: 600,
      width: 600,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // ═══════════════════════════════════════════════════════════
            // EN-TÊTE
            // ═══════════════════════════════════════════════════════════
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.slate100)),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: EdgeInsets.all(17),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nouveau Bon de Livraison',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(LucideIcons.x, color: AppColors.slate400),
                  ),
                ],
              ),
            ),

            // ═══════════════════════════════════════════════════════════
            // CONTENU
            // ═══════════════════════════════════════════════════════════
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ID Commande
                    _buildTextField(
                      label: 'ID Commande liee *',
                      controller: _linkedOrderIdController,
                      hint: 'Ex: 5',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'ID commande requis';
                        }
                        if (int.tryParse(value) == null) {
                          return 'ID invalide';
                        }
                        return null;
                      },
                    ),

                    // Livre à & Date
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'Livre à *',
                            controller: _deliveredToController,
                            hint: 'Ex: PAUL KAMGA',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Destinataire requis';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date de livraison *',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.slate700,
                                ),
                              ),
                              SizedBox(height: 8),
                              InkWell(
                                onTap: _selectDate,
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.slate300),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(LucideIcons.calendar, size: 16),
                                      SizedBox(width: 8),
                                      Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Adresse
                    _buildTextField(
                      label: 'Adresse de livraison',
                      controller: _addressController,
                      hint: 'Ex: Bonamoussadi, Douala',
                      maxLines: 2,
                    ),

                    // Livreur & Vehicule

                    // Statut
                    Text(
                      'Statut *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    SizedBox(height: 8),
                    DropdownButtonFormField<DeliveryStatus>(
                      initialValue: _selectedStatus,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: DeliveryStatus.pending,
                          child: Text('En attente'),
                        ),
                        DropdownMenuItem(
                          value: DeliveryStatus.delivered,
                          child: Text('Livre'),
                        ),
                        DropdownMenuItem(
                          value: DeliveryStatus.cancelled,
                          child: Text('Annule'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedStatus = value);
                        }
                      },
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // ═══════════════════════════════════════════════════════════
            // FOOTER
            // ═══════════════════════════════════════════════════════════
            Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.slate100)),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.ghost(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: Text('Annuler'),
                  ),
                  SizedBox(width: 12),
                  ShadButton(
                    onPressed: _isLoading ? null : _saveDeliveryNote,
                    backgroundColor: AppColors.primary600,
                    child: _isLoading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('Enregistrer', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          validator: validator,
        ),
        SizedBox(height: 16),
      ],
    );
  }
}
