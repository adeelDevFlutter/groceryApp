import 'product_model.dart';

class CartModel {

  final ProductModel product;

  int quantity;

  CartModel({

    required this.product,
    required this.quantity,
  });

  double get totalPrice {

    return product.price * quantity;
  }
}