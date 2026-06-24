import 'package:flutter/material.dart';

class InventoryDetailsPage extends StatelessWidget {
  final int inventoryId;

  const InventoryDetailsPage({
    super.key,
    required this.inventoryId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Details Inventaire'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description,
              size: 100,
              color: Colors.brown.shade400,
            ),
            const SizedBox(height: 24),
            const Text(
              'PAGE: DeTAILS INVENTAIRE',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'ID Inventaire: $inventoryId',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Details complets de l\'inventaire',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
