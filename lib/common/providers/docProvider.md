# 📚 **Guide COMPLET - Providers restants**

---

# 🧾 **3. InvoiceItemProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final itemProvider = context.watch<InvoiceItemProvider>();

// PROPRIeTeS
itemProvider.items              // List<InvoiceItemModel> - Liste des items
itemProvider.isLoading          // bool - etat de chargement
itemProvider.error              // String? - Message d'erreur
```

---

## **Fonction 1: loadItems(int invoiceId)**

**Description:** Charger tous les items d'une facture specifique

**Utilisation:**

```dart
@override
void initState() {
  super.initState();
  Future.microtask(() => context.read<InvoiceItemProvider>().loadItems(widget.invoiceId));
}
```

**📍 Pages où utiliser:**

- `InvoiceDetailsPage` - Afficher le detail d'une facture
- `PosHomePage` - Voir les items d'une facture existante (mode edition)

---

## **Fonction 2: addItem(InvoiceItemModel item)**

**Description:** Ajouter un item à une facture

**Utilisation:**

```dart
ElevatedButton(
  onPressed: () async {
    final item = InvoiceItemModel()
      ..invoiceId = currentInvoiceId
      ..productId = selectedProduct.id
      ..quantity = selectedQuantity
      ..price = selectedProduct.price
      ..total = selectedQuantity * selectedProduct.price;

    await context.read<InvoiceItemProvider>().addItem(item);
  },
  child: const Text('Ajouter au panier'),
)
```

**📍 Pages où utiliser:**

- `PosHomePage` - Ajouter produits au panier
- `InvoiceDetailsPage` - Ajouter un item à une facture existante (si editable)

---

## **Fonction 3: calculateTotal()**

**Description:** Calculer le total de tous les items charges

**Utilisation:**

```dart
Consumer<InvoiceItemProvider>(
  builder: (context, provider, child) {
    final total = provider.calculateTotal();
    return Text('Total: $total FCFA');
  },
)
```

**📍 Pages où utiliser:**

- `PosHomePage` - Afficher le total du panier en temps reel
- `InvoiceDetailsPage` - Verifier le total de la facture

---

## **Fonction 4: clearItems()**

**Description:** Vider la liste des items (apres creation facture)

**Utilisation:**

```dart
ElevatedButton(
  onPressed: () {
    context.read<InvoiceItemProvider>().clearItems();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Panier vide')),
    );
  },
  child: const Text('Vider'),
)
```

**📍 Pages où utiliser:**

- `PosHomePage` - Vider le panier apres validation de la vente
- `PosHomePage` - Bouton "Annuler la vente"

---

# 📦 **4. StockMovementProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final movementProvider = context.watch<StockMovementProvider>();

// PROPRIeTeS
movementProvider.movements      // List<StockMovementModel> - Liste des mouvements
movementProvider.isLoading      // bool - etat de chargement
movementProvider.error          // String? - Message d'erreur
```

---

## **Fonction 1: loadMovements(int productId)**

**Description:** Charger l'historique des mouvements d'un produit

**Utilisation:**

```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    context.read<StockMovementProvider>().loadMovements(widget.productId);
  });
}
```

**📍 Pages où utiliser:**

- `StockHistoryPage` - Afficher l'historique complet des mouvements d'un produit
- `ProductDetailsPage` - Voir les mouvements recents d'un produit

---

## **Fonction 2: addMovement(StockMovementModel movement)**

**Description:** Enregistrer un nouveau mouvement de stock

**Utilisation ENTReE DE STOCK:**

```dart
ElevatedButton(
  onPressed: () async {
    final movement = StockMovementModel()
      ..productId = selectedProductId
      ..type = StockMovementType.entry
      ..quantity = enteredQuantity
      ..user = 'Admin'
      ..date = DateTime.now();

    await context.read<StockMovementProvider>().addMovement(movement);

    // IMPORTANT: Mettre à jour aussi le stock du produit
    await context.read<ProductProvider>().adjustStock(
      selectedProductId,
      enteredQuantity, // Positif pour entree
    );
  },
  child: const Text('Valider Entree'),
)
```

