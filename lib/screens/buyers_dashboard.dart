import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'buyers-products.dart';
import 'buyer_order_booking_page.dart';
import 'buyer_bills_page.dart';
import 'buyer_orders_page.dart';

class BuyerDashboardPage extends StatelessWidget {
  final String userName;
  const BuyerDashboardPage({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // ================= HEADER =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Row(
                  children: [
                    Image.asset("assets/logo.png", height: 60),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "SHASTIKA GLOBAL IMPEX\nPRIVATE LIMITED",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.person, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.notifications_none),
                    const SizedBox(width: 8),
                    const Icon(Icons.menu),
                  ],
                ),
              ),

              // ================= BANNER =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFF1F8E9), Color(0xFFE8F5E9)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Buyer Dashboard",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Welcome, $userName! Here's your dashboard.\nWhat would you like to do?",
                      style: const TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ================= ACTION CARDS =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: buildActionCard(
                            context: context,
                            image: "assets/products-buyer.png",
                            title: "Products",
                            subtitle: "Browse our catalog",
                            buttonText: "View Products",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: buildActionCard(
                            context: context,
                            image: "assets/order booking-buyer.png",
                            title: "Order Booking",
                            subtitle: "Place a new order",
                            buttonText: "Book Order",
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: buildActionCard(
                            context: context,
                            image: "assets/orders-buyers.png",
                            title: "Orders",
                            subtitle: "View your orders",
                            buttonText: "View Orders",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: buildActionCard(
                            context: context,
                            image: "assets/bills-buyer.png",
                            title: "Bills",
                            subtitle: "Manage your bills",
                            buttonText: "View Bills",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ================= CHAT CARD =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        "assets/chat-buyer.png",
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Chat With Us",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Need help? Start a conversation with our team.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 170,
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {},
                          child: const Text(
                            "Chat Now",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================= TOP PRODUCTS =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Top Products",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/products'),
                      child: const Text("View All >", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 210,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    buildProductCard(context, "assets/images/coconut-product.webp", "Coconuts"),
                    buildProductCard(context, "assets/images/banana-product.webp", "Bananas"),
                    buildProductCard(context, "assets/images/pumpkin-product.webp", "Pumpkins"),
                    buildProductCard(context, "assets/images/watermelon-product.webp", "Watermelons"),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ================= ACTION CARD =================

  Widget buildActionCard({
    required BuildContext context,
    required String image,
    required String title,
    required String subtitle,
    required String buttonText,
  }) {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            flex: 6,
            child: Image.asset(image, fit: BoxFit.contain),
          ),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                if (title == "Products") {
                  context.push('/products');
                }

                if (title == "Order Booking") {
                  context.push('/order-booking');
                }

                if (title == "Orders") {
                  context.push('/orders');
                }

                if (title == "Bills") {
                  context.push('/bills');
                }
              },
              child: Text(
                buttonText,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= PRODUCT CARD =================

  Widget buildProductCard(BuildContext context, String image, String name) {
    return GestureDetector(
      onTap: () => context.push(Uri(path: '/products', queryParameters: {'category': name}).toString()),
      child: Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(image, fit: BoxFit.cover, width: double.infinity),
            ),
          ),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: () => context.push(Uri(path: '/products', queryParameters: {'category': name}).toString()),
            child: const Text(
              "View Details",
              style: TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    )); 
  }
}
