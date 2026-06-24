Voici une **documentation claire, courte et professionnelle** expliquant **comment utiliser chaque fonction des services CRUD** que je t’ai fournis.

Tu peux mettre ce document dans :
📁 `docs/isar_crud_usage.md`
ou dans ton Notion / GitHub.

---c

# 📚 **DOCUMENTATION D’UTILISATION — ISAR CRUD SERVICES**

Tous les services utilisent :

dart
final isar = IsarService.instance;

Il faut d’abord ouvrir la base dans `main.dart` :

dart
await IsarService.openIsar();

# 🟦 1. PRODUCT SERVICE

📁 `product_service.dart`
Permet de gerer le catalogue produits.

dart
final productService = ProductService();

## ✅ **createProduct(ProductModel product)**

Ajoute un nouveau produit dans la base.

dart
await productService.createProduct(
ProductModel()
..name = "Clou 2cm"
..price = 50
..buyingPrice = 30
..category = "Quincaillerie"
..stock = 100
..minStockLevel = 10
..unitOfMeasure = "pcs",
);

## ✅ **getAllProducts()**

Retourne tous les produits enregistres.

dart
final list = await productService.getAllProducts();

## ✅ **getProductById(int id)**

Retourne un produit specifique ou `null`.

dart
final product = await productService.getProductById(1);

## ✅ **searchProducts(String query)**

Recherche par nom.

dart
final result = await productService.searchProducts("clou");

## ✅ **updateProduct(ProductModel product)**

Met à jour un produit (mets updatedAt automatiquement).

dart
final updated = product.copyWith(price: 80);
await productService.updateProduct(updated);

## ✅ **deleteProduct(int id)**

Supprime un produit.

dart
await productService.deleteProduct(3);

## ✅ **adjustStock(int productId, double quantity)**

Modifie le stock (+ entree, - sortie).

dart
await productService.adjustStock(1, -5); // vente de 5 unites
await productService.adjustStock(1, +50); // approvisionnement

# 🟩 2. INVOICE SERVICE

📁 `invoice_service.dart`
Gere les factures.

dart
final invoiceService = InvoiceService();

## ✅ **createInvoice(InvoiceModel invoice)**

Cree une facture.

dart
final id = await invoiceService.createInvoice(
InvoiceModel()
..invoiceNumber = "FAC-2025-001"
..total = 12000
);

## ✅ **getAllInvoices()**

dart
final invoices = await invoiceService.getAllInvoices();

## ✅ **getInvoice(int id)**

dart
final invoice = await invoiceService.getInvoice(1);

## ✅ **cancelInvoice(int id)**

Annule une facture.

dart
await invoiceService.cancelInvoice(1);

## ✅ **getTotalForDay(DateTime date)**

Calcule le chiffre d'affaires du jour.

dart
final revenue = await invoiceService.getTotalForDay(DateTime.now());

# 🟨 3. INVOICE ITEM SERVICE

📁 `invoice_item_service.dart`
Gere les articles d’une facture.

dart
final itemService = InvoiceItemService();

## ✅ **addItem(InvoiceItemModel item)**

dart
await itemService.addItem(
InvoiceItemModel()
..invoiceId = 1
..productId = 2
..price = 500
..quantity = 3
..total = 1500
);

## ✅ **getItems(int invoiceId)**

dart
final items = await itemService.getItems(1);

# 🟥 4. STOCK MOVEMENT SERVICE

📁 `stock_movement_service.dart`
Historique du stock.

dart
final mvService = StockMovementService();

## ✅ **addMovement(StockMovementModel mv)**

dart
await mvService.addMovement(
StockMovementModel()
..productId = 1
..type = StockMovementType.exit
..quantity = 10
..user = "admin"
);

## ✅ **getMovements(int productId)**

dart
final history = await mvService.getMovements(1);

# 🟧 5. EXPENSE SERVICE

📁 `expense_service.dart`
Gestion des depenses.

dart
final expenseService = ExpenseService();

## ✅ **addExpense(ExpenseModel ex)**

dart
await expenseService.addExpense(
ExpenseModel()
..label = "Transport"
..amount = 3000
..category = "Logistique"
);

## ✅ **getExpensesForDay(DateTime date)**

dart
final expenses = await expenseService.getExpensesForDay(DateTime.now());

## ✅ **getTotalExpenses(DateTime date)**

dart
final total = await expenseService.getTotalExpenses(DateTime.now());

# 🟫 6. CASH REGISTER SERVICE

📁 `cash_register_service.dart`
Gestion de caisse.

dart
final cashService = CashRegisterService();

## ✅ **openRegister(double openingBalance)**

dart
final id = await cashService.openRegister(20000);

## ✅ **closeRegister(int id, double closingBalance)**

dart
await cashService.closeRegister(id, 35000);

## ✅ **getOpenRegister()**

dart
final reg = await cashService.getOpenRegister();
if (reg != null) debugPrint("Caisse ouverte : ${reg.openingBalance}");

# 🎉 DOCUMENTATION TERMINeE

Tu as maintenant une **doc complete et simple** pour chaque fonction CRUD.

Si tu veux, je peux aussi te generer :

### ✅ Version PDF

### ✅ Version markdown prête à coller dans GitHub

### ✅ Exemple complet de workflow (vente → facture → stock → mouvement → caisse)

### ✅ un "cheat sheet" pour developpeur

Tu veux laquelle ?
