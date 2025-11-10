import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'product.dart';

void main() => runApp(MaterialApp(home: ProductInventory()));

class ProductInventory extends StatefulWidget {
  const ProductInventory({super.key});

  @override
  _ProductInventoryState createState() => _ProductInventoryState();
}

class _ProductInventoryState extends State<ProductInventory> {
  final nameController = TextEditingController();
  final qtyController = TextEditingController();
  final priceController = TextEditingController();
  List<Product> productList = [];

  @override
  void initState() {
    super.initState();
    refreshProducts();
  }

  refreshProducts() async {
    productList = await DBHelper.instance.getProducts();
    setState(() {});
  }

  saveProduct() async {
    final product = Product(
      name: nameController.text,
      quantity: int.parse(qtyController.text),
      price: double.parse(priceController.text),
    );
    await DBHelper.instance.insertProduct(product);
    nameController.clear();
    qtyController.clear();
    priceController.clear();
    refreshProducts();
  }

  double get totalStockValue {
    return productList.fold(0, (sum, p) => sum + (p.quantity * p.price));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Product Inventory Tracker"), backgroundColor: Colors.deepPurple),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: "Product Name")),
            TextField(controller: qtyController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Quantity")),
            TextField(controller: priceController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: "Price")),
            SizedBox(height: 10),
            ElevatedButton(onPressed: saveProduct, child: Text("Save Product")),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: productList.length,
                itemBuilder: (context, index) {
                  final p = productList[index];
                  return ListTile(
                    title: Text(p.name),
                    subtitle: Text("Qty: ${p.quantity}, Price: ₹${p.price}"),
                    trailing: p.quantity < 5
                        ? Text("Low Stock!", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))
                        : null,
                  );
                },
              ),
            ),
            Text("Total Stock Value: ₹${totalStockValue.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
  }
}
