import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kids_mart/api/shop_api.dart';
import 'package:kids_mart/models/category.dart';
import 'package:kids_mart/models/product.dart';

String normalizePhone(String value) {
  const myanmarDigits = '၀၁၂၃၄၅၆၇၈၉';
  final converted = value.trim().split('').map((digit) {
    final index = myanmarDigits.indexOf(digit);
    return index == -1 ? digit : index.toString();
  }).join();
  return converted.replaceAll(RegExp(r'[\s()-]'), '');
}

bool isValidPhone(String value) {
  final phone = normalizePhone(value);
  return RegExp(r'^\+?\d{7,20}$').hasMatch(phone);
}

class SavedAddress {
  final String id, recipient, phone, address, city;
  const SavedAddress({
    required this.id,
    required this.recipient,
    required this.phone,
    required this.address,
    this.city = 'Yangon',
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'recipient': recipient,
    'phone': phone,
    'address': address,
    'city': city,
  };
  factory SavedAddress.fromJson(Map<String, dynamic> j) => SavedAddress(
    id: j['id'] as String,
    recipient: j['recipient'] as String,
    phone: j['phone'] as String,
    address: j['address'] as String,
    city: j['city'] as String? ?? 'Yangon',
  );
  String get summary => '$recipient\n$phone\n$address';
}

class OrderLine {
  final String productId, title;
  final int quantity, unitCents;
  const OrderLine({
    required this.productId,
    required this.title,
    required this.quantity,
    required this.unitCents,
  });
  int get totalCents => quantity * unitCents;
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'title': title,
    'quantity': quantity,
    'unitCents': unitCents,
  };
  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
    productId: j['productId'] as String,
    title: j['title'] as String,
    quantity: j['quantity'] as int,
    unitCents: j['unitCents'] as int,
  );
}

