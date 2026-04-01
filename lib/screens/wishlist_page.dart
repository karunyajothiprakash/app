import 'package:flutter/material.dart';
import '../services/wishlist_service.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({Key? key}) : super(key: key);

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final WishlistService _wishlist = WishlistService();

  @override
  void initState() {
    super.initState();
    _wishlist.addListener(_update);
  }

  @override
  void dispose() {
    _wishlist.removeListener(_update);
    super.dispose();
  }

  void _update() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text("Wishlist", style: TextStyle(color: Color(0xFF1B5E20))),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1B5E20)),
        elevation: 1,
      ),
      body: _wishlist.items.isEmpty
          ? const Center(child: Text("Your wishlist is empty."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _wishlist.items.length,
              itemBuilder: (context, index) {
                final item = _wishlist.items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Image.asset(item.image, width: 50, height: 50, fit: BoxFit.cover),
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () => _wishlist.toggleFavorite(item.image, item.name, item.description, item.packs),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
