import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/language_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/google_auth_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/farmer_onboarding_screen.dart';
import 'screens/vendor_onboarding_screen.dart';
import 'screens/logistics_onboarding_screen.dart';
import 'screens/farmer_dashboard_screen.dart';
import 'screens/voice_assistant_screen.dart';
import 'screens/vendor_dashboard_screen.dart';
import 'screens/logistics_dashboard_screen.dart';
import 'screens/upload_produce_screen.dart';
import 'screens/agent_processing_screen.dart';
import 'screens/agent_result_screen.dart';
import 'screens/quality_check_screen.dart';
import 'screens/market_prices_screen.dart';
import 'screens/micro_coop_screen.dart';
import 'screens/subsidy_screen.dart';
import 'screens/logistics_screen.dart';
import 'screens/community_impact_screen.dart';
import 'screens/farmer_profile_screen.dart';
import 'screens/notification_center_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/vendor_sell_requests_screen.dart';
import 'screens/farmer_my_requests_screen.dart';
import 'screens/ai_buy_hub_screen.dart';
import 'screens/farmer_purchase_requests_screen.dart';
import 'screens/buyer_purchase_requests_screen.dart';
import 'models/farmer_produce_request.dart';
import 'models/agent_result.dart';
import 'services/auth_service.dart';
import 'services/language_service.dart';
import 'services/firebase_demo_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize demo data for testing
  await FirebaseDemoInitializer.initializeDemoData();

  runApp(const AgriConnectApp());
}

class AgriConnectApp extends StatelessWidget {
  const AgriConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.languageNotifier,
      builder: (_, lang, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgriConnect',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFEEF5F0),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4C33)),
          fontFamily: 'Roboto',
        ),
        routes: {
          '/': (context) => const _SessionRouter(),
          '/splash': (context) => const SplashScreen(),
          '/language': (context) => const LanguageSelectionScreen(),
          '/google-auth': (context) => const GoogleAuthScreen(),
          '/login': (context) => const LoginScreen(),
          '/role-selection': (context) => const RoleSelectionScreen(),

          // Farmer flow
          '/farmer-onboarding': (context) => const FarmerOnboardingScreen(),
          '/farmer-dashboard': (context) => const FarmerDashboardScreen(),

          // Vendor / Buyer flow
          '/vendor-onboarding': (context) => const VendorOnboardingScreen(),
          '/vendor-dashboard': (context) => const VendorDashboardScreen(),

          // Logistics Provider flow
          '/logistics-onboarding': (context) => const LogisticsOnboardingScreen(),
          '/logistics-dashboard': (context) => const LogisticsDashboardScreen(),

          // Farmer tools
          '/upload-produce': (context) => const UploadProduceScreen(),
          '/agent-processing': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            return args is FarmerProduceRequest
                ? AgentProcessingScreen(request: args)
                : const UploadProduceScreen();
          },
          '/agent-results': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            return args is List<AgentResult>
                ? AgentResultScreen(results: args)
                : const UploadProduceScreen();
          },
          '/quality-check': (context) => const QualityCheckScreen(),
          '/market-prices': (context) => const MarketPricesScreen(),
          '/micro-coop': (context) => const MicroCoopScreen(),
          '/subsidy': (context) => const SubsidyScreen(),
          '/voice-assistant': (context) => const VoiceAssistantScreen(),
          '/logistics': (context) => const LogisticsScreen(),
          '/community-impact': (context) => const CommunityImpactScreen(),
          '/farmer-profile': (context) => const FarmerProfileScreen(),

          // Shared screens
          '/notifications': (context) => const NotificationCenterScreen(),
          '/profile': (context) => const ProfileScreen(),
          
          // Sell Request Management
          '/vendor-sell-requests': (context) => const VendorSellRequestsScreen(),
          '/farmer-my-requests': (context) => const FarmerMyRequestsScreen(),
          '/ai-buy-hub': (context) => const AiBuyHubScreen(),
          '/farmer-purchase-requests': (context) => const FarmerPurchaseRequestsScreen(),
          '/buyer-purchase-requests': (context) => const BuyerPurchaseRequestsScreen(),
        },
        initialRoute: '/',
      ),
    );
  }
}

/// Checks saved session → routes to correct dashboard or login.
class _SessionRouter extends StatefulWidget {
  const _SessionRouter();
  @override
  State<_SessionRouter> createState() => _SessionRouterState();
}

class _SessionRouterState extends State<_SessionRouter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  Future<void> _checkSession() async {
    // Wait for the beautiful splash animation to finish (3.9s)
    await Future.delayed(const Duration(milliseconds: 3900));
    
    // Check Firebase Auth first (Google Sign-In)
    final User? firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      // User is logged in via Firebase
      final role = await AuthService.getSavedRole();
      if (!mounted) return;
      if (role != null) {
        Navigator.of(context).pushReplacementNamed(AuthService.dashboardRoute(role));
      } else {
        // Firebase user but no role saved yet - go to role selection
        Navigator.of(context).pushReplacementNamed('/role-selection', arguments: {
          'name': firebaseUser.displayName ?? 'User',
          'email': firebaseUser.email,
          'uid': firebaseUser.uid,
          'isGoogleAuth': true,
        });
      }
    } else {
      // Not logged in via Firebase, check SharedPreferences (Phone OTP)
      final role = await AuthService.getSavedRole();
      if (!mounted) return;
      if (role != null) {
        Navigator.of(context).pushReplacementNamed(AuthService.dashboardRoute(role));
      } else {
        // No existing session - show Google Auth or Phone OTP choice
        Navigator.of(context).pushReplacementNamed('/google-auth');
      }
    }
  }

  @override
  Widget build(BuildContext context) => const SplashScreen();
}
