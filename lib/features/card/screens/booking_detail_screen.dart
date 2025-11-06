import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:vaahansuraksha/features/cart/providers/cart_provider.dart';
import 'package:vaahansuraksha/core/services/order_service.dart';

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  String selectedDate = '11 Jul';
  String selectedTime = '12 - 1 PM';
  String paymentMethod = 'cash';
  bool isLoading = false;

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Do something when payment succeeds
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Do something when payment fails
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when an external wallet is selected
  }

  Future<void> _handlePayment() async {
    setState(() {
      isLoading = true;
    });

    final cartProvider = context.read<CartProvider>();
    final orderService = OrderService(Provider.of(context, listen: false));

    try {
      final orderData = await orderService.createOneTimeOrder(
        name: 'Test Name',
        phoneNo: '1234567890',
        scheduledOn: DateTime.now().toIso8601String(),
        location: 'Test Location',
        planId: 'one-time',
        pricingType: 'fixed',
        carType: 'sedan',
        amount: 3197,
        serviceIds: cartProvider.cartItems.map((e) => e.id).toList(),
      );

      final options = {
        'key': 'rzp_test_YourKey', // Replace with your key
        'amount': orderData['amount'],
        'name': 'Vaahan Suraksha',
        'description': 'One Time Service',
        'order_id': orderData['orderId'],
        'prefill': {'contact': '1234567890', 'email': 'test@example.com'},
      };

      _razorpay.open(options);
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  final List<Map<String, String>> dates = [
    {'day': 'Fri', 'date': '11 Jul'},
    {'day': 'Sat', 'date': '12 Jul'},
    {'day': 'Sun', 'date': '13 Jul'},
    {'day': 'Mon', 'date': '14 Jul'},
    {'day': 'Tue', 'date': '15 Jul'},
  ];

  final List<String> times = [
    '12 - 1 PM',
    '1 - 2 PM',
    '2 - 3 PM',
    '3 - 4 PM',
    '4 - 5 PM',
    '5 - 6 PM'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Booking Details'),
        backgroundColor: Colors.white,
        elevation: 6,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height:10),
            _buildCartSummaryCard(),
            const SizedBox(height: 20),
            _buildDateSelector(),
            const SizedBox(height: 20),
            _buildTimeSelector(),
            const SizedBox(height: 20),
            _buildPaymentMethod(),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey[400]!, width: 1),
          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, -2))],
        ),
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : _handlePayment,
          icon: isLoading
              ? Container(
                  width: 24,
                  height: 24,
                  padding: const EdgeInsets.all(2.0),
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : const Icon(Icons.arrow_forward, color: Colors.white),
          label: const Text('Pay Now',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            elevation: 6,
            shadowColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildCartSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!, width: 1),
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cart Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Mode : ', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('Pickup', style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, size: 20, color: Colors.redAccent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Vaishali Ghaziabad, Meerut Division Uttar Pradesh 201010, India',
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
              const Icon(Icons.edit, size: 18, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 8),
          const Text('Items', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 8),
          _buildItemRow('Basic Service', 'Synthetic Oil', '₹ 2,999'),
          const SizedBox(height: 6),
          _buildItemRow('Top Assist', '', '₹ 99'),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          const Text('Bill Summary', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 6),
          _buildPriceRow('Item Total (Incl. of taxes)', '₹ 3,098'),
          const SizedBox(height: 4),
          _buildPriceRow('Safety & Warranty Fees', '₹ 99'),
          const Divider(),
          _buildPriceRow('Grand Total', '₹ 3,197', bold: true),
        ],
      ),
    );
  }

  Widget _buildItemRow(String title, String subtitle, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            if (subtitle.isNotEmpty)
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPriceRow(String title, String price, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
        Text(price,
            style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        SizedBox(
          height: 75,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final date = dates[index];
              final isSelected = date['date'] == selectedDate;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDate = date['date']!;
                  });
                },
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: [Colors.red.shade300, Colors.red.shade500])
                        : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[400]!, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(date['day']!,
                          style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : Colors.grey)),
                      const SizedBox(height: 4),
                      Text(date['date']!,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: times.map((time) {
            final isSelected = time == selectedTime;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedTime = time;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(colors: [Colors.red.shade300, Colors.red.shade500])
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey[400]!, width: 0.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(time,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.black)),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        RadioListTile<String>(
          value: 'cash',
          groupValue: paymentMethod,
          activeColor: Colors.red, // 🔴 Change color here
          onChanged: (value) {
            setState(() {
              paymentMethod = value!;
            });
          },
          title: const Text('Pay cash'),
        ),
        RadioListTile<String>(
          value: 'online',
          groupValue: paymentMethod,
          activeColor: Colors.red, // 🔴 Change color here
          onChanged: (value) {
            setState(() {
              paymentMethod = value!;
            });
          },
          title: const Text('Pay online'),
          subtitle: const Text(
            'Get instant discount of 10%; maximum Rs 200',
            style: TextStyle(color: Colors.orange),
          ),
        ),
      ],
    );
  }

}
