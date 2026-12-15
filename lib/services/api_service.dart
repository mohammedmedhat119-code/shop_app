import 'package:dio/dio.dart';

import '../models/product.dart';

class ApiService {
  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://dummyjson.com',
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  static const int pageSize = 20;

  Future<List<Product>> fetchProducts({
    required int page,
    String query = '',
  }) async {
    final response = await _dio.get(
      query.isEmpty ? '/products' : '/products/search',
      queryParameters: {
        'limit': pageSize,
        'skip': page * pageSize,
        if (query.isNotEmpty) 'q': query,
      },
    );
    final items = response.data['products'] as List;
    return items
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    return response.data['accessToken'] as String;
  }
}
