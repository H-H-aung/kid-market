import 'package:flutter/material.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/screens/auth_screen.dart';
import 'package:kids_mart/screens/product_details_screen.dart';
import 'package:kids_mart/widgets/empty_state.dart';
import 'package:kids_mart/widgets/product_row.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  Future<void> _signIn() async {
    final signedIn = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
    if (signedIn == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = store.wishlistProducts;
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text(
          'My Wishlist',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: !store.isSignedIn
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 58,
                      color: Color(0xFF8AA6C1),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Sign in to view your wishlist',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your saved favourites will be available after you sign in.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF71859A)),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _signIn,
                      child: const Text('Sign in'),
                    ),
                  ],
                ),
              ),
            )
          : CustomScrollView(
              slivers: [
                if (items.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyState(
                        Icons.favorite_border_rounded,
                        'No favourites yet',
                        'Tap a heart on a product to save it here.',
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => ProductRow(
                        product: items[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(
                              product: items[i],
                              onAdd: (p) => saveAction(
                                context,
                                () => store.addToCart(p),
                                success: 'Added to cart',
                              ),
                            ),
                          ),
                        ),
                        onAdd: () => saveAction(
                          context,
                          () => store.addToCart(items[i]),
                          success: 'Added to cart',
                        ),
                        trailing: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Add to cart',
                              onPressed: () => saveAction(
                                context,
                                () => store.addToCart(items[i]),
                                success: 'Added to cart',
                              ),
                              icon: const Icon(Icons.add_shopping_cart),
                            ),
                            IconButton(
                              tooltip: 'Remove favourite',
                              onPressed: () => saveAction(
                                context,
                                () => store.toggleFavourite(items[i]),
                              ),
                              icon: const Icon(
                                Icons.favorite_rounded,
                                color: Color(0xFFFF6F91),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
