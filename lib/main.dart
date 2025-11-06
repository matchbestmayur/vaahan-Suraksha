import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vaahansuraksha/features/cart/providers/cart_provider.dart';

import 'features/account/providers/my_vehicle_provider.dart';
import 'features/account/providers/profile_provider.dart';
import 'features/account/providers/subscription_provider.dart';
import 'features/account/providers/order_provider.dart'; // ADD THIS
import 'features/account/screens/PremiumPlanScreen.dart';
import 'features/account/screens/help_support_screen.dart';
import 'features/account/screens/order_detail_screen.dart';
import 'features/account/screens/order_history_screen.dart';
import 'features/account/screens/my_vehicle_screen.dart';
import 'features/account/screens/profile_screen.dart';
import 'features/account/screens/refer_and_earn_screen.dart';
import 'features/account/screens/set_preferences_screen.dart';
import 'features/account/screens/vaahan_money_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/car_selection/providers/car_brand_provider.dart';
import 'features/car_selection/providers/car_create_provider.dart';
import 'features/car_selection/providers/car_model_provider.dart';
import 'features/home/providers/service_provider.dart';
import 'features/home/screens/home_main_screen.dart';
import 'features/auth/screens/auth_wrapper.dart';
import 'features/auth/controllers/auth_provider.dart';
import 'features/auth/screens/signup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Auth Provider (must be first since others depend on it)
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        // Service Providers
        ChangeNotifierProvider(
          create: (ctx) => ServiceProvider(ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SubscriptionProvider(ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),

        // Account Providers
        ChangeNotifierProvider(
          create: (ctx) => ProfileProvider(auth: ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => OrderProvider(auth: ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => MyVehicleProvider(auth: ctx.read<AuthProvider>()),
        ),

        // Car Selection Providers
        ChangeNotifierProvider(
          create: (ctx) => CarBrandProvider(ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CarModelProvider(ctx.read<AuthProvider>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CarCreateProvider(auth: ctx.read<AuthProvider>()),
        ),
      ],
      child: MaterialApp(
        color: Colors.white,
        title: 'Vaahan Suraksha',
        theme: ThemeData(
          primarySwatch: Colors.red,
          appBarTheme: const AppBarTheme(
            elevation: 6,
            shadowColor: Colors.black87,
            backgroundColor: Colors.white,
          ),
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/home': (context) => const HomeMainScreen(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignUpScreen(),
          '/orderHistory': (context) => const OrderHistoryScreen(),
          '/myVehicles': (context) => const MyVehicleScreen(),
          '/helpSupport': (context) => const HelpSupportScreen(),
          '/vaahanMoney': (context) => const VaahanMoneyScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/setPreferences': (context) => const SetPreferencesScreen(),
          '/referAndEarn': (context) => const ReferAndEarnScreen(),
          '/premiumPlan': (context) => const PremiumPlanScreen(),
        },
        // Handle dynamic route for order detail (with orderId parameter)
        onGenerateRoute: (settings) {
          // Handle order detail route with parameter
          if (settings.name == '/orderDetail') {
            final orderId = settings.arguments as String?;
            if (orderId != null) {
              return MaterialPageRoute(
                builder: (context) => OrderDetailScreen(orderId: orderId),
              );
            }
          }

          // Return null to fall back to routes map
          return null;
        },
      ),
    );
  }
}
