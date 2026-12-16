
class CartModel {
  String id = "";
  String productId = "";
  String name = "";
  String image = "";
  double price = 0;
  int quantity = 1;

  CartModel();

  Map<String, dynamic> toMap() {
    return {
      "productId": productId,
      "name": name,
      "image": image,
      "price": price,
      "quantity": quantity,
    };
  }
}
  