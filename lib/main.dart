import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/account/providers/my_vehicle_provider.dart';
import 'features/account/providers/profile_provider.dart';
import 'features/account/providers/subscription_provider.dart';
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
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (ctx) => ProfileProvider(auth: ctx.read<AuthProvider>()),),
        ChangeNotifierProvider(create: (_) => CarBrandProvider()),
        ChangeNotifierProvider(create: (_) => CarModelProvider()),
        ChangeNotifierProvider(create: (ctx) => CarCreateProvider(auth: ctx.read<AuthProvider>()),),
        ChangeNotifierProvider(create: (ctx) => MyVehicleProvider(auth: ctx.read<AuthProvider>()),),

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
          '/signup': (context) => const LoginScreen(),
          '/orderHistory': (context) => const OrderHistoryScreen(),
          '/myVehicles': (context) => const MyVehicleScreen(),
          '/helpSupport': (context) => const HelpSupportScreen(),
          '/vaahanMoney': (context) => const VaahanMoneyScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/setPreferences': (context) => const SetPreferencesScreen(),
          '/referAndEarn': (context) => const ReferAndEarnScreen(),
          '/orderdetail': (context) => const OrderDetailScreen(),
          '/premiumPlan': (context) => const PremiumPlanScreen(),
        },
      ),
    );
  }
}
