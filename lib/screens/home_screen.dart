import 'package:flutter/material.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/models/product.dart';
import 'package:kids_mart/screens/product_list_screen.dart';
import 'package:kids_mart/widgets/category_widgets.dart';
import 'package:kids_mart/widgets/empty_state.dart';
import 'package:kids_mart/widgets/home_header.dart';
import 'package:kids_mart/widgets/learning_banner.dart';
import 'package:kids_mart/widgets/product_grid.dart';
import 'package:kids_mart/widgets/search_box.dart';
import 'package:kids_mart/widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<Product> onAdd;
  final VoidCallback? onViewCart;
  const HomeScreen({super.key, required this.onAdd, this.onViewCart});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  void _goToCart() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onViewCart?.call();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final items = store.catalog
        .where(
          (product) =>
              product.title.toLowerCase().contains(_query) ||
              product.categoryId.contains(_query),
        )
        .toList();

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: HomeHeader()),
        SliverToBoxAdapter(
          child: SearchBox(
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
        ),
        if (_query.isEmpty) ...[
          const SliverToBoxAdapter(child: LearningBanner()),
          const SliverToBoxAdapter(child: SectionHeader('Categories')),
          SliverToBoxAdapter(
            child: CategoryRow(
              items: store.categories,
              productItems: store.catalog,
              onSelected: (category) => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListScreen(
                    title: category.title,
                    categoryId: category.id,
                    items: store.catalog,
                    onAdd: widget.onAdd,
                    onViewCart: _goToCart,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionHeader(
              'Popular finds',
              onSeeAll: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListScreen(
                    title: 'Popular Products',
                    items: store.catalog,
                    onAdd: widget.onAdd,
                    onViewCart: _goToCart,
                  ),
                ),
              ),
            ),
          ),
        ] else
          const SliverToBoxAdapter(child: SectionHeader('Search results')),
        if (items.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: EmptyState(
                Icons.search_off_rounded,
                'No products found',
                'Try another name or category.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 130),
            sliver: ProductGrid(
              onAdd: widget.onAdd,
              onViewCart: _goToCart,
              items: items,
            ),
          ),
      ],
    );
  }
}