**Utilisation SORTIE DE STOCK:**

```dart
ElevatedButton(
  onPressed: () async {
    final movement = StockMovementModel()
      ..productId = selectedProductId
      ..type = StockMovementType.exit
      ..quantity = exitQuantity
      ..user = 'Admin'
      ..date = DateTime.now();

    await context.read<StockMovementProvider>().addMovement(movement);

    // IMPORTANT: Diminuer le stock
    await context.read<ProductProvider>().adjustStock(
      selectedProductId,
      -exitQuantity, // Negatif pour sortie
    );
  },
  child: const Text('Valider Sortie'),
)
```

**📍 Pages où utiliser:**

- `StockEntryPage` - Enregistrer une reception de marchandise
- `StockExitPage` - Enregistrer une sortie (perte, casse, vol)
- `StockAdjustPage` - Enregistrer un ajustement apres inventaire
- `PosHomePage` - Enregistrer automatiquement la sortie apres vente (facultatif, pour traçabilite complete)

---

## **Fonction 3: clearMovements()**

**Description:** Vider la liste des mouvements charges

**Utilisation:**

```dart
context.read<StockMovementProvider>().clearMovements();
```

**📍 Pages où utiliser:**

- `StockHistoryPage` - Nettoyer avant de charger un autre produit
- Changement de produit selectionne

---

# 💰 **5. ExpenseProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final expenseProvider = context.watch<ExpenseProvider>();

// PROPRIeTeS
expenseProvider.expenses            // List<ExpenseModel> - Liste des depenses
expenseProvider.isLoading           // bool - etat de chargement
expenseProvider.error               // String? - Message d'erreur
expenseProvider.totalExpensesToday  // double - Total depenses du jour
```

---

## **Fonction 1: loadExpensesForToday()**

**Description:** Charger toutes les depenses du jour actuel

**Utilisation:**

```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    context.read<ExpenseProvider>().loadExpensesForToday();
  });
}
```

**📍 Pages où utiliser:**

- `ExpenseListPage` - Liste des depenses du jour
- `HomePage` - Dashboard avec resume des depenses
- `CashPage` - Afficher depenses pour calcul de caisse
- `ReportsPage` - Vue d'ensemble financiere

---

## **Fonction 2: loadExpensesForDate(DateTime date)**

**Description:** Charger les depenses pour une date specifique

**Utilisation:**

```dart
Future<void> _loadForDate(DateTime date) async {
  await context.read<ExpenseProvider>().loadExpensesForDate(date);
}
```

**📍 Pages où utiliser:**

- `ExpenseListPage` - Filtrer par date
- `ReportsPage` - Rapport pour un jour/mois specifique
- `CashHistoryPage` - Voir depenses d'une journee passee

---

## **Fonction 3: addExpense(ExpenseModel expense)**

**Description:** Ajouter une nouvelle depense

**Utilisation:**

```dart
ElevatedButton(
  onPressed: () async {
    final expense = ExpenseModel()
      ..description = _StringSanitizer.sanitize(descriptionController.text.text)!
      ..amount = double.parse(_amountController.text)
      ..date = DateTime.now();

    await context.read<ExpenseProvider>().addExpense(expense);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Depense enregistree')),
      );
      Navigator.pop(context);
    }
  },
  child: const Text('Enregistrer'),
)
```

**📍 Pages où utiliser:**

- `AddExpensePage` - Formulaire d'ajout de depense
- `CashPage` - Ajouter une depense rapide depuis la caisse

---

## **Fonction 4: getTotalForDate(DateTime date)**

**Description:** Obtenir le total des depenses pour une date

**Utilisation:**

```dart
FutureBuilder<double>(
  future: context.read<ExpenseProvider>().getTotalForDate(selectedDate),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      return Text('Total depenses: ${snapshot.data} FCFA');
    }
    return const CircularProgressIndicator();
  },
)
```

**📍 Pages où utiliser:**

- `ReportsPage` - Graphiques et statistiques
- `CashHistoryPage` - Detail d'une journee
- `CloseCashPage` - Calcul du solde de caisse

---

# 🏦 **6. CashRegisterProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final cashProvider = context.watch<CashRegisterProvider>();

// PROPRIeTeS
cashProvider.currentRegister    // CashRegisterModel? - Caisse actuelle
cashProvider.isLoading          // bool - etat de chargement
cashProvider.error              // String? - Message d'erreur
cashProvider.isRegisterOpen     // bool - Caisse ouverte ou fermee
```

