
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/checkout_bar.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ตะกร้าสินค้า'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return const Center(
              child: Text(
                'ยังไม่มีสินค้าในตะกร้า',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          final items = cart.items;

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (context, index) =>
               const Divider(height: 1),

            itemBuilder: (context, i) {
              final item = items[i];

              return Dismissible(
                key: ValueKey(item.product.id),

                direction: DismissDirection.endToStart,

                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                    size: 30,
                  ),
                ),

                onDismissed: (direction) {
                  cart.remove(item.product.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'ลบ ${item.product.title} แล้ว',
                      ),
                    ),
                  );
                },

                child: ListTile(
                  leading: Image.network(
                    item.product.thumbnail,
                    width: 55,
                    height: 55,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image);
                    },
                  ),

                  title: Text(item.product.title),

                  subtitle: Text(
                    '\$${item.subtotal.toStringAsFixed(2)}',
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle_outline,
                        ),
                        onPressed: () {
                          cart.decrease(item.product.id);
                        },
                      ),

                      Text('${item.quantity}'),

                      IconButton(
                        icon: const Icon(
                          Icons.add_circle_outline,
                        ),
                        onPressed: () {
                          cart.increase(item.product.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      bottomNavigationBar: const CheckoutBar(),
    );
  }
}
