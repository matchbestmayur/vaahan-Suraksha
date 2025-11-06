import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vaahansuraksha/features/account/providers/subscription_provider.dart';
import 'home_screen.dart';
import '../../help/screens/help_screen.dart';
import '../../card/screens/cart_screen.dart';
import '../../account/screens/account_screen.dart';

class HomeMainScreen extends StatefulWidget {
  const HomeMainScreen({super.key});

  @override
  State<HomeMainScreen> createState() => _HomeMainScreenState();
}

class _HomeMainScreenState extends State<HomeMainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscriptionProvider, child) {
        final bool hasActiveSubscription =
            subscriptionProvider.hasActiveSubscription;

        final List<Widget> screens = [
          const HomeScreen(),
          const HelpScreen(),
          if (hasActiveSubscription) const CartScreen(),
          const AccountScreen(),
        ];

        final List<BottomNavigationBarItem> items = [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.help_outline),
            label: 'Help',
          ),
          if (hasActiveSubscription)
            const BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: 'Cart',
            ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Account',
          ),
        ];

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: screens,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.red,
            unselectedItemColor: Colors.grey,
            backgroundColor: Colors.white,
            elevation: 1,
            items: items,
          ),
        );
      },
    );
  }
}