---

## **Fonction 1: loadOpenRegister()**

**Description:** Charger la caisse actuellement ouverte

**Utilisation:**

```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    context.read<CashRegisterProvider>().loadOpenRegister();
  });
}
```

**📍 Pages où utiliser:**

- `HomePage` - Verifier si caisse ouverte au demarrage
- `PosHomePage` - Bloquer les ventes si caisse fermee
- `CashPage` - Afficher l'etat de la caisse
- Toutes les pages qui necessitent une caisse ouverte

---

## **Fonction 2: openRegister(double openingBalance)**

**Description:** Ouvrir une nouvelle caisse avec un fond de depart

**Utilisation:**

```dart
ElevatedButton(
  onPressed: () async {
    final balance = double.parse(_balanceController.text);

    await context.read<CashRegisterProvider>().openRegister(balance);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Caisse ouverte !')),
      );
      context.go('/home');
    }
  },
  child: const Text('Ouvrir la caisse'),
)
```

**📍 Pages où utiliser:**

- `OpenCashPage` - Formulaire d'ouverture de caisse
- `HomePage` - Bouton rapide si caisse fermee

---

## **Fonction 3: closeRegister(double closingBalance)**

**Description:** Fermer la caisse avec le solde de fin

**Utilisation:**

```dart
ElevatedButton(
  onPressed: () async {
    final cashProvider = context.read<CashRegisterProvider>();

    if (cashProvider.currentRegister == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune caisse ouverte')),
      );
      return;
    }

    final closingBalance = double.parse(_closingBalanceController.text);

    await cashProvider.closeRegister(closingBalance);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Caisse fermee')),
      );
      context.go('/home');
    }
  },
  child: const Text('Fermer la caisse'),
)
```

**📍 Pages où utiliser:**

- `CloseCashPage` - Formulaire de clôture avec calculs
- `CashPage` - Bouton de fermeture rapide

---

## **Verification si caisse ouverte (isRegisterOpen)**

**Utilisation:**

```dart
final cashProvider = context.watch<CashRegisterProvider>();

if (!cashProvider.isRegisterOpen) {
  return Scaffold(
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text('Caisse fermee'),
          const Text('Veuillez ouvrir la caisse pour continuer'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/cash/open'),
            child: const Text('Ouvrir la caisse'),
          ),
        ],
      ),
    ),
  );
}

// Si caisse ouverte, continuer normalement
return Scaffold(...);
```

**📍 Pages où utiliser:**

- `PosHomePage` - Bloquer vente si caisse fermee
- `HomePage` - Afficher statut caisse
- `CashPage` - etat de la caisse

---

## **Afficher infos caisse actuelle (currentRegister)**

**Utilisation:**

```dart
Consumer<CashRegisterProvider>(
  builder: (context, provider, child) {
    final register = provider.currentRegister;

    if (register == null) {
      return const Text('Aucune caisse ouverte');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ouverture: ${DateFormat('HH:mm').format(register.openTime)}'),
            Text('Fond de depart: ${register.openingBalance} FCFA'),
            Text('Ventes: ${register.totalSales} FCFA'),
            Text('Statut: ${register.status == CashRegisterStatus.open ? "Ouverte" : "Fermee"}'),
          ],
        ),
      ),
    );
  },
)
```

