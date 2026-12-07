
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import 'cart_screen.dart';
import 'favorite_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() =>
      _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ApiService _api = ApiService();
  final TextEditingController _searchController =
      TextEditingController();

  late Future<List<Product>> _futureProducts;

  bool showGrid = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _futureProducts = _api.fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // โหลดสินค้าตามคำค้นหา
  void _searchProducts(String query) {
    final keyword = query.trim();

    setState(() {
      _searchQuery = keyword;

      if (keyword.isEmpty) {
        _futureProducts = _api.fetchProducts();
      } else {
        _futureProducts = _api.searchProducts(keyword);
      }
    });
  }

  // ล้างคำค้นหา
  void _clearSearch() {
    _searchController.clear();
    _searchProducts('');
  }

  // โหลดข้อมูลใหม่
  void _reload() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _futureProducts = _api.fetchProducts();
      } else {
        _futureProducts = _api.searchProducts(_searchQuery);
      }
    });
  }

  // Refresh ข้อมูล
  Future<void> _refresh() async {
    _reload();

    try {
      await _futureProducts;
    } catch (_) {}
  }

  // เพิ่มสินค้าลงตะกร้า
  void _addToCart(Product product) {
    context.read<CartProvider>().add(product);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('เพิ่ม ${product.title} ลงตะกร้าแล้ว'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  // เพิ่มหรือนำสินค้าออกจากรายการโปรด
  void _toggleFavorite(Product product) {
    final favorite = context.read<FavoriteProvider>();
    final wasFavorite = favorite.isFavorite(product.id);

    favorite.toggleFavorite(product);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? 'นำ ${product.title} ออกจากรายการโปรดแล้ว'
                : 'เพิ่ม ${product.title} ในรายการโปรดแล้ว',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  // เปิดหน้าตะกร้า
  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CartScreen(),
      ),
    );
  }

  // เปิดหน้ารายการโปรด
  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoriteScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Shop'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // ปุ่มรายการโปรด
          Consumer<FavoriteProvider>(
            builder: (context, favorite, child) {
              return IconButton(
                tooltip: 'รายการโปรด',
                onPressed: _openFavorites,
                icon: Badge(
                  isLabelVisible: favorite.totalFavorites > 0,
                  label: Text('${favorite.totalFavorites}'),
                  child: const Icon(Icons.favorite),
                ),
              );
            },
          ),

          // ปุ่มตะกร้าสินค้า
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                onPressed: _openCart,
                icon: Badge(
                  isLabelVisible: cart.totalQuantity > 0,
                  label: Text('${cart.totalQuantity}'),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                  ),
                ),
              );
            },
          ),

          // สลับ List / Grid
          IconButton(
            tooltip: showGrid ? 'List View' : 'Grid View',
            icon: Icon(
              showGrid ? Icons.view_list : Icons.grid_view,
            ),
            onPressed: () {
              setState(() {
                showGrid = !showGrid;
              });
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // ช่องค้นหาสินค้า
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _searchProducts,
              decoration: InputDecoration(
                hintText: 'ค้นหาสินค้า...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'ล้างคำค้นหา',
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : IconButton(
                        tooltip: 'ค้นหา',
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          _searchProducts(
                            _searchController.text,
                          );
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // แสดงผลรายการสินค้า
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _futureProducts,
              builder: (context, snapshot) {
                // Loading
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Error
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'โหลดข้อมูลไม่สำเร็จ',
                            style: TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          Text('${snapshot.error}'),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _reload,
                            icon: const Icon(Icons.refresh),
                            label: const Text('ลองใหม่'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final products = snapshot.data ?? [];

                // ไม่พบสินค้า
                if (products.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'ยังไม่มีสินค้า'
                          : 'ไม่พบสินค้าที่ค้นหา',
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                }

                // แสดงสินค้า
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: showGrid
                      ? GridView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemBuilder: (context, index) {
                            return _buildProductCard(
                              products[index],
                            );
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            return _buildProductListItem(
                              products[index],
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // แสดงสินค้าแบบ Grid View
  Widget _buildProductCard(Product product) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: Image.network(
                product.thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 40,
                    ),
                  );
                },
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 5),

                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Consumer<FavoriteProvider>(
                      builder: (context, favorite, child) {
                        final isFavorite =
                            favorite.isFavorite(product.id);

                        return IconButton(
                          tooltip: 'รายการโปรด',
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavorite ? Colors.red : null,
                          ),
                          onPressed: () {
                            _toggleFavorite(product);
                          },
                        );
                      },
                    ),

                    IconButton(
                      tooltip: 'เพิ่มลงตะกร้า',
                      icon: const Icon(
                        Icons.add_shopping_cart,
                      ),
                      onPressed: () {
                        _addToCart(product);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // แสดงสินค้าแบบ List View
  Widget _buildProductListItem(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: SizedBox(
          width: 60,
          height: 60,
          child: Image.network(
            product.thumbnail,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.broken_image);
            },
          ),
        ),

        title: Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        subtitle: Text(
          '\$${product.price.toStringAsFixed(2)}',
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Consumer<FavoriteProvider>(
              builder: (context, favorite, child) {
                final isFavorite =
                    favorite.isFavorite(product.id);

                return IconButton(
                  tooltip: 'รายการโปรด',
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavorite ? Colors.red : null,
                  ),
                  onPressed: () {
                    _toggleFavorite(product);
                  },
                );
              },
            ),

            IconButton(
              tooltip: 'เพิ่มลงตะกร้า',
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: () {
                _addToCart(product);
              },
            ),
          ],
        ),
      ),
    );
  }
}
