import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product.dart';
import 'auth_provider.dart';

class FavoritesNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => ref.read(storageServiceProvider).favorites;

  bool isFavorite(int id) => state.any((product) => product.id == id);

  Future<void> toggle(Product product) async {
    if (isFavorite(product.id)) {
      state = state.where((item) => item.id != product.id).toList();
    } else {
      state = [...state, product];
    }
    await ref.read(storageServiceProvider).saveFavorites(state);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<Product>>(
  FavoritesNotifier.new,
);
