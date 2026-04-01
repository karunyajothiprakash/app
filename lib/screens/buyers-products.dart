import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/cart_service.dart';
import '../services/wishlist_service.dart';
import '../services/api_service.dart';

class BuyerProductsPage extends StatefulWidget {
  final String? categoryFilter;
  const BuyerProductsPage({super.key, this.categoryFilter});

  @override
  State<BuyerProductsPage> createState() => _BuyerProductsPageState();
}

class _BuyerProductsPageState extends State<BuyerProductsPage> {
  List<dynamic> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    final res = await ApiService.getProducts();
    if (res['success']) {
      setState(() {
        products = res['data'];
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Error loading products")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> displayProducts = products;
    if (widget.categoryFilter != null) {
      displayProducts = products.where((p) => p['category'] == widget.categoryFilter).toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER =====
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 16, 12),
              child: Row(
                children: [
                   IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF1B5E20)),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
                  ),
                  Image.asset("assets/logo.png", height: 50),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.categoryFilter ?? "Products",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: WishlistService(),
                    builder: (context, _) {
                      final count = WishlistService().items.length;
                      return Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.favorite_border, color: Color(0xFF1B5E20)),
                            onPressed: () => context.push('/wishlist'),
                          ),
                          if (count > 0)
                            Positioned(
                              right: 4, top: 4,
                              child: CircleAvatar(
                                radius: 8, backgroundColor: Colors.red,
                                child: Text("$count", style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            )
                        ],
                      );
                    }
                  ),
                  AnimatedBuilder(
                    animation: CartService(),
                    builder: (context, _) {
                      final count = CartService().totalQuantity;
                      return Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF1B5E20)),
                            onPressed: () => context.push('/cart'),
                          ),
                          if (count > 0)
                            Positioned(
                              right: 4, top: 4,
                              child: CircleAvatar(
                                radius: 8, backgroundColor: Colors.red,
                                child: Text("$count", style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            )
                        ],
                      );
                    }
                  ),
                ],
              ),
            ),

            // ===== SEARCH BAR =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search for products...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ===== PRODUCT LIST =====
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)))
                  : displayProducts.isEmpty
                      ? const Center(child: Text("No products found.", style: TextStyle(color: Colors.grey)))
                      : RefreshIndicator(
                          onRefresh: _fetchProducts,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            itemCount: displayProducts.length,
                            itemBuilder: (context, index) {
                              final p = displayProducts[index];
                              return ProductCard(
                                image: p['image'] ?? 'assets/logo.png',
                                name: p['name'] ?? "Unknown",
                                description: p['description'] ?? "",
                                packs: List<String>.from(p['packs'] ?? []),
                                price: p['price']?.toDouble() ?? 0.0,
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// ================= PRODUCT CARD =======================
// ======================================================

class ProductCard extends StatefulWidget {
  final String image;
  final String name;
  final String description;
  final List<String> packs;
  final double price;

  const ProductCard({
    super.key,
    required this.image,
    required this.name,
    required this.description,
    required this.packs,
    required this.price,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  String? selectedPack;

  @override
  void initState() {
    super.initState();
    if (widget.packs.isNotEmpty) selectedPack = widget.packs.first;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([WishlistService(), CartService()]),
      builder: (context, _) {
        final isFav = WishlistService().isFavorite(widget.name);
        int cartQty = 0;
        try {
          cartQty = CartService().items.firstWhere((item) => item.name == widget.name && item.packSize == (selectedPack ?? "Standard")).quantity;
        } catch(e) {}
        
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== IMAGE + DETAILS =====
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // IMAGE
                  Stack(
                    children: [
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F8E9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(widget.image, fit: BoxFit.contain),
                      ),
                      Positioned(
                        top: -5,
                        right: -5,
                        child: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : Colors.grey,
                          ),
                          onPressed: () {
                            WishlistService().toggleFavorite(
                              widget.image, widget.name, widget.description, widget.packs
                            );
                            ScaffoldMessenger.of(context).hideCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isFav ? "Removed from Wishlist" : "Added to Wishlist"),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  // DETAILS
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("₹${widget.price.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16, color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(widget.description, style: const TextStyle(fontSize: 13, color: Colors.black54)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // ===== PACK OPTIONS =====
              if (widget.packs.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.packs.map((p) => ChoiceChip(
                    label: Text(p, style: TextStyle(fontSize: 12, color: selectedPack == p ? Colors.white : Colors.black87)),
                    selected: selectedPack == p,
                    selectedColor: const Color(0xFF2E7D32),
                    backgroundColor: const Color(0xFFE8F5E9),
                    showCheckmark: false,
                    onSelected: (val) {
                      if (val) setState(() => selectedPack = p);
                    },
                  )).toList(),
                ),
              
              if (widget.packs.isNotEmpty) const SizedBox(height: 14),
              
              // ===== ORDER SECTION =====
              Row(
                children: [
                  Expanded(
                    child: (cartQty == 0)
                        ? SizedBox(
                            height: 42,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: () {
                                CartService().addItem(widget.image, widget.name, selectedPack ?? "Standard", 1);
                                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${widget.name} added to Cart!"), 
                                    backgroundColor: Colors.green,
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 18),
                              label: const Text("Add to Cart", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                            ),
                          )
                        : Container(
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              border: Border.all(color: const Color(0xFF2E7D32)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, color: Color(0xFF2E7D32)),
                                  onPressed: () => CartService().addItem(widget.image, widget.name, selectedPack ?? "Standard", -1),
                                ),
                                Text(
                                  "$cartQty in Cart",
                                  style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, color: Color(0xFF2E7D32)),
                                  onPressed: () => CartService().addItem(widget.image, widget.name, selectedPack ?? "Standard", 1),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        );
      }
    );
  }
}
