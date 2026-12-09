import 'package:flutter/material.dart';
import 'package:kids_mart/api/api_config.dart';
import 'package:kids_mart/constants/colors.dart';
import 'package:kids_mart/models/product.dart';
import 'package:kids_mart/widgets/mini_chip.dart';
import 'package:kids_mart/widgets/favourite_button.dart';
import 'package:kids_mart/data/app_store.dart';
import 'package:kids_mart/utils/money.dart';
import 'package:kids_mart/widgets/added_to_cart_sheet.dart';
import 'package:kids_mart/api/shop_api.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final ValueChanged<Product> onAdd;
  final VoidCallback? onViewCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAdd,
    this.onViewCart,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late Product _product;
  Product get product => _product;
  int _quantity = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _loadProductDetails();
  }

  Future<void> _loadProductDetails() async {
    final id = int.tryParse(widget.product.id);
    if (id == null) return;
    try {
      final response = await ShopApi().product(id);
      final data = Map<String, dynamic>.from((response as Map)['data'] as Map);
      final images = Product.imageUrlsFromJson(data);
      if (!mounted) return;
      setState(() {
        _product = Product(
          data['name']?.toString() ?? widget.product.title,
          data['category_name']?.toString() ?? widget.product.age,
          double.tryParse(data['price'].toString()) ?? widget.product.price,
          widget.product.icon,
          widget.product.color,
          id: widget.product.id,
          categoryId: widget.product.categoryId,
          description:
              data['description']?.toString() ?? widget.product.description,
          imageUrl: data['image_url']?.toString() ?? widget.product.imageUrl,
          imageUrls: images.isEmpty ? widget.product.images : images,
        );
      });
    } catch (_) {
      // The product list image remains available if its detail request fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [FavouriteButton(product: product)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 110),
        children: [
          _ProductImageCarousel(product: product),
          const SizedBox(height: 20),
          Text(
            product.title,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                product.age,
                style: const TextStyle(
                  color: blue,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            formatMmk(product.price),
            style: const TextStyle(
              fontSize: 23,
              color: ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Learning benefits',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MiniChip('Creativity'),
              MiniChip('Problem solving'),
              MiniChip('Early learning'),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Description',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            product.description.isNotEmpty
                ? product.description
                : switch (product.categoryId) {
                    'toys' =>
                      'Build, play and explore with ${product.title}. A hands-on way to practise creativity and problem solving.',
                    'courses' =>
                      'Explore ${product.title} with playful learning activities for curious children.',
                    'flashcards' =>
                      'Practise new words and ideas together with ${product.title}.',
                    _ =>
                      'Discover ${product.title} and make reading part of your everyday learning adventures.',
                  },
            style: const TextStyle(color: muted, height: 1.55),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: blue.withValues(alpha: .14)),
                boxShadow: [
                  BoxShadow(
                    color: ink.withValues(alpha: .08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  IconButton(
                    tooltip: 'Decrease quantity',
                    constraints: const BoxConstraints.tightFor(
                      width: 38,
                      height: 38,
                    ),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFE8F3FF),
                      foregroundColor: blue,
                      disabledBackgroundColor: const Color(0xFFF0F3F7),
                      disabledForegroundColor: muted.withValues(alpha: .4),
                      shape: const CircleBorder(),
                    ),
                    onPressed: _quantity > 1 && !_saving
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove_rounded, size: 19),
                  ),
                  Container(
                    width: 42,
                    alignment: Alignment.center,
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Increase quantity',
                    constraints: const BoxConstraints.tightFor(
                      width: 38,
                      height: 38,
                    ),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFE8F3FF),
                      foregroundColor: blue,
                      disabledBackgroundColor: const Color(0xFFF0F3F7),
                      disabledForegroundColor: muted.withValues(alpha: .4),
                      shape: const CircleBorder(),
                    ),
                    onPressed: _quantity < 99 && !_saving
                        ? () => setState(() => _quantity++)
                        : null,
                    icon: const Icon(Icons.add_rounded, size: 19),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    padding: const EdgeInsets.only(left: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: blue.withValues(alpha: .16)),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          formatMmk(product.price * _quantity),
                          style: const TextStyle(
                            color: blue,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving
                    ? null
                    : () async {
                        final store = AppScope.maybeOf(context);
                        if (store == null) {
                          for (var i = 0; i < _quantity; i++) {
                            widget.onAdd(product);
                          }
                          return;
                        }
                        setState(() => _saving = true);
                        final added = await saveAction(
                          context,
                          () => store.addToCart(product, quantity: _quantity),
                        );
                        if (added && context.mounted) {
                          await showAddedToCartSheet(
                            context,
                            product: product,
                            quantity: _quantity,
                            onViewCart: widget.onViewCart,
                          );
                        }
                        if (mounted) setState(() => _saving = false);
                      },
                child: Text(_saving ? 'Saving...' : 'Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImageCarousel extends StatefulWidget {
  const _ProductImageCarousel({required this.product});
  final Product product;

  @override
  State<_ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<_ProductImageCarousel> {
  var _currentPage = 0;
  final _pageController = PageController();

  static const _demoImages = [
    'assets/products/books.png',
    'assets/products/toys.png',
    'assets/products/flashcards.png',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use API images whenever they are available. Demo images are only a
    // fallback for local demo products that have no image data.
    final images = widget.product.images.isEmpty
        ? _demoImages
        : widget.product.images;
    return SizedBox(
      height: 270,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: images.isEmpty ? 1 : images.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final image = images[index];
              return ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: ColoredBox(
                  color: widget.product.color,
                  child: image.startsWith('assets/')
                      ? Image.asset(image, fit: BoxFit.contain)
                      : Image.network(
                          _resolveImageUrl(image),
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Image.asset(
                            _demoImages[index % _demoImages.length],
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
              );
            },
          ),
          if (images.length > 1) ...[
            Positioned(
              left: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                  tooltip: 'Previous image',
                  onPressed: _currentPage == 0
                      ? null
                      : () => _pageController.previousPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                        ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
              ),
            ),
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton.filledTonal(
                  tooltip: 'Next image',
                  onPressed: _currentPage == images.length - 1
                      ? null
                      : () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                        ),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ),
          ],
          if (images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < images.length; index++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: _currentPage == index ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: _currentPage == index ? blue : Colors.white70,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _resolveImageUrl(String image) {
    final uri = Uri.tryParse(image);
    if (uri?.hasScheme == true) return image;
    return Uri.parse(ApiConfig.shopBaseUrl).resolve(image).toString();
  }
}
