import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/product_list_screen.dart';

void main() {
  runApp(
    // MultiProvider : วาง Provider หลายตัวไว้เหนือ MaterialApp
    // ทุกหน้าจอจึงเข้าถึงตะกร้าและรายการโปรดตัวเดียวกันได้
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
      ],
      child: const ShopApp(),
    ),
  );
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFE65100),
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
    );
  }
}
