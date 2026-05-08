import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/farmer_onboarding_screen.dart';
import 'screens/vendor_onboarding_screen.dart';
import 'screens/farmer_dashboard_screen.dart';
import 'screens/vendor_dashboard_screen.dart';

void main() {
  runApp(const AgriSevaApp());
}

class AgriSevaApp extends StatelessWidget {
  const AgriSevaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgriSeva AI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFEEF5F0),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4C33)),
        fontFamily: 'Roboto',
      ),
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const LoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/role-selection': (context) => const RoleSelectionScreen(),
        '/farmer-onboarding': (context) => const FarmerOnboardingScreen(),
        '/vendor-onboarding': (context) => const VendorOnboardingScreen(),
        '/farmer-dashboard': (context) => const FarmerDashboardScreen(),
        '/vendor-dashboard': (context) => const VendorDashboardScreen(),
      },
      initialRoute: '/',
    );
  }
}
