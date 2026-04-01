import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/cart_service.dart';
import '../services/api_service.dart';

class BuyerOrderBookingPage extends StatefulWidget {
  final String? initialProduct;
  const BuyerOrderBookingPage({super.key, this.initialProduct});

  @override
  State<BuyerOrderBookingPage> createState() =>
      _BuyerOrderBookingPageState();
}

class _BuyerOrderBookingPageState extends State<BuyerOrderBookingPage> {
  String? selectedProduct;
  Map<String, TextEditingController> cartVolumeControllers = {};
  Map<String, String> cartUnits = {};

  @override
  void initState() {
    super.initState();
    selectedProduct = widget.initialProduct;
    // Initialize controllers for any cart items
    for (var item in CartService().items) {
      cartVolumeControllers[item.name] = TextEditingController(text: item.quantity.toString());
      cartUnits[item.name] = "MT";
    }
  }
  String unit = "MT";
  DateTime? deliveryDate;

  final products = [
    "Tender Coconut",
    "Green Coconut",
    "Husked Coconut",
    "Semi-Husked Coconut",
    "Dehusked Coconut",
    "Fresh Organic Coconut",
    "Fresh Tomatoes",
    "Watermelon",
    "Black Diamond Watermelon",
    "Cart Order [Multi-Item]",
    "Cart Order Checkout"
  ];

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() => deliveryDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // ================= HEADER WITH BACK BUTTON =================
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 16, 16),
                child: Row(
                  children: [

                    IconButton(
                      icon: const Icon(Icons.arrow_back,
                          color: Color(0xFF1B5E20)),
                      onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
                    ),

                    Image.asset("assets/logo.png", height: 50),

                    const Spacer(),

                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFE8F5E9),
                      child: Icon(Icons.person, color: Color(0xFF2E7D32)),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.notifications_none),
                    const SizedBox(width: 10),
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
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order Booking",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Please fill out the form below to place your bulk order request.",
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ================= FORM CARD =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      if (selectedProduct != null && selectedProduct!.contains("Cart Order")) ...[
                        const Text(
                          "Cart Summary",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F8E9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFC8E6C9)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: CartService().items.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.shopping_bag, size: 16, color: Color(0xFF2E7D32)),
                                      const SizedBox(width: 6),
                                      Expanded(child: Text("${item.name} (${item.packSize})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SizedBox(
                                          height: 42,
                                          child: TextField(
                                            controller: cartVolumeControllers[item.name],
                                            keyboardType: TextInputType.number,
                                            decoration: InputDecoration(
                                              hintText: "Enter volume...",
                                              filled: true,
                                              fillColor: Colors.white,
                                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        height: 42,
                                        padding: const EdgeInsets.symmetric(horizontal: 10),
                                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: cartUnits[item.name] ?? "MT",
                                            items: const [
                                              DropdownMenuItem(value: "MT", child: Text("MT")),
                                              DropdownMenuItem(value: "KG", child: Text("KG")),
                                              DropdownMenuItem(value: "Ton", child: Text("Ton")),
                                            ],
                                            onChanged: (v) => setState(() => cartUnits[item.name] = v!),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        const Text(
                          "Select Product",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        buildDropdown(
                          hint: "Select product...",
                          value: selectedProduct,
                          items: products,
                          onChanged: (v) => setState(() => selectedProduct = v),
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          "Enter Total Shipment Volume (Quantity)",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: buildTextField("Enter bulk quantity"),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F4F7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: unit,
                                  items: const [
                                    DropdownMenuItem(
                                        value: "MT", child: Text("MT")),
                                    DropdownMenuItem(
                                        value: "KG", child: Text("KG")),
                                    DropdownMenuItem(
                                        value: "Ton", child: Text("Ton")),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => unit = v!),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                      ],

                      const Text(
                        "Specify Requirements",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),

                      buildTextField(
                        "Enter your requirements...",
                        maxLines: 4,
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        "Select Required Delivery Date",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),

                      GestureDetector(
                        onTap: pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F4F7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  deliveryDate == null
                                      ? "Select delivery date..."
                                      : deliveryDate!
                                          .toString()
                                          .split(" ")[0],
                                ),
                              ),
                              const Icon(Icons.calendar_today,
                                  color: Color(0xFF2E7D32)),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () async {
                            if (selectedProduct == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please select a product first.")),
                              );
                              return;
                            }
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Connecting to Shastika Backend to secure your order...")),
                            );

                            List<Map<String, dynamic>> items = [];

                            if (selectedProduct!.contains("Cart Order")) {
                              for (var item in CartService().items) {
                                items.add({
                                  "name": item.name,
                                  "packSize": item.packSize,
                                  "volume": cartVolumeControllers[item.name]?.text ?? "1",
                                  "unit": cartUnits[item.name] ?? "MT"
                                });
                              }
                            } else {
                              items.add({
                                "name": selectedProduct,
                                "packSize": "Custom Bulk",
                                "volume": "1",
                                "unit": "Unit"
                              });
                            }

                            Map<String, dynamic> payload = {
                              "items": items,
                              "requirements": "Standard checkout", // In future: bind to a remarks TextField
                              "delivery_date": deliveryDate?.toString().split(" ")[0] ?? "Not specified",
                              "delivery_address": "Default Warehouse Address",
                            };

                            final res = await ApiService.placeOrder(payload);

                            if (res['success']) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Order saved successfully to Database!"), backgroundColor: Colors.green),
                                );
                              }
                              if (selectedProduct!.contains("Cart Order")) {
                                CartService().clearCart();
                              }
                              Future.delayed(const Duration(milliseconds: 1500), () {
                                if (mounted) {
                                  if (context.canPop()) {
                                    context.pop();
                                  } else {
                                    context.go('/dashboard');
                                  }
                                }
                              });
                            } else {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(res['message'] ?? "Failed to save order."), backgroundColor: Colors.red),
                                );
                              }
                            }
                          },
                          child: const Text(
                            "Submit Order Request",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      const Center(
                        child: Text(
                          "Your order request will be reviewed by our team.\nYou will receive confirmation once approved.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 13, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================

  Widget buildTextField(String hint, {int maxLines = 1}) {
    return TextField(
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F4F7),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint),
          isExpanded: true,
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
