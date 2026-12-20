import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// CartProvider : เก็บ "สถานะของตะกร้าสินค้า" ที่ทุกหน้าจอใช้ร่วมกัน
///
/// - extends ChangeNotifier  -> ทำให้คลาสนี้ "แจ้งเตือน" ผู้ฟังได้
/// - notifyListeners()       -> เรียกทุกครั้งที่ข้อมูลเปลี่ยน
///                              เพื่อให้ Consumer / context.watch สร้าง UI ใหม่
class CartProvider extends ChangeNotifier {
  // key = product.id  (ป้องกันสินค้าซ้ำในตะกร้า)
  final Map<int, CartItem> _items = {};

  // ---------- Getter (อ่านอย่างเดียว) ----------
  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  /// จำนวนชิ้นทั้งหมด (ใช้แสดงบน Badge)
  int get totalQuantity =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  /// ราคารวมทั้งตะกร้า
  double get totalPrice =>
      _items.values.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  // ---------- Action (เปลี่ยนสถานะ + แจ้งเตือน) ----------
  void add(Product product, {int quantity = 1}) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void increase(int productId) {
    final item = _items[productId];
    if (item == null) return;
    item.quantity++;
    notifyListeners();
  }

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

  void remove(int productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
