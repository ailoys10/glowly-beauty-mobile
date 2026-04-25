// lib/services/product_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/product_model.dart';
import '../models/api_exception.dart';
import 'auth_service.dart';

class ProductService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  void _handleError(http.Response response) {
    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}
    if (response.statusCode == 401) {
      throw ApiException(
          message: 'Sesi habis. Silakan login kembali.', statusCode: 401);
    }
    throw ApiException(
      message: data['message'] ?? 'Terjadi kesalahan server.',
      statusCode: response.statusCode,
    );
  }

  Future<List<Product>> getProducts({String? search, String? category}) async {
    try {
      final headers = await _headers();
      String url = '${AppConfig.baseUrl}${AppConfig.productsEndpoint}';
      final params = <String, String>{};
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (category != null && category.isNotEmpty)
        params['category'] = category;
      if (params.isNotEmpty) url += '?${Uri(queryParameters: params).query}';

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        return data.map((j) => Product.fromJson(j)).toList();
      }
      _handleError(response);
      return [];
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(message: 'Gagal memuat produk.');
    }
  }

  Future<Product> createProduct(Product product, {File? imageFile}) async {
    try {
      final token = await _authService.getToken();
      // Upload dengan multipart jika ada file gambar
      if (imageFile != null) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${AppConfig.baseUrl}${AppConfig.productsEndpoint}'),
        );
        request.headers['Authorization'] = 'Bearer $token';
        request.fields.addAll({
          'name': product.name,
          'description': product.description,
          'price': product.price.toString(),
          'stock': product.stock.toString(),
          'category': product.category,
        });
        request.files
            .add(await http.MultipartFile.fromPath('image', imageFile.path));
        final streamed =
            await request.send().timeout(const Duration(seconds: 30));
        final response = await http.Response.fromStream(streamed);
        if (response.statusCode == 200 || response.statusCode == 201) {
          return Product.fromJson(jsonDecode(response.body));
        }
        _handleError(response);
      }

      // Upload tanpa file (pakai URL)
      final headers = await _headers();
      final response = await http
          .post(
            Uri.parse('${AppConfig.baseUrl}${AppConfig.productsEndpoint}'),
            headers: headers,
            body: jsonEncode(product.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Product.fromJson(jsonDecode(response.body));
      }
      _handleError(response);
      throw ApiException(message: 'Gagal menambah produk.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(message: 'Gagal menambah produk.');
    }
  }

  Future<Product> updateProduct(int id, Product product,
      {File? imageFile}) async {
    try {
      final token = await _authService.getToken();
      if (imageFile != null) {
        final request = http.MultipartRequest(
          'PUT',
          Uri.parse('${AppConfig.baseUrl}${AppConfig.productsEndpoint}/$id'),
        );
        request.headers['Authorization'] = 'Bearer $token';
        request.fields.addAll({
          'name': product.name,
          'description': product.description,
          'price': product.price.toString(),
          'stock': product.stock.toString(),
          'category': product.category,
        });
        request.files
            .add(await http.MultipartFile.fromPath('image', imageFile.path));
        final streamed =
            await request.send().timeout(const Duration(seconds: 30));
        final response = await http.Response.fromStream(streamed);
        if (response.statusCode == 200)
          return Product.fromJson(jsonDecode(response.body));
        _handleError(response);
      }

      final headers = await _headers();
      final response = await http
          .put(
            Uri.parse('${AppConfig.baseUrl}${AppConfig.productsEndpoint}/$id'),
            headers: headers,
            body: jsonEncode(product.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200)
        return Product.fromJson(jsonDecode(response.body));
      _handleError(response);
      throw ApiException(message: 'Gagal mengubah produk.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(message: 'Gagal mengubah produk.');
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      final headers = await _headers();
      final response = await http
          .delete(
            Uri.parse('${AppConfig.baseUrl}${AppConfig.productsEndpoint}/$id'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200 && response.statusCode != 204)
        _handleError(response);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(message: 'Gagal menghapus produk.');
    }
  }
}
