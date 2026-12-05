import 'package:flutter/material.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/screens/orders_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order, required this.onContinueShopping});
  final SavedOrder order;
  final VoidCallback onContinueShopping;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: canvas,
    body: SafeArea(child: Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircleAvatar(radius: 42, backgroundColor: Color(0xFFD9F5E9), child: Icon(Icons.check_rounded, size: 46, color: Color(0xFF159B72))),
        const SizedBox(height: 24),
        const Text('Your order has been saved', textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        Text('Order ${order.id}', textAlign: TextAlign.center, style: const TextStyle(color: muted)),
        const SizedBox(height: 28),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrdersScreen(orderId: order.id))), child: const Text('View orders'))),
        TextButton(onPressed: onContinueShopping, child: const Text('Continue shopping')),
      ]),
    ))),
  );
}