class SavedOrder {
  final String id;
  final DateTime createdAt;
  final List<OrderLine> lines;
  final SavedAddress address;
  final int? totalCentsOverride;
  final String status;
  final bool isRemote;
  SavedOrder({
    required this.id,
    required this.createdAt,
    required List<OrderLine> lines,
    required this.address,
    this.totalCentsOverride,
    this.status = 'saved',
    this.isRemote = false,
  }) : lines = List.unmodifiable(lines);
  int get totalCents =>
      totalCentsOverride ?? lines.fold(0, (sum, line) => sum + line.totalCents);
  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'lines': lines.map((e) => e.toJson()).toList(),
    'address': address.toJson(),
    'totalCentsOverride': totalCentsOverride,
    'status': status,
    'isRemote': isRemote,
  };
  factory SavedOrder.fromJson(Map<String, dynamic> j) => SavedOrder(
    id: j['id'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    lines: (j['lines'] as List)
        .map((e) => OrderLine.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    address: SavedAddress.fromJson(
      Map<String, dynamic>.from(j['address'] as Map),
    ),
    totalCentsOverride: j['totalCentsOverride'] as int?,
    status: j['status'] as String? ?? 'saved',
    isRemote: j['isRemote'] as bool? ?? false,
  );
}

class AppNotification {
  final String id, orderId;
  final DateTime createdAt;
  const AppNotification({
    required this.id,
    required this.orderId,
    required this.createdAt,
  });
  String get title => 'Order saved';
  String get message =>
      'Your order $orderId was saved on this device. No payment was collected.';
}

class AppStore extends ChangeNotifier {
  static const storageKey = 'kids_mart.account.v1';
  final Future<bool> Function(String)? _persist;
  List<Product> _catalog;
  List<Category> _categories;
  String _name = '', _email = '', _accessToken = '';
  int _sessionVersion = 0;
  final Map<String, int> _cart = {};
  final Set<String> _wishlist = {};
  final List<SavedAddress> _addresses = [];
  final List<SavedOrder> _orders = [];
  final Set<String> _readNotificationIds = {};
  String? _defaultAddressId;
  Future<void> _pending = Future<void>.value();

  AppStore({
    SharedPreferences? preferences,
    Future<bool> Function(String)? persist,
    List<Product>? catalog,
    List<Category>? categories,
  }) : _persist =
           persist ??
           (preferences == null
               ? null
               : (value) => preferences.setString(storageKey, value)),
       _catalog = catalog ?? const [],
       _categories = categories ?? const [] {
    final raw = preferences?.getString(storageKey);
    if (raw != null) _restore(jsonDecode(raw) as Map<String, dynamic>);
  }
  static Future<AppStore> open() async {
    final store = AppStore(preferences: await SharedPreferences.getInstance());
    await Future.wait([store.refreshCatalog(), store.refreshProfile()]);
    await store.refreshOrders();
    return store;
  }

  String get name => _name;
  String get email => _email;
  bool get isSignedIn => _accessToken.isNotEmpty;
  int get sessionVersion => _sessionVersion;
  String get accessToken => _accessToken;
  List<Product> get catalog => List.unmodifiable(_catalog);
  List<Category> get categories => List.unmodifiable(_categories);
  Map<String, int> get cart => Map.unmodifiable(_cart);
  List<Product> get cartProducts =>
      catalog.where((p) => _cart.containsKey(p.id)).toList();
  List<Product> get wishlistProducts =>
      catalog.where((p) => _wishlist.contains(p.id)).toList();
  List<SavedAddress> get addresses => List.unmodifiable(_addresses);
  List<SavedOrder> get orders => List.unmodifiable(_orders);
  List<AppNotification> get notifications => _orders
      .map(
        (order) => AppNotification(
          id: 'order:${order.id}',
          orderId: order.id,
          createdAt: order.createdAt,
        ),
      )
      .toList(growable: false);
  bool isNotificationRead(String id) => _readNotificationIds.contains(id);
  int get unreadNotificationCount =>
      notifications.where((item) => !isNotificationRead(item.id)).length;
  SavedAddress? get defaultAddress =>
      _addresses.where((a) => a.id == _defaultAddressId).firstOrNull;
  int get cartCount => _cart.values.fold(0, (sum, count) => sum + count);
  int get totalCents => cartProducts.fold(
    0,
    (sum, p) => sum + (p.price * 100).round() * _cart[p.id]!,
  );
  bool isFavourite(Product product) => _wishlist.contains(product.id);

  Map<String, dynamic> _snapshot() => {
    'name': _name,
    'email': _email,
    'accessToken': _accessToken,
    'cart': Map<String, int>.from(_cart),
    'wishlist': _wishlist.toList(),
    'addresses': _addresses.map((a) => a.toJson()).toList(),
    'defaultAddressId': _defaultAddressId,
    'orders': _orders.map((o) => o.toJson()).toList(),
    'readNotificationIds': _readNotificationIds.toList(),
  };
  void _restore(Map<String, dynamic> j) {
    _readNotificationIds
      ..clear()
      ..addAll((j['readNotificationIds'] as List? ?? []).cast<String>());
    _name = j['name'] as String? ?? '';
    _email = j['email'] as String? ?? '';
    _accessToken = j['accessToken'] as String? ?? '';
    _cart.clear();
    for (final entry in Map<String, dynamic>.from(
      j['cart'] as Map? ?? {},
    ).entries) {
      final count = entry.value as int;
      if (count > 0 && catalog.any((p) => p.id == entry.key)) {
        _cart[entry.key] = count.clamp(1, 99);
      }
    }
    _wishlist
      ..clear()
      ..addAll((j['wishlist'] as List? ?? []).cast<String>());
    _addresses
      ..clear()
      ..addAll(
        (j['addresses'] as List? ?? []).map(
          (a) => SavedAddress.fromJson(Map<String, dynamic>.from(a as Map)),
        ),
      );
    _defaultAddressId = j['defaultAddressId'] as String?;
    _orders
      ..clear()
      ..addAll(
        (j['orders'] as List? ?? []).map(
          (o) => SavedOrder.fromJson(Map<String, dynamic>.from(o as Map)),
        ),
      );
  }

  Future<void> _change(VoidCallback update) {
    final operation = _pending.then((_) async {
      final before = _snapshot();
      try {
        update();
        if (_persist != null && !await _persist(jsonEncode(_snapshot()))) {
          throw StateError('Could not save changes');
        }
      } catch (_) {
        _restore(before);
        notifyListeners();
        rethrow;
      }
      notifyListeners();
    });
    _pending = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> saveProfile(String name, String email) => _change(() {
    if (name.trim().isEmpty ||
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim())) {
      throw ArgumentError('Enter your name and a valid email');
    }
    _name = name.trim();
    _email = email.trim();
  });
  Future<void> saveSession({
    required String name,
    required String email,
    required String accessToken,
  }) => _change(() {
    if (accessToken.isEmpty) throw ArgumentError('Missing access token');
    _name = name.trim();
    _email = email.trim();
    _accessToken = accessToken;
    _sessionVersion++;
  });
  Future<void> signOut() => _change(() {
    _name = '';
    _email = '';
    _accessToken = '';
    _sessionVersion++;
  });
  Future<void> refreshProfile() async {
    if (!isSignedIn) return;
    try {
      final response = await ShopApi(accessToken: _accessToken).me();
      if (response is! Map) return;
      final root = Map<String, dynamic>.from(response);
      final rawUser = root['data'] ?? root['user'] ?? root;
      if (rawUser is! Map) return;
      final user = Map<String, dynamic>.from(rawUser);
      final name = user['name']?.toString().trim();
      final email = user['email']?.toString().trim();
      if ((name == null || name.isEmpty) && (email == null || email.isEmpty)) {
        return;
      }
      await _change(() {
        if (name != null && name.isNotEmpty) _name = name;
        if (email != null && email.isNotEmpty) _email = email;
      });
    } catch (_) {
      // Keep the saved profile visible when the API is unavailable.
    }
  }

  Future<void> refreshCatalog() async {
    try {
      final api = ShopApi();
      final responses = await Future.wait([
        api.categories(),
        api.products(limit: 100),
      ]);
      final categoryResponse = Map<String, dynamic>.from(responses[0] as Map);
      final productResponse = Map<String, dynamic>.from(responses[1] as Map);
      final categoryItems = (categoryResponse['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final productItems = (productResponse['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      const colors = [
        Color(0xFFFFE7A8),
        Color(0xFFDCEEFF),
        Color(0xFFFFDAE1),
        Color(0xFFD1F4E8),
      ];
      const icons = [
        Icons.shopping_bag_rounded,
        Icons.auto_awesome_rounded,
        Icons.toys_rounded,
        Icons.menu_book_rounded,
      ];
      _categories = [
        for (var index = 0; index < categoryItems.length; index++)
          Category(
            categoryItems[index]['name'] as String? ?? 'Category',
            categoryItems[index]['name'] as String? ?? 'Category',
            icons[index % icons.length],
            colors[index % colors.length],
            id: categoryItems[index]['id'].toString(),
          ),
      ];
      final colorForCategory = <String, Color>{
        for (var index = 0; index < _categories.length; index++)
          _categories[index].id: colors[index % colors.length],
      };
      _catalog = [
        for (var index = 0; index < productItems.length; index++)
          Product(
            productItems[index]['name'] as String? ?? 'Product',
            productItems[index]['category_name'] as String? ?? '',
            double.tryParse(productItems[index]['price'].toString()) ?? 0,
            icons[index % icons.length],
            colorForCategory[productItems[index]['category_id'].toString()] ??
                colors[index % colors.length],
            id: productItems[index]['id'].toString(),
            categoryId: productItems[index]['category_id'].toString(),
            description: productItems[index]['description'] as String? ?? '',
            imageUrl: productItems[index]['image_url'] as String?,
            imageUrls: Product.imageUrlsFromJson(productItems[index]),
          ),
      ];
      notifyListeners();
    } catch (_) {
      // Keep the current API data visible. The app deliberately has no demo
      // catalog, so an unavailable API results in an empty product state.
    }
  }

  Future<void> refreshOrders() async {
    if (!isSignedIn) return;
    try {
      final response = await ShopApi(
        accessToken: _accessToken,
      ).orders(limit: 100);
      final data = Map<String, dynamic>.from(response as Map);
      final rows = (data['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
      final remoteOrders = rows.map((row) {
        final total = double.tryParse(row['total'].toString()) ?? 0;
        return SavedOrder(
          id: row['order_number']?.toString() ?? row['id'].toString(),
          createdAt:
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
          lines: const [],
          address: const SavedAddress(
            id: 'remote',
            recipient: '',
            phone: '',
            address: '',
          ),
          totalCentsOverride: (total * 100).round(),
          status: row['status']?.toString() ?? 'pending',
          isRemote: true,
        );
      }).toList();
      _orders.removeWhere((order) => order.isRemote);
      _orders.insertAll(0, remoteOrders);
      notifyListeners();
    } catch (_) {
      // Keep locally saved orders visible when the API cannot be reached.
    }
  }

  Future<void> markNotificationRead(String id) => _change(() {
    if (!notifications.any((item) => item.id == id)) {
      throw ArgumentError('Notification not found');
    }
    _readNotificationIds.add(id);
  });
  Future<void> markAllNotificationsRead() => _change(() {
    _readNotificationIds.addAll(notifications.map((item) => item.id));
  });
  Future<void> addToCart(Product product, {int quantity = 1}) => _change(() {
    if (!catalog.any((p) => p.id == product.id) || quantity < 1) {
      throw ArgumentError('Invalid product or quantity');
    }
    final next = (_cart[product.id] ?? 0) + quantity;
    if (next > 99) throw StateError('Maximum quantity is 99');
    _cart[product.id] = next;
  });
  Future<void> setQuantity(Product product, int quantity) => _change(() {
    if (quantity < 0 || quantity > 99) {
      throw ArgumentError('Quantity must be between 0 and 99');
    }
    if (quantity == 0) {
      _cart.remove(product.id);
    } else if (catalog.any((p) => p.id == product.id)) {
      _cart[product.id] = quantity;
    }
  });
  Future<void> toggleFavourite(Product product) => _change(() {
    if (!catalog.any((p) => p.id == product.id)) {
      throw ArgumentError('Unknown product');
    }
    if (!_wishlist.remove(product.id)) _wishlist.add(product.id);
  });
  Future<void> saveAddress(SavedAddress address) => _change(() {
    if (address.recipient.trim().isEmpty ||
        address.address.trim().isEmpty ||
        !isValidPhone(address.phone)) {
      throw ArgumentError('Enter a name, phone number and address');
    }
    final normalized = SavedAddress(
      id: address.id,
      recipient: address.recipient.trim(),
      phone: normalizePhone(address.phone),
      address: address.address.trim(),
      city: address.city.trim().isEmpty ? 'Yangon' : address.city.trim(),
    );
    final index = _addresses.indexWhere((a) => a.id == normalized.id);
    if (index < 0) {
      _addresses.add(normalized);
    } else {
      _addresses[index] = normalized;
    }
    _defaultAddressId ??= normalized.id;
  });
  Future<void> removeAddress(String id) => _change(() {
    _addresses.removeWhere((a) => a.id == id);
    if (_defaultAddressId == id) _defaultAddressId = _addresses.firstOrNull?.id;
  });
  Future<void> setDefaultAddress(String id) => _change(() {
    if (!_addresses.any((a) => a.id == id)) {
      throw ArgumentError('Address not found');
    }
    _defaultAddressId = id;
  });
  Future<SavedOrder> checkout() async {
    if (!isSignedIn) throw StateError('Sign in is required');
    if (_cart.isEmpty) throw StateError('Your cart is empty');
    final address = defaultAddress;
    if (address == null) throw StateError('Add a delivery address first');
    final api = ShopApi(accessToken: _accessToken);
    final existing = Map<String, dynamic>.from(await api.cart() as Map);
    final serverItems = (existing['data'] as Map)['items'] as List;
    final serverIds = <int>{
      for (final item in serverItems) (item as Map)['product_id'] as int,
    };
    final localIds = cartProducts
        .map((product) => int.tryParse(product.id))
        .whereType<int>()
        .toSet();
    for (final productId in serverIds.difference(localIds)) {
      await api.removeCartItem(productId);
    }
    for (final product in cartProducts) {
      final productId = int.tryParse(product.id);
      if (productId == null) throw StateError('Invalid product');
      final quantity = _cart[product.id]!;
      if (serverIds.contains(productId)) {
        await api.updateCartItem(productId: productId, quantity: quantity);
      } else {
        await api.addToCart(productId: productId, quantity: quantity);
      }
    }
    final addressResponse = await api.addAddress(
      label: 'Home',
      recipientName: address.recipient,
      phone: address.phone,
      addressLine1: address.address,
      city: address.city,
      isDefault: true,
    );
    final addressData = Map<String, dynamic>.from(
      (addressResponse as Map)['data'] as Map,
    );
    final orderResponse = await api.createOrder(
      addressId: addressData['id'] as int,
      paymentMethod: 'cod',
    );
    final orderData = Map<String, dynamic>.from(
      (orderResponse as Map)['data'] as Map,
    );
    SavedOrder? order;
    await _change(() {
      if (_cart.isEmpty) throw StateError('Your cart is empty');
      final now = DateTime.now();
      order = SavedOrder(
        id:
            orderData['order_number']?.toString() ??
            'ORD-${now.microsecondsSinceEpoch}',
        createdAt: now,
        address: address,
        status: orderData['status']?.toString() ?? 'pending',
        isRemote: true,
        lines: cartProducts
            .map(
              (p) => OrderLine(
                productId: p.id,
                title: p.title,
                quantity: _cart[p.id]!,
                unitCents: (p.price * 100).round(),
              ),
            )
            .toList(),
      );
      _orders.insert(0, order!);
      _cart.clear();
    });
    return order!;
  }
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
    : _store = store,
      super(notifier: store);
  final AppStore _store;
  static AppStore? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()?._store;
  static AppStore of(BuildContext context) {
    final store = maybeOf(context);
    assert(store != null, 'AppScope is required');
    return store!;
  }
}

Future<bool> saveAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    if (context.mounted && success != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
    }
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save changes. Please try again.'),
        ),
      );
    }
    return false;
  }
}
