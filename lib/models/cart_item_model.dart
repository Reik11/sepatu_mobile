import 'shoe_model.dart';

class CartItemModel {
  final ShoeModel shoe;
  final int size;
  int quantity;

  CartItemModel({
    required this.shoe,
    required this.size,
    this.quantity = 1,
  });

  double get subtotal => shoe.price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'shoe_id': shoe.id,
      'shoe_size': size,
      'quantity': quantity,
      'price': shoe.price,
    };
  }
}
