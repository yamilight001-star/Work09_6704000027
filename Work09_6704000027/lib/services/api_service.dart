import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cart_item.dart';
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  /// HTTP GET : ดึงรายการสินค้า
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    final uri = Uri.parse('$baseUrl/products?limit=$limit');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    return _parseProducts(response);
  }

  /// (ท้าทาย) HTTP GET : ค้นหาสินค้า /products/search?q=...
  Future<List<Product>> searchProducts(String keyword) async {
    final uri = Uri.parse('$baseUrl/products/search')
        .replace(queryParameters: {'q': keyword});
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    return _parseProducts(response);
  }

  List<Product> _parseProducts(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('โหลดข้อมูลไม่สำเร็จ (HTTP ${response.statusCode})');
    }
    final Map<String, dynamic> data = jsonDecode(response.body);
    final List<dynamic> items = data['products'];
    return items
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// HTTP POST : ชำระเงิน ส่งตะกร้าไปที่ /carts/add
  /// Body: { "userId": 1, "products": [ { "id": 1, "quantity": 2 }, ... ] }
  Future<Map<String, dynamic>> checkout(
    List<CartItem> items, {
    int userId = 1,
  }) async {
    final uri = Uri.parse('$baseUrl/carts/add');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'userId': userId,
            'products': items
                .map(
                  (item) => {'id': item.product.id, 'quantity': item.quantity},
                )
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('ชำระเงินไม่สำเร็จ (HTTP ${response.statusCode})');
  }
}
