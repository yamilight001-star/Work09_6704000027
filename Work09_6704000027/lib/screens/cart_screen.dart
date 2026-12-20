import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/api_service.dart';

/// หน้าตะกร้า
/// - ลบสินค้าได้ 2 วิธี: ปุ่มถังขยะ และปัดรายการ (Dismissible)
/// - ชำระเงิน: POST /carts/add แสดง Loading ระหว่างส่ง แจ้ง Error ถ้าล้มเหลว
///   และเรียก clear() เมื่อสำเร็จเท่านั้น
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _api = ApiService();
  bool _isPaying = false; // Local State : กำลังส่งคำสั่งซื้อ

  Future<void> _checkout() async {
    final cart = context.read<CartProvider>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการสั่งซื้อ'),
        content: Text('ยอดชำระ \$${cart.totalPrice.toStringAsFixed(2)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _isPaying = true); // เริ่มส่ง: แสดง Loading และปิดปุ่ม
    try {
      final result = await _api.checkout(cart.items);
      if (!mounted) return;
      cart.clear(); // ล้างตะกร้าหลัง Server ตอบสำเร็จเท่านั้น
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
          title: const Text('สั่งซื้อสำเร็จ'),
          content: Text(
            'เลขที่ตะกร้า: ${result['id']}\n'
            'จำนวน ${result['totalQuantity']} ชิ้น\n'
            'ยอดรวม \$${result['total']}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('ตกลง'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      // ล้มเหลว: แจ้ง Error และคงสินค้าในตะกร้าไว้
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ชำระเงินไม่สำเร็จ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ตะกร้าสินค้า')),
      body: Stack(
        children: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              if (cart.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.remove_shopping_cart,
                        size: 72,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text('ยังไม่มีสินค้าในตะกร้า'),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: cart.items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final item = cart.items[i];
                  final p = item.product;
                  // Dismissible : ปัดจากขวาไปซ้ายเพื่อลบ
                  return Dismissible(
                    key: ValueKey(p.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) {
                      cart.remove(p.id);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('ลบ ${p.title} แล้ว'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                    },
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                p.thumbnail,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: Icon(Icons.image),
                                    ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text('\$${item.subtotal.toStringAsFixed(2)}'),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => cart.decrease(p.id),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => cart.increase(p.id),
                            ),
                            // ปุ่มลบ (remove) ทั้งรายการ
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'ลบออกจากตะกร้า',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => cart.remove(p.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          // Loading ทับหน้าจอระหว่างส่งคำสั่งซื้อ
          if (_isPaying)
            const ColoredBox(
              color: Colors.black38,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('กำลังส่งคำสั่งซื้อ...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, _) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('รวม ${cart.totalQuantity} ชิ้น'),
                    Text(
                      '\$${cart.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                FilledButton(
                  onPressed: (cart.isEmpty || _isPaying) ? null : _checkout,
                  child: Text(_isPaying ? 'กำลังส่ง...' : 'ชำระเงิน'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
