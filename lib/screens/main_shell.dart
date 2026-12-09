import 'package:flutter/material.dart';
import 'package:kids_mart/models/product.dart';
import 'package:kids_mart/screens/cart_screen.dart';
import 'package:kids_mart/screens/explore_screen.dart';
import 'package:kids_mart/screens/home_screen.dart';
import 'package:kids_mart/screens/profile_screen.dart';
import 'package:kids_mart/widgets/glass_nav.dart';
import 'package:kids_mart/widgets/added_to_cart_sheet.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/utils/auth_gate.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  Future<void> _addToCart(Product product) async {
    if (!await requireSignIn(context) || !mounted) return;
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

  Future<void> _openProtectedPage(int nextIndex) async {
    if (!await requireSignIn(context) || !mounted) return;
    setState(() => index = nextIndex);
  }

  void _openCart() => _openProtectedPage(2);

  @override
  Widget build(BuildContext context) {
    final signedIn = AppScope.of(context).isSignedIn;
    final pages = [
      HomeScreen(onAdd: _addToCart, onViewCart: _openCart),
      ExploreScreen(onAdd: _addToCart, onViewCart: _openCart),
      CartScreen(onContinueShopping: () => setState(() => index = 0)),
      ProfileScreen(key: ValueKey(signedIn)),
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
        onTap: (value) {
          if (value < 2) {
            setState(() => index = value);
          } else {
            _openProtectedPage(value);
          }
        },
      ),
    );
  }
}
