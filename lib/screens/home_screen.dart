import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/products_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    final state = ref.read(productsProvider);
    if (position.pixels >= position.maxScrollExtent - 200 &&
        !state.isLoading &&
        state.errorMessage == null) {
      ref.read(productsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => context.go('/favorites'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search products',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (query) =>
                  ref.read(productsProvider.notifier).search(query.trim()),
            ),
          ),
          Expanded(child: _ProductsBody(scrollController: _scrollController)),
        ],
      ),
    );
  }
}

class _ProductsBody extends ConsumerWidget {
  const _ProductsBody({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productsProvider);
    final favorites = ref.watch(favoritesProvider);
    final notifier = ref.read(productsProvider.notifier);

    if (state.products.isEmpty && state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.products.isEmpty && state.errorMessage != null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: notifier.loadMore,
      );
    }
    if (state.products.isEmpty) {
      return const EmptyView(message: 'No products found');
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: GridView.builder(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: state.products.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.products.length) {
            return state.errorMessage != null
                ? ErrorView(
                    message: state.errorMessage!,
                    onRetry: notifier.loadMore,
                  )
                : const Center(child: CircularProgressIndicator());
          }
          final product = state.products[index];
          return ProductCard(
            product: product,
            isFavorite: favorites.any((item) => item.id == product.id),
            onTap: () => context.go('/home/details', extra: product),
            onFavoriteToggle: () =>
                ref.read(favoritesProvider.notifier).toggle(product),
          );
        },
      ),
    );
  }
}
