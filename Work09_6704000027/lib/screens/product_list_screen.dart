import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../services/api_service.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _api = ApiService();
  final _searchCtrl = TextEditingController();
  late Future<List<Product>> _futureProducts;
  String _keyword = '';

  @override
  void initState() {
    super.initState();
    _futureProducts = _api.fetchProducts();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      // มีคำค้น -> GET /products/search?q=...  ไม่มี -> GET /products
      _futureProducts = _keyword.isEmpty
          ? _api.fetchProducts()
          : _api.searchProducts(_keyword);
    });
  }

  void _search(String value) {
    _keyword = value.trim();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Shop'),
        actions: [
          // ไอคอนรายการโปรด + จำนวน (ฟังเฉพาะ FavoriteProvider)
          Consumer<FavoriteProvider>(
            builder: (context, fav, child) {
              return IconButton(
                tooltip: 'รายการโปรด',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ),
                icon: Badge(
                  isLabelVisible: fav.count > 0,
                  label: Text('${fav.count}'),
                  child: const Icon(Icons.favorite_border),
                ),
              );
            },
          ),
          // Consumer : สร้างใหม่เฉพาะไอคอนตะกร้า เมื่อ CartProvider เปลี่ยน
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                tooltip: 'ตะกร้าสินค้า',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartScreen()),
                ),
                icon: Badge(
                  isLabelVisible: cart.totalQuantity > 0,
                  label: Text('${cart.totalQuantity}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'ค้นหาสินค้า เช่น phone, laptop',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'ล้างคำค้น',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    _search('');
                  },
                ),
                filled: true,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<Product>>(
        future: _futureProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 56, color: Colors.red),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('ลองใหม่'),
                  ),
                ],
              ),
            );
          }

          final products = snapshot.data!;
          if (products.isEmpty) {
            return Center(child: Text('ไม่พบสินค้า "$_keyword"'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.68,
            ),
            itemCount: products.length,
            itemBuilder: (context, i) => _ProductGridItem(product: products[i]),
          );
        },
      ),
    );
  }
}

class _ProductGridItem extends StatelessWidget {
  final Product product;
  const _ProductGridItem({required this.product});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    product.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Center(child: Icon(Icons.image_not_supported)),
                  ),
                  // ปุ่มหัวใจ: watch เพื่อเปลี่ยนไอคอนตามสถานะรายการโปรด
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _FavoriteButton(product: product),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 4, 4),
              child: Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Row(
              children: [
                const SizedBox(width: 8),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: color.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'เพิ่มลงตะกร้า',
                  icon: const Icon(Icons.add_shopping_cart),
                  onPressed: () {
                    // context.read : เรียกใช้เมธอด โดยไม่ต้อง rebuild widget นี้
                    context.read<CartProvider>().add(product);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('เพิ่ม ${product.title} ลงตะกร้าแล้ว'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final Product product;
  const _FavoriteButton({required this.product});

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoriteProvider>().isFavorite(product.id);
    return Material(
      color: Colors.white70,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: isFav ? 'เอาออกจากรายการโปรด' : 'เพิ่มในรายการโปรด',
        icon: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? Colors.red : Colors.black54,
        ),
        onPressed: () => context.read<FavoriteProvider>().toggle(product),
      ),
    );
  }
}
