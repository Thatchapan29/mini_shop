
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'https://dummyjson.com';

  // ดึงข้อมูลสินค้าจาก API
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    final uri = Uri.parse('$baseUrl/products?limit=$limit');

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final List<dynamic> items = data['products'];

      return items
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'โหลดข้อมูลไม่สำเร็จ (HTTP ${response.statusCode})',
      );
    }
  }

  // ส่งข้อมูลตะกร้าสินค้าไปยัง API
  Future<Map<String, dynamic>> addCart({
    required int userId,
    required List<Map<String, int>> products,
  }) async {
    final uri = Uri.parse('$baseUrl/carts/add');

    final response = await http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'userId': userId,
            'products': products,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return jsonDecode(response.body)
          as Map<String, dynamic>;
    } else {
      throw Exception(
        'ชำระเงินไม่สำเร็จ (HTTP ${response.statusCode})',
      );
    }
  }

  // ค้นหาสินค้าจาก API
  Future<List<Product>> searchProducts(String query) async {
    final uri = Uri.parse(
      '$baseUrl/products/search',
    ).replace(
      queryParameters: {'q': query},
    );

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
          jsonDecode(response.body);

      final List<dynamic> items = data['products'];

      return items
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'ค้นหาสินค้าไม่สำเร็จ (HTTP ${response.statusCode})',
      );
    }
  }
}
