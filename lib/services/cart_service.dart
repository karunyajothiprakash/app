import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartItem {
  final String image;
  final String name;
  final String packSize;
  int quantity;

  CartItem({
    required this.image,
    required this.name,
    required this.packSize,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'image': image,
      'name': name,
      'packSize': packSize,
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      image: map['image'],
      name: map['name'],
      packSize: map['packSize'],
      quantity: map['quantity'],
    );
  }
}

class CartService extends ChangeNotifier {
  // Singleton Pattern
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  
  CartService._internal() {
    _loadCart();
  }

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  final List<CartItem> _items = [];
  List<CartItem> get items => _items;

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedCart = jsonEncode(_items.map((item) => item.toMap()).toList());
    await prefs.setString('shopping_cart', encodedCart);
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartString = prefs.getString('shopping_cart');
    if (cartString != null && cartString.isNotEmpty) {
      final List<dynamic> decodedList = jsonDecode(cartString);
      _items.clear();
      _items.addAll(decodedList.map((item) => CartItem.fromMap(item as Map<String, dynamic>)));
    }
    
    _isLoaded = true;
    notifyListeners();
  }

  int get totalQuantity {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  void addItem(String image, String name, String packSize, int quantity) {
    final int existingIndex = _items.indexWhere(
        (item) => item.name == name && item.packSize == packSize);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
      if (_items[existingIndex].quantity <= 0) {
        _items.removeAt(existingIndex);
      }
    } else if (quantity > 0) {
      _items.add(CartItem(
        image: image,
        name: name,
        packSize: packSize,
        quantity: quantity,
      ));
    }
    notifyListeners();
    _saveCart();
  }

  void removeItem(CartItem item) {
    _items.remove(item);
    notifyListeners();
    _saveCart();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }
}
