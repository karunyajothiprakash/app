import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';

class AdminDashboardPage extends StatefulWidget {
  final String userName;
  const AdminDashboardPage({super.key, required this.userName});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  // Orders Data
  List<dynamic> allOrders = [];
  bool isLoadingOrders = true;

  // Products Data
  List<dynamic> allProducts = [];
  bool isLoadingProducts = true;
  
  // Available Statuses
  final List<String> statusOptions = [
    "Pending", "Processing", "Shipped", "Delivered", "Paid", "Overdue"
  ];

  @override
  void initState() {
    super.initState();
    _fetchAllOrders();
    _fetchAllProducts();
  }

  // --- API CALLS --- //

  Future<void> _fetchAllOrders() async {
    final res = await ApiService.getAllOrders();
    if (res['success']) {
      setState(() {
        allOrders = res['data'];
        isLoadingOrders = false;
      });
    } else {
      setState(() => isLoadingOrders = false);
      _showToast(res['message'] ?? "Error loading orders", isError: true);
    }
  }

  Future<void> _fetchAllProducts() async {
    final res = await ApiService.getProducts();
    if (res['success']) {
      setState(() {
        allProducts = res['data'];
        isLoadingProducts = false;
      });
    } else {
      setState(() => isLoadingProducts = false);
      _showToast(res['message'] ?? "Error loading products", isError: true);
    }
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    _showLoadingDialog();
    final res = await ApiService.updateOrderStatus(orderId, newStatus);
    if (mounted) Navigator.pop(context); // Close loading dialog
    
    if (res['success']) {
      _showToast(res['message'] ?? "Status updated successfully", isError: false);
      _fetchAllOrders(); // Refresh list to reflect changes
    } else {
      _showToast(res['message'] ?? "Error updating status", isError: true);
    }
  }

  Future<void> _updatePrice(String productId, double newPrice) async {
    _showLoadingDialog();
    final res = await ApiService.updateProductPrice(productId, newPrice);
    if (mounted) Navigator.pop(context); // Close loading dialog
    
    if (res['success']) {
      _showToast(res['message'] ?? "Price updated successfully", isError: false);
      _fetchAllProducts(); // Refresh list to reflect changes
    } else {
      _showToast(res['message'] ?? "Error updating price", isError: true);
    }
  }

  void _handleLogout() async {
    await ApiService.logout();
    if (mounted) {
      context.go('/login');
    }
  }

  // --- HELPERS --- //

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)));
      },
    );
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Paid':
      case 'Delivered': return Colors.green;
      case 'Pending':
      case 'Processing': return Colors.orange;
      case 'Shipped': return Colors.blue;
      case 'Overdue': return Colors.red;
      default: return Colors.grey;
    }
  }

  // --- DIALOGS --- //

  void _showStatusDialog(String orderId, String currentStatus) {
    String selectedStatus = currentStatus;
    if (!statusOptions.contains(selectedStatus)) selectedStatus = "Pending";

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Update Order Status", style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text("Order #$orderId"),
                   const SizedBox(height: 16),
                   DropdownButtonFormField<String>(
                    value: selectedStatus,
                    items: statusOptions.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                    onChanged: (newValue) => setDialogState(() => selectedStatus = newValue!),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  )
                ],
              ),
              actions: [
                TextButton(
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                  child: const Text("Update", style: TextStyle(color: Colors.white)),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _updateStatus(orderId, selectedStatus);
                  },
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _showPriceDialog(String productId, String productName, double currentPrice) {
    TextEditingController priceCtrl = TextEditingController(text: currentPrice.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Update Product Price", style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(productName, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: "New Price (₹)",
                  prefixIcon: const Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              )
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
              child: const Text("Save Price", style: TextStyle(color: Colors.white)),
              onPressed: () {
                double? parsed = double.tryParse(priceCtrl.text);
                if (parsed != null) {
                  Navigator.of(context).pop();
                  _updatePrice(productId, parsed);
                } else {
                  _showToast("Invalid price format", isError: true);
                }
              },
            ),
          ],
        );
      },
    );
  }


  // --- BUILD METODS --- //

  Widget _buildOrdersTab() {
    if (isLoadingOrders) return const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)));
    if (allOrders.isEmpty) return const Center(child: Text("No orders found in the system.", style: TextStyle(color: Colors.grey, fontSize: 16)));

    return RefreshIndicator(
      onRefresh: _fetchAllOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allOrders.length,
        itemBuilder: (context, index) {
          final o = allOrders[index];
          final status = o['status'] ?? "Pending";
          final color = _getStatusColor(status);
          
          String itemsSummary = "";
          if (o['items'] != null) {
            for (var i in o['items']) {
              itemsSummary += "• ${i['name']} (${i['volume']} ${i['unit']})\n";
            }
          }
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Order #${o['order_id'] ?? "UNKNOWN"}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.person_outline, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(o['user_email'] ?? "Unknown Buyer", style: const TextStyle(color: Colors.black87, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text("Placed on ${o['created_at'] != null ? o['created_at'].toString().split(" ")[0] : "N/A"}", style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F8E9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFC8E6C9)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 16, color: Color(0xFF2E7D32)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          itemsSummary.trim(),
                          style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showStatusDialog(o['order_id'], status),
                    icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                    label: const Text("Update Status", style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPricingTab() {
    if (isLoadingProducts) return const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)));
    if (allProducts.isEmpty) return const Center(child: Text("No products found in DB.", style: TextStyle(color: Colors.grey, fontSize: 16)));

    return RefreshIndicator(
      onRefresh: _fetchAllProducts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: allProducts.length,
        itemBuilder: (context, index) {
          final p = allProducts[index];
          final price = p['price']?.toDouble() ?? 0.0;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                // Product Image Handle
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(color: const Color(0xFFF1F8E9), borderRadius: BorderRadius.circular(10)),
                  child: Image.asset(p['image'] ?? 'assets/logo.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 14),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p['name'] ?? "Unknown", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 6),
                      Text("Current Price: ₹${price.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFF1B5E20), fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // Update Button
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF1B5E20)),
                  onPressed: () => _showPriceDialog(p['id'], p['name'] ?? "Unknown", price),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF1F8E9),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text("Admin Dashboard", style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Color(0xFF1B5E20),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF1B5E20),
            tabs: [
              Tab(text: "Orders"),
              Tab(text: "Pricing"),
            ],
          ),
          actions: [
            IconButton(
               icon: const Icon(Icons.logout, color: Colors.red),
               onPressed: _handleLogout,
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildOrdersTab(),
            _buildPricingTab(),
          ],
        ),
      ),
    );
  }
}
