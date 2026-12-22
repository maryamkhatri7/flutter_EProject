
import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedCategory = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  
Future<void> addProduct() async {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();

  final categoriesStream = _service.streamCategories();

  String? selectedCategory;
  bool isSaving = false;
  List<String> availableCategories = [];

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Add New Product'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      prefixIcon: Icon(Icons.shopping_bag),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price (Rs.)',
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Stock Quantity',
                      prefixIcon: Icon(Icons.inventory),
                    ),
                  ),

                  const SizedBox(height: 12),

                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: categoriesStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Text(
                          'Could not load categories.',
                          style: TextStyle(color: Colors.red),
                        );
                      }

                      if (snapshot.connectionState ==
                              ConnectionState.waiting &&
                          !snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      availableCategories =
                          (snapshot.data ?? [])
                              .where((item) => item['active'] != false)
                              .map((item) =>
                                  item['name']?.toString() ?? '')
                              .where((name) => name.isNotEmpty)
                              .toList();

                      final currentCategory =
                          availableCategories.contains(selectedCategory)
                              ? selectedCategory
                              : availableCategories.isNotEmpty
                                  ? availableCategories.first
                                  : null;

                      if (availableCategories.isEmpty) {
                        return const Text(
                          'Please create a category first.',
                          style: TextStyle(color: Colors.orange),
                        );
                      }

                      return DropdownButtonFormField<String>(
                        initialValue: currentCategory,
                        decoration: const InputDecoration(
                          labelText: 'Select Category',
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: availableCategories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: isSaving
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),

              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        final price =
                            double.tryParse(priceController.text);
                        final stock =
                            int.tryParse(stockController.text);

                        final category = selectedCategory ??
                            (availableCategories.isNotEmpty
                                ? availableCategories.first
                                : null);

                        if (name.isEmpty ||
                            price == null ||
                            price <= 0 ||
                            stock == null ||
                            stock < 0 ||
                            category == null) {
                          ScaffoldMessenger.of(dialogContext)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Please enter valid product details and select a category.',
                              ),
                            ),
                          );
                          return;
                        }

                        setDialogState(() {
                          isSaving = true;
                        });

                        try {
                          await _service.addProduct(
                            name: name,
                            category: category,
                            price: price,
                            stock: stock,
                          );

                          if (!mounted || !dialogContext.mounted) {
                            return;
                          }

                          Navigator.pop(dialogContext);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Product saved successfully!',
                              ),
                            ),
                          );
                        } catch (error) {
                          if (!dialogContext.mounted) return;

                          setDialogState(() {
                            isSaving = false;
                          });

                          ScaffoldMessenger.of(dialogContext)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                'Error: $error',
                              ),
                            ),
                          );
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save Product'),
              ),
            ],
          );
        },
      );
    },
  );

  nameController.dispose();
  priceController.dispose();
  stockController.dispose();
}


  Future<void> deleteProduct(Map<String, dynamic> product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product?'),
          content: Text(
            'Are you sure you want to delete ${product['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _service.deleteProduct(product['id'] as String);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted from Firebase.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete product: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addProduct,
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.streamProducts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 55,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load inventory',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final products = snapshot.data ?? [];

          final filteredProducts = products.where((product) {
            final name = (product['name'] ?? '')
                .toString()
                .toLowerCase();

            final matchesSearch =
                name.contains(searchQuery.toLowerCase());

            final matchesCategory = selectedCategory == 'All' ||
                product['category'] == selectedCategory;

            return matchesSearch && matchesCategory;
          }).toList();

          final totalStock = products.fold<int>(
            0,
            (sum, product) =>
                sum + ((product['stock'] as num?)?.toInt() ?? 0),
          );

          final lowStock = products.where((product) {
            final stock = (product['stock'] as num?)?.toInt() ?? 0;
            return stock > 0 && stock <= 10;
          }).length;

          final outOfStock = products.where((product) {
            return ((product['stock'] as num?)?.toInt() ?? 0) == 0;
          }).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Inventory Overview',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _statCard(
                    'Products',
                    products.length.toString(),
                    Icons.inventory_2,
                    Colors.purple,
                  ),
                  _statCard(
                    'Total Stock',
                    totalStock.toString(),
                    Icons.warehouse,
                    Colors.blue,
                  ),
                  _statCard(
                    'Low Stock',
                    lowStock.toString(),
                    Icons.warning_amber,
                    Colors.orange,
                  ),
                  _statCard(
                    'Out of Stock',
                    outOfStock.toString(),
                    Icons.remove_shopping_cart,
                    Colors.red,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'Product Inventory',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                      setState(() {
                        searchQuery = '';
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              
StreamBuilder<List<Map<String, dynamic>>>(
  stream: _service.streamCategories(),
  builder: (context, categorySnapshot) {
    if (categorySnapshot.hasError) {
      return const Text(
        'Could not load categories.',
        style: TextStyle(color: Colors.red),
      );
    }

    if (categorySnapshot.connectionState ==
            ConnectionState.waiting &&
        !categorySnapshot.hasData) {
      return const LinearProgressIndicator();
    }

    final categoryNames = (categorySnapshot.data ?? [])
        .where((item) => item['active'] != false)
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    final options = ['All', ...categoryNames];

    final currentSelection =
        options.contains(selectedCategory)
            ? selectedCategory
            : 'All';

    return DropdownButtonFormField<String>(
      key: ValueKey(currentSelection),
      initialValue: currentSelection,
      decoration: const InputDecoration(
        labelText: 'Filter by Category',
        prefixIcon: Icon(Icons.filter_list),
      ),
      items: options.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            selectedCategory = value;
          });
        }
      },
    );
  },
),


              const SizedBox(height: 16),

              if (filteredProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text('No products found in Firestore.'),
                  ),
                ),

              ...filteredProducts.map((product) {
                final stock =
                    (product['stock'] as num?)?.toInt() ?? 0;
                final price =
                    (product['price'] as num?)?.toDouble() ?? 0;

                final stockColor = stock == 0
                    ? Colors.red
                    : stock <= 10
                        ? Colors.orange
                        : Colors.green;

                final stockStatus = stock == 0
                    ? 'Out of Stock'
                    : stock <= 10
                        ? 'Low Stock'
                        : 'In Stock';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFFEDE7F6),
                              child: Icon(
                                Icons.child_care,
                                color: Color(0xFF6750A4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name']?.toString() ?? 'Unnamed',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    product['category']?.toString() ??
                                        'General',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => deleteProduct(product),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Rs. ${price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6750A4),
                              ),
                            ),
                            Text('Stock: $stock'),
                            Chip(
                              label: Text(
                                stockStatus,
                                style: TextStyle(
                                  color: stockColor,
                                  fontSize: 11,
                                ),
                              ),
                              backgroundColor:
                                  stockColor.withValues(alpha: 0.12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 75),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      width: 155,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
