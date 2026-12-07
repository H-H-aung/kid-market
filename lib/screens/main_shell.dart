import 'package:flutter/material.dart';
import 'package:kids_mart/models/product.dart';
import 'package:kids_mart/screens/cart_screen.dart';
import 'package:kids_mart/screens/explore_screen.dart';
import 'package:kids_mart/screens/home_screen.dart';
import 'package:kids_mart/screens/profile_screen.dart';
import 'package:kids_mart/widgets/glass_nav.dart';
import 'package:kids_mart/widgets/added_to_cart_sheet.dart';
import 'package:kids_mart/data/app_store.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  Future<void> _addToCart(Product product) async {
    final added = await saveAction(
      context,
      () => AppScope.of(context).addToCart(product),
    );
    if (added && mounted) {
      await showAddedToCartSheet(
        context,
        product: product,
        onViewCart: () => setState(() => index = 2),
      );
    }
  }

  void _openCart() => setState(() => index = 2);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onAdd: _addToCart, onViewCart: _openCart),
      ExploreScreen(onAdd: _addToCart, onViewCart: _openCart),
      CartScreen(onContinueShopping: () => setState(() => index = 0)),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: GlassNav(
        index: index,
        cartCount: AppScope.of(context).cartCount,
        onTap: (value) => setState(() => index = value),
      ),
    );
  }
}