**📍 Pages où utiliser:**

- `CashPage` - Dashboard caisse
- `HomePage` - Widget resume caisse
- `ReportsPage` - Info session en cours

---

# 🎯 **Resume par PAGE - Tous les Providers**

## **HomePage**

```dart
// initState
context.read<InvoiceProvider>().calculateTotalSalesToday();
context.read<ExpenseProvider>().loadExpensesForToday();
context.read<CashRegisterProvider>().loadOpenRegister();
context.read<ProductProvider>().loadProducts();
```

## **PosHomePage**

```dart
// initState
context.read<ProductProvider>().loadProducts();
context.read<CashRegisterProvider>().loadOpenRegister();

// Actions
context.read<ProductProvider>().searchProducts(query);
context.read<InvoiceItemProvider>().addItem(item);
context.read<InvoiceItemProvider>().calculateTotal();
context.read<InvoiceProvider>().createInvoice(invoice);
context.read<ProductProvider>().adjustStock(productId, -quantity);
context.read<StockMovementProvider>().addMovement(movement);
context.read<InvoiceItemProvider>().clearItems();
```

## **ProductListPage**

```dart
// initState
context.read<ProductProvider>().loadProducts();

// Actions
context.read<ProductProvider>().deleteProduct(id);
context.read<ProductProvider>().searchProducts(query);
```

## **AddProductPage**

```dart
// Actions
context.read<ProductProvider>().addProduct(product);
```

## **EditProductPage**

```dart
// initState
context.read<ProductProvider>().getProductById(productId);

// Actions
context.read<ProductProvider>().updateProduct(product);
context.read<ProductProvider>().deleteProduct(productId);
```

## **StockPage**

```dart
// initState
context.read<ProductProvider>().loadProducts();
```

## **StockEntryPage**

```dart
// Actions
context.read<StockMovementProvider>().addMovement(movement); // type: entry
context.read<ProductProvider>().adjustStock(productId, +quantity);
```

## **StockExitPage**

```dart
// Actions
context.read<StockMovementProvider>().addMovement(movement); // type: exit
context.read<ProductProvider>().adjustStock(productId, -quantity);
```

## **StockAdjustPage**

```dart
// Actions
context.read<ProductProvider>().adjustStock(productId, quantity);
context.read<StockMovementProvider>().addMovement(movement);
```

## **StockHistoryPage**

```dart
// initState
context.read<StockMovementProvider>().loadMovements(productId);
```

## **InvoiceListPage**

```dart
// initState
context.read<InvoiceProvider>().loadInvoices();
```

## **InvoiceDetailsPage**

```dart
// initState
context.read<InvoiceProvider>().getInvoiceById(invoiceId);
context.read<InvoiceItemProvider>().loadItems(invoiceId);

// Actions
context.read<InvoiceProvider>().cancelInvoice(invoiceId);
```

## **CashPage**

```dart
// initState
context.read<CashRegisterProvider>().loadOpenRegister();
context.read<InvoiceProvider>().calculateTotalSalesToday();
context.read<ExpenseProvider>().loadExpensesForToday();
```

## **OpenCashPage**

```dart
// Actions
context.read<CashRegisterProvider>().openRegister(openingBalance);
```

## **CloseCashPage**

```dart
// Actions
context.read<CashRegisterProvider>().closeRegister(closingBalance);
```

## **ExpenseListPage**

```dart
// initState
context.read<ExpenseProvider>().loadExpensesForToday();
```

## **AddExpensePage**

```dart
// Actions
context.read<ExpenseProvider>().addExpense(expense);
```

## **ReportsPage / SalesReportPage**

