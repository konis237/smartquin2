import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/repositories/delivery_note_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class EditDeliveryNotePage extends StatefulWidget {
  final DeliveryNoteModel deliveryNote;

  const EditDeliveryNotePage({
    super.key,
    required this.deliveryNote,
  });

  @override
  State<EditDeliveryNotePage> createState() => _EditDeliveryNotePageState();
}

class _EditDeliveryNotePageState extends State<EditDeliveryNotePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _deliveredToController;
  late TextEditingController _addressController;

  late DateTime _selectedDate = DateTime.now();
  late DeliveryStatus _selectedStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _deliveredToController = TextEditingController(text: widget.deliveryNote.deliveredTo);
    _addressController = TextEditingController(text: widget.deliveryNote.deliveryAddress ?? '');
    _selectedStatus = widget.deliveryNote.status;
  }

  @override
  void dispose() {
    _deliveredToController.dispose();
    _addressController.dispose();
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

  Future<void> _updateDeliveryNote() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      widget.deliveryNote.deliveredTo =
          StringSanitizer.sanitize(_deliveredToController.text.trim())!;
      widget.deliveryNote.deliveryAddress =
          StringSanitizer.sanitize(_addressController.text.trim())!;
      widget.deliveryNote.status = _selectedStatus;

      await context.read<DeliveryNoteProvider>().updateDeliveryNote(widget.deliveryNote);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Bon de livraison modifie'),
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
            // EN-TÊTE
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
                    'Modifier le Bon de Livraison',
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

            // CONTENU (similaire à AddDeliveryNotePage)
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // N° Bon (lecture seule)
                    _buildReadOnlyField(
                      label: 'N° Bon',
                      value: widget.deliveryNote.deliveryNumber,
                    ),

                    // Livre à & Date
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            label: 'Livre à',
                            controller: _deliveredToController,
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date de livraison',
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
                      label: 'Adresse',
                      controller: _addressController,
                      maxLines: 2,
                    ),

                    // Livreur & Vehicule

                    // Statut
                    Text(
                      'Statut',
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

                    // Notes
                  ],
                ),
              ),
            ),

            // FOOTER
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
                    onPressed: _isLoading ? null : _updateDeliveryNote,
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

  Widget _buildReadOnlyField({
    required String label,
    required String value,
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
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.slate100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.slate700,
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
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
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
}
