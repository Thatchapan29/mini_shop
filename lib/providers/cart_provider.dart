
import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  // เก็บสินค้าโดยใช้ id เป็น Key
  final Map<int, CartItem> _items = {};

  // Getter
  List<CartItem> get items => _items.values
      .map((item) => CartItem(
            product: item.product,
            quantity: item.quantity,
          ))
      .toList();

  bool get isEmpty => _items.isEmpty;

  int get totalQuantity => _items.values.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

  double get totalPrice => _items.values.fold<double>(
        0.0,
        (sum, item) => sum + item.subtotal,
      );

  int quantityOf(int productId) =>
      _items[productId]?.quantity ?? 0;

  // เพิ่มสินค้า
  void add(Product product, {int quantity = 1}) {
    if (quantity <= 0) return;

    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(
        product: product,
        quantity: quantity,
      );
    }

    notifyListeners();
  }

  // เพิ่มจำนวนสินค้า
  void increase(int productId) {
    final item = _items[productId];

    if (item != null) {
      add(item.product);
    }
  }

  // ลดจำนวนสินค้า
  void decrease(int productId) {
    final item = _items[productId];

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(productId);
    }

    notifyListeners();
  }

  // ลบสินค้า
  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // ล้างตะกร้า
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
