
import 'package:flutter/foundation.dart';

import '../models/product.dart';

class FavoriteProvider extends ChangeNotifier {
  // เก็บสินค้าที่ชื่นชอบ โดยใช้ id เป็น Key
  final Map<int, Product> _favorites = {};

  // รายการสินค้าที่ชื่นชอบ
  List<Product> get favorites =>
      _favorites.values.toList();

  // ตรวจสอบว่าสินค้าเป็นรายการโปรดหรือไม่
  bool isFavorite(int productId) {
    return _favorites.containsKey(productId);
  }

  // จำนวนสินค้าที่ชื่นชอบ
  int get totalFavorites => _favorites.length;

  // เพิ่มหรือนำสินค้าออกจากรายการโปรด
  void toggleFavorite(Product product) {
    if (_favorites.containsKey(product.id)) {
      _favorites.remove(product.id);
    } else {
      _favorites[product.id] = product;
    }

    notifyListeners();
  }

  // ลบสินค้าออกจากรายการโปรด
  void removeFavorite(int productId) {
    _favorites.remove(productId);
    notifyListeners();
  }

  // ล้างรายการโปรดทั้งหมด
  void clear() {
    _favorites.clear();
    notifyListeners();
  }
}