```dart
// initState
context.read<InvoiceProvider>().calculateTotalSalesToday();
context.read<InvoiceProvider>().getTotalForDate(selectedDate);
context.read<ExpenseProvider>().getTotalForDate(selectedDate);
```

---

# 📦 **ProductProvider - Resume où utiliser les fonctions**

## **loadProducts()**

📍 **Pages:** `ProductListPage`, `PosHomePage`, `StockPage`, `HomePage`, `InventoryPage`

## **addProduct(product)**

📍 **Pages:** `AddProductPage`

## **updateProduct(product)**

📍 **Pages:** `EditProductPage`

## **deleteProduct(id)**

📍 **Pages:** `ProductListPage`, `EditProductPage`

## **searchProducts(query)**

📍 **Pages:** `PosHomePage`, `ProductListPage`, `StockEntryPage`, `StockExitPage`, `StockAdjustPage`

## **adjustStock(productId, quantity)**

📍 **Pages:** `StockEntryPage` (+), `StockExitPage` (-), `StockAdjustPage` (+/-), `PosHomePage` (- apres vente), `InventoryPage` (ajustement)

## **getProductById(id)**

📍 **Pages:** `EditProductPage`, `ProductDetailsPage`, `InvoiceDetailsPage`, `StockHistoryPage`

---

Voilà le guide complet ! 🎉 Veux-tu maintenant que je cree **une page complete fonctionnelle** avec tous les providers integres (par exemple le POS complet) ? 🚀

# 📚 **Guide COMPLET d'utilisation des Providers - TOUTES les fonctions**

---

# 📦 **1. ProductProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final productProvider = context.watch<ProductProvider>();

// PROPRIeTeS
productProvider.products          // List<ProductModel> - Liste des produits
productProvider.isLoading        // bool - etat de chargement
productProvider.error            // String? - Message d'erreur
```

---

## **Fonction 1: loadProducts()**

**Description:** Charger tous les produits depuis la base de donnees

```dart
// ❌ NE PAS FAIRE dans build()
context.read<ProductProvider>().loadProducts();

// ✅ FAIRE dans initState
@override
void initState() {
  super.initState();
  Future.microtask(() => context.read<ProductProvider>().loadProducts());
}

