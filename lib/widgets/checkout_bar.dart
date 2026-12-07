
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/api_service.dart';

class CheckoutBar extends StatefulWidget {
  const CheckoutBar({super.key});

  @override
  State<CheckoutBar> createState() => _CheckoutBarState();
}

class _CheckoutBarState extends State<CheckoutBar> {
  final ApiService _api = ApiService();

  bool _isSubmitting = false;

  Future<void> _confirm() async {
    if (_isSubmitting) return;

    final cart = context.read<CartProvider>();
    final total = cart.totalPrice.toStringAsFixed(2);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ยืนยันการสั่งซื้อ'),
        content: Text('ยอดชำระ \$$total'),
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

    // ป้องกันการกดซ้ำ
    setState(() {
      _isSubmitting = true;
    });

    try {
      // เตรียมรายการสินค้าในตะกร้า
      final products = cart.items.map((item) {
        return {
          'id': item.product.id,
          'quantity': item.quantity,
        };
      }).toList();

      // ส่ง POST API
      final result = await _api.addCart(
        userId: 1,
        products: products,
      );

      if (!mounted) return;

      // ล้างตะกร้าเมื่อ API สำเร็จเท่านั้น
      cart.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'สั่งซื้อสำเร็จ! Order ID: ${result['id']}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // หากเกิด Error จะไม่ล้างตะกร้า
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('สั่งซื้อไม่สำเร็จ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final total = cart.totalPrice.toStringAsFixed(2);

    return BottomAppBar(
      child: Row(
        children: [
          Expanded(
            child: Text(
              'รวม ${cart.totalQuantity} ชิ้น  \$$total',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          FilledButton(
            onPressed: cart.isEmpty || _isSubmitting
                ? null
                : _confirm,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text('ชำระเงิน'),
          ),
        ],
      ),
    );
  }
}
