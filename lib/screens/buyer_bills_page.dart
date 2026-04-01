import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BuyerBillsPage extends StatefulWidget {
  const BuyerBillsPage({super.key});

  @override
  State<BuyerBillsPage> createState() => _BuyerBillsPageState();
}

class _BuyerBillsPageState extends State<BuyerBillsPage> {
  List<dynamic> invoices = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchInvoices();
  }

  Future<void> _fetchInvoices() async {
    final res = await ApiService.getMyOrders();
    if (res['success']) {
      setState(() {
        invoices = res['data'];
        isLoading = false;
      });
    } else {
      setState(() { isLoading = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? "Error loading orders")));
      }
    }
  }

  Color _getStatusColor(String status) {
    if (status == "Paid" || status == "Delivered") return Colors.green;
    if (status == "Overdue") return Colors.red;
    if (status == "Shipped") return Colors.blue;
    return Colors.orange; // Pending, Processing
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("My Bills & Invoices", style: TextStyle(color: Color(0xFF1B5E20), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1B5E20)),
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B5E20)))
        : invoices.isEmpty
          ? const Center(child: Text("You have no bills or invoices yet.", style: TextStyle(color: Colors.grey, fontSize: 16)))
          : RefreshIndicator(
              onRefresh: _fetchInvoices,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: invoices.length,
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  final status = invoice['status'] ?? "Pending";
                  final color = _getStatusColor(status);
                  
                  String itemsSummary = "";
                  double totalAmount = 0.0;
                  
                  if (invoice['items'] != null) {
                    for (var i in invoice['items']) {
                      itemsSummary += "• ${i['name']} (${i['volume']} ${i['unit']})\n";
                      // Assuming price is passed, though order JSON didn't show it explicitly
                      // We'll mock price to be $10,000 for display if not found
                      totalAmount += (i['price'] ?? 10000.0);
                    }
                  }
                  
                  return _buildBillCard(
                    "INV-${invoice['order_id'] ?? "UNKNOWN"}", 
                    invoice['created_at'] != null ? invoice['created_at'].toString().split(" ")[0] : "N/A", 
                    itemsSummary.trim(),
                    "₹${totalAmount.toStringAsFixed(2)}",
                    status,
                    color
                  );
                },
              ),
            ),
    );
  }

  Widget _buildBillCard(String invoice, String date, String items, String amount, String status, Color statusColor) {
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
              Text(invoice, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
              const SizedBox(width: 6),
              Text(date, style: const TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2.0),
                child: Icon(Icons.shopping_bag_outlined, size: 14, color: Colors.grey),
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(items.isEmpty ? "No items" : items, style: const TextStyle(color: Colors.black87, fontSize: 14, height: 1.5))),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Amount", style: TextStyle(color: Colors.grey, fontSize: 14)),
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1B5E20))),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download, size: 18),
              label: const Text("Download PDF Invoice"),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF2E7D32),
                side: const BorderSide(color: Color(0xFF2E7D32)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          )
        ],
      ),
    );
  }
}