// ✅ FAIRE dans un bouton refresh
ElevatedButton(
  onPressed: () => context.read<ProductProvider>().loadProducts(),
  child: const Text('Rafraîchir'),
)
```

**📍 Pages:** `ProductListPage`, `PosHomePage`, `StockPage`, `HomePage`

**Exemple complet:**

```dart
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ProductProvider>().loadProducts());
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    if (productProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (productProvider.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Erreur: ${productProvider.error}'),
              ElevatedButton(
                onPressed: () => context.read<ProductProvider>().loadProducts(),
                child: const Text('Reessayer'),
              ),
            ],
          ),
        ),
      );
    }

    final products = productProvider.products;

    return Scaffold(
      appBar: AppBar(title: const Text('Produits')),
      body: RefreshIndicator(
        onRefresh: () => context.read<ProductProvider>().loadProducts(),
        child: ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text('${product.price} FCFA - Stock: ${product.stock}'),
            );
          },
        ),
      ),
    );
  }
}
```

---

## **Fonction 2: addProduct(ProductModel product)**

**Description:** Ajouter un nouveau produit

```dart
ElevatedButton(
  onPressed: () async {
    try {
      final product = ProductModel()
        ..name = StringSanitizer.sanitize(_nameController.text)!
        ..price = double.parse(_priceController.text)
        ..stock = double.parse(_stockController.text)
        ..barcode = _barcodeController.text
        ..category = _selectedCategory;

      await context.read<ProductProvider>().addProduct(product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit ajoute avec succes'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Retour à la liste
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
  child: const Text('Ajouter'),
)
```

**📍 Pages:** `AddProductPage`

**Exemple complet avec formulaire:**

```dart
class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _barcodeController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final product = ProductModel()
        ..name = StringSanitizer.sanitize(_nameController.text)!.trim()
        ..price = double.parse(_priceController.text)
        ..stock = double.parse(_stockController.text)
        ..barcode = _barcodeController.text.trim()
        ..category = _selectedCategory;

      await context.read<ProductProvider>().addProduct(product);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit ajoute !'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un Produit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom du produit *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer un nom';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Prix *',
                border: OutlineInputBorder(),
                suffixText: 'FCFA',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer un prix';
                }
                if (double.tryParse(value) == null) {
                  return 'Prix invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: 'Stock initial *',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer le stock';
                }
                if (double.tryParse(value) == null) {
                  return 'Stock invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _barcodeController,
              decoration: const InputDecoration(
                labelText: 'Code-barres',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveProduct,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## **Fonction 3: updateProduct(ProductModel product)**

**Description:** Mettre à jour un produit existant

```dart
ElevatedButton(
  onPressed: () async {
    try {
      // Modifier les proprietes du produit
      updatedProduct.name = StringSanitizer.sanitize(_nameController.text)!;
      updatedProduct.price = double.parse(_priceController.text);
      updatedProduct.stock = double.parse(_stockController.text);

      await context.read<ProductProvider>().updateProduct(updatedProduct);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produit modifie')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  },
  child: const Text('Modifier'),
)
```

**📍 Pages:** `EditProductPage`

**Exemple complet:**

```dart
class EditProductPage extends StatefulWidget {
  final int productId;

  const EditProductPage({super.key, required this.productId});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  ProductModel? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final product = await context.read<ProductProvider>().getProductById(widget.productId);

    if (product != null) {
      setState(() {
        _product = product;
        StringSanitizer.sanitize(_nameController.text)! = product.name;
        _priceController.text = product.price.toString();
        _stockController.text = product.stock.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_product == null) return;

    try {
      _product!.name = StringSanitizer.sanitize(_nameController.text)!.trim();
      _product!.price = double.parse(_priceController.text);
      _product!.stock = double.parse(_stockController.text);

      await context.read<ProductProvider>().updateProduct(_product!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produit modifie avec succes')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_product == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Produit non trouve'),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier Produit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nom requis';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Prix',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: 'Stock',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _updateProduct,
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }
}
```

---

## **Fonction 4: deleteProduct(int id)**

**Description:** Supprimer un produit

```dart
IconButton(
  icon: const Icon(Icons.delete, color: Colors.red),
  onPressed: () async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce produit ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await context.read<ProductProvider>().deleteProduct(productId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produit supprime'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  },
)
```

**📍 Pages:** `ProductListPage`, `EditProductPage`

**Exemple dans une liste:**

```dart
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];
    return ListTile(
      title: Text(product.name),
      subtitle: Text('${product.price} FCFA'),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _confirmDelete(context, product.id),
      ),
    );
  },
)

Future<void> _confirmDelete(BuildContext context, int productId) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Supprimer ?'),
      content: const Text('Cette action est irreversible.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    await context.read<ProductProvider>().deleteProduct(productId);
  }
}
```

---

## **Fonction 5: searchProducts(String query)**

**Description:** Rechercher des produits par nom

```dart
TextField(
  decoration: const InputDecoration(
    labelText: 'Rechercher...',
    prefixIcon: Icon(Icons.search),
  ),
  onChanged: (query) async {
    if (query.isEmpty) {
      setState(() {
        searchResults = [];
      });
      return;
    }

    final results = await context.read<ProductProvider>().searchProducts(query);
    setState(() {
      searchResults = results;
    });
  },
)
```

**📍 Pages:** `PosHomePage`, `ProductListPage`

**Exemple complet avec recherche:**

```dart
class ProductSearchDelegate extends SearchDelegate<ProductModel?> {
  final ProductProvider productProvider;

  ProductSearchDelegate(this.productProvider);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<List<ProductModel>>(
      future: productProvider.searchProducts(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }

        final products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const Center(child: Text('Aucun produit trouve'));
        }

        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text('${product.price} FCFA'),
              trailing: Text('Stock: ${product.stock}'),
              onTap: () => close(context, product),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('Commencez à taper pour rechercher'));
    }
    return buildResults(context);
  }
}

// Utilisation dans une page
IconButton(
  icon: const Icon(Icons.search),
  onPressed: () async {
    final product = await showSearch<ProductModel?>(
      context: context,
      delegate: ProductSearchDelegate(context.read<ProductProvider>()),
    );

    if (product != null) {
      // Faire quelque chose avec le produit selectionne
      debugPrint('Produit selectionne: ${product.name}');
    }
  },
)
```

---

## **Fonction 6: adjustStock(int productId, double quantity)**

**Description:** Ajuster la quantite en stock (+ ou -)

```dart
// Augmenter le stock (+50)
ElevatedButton(
  onPressed: () async {
    await context.read<ProductProvider>().adjustStock(
      productId: product.id,
      quantity: 50,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Stock augmente de 50')),
    );
  },
  child: const Text('+50'),
)

// Diminuer le stock (-10)
ElevatedButton(
  onPressed: () async {
    await context.read<ProductProvider>().adjustStock(
      productId: product.id,
      quantity: -10,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Stock diminue de 10')),
    );
  },
  child: const Text('-10'),
)
```

**📍 Pages:** `StockAdjustPage`, `PosHomePage` (apres vente), `StockEntryPage`, `StockExitPage`

**Exemple complet - Ajustement de stock:**

```dart
class StockAdjustPage extends StatefulWidget {
  const StockAdjustPage({super.key});

  @override
  State<StockAdjustPage> createState() => _StockAdjustPageState();
}

class _StockAdjustPageState extends State<StockAdjustPage> {
  final _quantityController = TextEditingController();
  ProductModel? _selectedProduct;
  bool _isAdding = true; // true = ajouter, false = retirer

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _adjustStock() async {
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selectionnez un produit')),
      );
      return;
    }

    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantite invalide')),
      );
      return;
    }

    try {
      // Quantite positive si ajout, negative si retrait
      final adjustedQuantity = _isAdding ? quantity : -quantity;

      await context.read<ProductProvider>().adjustStock(
        _selectedProduct!.id,
        adjustedQuantity,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isAdding
                ? 'Stock augmente de $quantity'
                : 'Stock diminue de $quantity'
            ),
            backgroundColor: Colors.green,
          ),
        );

        _quantityController.clear();
        setState(() => _selectedProduct = null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustement Stock')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Selection du produit
            ListTile(
              title: Text(
                _selectedProduct?.name ?? 'Selectionner un produit',
              ),
              subtitle: _selectedProduct != null
                  ? Text('Stock actuel: ${_selectedProduct!.stock}')
                  : null,
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: () async {
                final product = await showSearch<ProductModel?>(
                  context: context,
                  delegate: ProductSearchDelegate(
                    context.read<ProductProvider>(),
                  ),
                );
                if (product != null) {
                  setState(() => _selectedProduct = product);
                }
              },
            ),

            const SizedBox(height: 16),

            // Type d'ajustement
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Ajouter'),
                  icon: Icon(Icons.add, color: Colors.green),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Retirer'),
                  icon: Icon(Icons.remove, color: Colors.red),
                ),
              ],
              selected: {_isAdding},
              onSelectionChanged: (Set<bool> newSelection) {
                setState(() => _isAdding = newSelection.first);
              },
            ),

            const SizedBox(height: 16),

            // Quantite
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantite',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 24),

            // Bouton valider
            ElevatedButton(
              onPressed: _adjustStock,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isAdding ? Colors.green : Colors.red,
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(
                _isAdding ? 'Ajouter au stock' : 'Retirer du stock',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## **Fonction 7: getProductById(int id)**

**Description:** Recuperer un produit specifique par son ID

```dart
Future<void> _loadProduct() async {
  final product = await context.read<ProductProvider>().getProductById(widget.productId);

  if (product != null) {
    setState(() {
      _product = product;
      StringSanitizer.sanitize(_nameController.text)! = product.name;
      _priceController.text = product.price.toString();
    });
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Produit non trouve')),
    );
    Navigator.pop(context);
  }
}
```

**📍 Pages:** `EditProductPage`, `InvoiceDetailsPage`, `StockHistoryPage`

**Exemple complet:**

```dart
class ProductDetailsPage extends StatefulWidget {
  final int productId;

  const ProductDetailsPage({super.key, required this.productId});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  ProductModel? _product;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final product = await context.read<ProductProvider>().getProductById(widget.productId);

    setState(() {
      _product = product;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Produit')),
        body: const Center(child: Text('Produit non trouve')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_product!.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nom: ${_product!.name}', style: const TextStyle(fontSize: 20)),
            Text('Prix: ${_product!.price} FCFA', style: const TextStyle(fontSize: 18)),
            Text('Stock: ${_product!.stock}', style: const TextStyle(fontSize: 18)),
            Text('Code-barres: ${_product!.barcode}'),
            Text('Categorie: ${_product!.category}'),
          ],
        ),
      ),
    );
  }
}
```

---

# 📄 **2. InvoiceProvider - Guide Complet**

## **Toutes les proprietes disponibles**

```dart
final invoiceProvider = context.watch<InvoiceProvider>();

// PROPRIeTeS
invoiceProvider.invoices           // List<InvoiceModel> - Liste des factures
invoiceProvider.isLoading          // bool - etat de chargement
invoiceProvider.error              // String? - Message d'erreur
invoiceProvider.totalSalesToday    // double - Total ventes du jour
```

---

## **Fonction 1: loadInvoices()**

**Description:** Charger toutes les factures

```dart
@override
void initState() {
  super.initState();
  Future.microtask(() => context.read<InvoiceProvider>().loadInvoices());
}
```

**📍 Pages:** `InvoiceListPage`, `HomePage`, `ReportsPage`, `CashPage`

**Exemple complet:**

```dart
class InvoiceListPage extends StatefulWidget {
  const InvoiceListPage({super.key});

  @override
  State<InvoiceListPage> createState() => _InvoiceListPageState();
}

class _InvoiceListPageState extends State<InvoiceListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<InvoiceProvider>().loadInvoices());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Factures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {

            },
          ),
        ],
      ),
      body: Consumer<InvoiceProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Erreur: ${provider.error}'),
                  ElevatedButton(
                    onPressed: () => provider.loadInvoices(),
                    child: const Text('Reessayer'),
                  ),
                ],
              ),
            );
          }

          final invoices = provider.invoices;

          if (invoices.isEmpty) {
            return const Center(child: Text('Aucune facture'));
          }

          return ListView.builder(
            itemCount: invoices.length,
            itemBuilder: (context, index) {
              final invoice = invoices[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: invoice.isCancelled ? Colors.red : Colors.green,
                    child: Icon(
                      invoice.isCancelled ? Icons.cancel : Icons.receipt,
                      color: Colors.white,
                    ),
                  ),
                  title: Text('Facture ${invoice.invoiceNumber}'),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(invoice.createdAt),
),
trailing: Column(
mainAxisAlignment: MainAxisAlignment.center,
crossAxisAlignment: CrossAxisAlignment.end,
children: [
Text(
'${invoice.total} FCFA',
style: const TextStyle(
fontWeight: FontWeight.bold,
fontSize: 16,
),
),
if (invoice.isCancelled)
const Text(
'Annulee',
style: TextStyle(color: Colors.red, fontSize: 12),
),
],
),
onTap: () => context.push('/invoices/details/${invoice.id}'),
),
);
},
);
},
),
);
}
}
```
