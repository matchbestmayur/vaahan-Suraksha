import 'package:flutter/material.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = {
      'status': 'Cancelled',
      'orderId': '20250711976480016',
      'pickupSlot': '11th Jul, 12:00 PM',
      'payment': 'Cash',
      'company': 'Maruti Suzuki',
      'model': 'Swift',
      'fuel': 'Petrol',
      'regNo': 'HSWIFTP7814335905',
      'image':
      'https://imgs.search.brave.com/NesI6hLIkYvbS6OGVlFtdPCMX8psVeSi9DP9vIJMNuM/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9kMWh2/N2VlOTV6ZnQxaS5j/bG91ZGZyb250Lm5l/dC9jdXN0b20vYmxv/Zy1wb3N0L3N0YW5k/YXJkL2hvbmRhLWNp/dHktcy1jdnQtY2Fy/LXJldmlldy02MjAy/MzI3NjVlZjQxLmpw/Zw',
      'itemTotal': 3098,
      'warrantyFee': 99,
      'grandTotal': 3197
    };

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 6,
        shadowColor: Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Order Details', style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(height: 15),
            _buildSectionCard([
              _buildDetailRow('Order Status', order['status'] as String, color: Colors.orange),
              _buildDashedDivider(),
              _buildDetailRow('Order Id', order['orderId'] as String),
              _buildDetailRow('Pickup Slot', order['pickupSlot'] as String),
              _buildDetailRow('Payment Method', order['payment'] as String, bold: true),
            ]),
            const SizedBox(height: 15),
            _buildCarCard(order),
            const SizedBox(height: 15),
            _buildBillSummary(order),
            const SizedBox(height: 20),
            _buildFaqSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String? value,
      {Color? color, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
          const Spacer(),
          Text(
            value ?? '',
            style: TextStyle(
              fontSize: 14,
              color: color ?? Colors.black,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashWidth = 6.0;
          final dashCount = (constraints.constrainWidth() / (2 * dashWidth)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              dashCount,
                  (_) => SizedBox(
                width: dashWidth,
                height: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Colors.grey),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!, width: 1),
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildCarCard(Map<String, dynamic> order) {
    return Material(
      elevation: 6,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!, width: 1),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: Image.network(order['image'], height: 50, width: 50, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${order['company']} ${order['model']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.local_gas_station, size: 14),
                      const SizedBox(width: 4),
                      Text(order['fuel']),
                      const SizedBox(width: 12),
                      const Icon(Icons.car_repair, size: 14),
                      const SizedBox(width: 4),
                      Text(order['regNo']),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillSummary(Map<String, dynamic> order) {
    return _buildSectionCard([
      const Align(
        alignment: Alignment.centerLeft,
        child: Text('Bill Summary',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      const SizedBox(height: 12),
      _buildDetailRow('Item Total (Incl. of taxes)', '₹ ${order['itemTotal']}'),
      _buildDetailRow('Coupon Discount', '₹ 0'),
      _buildDetailRow('GoApp Money', '₹ 0'),
      _buildDetailRow('Safety & Warranty Fees', '+ ₹ ${order['warrantyFee']}'),
      _buildDetailRow('Order Total', '₹ ${order['grandTotal']}'),
      _buildDetailRow('Already Paid', '₹ 0', color: Colors.green),
      const Divider(height: 24),
      _buildDetailRow('Grand Total', '₹ ${order['grandTotal']}', bold: true),
    ]);
  }

  Widget _buildFaqSection() {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: const Text('Frequently Asked Questions',
            style: TextStyle(fontWeight: FontWeight.bold)),
        children: const [
          Text(
              "Q: What if the service is delayed?\nA: You can track your order or contact support.\n\nQ: Can I reschedule my pickup?\nA: Yes, use the order tracking screen to reschedule."),
        ],
      ),
    );
  }
}
