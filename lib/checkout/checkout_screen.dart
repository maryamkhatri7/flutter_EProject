
import 'package:flutter/material.dart';
import '../cart/cart_screen.dart';
import '../home.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CheckoutScreen({
    super.key,
    required this.cart,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {

  final Color green = const Color(0xFF78945B);
  final Color darkGreen = Color(0xFF3e563b);
  final Color cream = const Color(0xFFF3F5EA);

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = "Cash on Delivery";
  final couponController = TextEditingController();
  bool couponApplied = false;
  String couponMessage = "";

  double getDiscount() {
    return couponApplied ? getSubtotal() * 0.10 : 0;
  }

  double getSubtotal() {
    double total = 0;

    for (int i = 0; i < widget.cart.length; i++) {
      total += widget.cart[i]["price"] * widget.cart[i]["quantity"];
    }

    return total;
  }

  double getShipping() {
    return widget.cart.isEmpty ? 0 : 150;
  }

  double getTotal() {
    return getSubtotal() + getShipping() - getDiscount();
  }

  String price(double value) {
    return value.toStringAsFixed(0);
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
    void goCart() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const CartScreen(),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    couponController.dispose();
    super.dispose();
  }

  void placeOrder() {

    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all delivery details."),
        ),
      );

      return;
    }

    final String orderId = "BSH${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}";

    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0xFFE5EBD9),

                child: Icon(
                  Icons.check,
                  color: darkGreen,
                  size: 35,
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Order Placed!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Thank you for shopping with BabyShopHub. Your order has been placed successfully.",
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      "ORDER ID: $orderId",
                      style: TextStyle(
                        color: darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text("Total: Rs. ${price(getTotal())}"),
                    Text("Payment: $paymentMethod"),
                    Text("Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                  ),

                  onPressed: () {
                    Navigator.pop(dialogContext);
                    goHome();
                  },

                  child: const Text("CONTINUE"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void applyCoupon() {
    String code = couponController.text.trim().toUpperCase();

    setState(() {
      if (code == "BABY10") {
        couponApplied = true;
        couponMessage = "10% discount applied!";
      } else {
        couponApplied = false;
        couponMessage = "Invalid coupon code. Try BABY10.";
      }
    });
  }

  Widget couponSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Have a coupon?",
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: couponController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: "Enter code (e.g. BABY10)",
                  filled: true,
                  fillColor: cream,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: applyCoupon,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text("APPLY"),
              ),
            ),
          ],
        ),
        if (couponMessage.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            couponMessage,
            style: TextStyle(
              color: couponApplied ? darkGreen : Colors.redAccent,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget inputField(
    String title,
    String hint,
    TextEditingController controller,
    IconData icon,
  ) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 8),

        TextField(
          controller: controller,

          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: green,
              size: 20,
            ),
            filled: true,
            fillColor: cream,
            contentPadding: const EdgeInsets.all(15),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget sectionTitle(String title, IconData icon) {

    return Row(
      children: [

        Icon(icon, color: green, size: 21),

        const SizedBox(width: 9),

        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),
      ],
    );
  }

  Widget checkoutDetails() {

    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEAEDE3),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          sectionTitle(
            "Delivery Information",
            Icons.location_on_outlined,
          ),

          const SizedBox(height: 22),

          inputField(
            "Full Name",
            "Enter your full name",
            nameController,
            Icons.person_outline,
          ),

          const SizedBox(height: 17),

          inputField(
            "Phone Number",
            "Enter your phone number",
            phoneController,
            Icons.phone_outlined,
          ),

          const SizedBox(height: 17),

          inputField(
            "City",
            "Enter your city",
            cityController,
            Icons.location_city_outlined,
          ),

          const SizedBox(height: 17),

          inputField(
            "Complete Address",
            "House number, street and area",
            addressController,
            Icons.home_outlined,
          ),

          const SizedBox(height: 28),

          const Divider(),

          const SizedBox(height: 20),

          sectionTitle(
            "Payment Method",
            Icons.payment_outlined,
          ),

          const SizedBox(height: 15),

          paymentOption(
            "Cash on Delivery",
            "Pay when your order arrives",
            Icons.payments_outlined,
          ),

          const SizedBox(height: 10),

          paymentOption(
            "Online Payment",
            "Pre-payment option",
            Icons.credit_card_outlined,
          ),

          const SizedBox(height: 15),

        ],
      ),
    );
  }

  Widget paymentOption(
    String title,
    String subtitle,
    IconData icon,
  ) {

    bool selected = paymentMethod == title;

    return InkWell(
      onTap: () {
        setState(() {
          paymentMethod = title;
        });
      },

      child: Container(
        padding: const EdgeInsets.all(13),

        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFF0F3E9)
              : Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: selected ? green : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
        ),

        child: Row(
          children: [

            Icon(icon, color: darkGreen, size: 23),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? green : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget orderSummary() {

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFEAEDE3),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          sectionTitle(
            "Order Summary",
            Icons.shopping_bag_outlined,
          ),

          const SizedBox(height: 20),

          for (int i = 0; i < widget.cart.length; i++)

            Padding(
              padding: const EdgeInsets.only(bottom: 14),

              child: Row(
                children: [

                  Container(
                    width: 58,
                    height: 58,

                    decoration: BoxDecoration(
                      color: widget.cart[i]["color"],
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Icon(
                      widget.cart[i]["icon"],
                      color: darkGreen,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 11),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          widget.cart[i]["name"],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: darkGreen,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "QTY: ${widget.cart[i]["quantity"]}",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    "Rs. ${price(widget.cart[i]["price"] * widget.cart[i]["quantity"])}",

                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 4),

          couponSection(),

          const Divider(height: 25),

          summaryRow("Subtotal", getSubtotal()),

          const SizedBox(height: 12),

          summaryRow("Shipping", getShipping()),

          if (couponApplied) ...[
            const SizedBox(height: 12),
            summaryRow("Coupon discount (10%)", -getDiscount()),
          ],

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Text(
                "TOTAL",
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                "Rs. ${price(getTotal())}",
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 50,

            child: ElevatedButton(
              onPressed: placeOrder,

              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Text(
                    "PLACE ORDER",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.7,
                    ),
                  ),

                  SizedBox(width: 9),

                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Center(
            child: Text(
              "Gentle things for new beginnings.",
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryRow(String title, double amount) {

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 13,
          ),
        ),

        Text(
          "Rs. ${price(amount)}",
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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
            onPressed: goCart,
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 19),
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
                child: const Icon(Icons.local_mall_outlined, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 11),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("CHECKOUT", style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  SizedBox(height: 3),
                  Text("A few details to complete your order", style: TextStyle(color: Color(0xFFDCE8CF), fontSize: 11)),
                ],
              ),
            ],
          ),
        ),

        body: widget.cart.isEmpty

            ? Center(
                child: Text(
                  "Your cart is empty",
                  style: TextStyle(
                    color: darkGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )

            : LayoutBuilder(
                builder: (context, constraints) {

                  bool isDesktop = constraints.maxWidth > 800;

                  return SingleChildScrollView(
                    padding: EdgeInsets.all(isDesktop ? 30 : 16),

                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 1150,
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              "Complete Your Order",
                              style: TextStyle(
                                fontSize: isDesktop ? 27 : 23,
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              "Just a few details before your little one's goodies arrive.",
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 25),

                            if (isDesktop)

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Expanded(
                                    flex: 6,
                                    child: checkoutDetails(),
                                  ),

                                  const SizedBox(width: 22),

                                  Expanded(
                                    flex: 4,
                                    child: orderSummary(),
                                  ),
                                ],
                              )

                            else

                              Column(
                                children: [

                                  checkoutDetails(),

                                  const SizedBox(height: 18),

                                  orderSummary(),
                                ],
                              ),

                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
