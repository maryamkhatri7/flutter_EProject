
import 'package:flutter/material.dart';
import '../checkout/checkout_screen.dart';
import '../home.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {

  final Color green = const Color(0xFF78945B);
  final Color darkGreen = const Color(0xFF344A2C);
  final Color cream = const Color(0xFFF3F5EA);

  List<Map<String, dynamic>> cart = [
    {
      "id": 1,
      "name": "Soft Cotton Baby Set",
      "price": 1800.0,
      "quantity": 1,
      "icon": Icons.checkroom,
      "color": const Color(0xFFE8EAD9),
    },
    {
      "id": 2,
      "name": "Cute Teddy Bear",
      "price": 1200.0,
      "quantity": 2,
      "icon": Icons.toys,
      "color": const Color(0xFFF1E4D8),
    },
    {
      "id": 3,
      "name": "Baby Feeding Bottle",
      "price": 950.0,
      "quantity": 1,
      "icon": Icons.baby_changing_station,
      "color": const Color(0xFFE1EBE9),
    },
  ];

  double getSubtotal() {
    double total = 0;

    for (int i = 0; i < cart.length; i++) {
      total += cart[i]["price"] * cart[i]["quantity"];
    }

    return total;
  }

  double getDelivery() {
    return cart.isEmpty ? 0 : 150;
  }

  double getTotal() {
    return getSubtotal() + getDelivery();
  }

  String formatPrice(double price) {
    return price.toStringAsFixed(0);
  }

  void goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const Home(),
      ),
      (route) => false,
    );
  }

  void changeQuantity(int index, int amount) {
    setState(() {
      cart[index]["quantity"] += amount;

      if (cart[index]["quantity"] <= 0) {
        cart.removeAt(index);
      }
    });
  }

  void removeProduct(int index) {
    setState(() {
      cart.removeAt(index);
    });
  }

  void openCheckout() {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Your cart is empty"),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cart: cart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        goHome();
        return false;
      },

      child: Scaffold(
        backgroundColor: cream,

        appBar: AppBar(
          backgroundColor: darkGreen,
          elevation: 0,
          centerTitle: false,
          toolbarHeight: 72,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 19),
            onPressed: goHome,
          ),
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_basket_outlined, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("YOUR CART", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  SizedBox(height: 3),
                  Text("Little essentials, ready to go", style: TextStyle(color: Color(0xFFDCE8CF), fontSize: 11)),
                ],
              ),
            ],
          ),
        ),

        body: SafeArea(
          child: Column(
            children: [

              Expanded(
                child: cart.isEmpty

                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 65,
                              color: green,
                            ),

                            const SizedBox(height: 15),

                            Text(
                              "Your cart is empty",
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              "Add something special for your little one.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )

                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          16, 5, 16, 10,
                        ),

                        itemCount: cart.length,

                        itemBuilder: (context, index) {
                          var item = cart[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(10),

                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: const Color(0xFFEAEDE3),
                              ),
                            ),

                            child: Row(
                              children: [

                                Container(
                                  width: 68,
                                  height: 72,

                                  decoration: BoxDecoration(
                                    color: item["color"],
                                    borderRadius: BorderRadius.circular(10),
                                  ),

                                  child: Icon(
                                    item["icon"],
                                    size: 34,
                                    color: darkGreen,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [

                                      Text(
                                        item["name"],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,

                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: darkGreen,
                                        ),
                                      ),

                                      const SizedBox(height: 7),

                                      Text(
                                        "QTY: ${item["quantity"]}",
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 11,
                                        ),
                                      ),

                                      const SizedBox(height: 7),

                                      Row(
                                        children: [

                                          InkWell(
                                            onTap: () {
                                              changeQuantity(index, -1);
                                            },
                                            child: Icon(
                                              Icons.remove_circle_outline,
                                              color: green,
                                              size: 19,
                                            ),
                                          ),

                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                            ),
                                            child: Text(
                                              "${item["quantity"]}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),

                                          InkWell(
                                            onTap: () {
                                              changeQuantity(index, 1);
                                            },
                                            child: Icon(
                                              Icons.add_circle_outline,
                                              color: green,
                                              size: 19,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [

                                    IconButton(
                                      onPressed: () {
                                        removeProduct(index);
                                      },
                                      icon: const Icon(
                                        Icons.close,
                                        size: 17,
                                        color: Colors.redAccent,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),

                                    const SizedBox(height: 13),

                                    Text(
                                      "Rs. ${formatPrice(item["price"] * item["quantity"])}",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: darkGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 18),

                decoration: BoxDecoration(
                  color: const Color(0xFFFAFCF6),
                  border: Border.all(color: const Color(0xFFE1E9D8)),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "ORDER SUMMARY",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                        color: darkGreen,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Subtotal",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          "Rs. ${formatPrice(getSubtotal())}",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Shipping Fee",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          "Rs. ${formatPrice(getDelivery())}",
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 11),
                      child: Divider(height: 1),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "TOTAL",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                        Text(
                          "Rs. ${formatPrice(getTotal())}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: darkGreen,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: ElevatedButton(
                        onPressed: openCheckout,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),

                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "PROCEED TO CHECKOUT",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(width: 9),
                            Icon(Icons.arrow_forward, size: 17),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
