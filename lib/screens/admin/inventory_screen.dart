
import 'package:flutter/material.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final List<Map<String, dynamic>> products = [
    {
      'name': 'Baby Stroller',
      'category': 'Baby Gear',
      'price': 25000.0,
      'stock': 25,
    },
    {
      'name': 'Baby Feeding Bottle',
      'category': 'Feeding',
      'price': 1500.0,
      'stock': 8,
    },
    {
      'name': 'Baby Clothing Set',
      'category': 'Clothing',
      'price': 3500.0,
      'stock': 40,
    },
    {
      'name': 'Baby Walker',
      'category': 'Baby Gear',
      'price': 12000.0,
      'stock': 0,
    },
    {
      'name': 'Baby Diaper Pack',
      'category': 'Baby Care',
      'price': 2200.0,
      'stock': 15,
    },
  ];

  String searchQuery = '';
  String selectedCategory = 'All';

  List<String> categories = [
    'All',
    'Baby Gear',
    'Feeding',
    'Clothing',
    'Baby Care',
  ];

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((product) {
      final matchesSearch = product['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      final matchesCategory = selectedCategory == 'All' ||
          product['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  int get totalStock {
    return products.fold(
      0,
      (sum, product) => sum + (product['stock'] as int),
    );
  }

  int get lowStock {
    return products.where((p) {
      final stock = p['stock'] as int;
      return stock > 0 && stock <= 10;
    }).length;
  }

  int get outOfStock {
    return products.where((p) => p['stock'] == 0).length;
  }

  void addProduct() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();

    String category = 'Baby Gear';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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

                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: categories
                          .where((c) => c != 'All')
                          .map((c) {
                        return DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            category = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text);
                    final stock = int.tryParse(stockController.text);

                    if (name.isEmpty ||
                        price == null ||
                        price <= 0 ||
                        stock == null ||
                        stock < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter valid product details.'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      products.add({
                        'name': name,
                        'category': category,
                        'price': price,
                        'stock': stock,
                      });
                    });

                    Navigator.pop(dialogContext);
                    nameController.dispose();
                    priceController.dispose();
                    stockController.dispose();
                  },
                  child: const Text('Add Product'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      priceController.dispose();
      stockController.dispose();
    });
  }

  void deleteProduct(int index) {
    final product = filteredProducts[index];
    final originalIndex = products.indexOf(product);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product?'),
          content: Text(
            'Are you sure you want to delete ${product['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                setState(() {
                  products.removeAt(originalIndex);
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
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

      body: ListView(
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
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Filter by Category',
              prefixIcon: Icon(Icons.filter_list),
            ),
            items: categories.map((category) {
              return DropdownMenuItem(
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
          ),

          const SizedBox(height: 16),

          if (filteredProducts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text('No products found.'),
              ),
            ),

          ...filteredProducts.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            final stock = product['stock'] as int;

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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                product['category'],
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),

                        IconButton(
                          onPressed: () => deleteProduct(index),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          tooltip: 'Delete Product',
                        ),
                      ],
                    ),

                    const Divider(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs. ${product['price']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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
        ],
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
