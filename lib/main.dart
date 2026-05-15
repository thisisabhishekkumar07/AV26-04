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
import 'screens/soil_health_upload_screen.dart';
import 'screens/virtual_soil_card_screen.dart';
import 'screens/smart_crop_calendar_screen.dart';
import 'screens/seed_variety_advisor_entry_screen.dart';
import 'screens/yield_prediction_screen.dart';
import 'screens/prediction_result_screen.dart';
import 'screens/supply_chain_matchmaking_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/permission_gate.dart';
import 'models/farmer_produce_request.dart';
import 'models/agent_result.dart';
import 'models/soil_data_model.dart';
import 'models/yield_prediction_model.dart';
import 'services/language_service.dart';
import 'services/firebase_demo_initializer.dart';
import 'services/weather_service.dart';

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
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4C33)),
          scaffoldBackgroundColor: const Color(0xFFEEF5F0),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, iconTheme: IconThemeData(color: Colors.black87)),
          cardTheme: CardThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
          fontFamily: 'Roboto',
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D4C33), brightness: Brightness.dark),
          scaffoldBackgroundColor: const Color(0xFF08110C),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, iconTheme: IconThemeData(color: Colors.white70)),
          cardTheme: CardThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
          fontFamily: 'Roboto',
        ),
        themeMode: ThemeMode.system,
        routes: {
          '/': (context) => const _AuthRouter(),
          '/splash': (context) => const SplashScreen(),
          '/language': (context) => const LanguageSelectionScreen(),
          '/auth': (context) => const AuthScreen(),
          '/permission-gate': (context) => const PermissionGate(),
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
          '/soil-upload': (context) => const SoilHealthUploadScreen(),
          '/virtual-soil-card': (context) => const VirtualSoilCardScreen(),
          '/seed-variety-advisor': (context) => const SeedVarietyAdvisorEntryScreen(),
          '/yield-prediction': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            if (args is Map<String, dynamic>) {
              final soilData = args['soilData'] as SoilData?;
              if (soilData != null) {
                return YieldPredictionScreen(
                  soilData: soilData,
                  latitude: args['latitude'] as double?,
                  longitude: args['longitude'] as double?,
                  city: args['city'] as String?,
                );
              }
            } else if (args is SoilData) {
              return YieldPredictionScreen(soilData: args);
            }
            return const SoilHealthUploadScreen();
          },
          '/prediction-result': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            if (args is Map<String, dynamic>) {
              final prediction = args['prediction'] as YieldPredictionResult?;
              final soilData = args['soilData'] as SoilData?;
              final weatherData = args['weatherData'] as WeatherData?;
              if (prediction != null && soilData != null && weatherData != null) {
                return PredictionResultScreen(
                  prediction: prediction,
                  soilData: soilData,
                  weatherData: weatherData,
                );
              }
            }
            return const SoilHealthUploadScreen();
          },
          '/smart-crop-calendar': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            if (args is SmartCropCalendarArguments) {
              return SmartCropCalendarScreen(args: args);
            }
            if (args is Map<String, dynamic>) {
              return SmartCropCalendarScreen(args: SmartCropCalendarArguments.fromMap(args));
            }
            return SmartCropCalendarScreen(args: SmartCropCalendarArguments.fallback());
          },
          '/supply-chain': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            if (args is SupplyChainMatchmakingArguments) {
              return SupplyChainMatchmakingScreen(args: args);
            }
            if (args is Map<String, dynamic>) {
              return SupplyChainMatchmakingScreen(args: SupplyChainMatchmakingArguments.fromMap(args));
            }
            return SupplyChainMatchmakingScreen(
              args: SupplyChainMatchmakingArguments.fromMap({
                'cropName': 'Tomato',
                'predictedYield': 4.2,
                'harvestDate': DateTime.now().add(const Duration(days: 135)),
                'location': 'Bengaluru Rural',
                'estimatedValue': 245000.0,
                'profitEstimate': 90000.0,
              }),
            );
          },
          '/farmer-purchase-requests': (context) => const FarmerPurchaseRequestsScreen(),
          '/buyer-purchase-requests': (context) => const BuyerPurchaseRequestsScreen(),
        },
        initialRoute: '/',
      ),
    );
  }
}

/// Checks saved session → routes to correct dashboard or login.
class _AuthRouter extends StatefulWidget {
  const _AuthRouter();
  @override
  State<_AuthRouter> createState() => _AuthRouterState();
}

class _AuthRouterState extends State<_AuthRouter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAuth());
  }

  Future<void> _checkAuth() async {
    // Wait for splash
    await Future.delayed(const Duration(milliseconds: 3900));
    
    final User? user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;
    
    if (user != null) {
      // User is authenticated, check permissions
      Navigator.of(context).pushReplacementNamed('/permission-gate');
    } else {
      // Not authenticated, show auth screen
      Navigator.of(context).pushReplacementNamed('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}
