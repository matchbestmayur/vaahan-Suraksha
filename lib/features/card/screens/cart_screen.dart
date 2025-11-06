import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vaahansuraksha/features/cart/providers/cart_provider.dart';
import '../../../core/models/service_model.dart';
import 'booking_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String selectedMode = 'Pickup';

  Widget _buildCartItem(ServiceModel service) {
    return ListTile(
      leading: Image.asset('assets/icons/help_support.png', height: 50),
      title: Text(service.name, style: const TextStyle(fontSize: 15)),
      trailing: IconButton(
        icon: const Icon(Icons.remove_circle, color: Colors.red),
        onPressed: () {
          context.read<CartProvider>().removeFromCart(service);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text('My Cart'),
            actions: [
              Padding(
                padding: const EdgeInsets.all(0.0),
                child: Row(
                  children: [
                    ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset('assets/images/default_car.png', height: 40, width: 40, fit: BoxFit.cover)),
                    const SizedBox(width: 4),
                    const Text('SWIFT', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 12),
                  ],
                ),
              )
            ],
          ),
          body: cartProvider.cartItems.isEmpty
              ? const Center(
                  child: Text('Your cart is empty'),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[400]!, width: 1),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: cartProvider.cartItems.length,
                            itemBuilder: (context, index) {
                              final service = cartProvider.cartItems[index];
                              return _buildCartItem(service);
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[400]!, width: 1),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Any other requirements...',
                              suffixIcon: const Icon(Icons.edit),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
          bottomNavigationBar: cartProvider.cartItems.isEmpty
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[400]!, width: 1),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Services: ${cartProvider.cartItems.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const BookingDetailScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          elevation: 6,
                          shadowColor: Colors.black12,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Checkout', style: TextStyle(color: Colors.white)),
                      )
                    ],
                  ),
                ),
        );
      },
    );
  }
}