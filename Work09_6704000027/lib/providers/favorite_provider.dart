import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// FavoriteProvider : เก็บสินค้าโปรด (Shared State) ใช้ร่วมกันหลายหน้าจอ
class FavoriteProvider extends ChangeNotifier {
  // key = product.id
  final Map<int, Product> _items = {};

  List<Product> get items => _items.values.toList();

  int get count => _items.length;

  bool isFavorite(int productId) => _items.containsKey(productId);

  /// กดหัวใจ: ถ้ายังไม่เป็นรายการโปรดให้เพิ่ม ถ้าเป็นแล้วให้เอาออก
  void toggle(Product product) {
    if (_items.containsKey(product.id)) {
      _items.remove(product.id);
    } else {
      _items[product.id] = product;
    }
    notifyListeners();
  }

  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }
}
