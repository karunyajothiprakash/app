import 'package:flutter/foundation.dart';

class WishlistItem {
  final String image;
  final String name;
  final String description;
  final List<String> packs;

  WishlistItem({
    required this.image,
    required this.name,
    required this.description,
    required this.packs,
  });
}

class WishlistService extends ChangeNotifier {
  // Singleton Pattern
  static final WishlistService _instance = WishlistService._internal();
  factory WishlistService() => _instance;
  WishlistService._internal();

  final List<WishlistItem> _items = [];
  List<WishlistItem> get items => _items;

  bool isFavorite(String name) {
    return _items.any((item) => item.name == name);
  }

  void toggleFavorite(String image, String name, String description, List<String> packs) {
    final int existingIndex = _items.indexWhere((item) => item.name == name);

    if (existingIndex >= 0) {
      _items.removeAt(existingIndex);
    } else {
      _items.add(WishlistItem(
        image: image,
        name: name,
        description: description,
        packs: packs,
      ));
    }
    notifyListeners();
  }
}
