import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/login_screen.dart';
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
import 'models/farmer_produce_request.dart';
import 'models/agent_result.dart';
import 'services/auth_service.dart';
import 'services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LanguageService.load();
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
    final role = await AuthService.getSavedRole();
    if (!mounted) return;
    if (role != null) {
      Navigator.of(context).pushReplacementNamed(AuthService.dashboardRoute(role));
    } else {
      Navigator.of(context).pushReplacementNamed('/language');
    }
  }

  @override
  Widget build(BuildContext context) => const SplashScreen();
}
