import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';

class ProductsState {
  const ProductsState({
    this.products = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.errorMessage,
    this.query = '',
  });

  final List<Product> products;
  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;
  final String query;

  ProductsState copyWith({
    List<Product>? products,
    bool? isLoading,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
    String? query,
  }) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: query ?? this.query,
    );
  }
}

class ProductsNotifier extends Notifier<ProductsState> {
  int _page = 0;

  @override
  ProductsState build() {
    Future.microtask(loadMore);
    return const ProductsState(isLoading: true);
  }

  Future<void> loadMore() async {
    if (!state.hasMore) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final items = await ref
          .read(apiServiceProvider)
          .fetchProducts(page: _page, query: state.query);
      _page++;
      state = state.copyWith(
        products: [...state.products, ...items],
        isLoading: false,
        hasMore: items.length == ApiService.pageSize,
      );
      await _saveCache();
    } on DioException catch (e) {
      if (_showCachedProducts()) return;
      state = state.copyWith(isLoading: false, errorMessage: _messageFor(e));
    }
  }

  Future<void> search(String query) async {
    _page = 0;
    state = ProductsState(query: query, isLoading: true);
    await loadMore();
  }

  Future<void> refresh() async {
    try {
      final items = await ref
          .read(apiServiceProvider)
          .fetchProducts(page: 0, query: state.query);
      _page = 1;
      state = ProductsState(
        products: items,
        query: state.query,
        hasMore: items.length == ApiService.pageSize,
      );
      await _saveCache();
    } on DioException catch (e) {
      state = state.copyWith(errorMessage: _messageFor(e));
    }
  }

  Future<void> _saveCache() async {
    if (state.query.isNotEmpty) return;
    await ref.read(storageServiceProvider).saveCachedProducts(state.products);
  }

  bool _showCachedProducts() {
    if (state.query.isNotEmpty || state.products.isNotEmpty) return false;
    final cached = ref.read(storageServiceProvider).cachedProducts;
    if (cached.isEmpty) return false;
    state = ProductsState(products: cached, hasMore: false);
    return true;
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        return 'Server error (${e.response?.statusCode}). Try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

final productsProvider = NotifierProvider<ProductsNotifier, ProductsState>(
  ProductsNotifier.new,
);
