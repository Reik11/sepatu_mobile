import 'package:flutter/material.dart';
import '../models/shoe_model.dart';
import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItemModel> _items = {};

  Map<String, CartItemModel> get items => {..._items};

  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotalAmount => _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  // Flat rate dynamic shipping fee mock
  double get shippingFee => itemCount > 0 ? 15000.0 : 0.0;

  double get totalAmount => subtotalAmount + shippingFee;

  /**
   * Add a shoe to the cart with a specific size and quantity.
   */
  void addItem(ShoeModel shoe, int size, int quantity) {
    final String key = '${shoe.id}_$size';

    if (_items.containsKey(key)) {
      _items.update(
        key,
        (existing) => CartItemModel(
          shoe: existing.shoe,
          size: existing.size,
          quantity: existing.quantity + quantity,
        ),
      );
    } else {
      _items.putIfAbsent(
        key,
        () => CartItemModel(
          shoe: shoe,
          size: size,
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  /**
   * Increase or decrease quantity of a cart item.
   */
  void adjustQuantity(int shoeId, int size, int change) {
    final String key = '${shoeId}_$size';
    if (!_items.containsKey(key)) return;

    if (_items[key]!.quantity + change <= 0) {
      _items.remove(key);
    } else {
      _items[key]!.quantity += change;
    }
    notifyListeners();
  }

  /**
   * Completely remove a specific item/size from cart.
   */
  void removeItem(int shoeId, int size) {
    _items.remove('${shoeId}_$size');
    notifyListeners();
  }

  /**
   * Clear all items in cart.
   */
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
