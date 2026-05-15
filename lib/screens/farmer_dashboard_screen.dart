import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/weather_service.dart';
import '../models/soil_data_model.dart';
import 'home_screen.dart';
import 'virtual_soil_card_screen.dart';
import 'seed_variety_advisor_screen.dart';
import 'weather_intelligence_screen.dart';
import 'historical_yield_screen.dart';
import 'final_ai_recommendation_screen.dart';

class FarmerDashboardScreen extends StatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  State<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends State<FarmerDashboardScreen> {
  int _selectedTab = 0;
  int _unreadCount = 0;
  String _userName = 'Farmer';
  WeatherData? _weatherData;
  bool _isLoadingWeather = false;
  Position? _currentPosition;
  String _currentCity = '';
  String _currentDistrict = '';
  String _currentState = '';
  String? _weatherError;

  final SoilData _defaultSoilData = SoilData(
    n: 120,
    p: 25,
    k: 180,
    ph: 6.8,
    organicCarbon: 0.8,
  );

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadWeather();
  }

  Future<void> _loadUserData() async {
    final name = await AuthService.getSavedName();
    final count = await NotificationService.unreadCount();
    if (!mounted) return;

    setState(() {
      _userName = name;
      _unreadCount = count;
    });
  }

  Future<void> _loadWeather() async {
    if (_isLoadingWeather) return;
    setState(() => _isLoadingWeather = true);
    try {
      final position = await _determinePosition();
      if (!mounted) return;
      _currentPosition = position;

      final locationLabels = _resolveLocationLabels(position.latitude, position.longitude);
      final weather = await WeatherService.fetchWeather(
        latitude: position.latitude,
        longitude: position.longitude,
        city: locationLabels['city'] ?? 'Unknown',
      );

      if (!mounted) return;
      setState(() {
        _weatherData = weather;
        _currentCity = locationLabels['city'] ?? weather.locationName;
        _currentDistrict = locationLabels['district'] ?? '';
        _currentState = locationLabels['state'] ?? '';
        _weatherError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _weatherError = 'Unable to load weather. Please try again later.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  Future<Position> _determinePosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Map<String, String> _resolveLocationLabels(double lat, double lon) {
    if (lat >= 12.0 && lat <= 13.5 && lon >= 76.0 && lon <= 78.0) {
      return {
        'city': 'Bengaluru',
        'district': 'Bengaluru Rural',
        'state': 'Karnataka',
      };
    }

    final region = _lookupRegion(lat, lon);
    if (region != null) {
      return {
        'city': region['district'] as String,
        'district': region['district'] as String,
        'state': region['state'] as String,
      };
    }

    return {
      'city': 'Unknown',
      'district': '',
      'state': '',
    };
  }

  Map<String, Object>? _lookupRegion(double lat, double lon) {
    final knownRegions = [
      {
        'state': 'Karnataka',
        'district': 'Bengaluru Rural',
        'latMin': 12.0,
        'latMax': 13.5,
        'lonMin': 76.0,
        'lonMax': 78.0,
      },
      {
        'state': 'Maharashtra',
        'district': 'Pune',
        'latMin': 17.5,
        'latMax': 19.5,
        'lonMin': 72.5,
        'lonMax': 75.5,
      },
      {
        'state': 'Uttar Pradesh',
        'district': 'Varanasi',
        'latMin': 25.2,
        'latMax': 25.6,
        'lonMin': 82.9,
        'lonMax': 83.3,
      },
    ];

    for (final region in knownRegions) {
      final latMin = region['latMin'] as double;
      final latMax = region['latMax'] as double;
      final lonMin = region['lonMin'] as double;
      final lonMax = region['lonMax'] as double;
      if (lat >= latMin && lat <= latMax && lon >= lonMin && lon <= lonMax) {
        return region;
      }
    }

    return null;
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  Widget _buildBody() {
    final screens = [
      HomeScreen(
        userName: _userName,
        weatherData: _weatherData,
        currentCity: _currentCity,
        currentDistrict: _currentDistrict,
        currentState: _currentState,
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        isLoading: _isLoadingWeather,
        onGenerateRecommendation: () => _onTabSelected(5),
      ),
      const VirtualSoilCardScreen(),
      WeatherIntelligenceScreen(
        weatherData: _weatherData,
        currentLocation: _currentCity.isNotEmpty ? '$_currentCity, $_currentState' : 'Detecting location...',
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        isLoading: _isLoadingWeather,
        errorMessage: _weatherError,
      ),
      const HistoricalYieldScreen(),
      SeedVarietyAdvisorScreen(
        crop: 'Rice',
        soilData: _defaultSoilData,
        weatherData: _weatherData ?? WeatherData(
          temperature: 28.0,
          humidity: 60,
          rainfall: 0.0,
          forecastRainfall: 120.0,
          rainyDays: 5,
          monsoonRisk: 'Medium',
          droughtRisk: 'Low',
          locationName: 'Default Location',
        ),
        predictedYield: 3.5,
      ),
      const FinalAIRecommendationScreen(),
    ];

    return IndexedStack(index: _selectedTab, children: screens);
  }

  NavigationBar _buildBottomNavBar() {
    return NavigationBar(
      selectedIndex: _selectedTab,
      onDestinationSelected: _onTabSelected,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.terrain_outlined), selectedIcon: Icon(Icons.terrain), label: 'Soil'),
        NavigationDestination(icon: Icon(Icons.cloud_outlined), selectedIcon: Icon(Icons.cloud), label: 'Weather'),
        NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Historical'),
        NavigationDestination(icon: Icon(Icons.grass_outlined), selectedIcon: Icon(Icons.grass), label: 'Variety'),
        NavigationDestination(icon: Icon(Icons.star_outline), selectedIcon: Icon(Icons.star), label: 'Final AI'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AgriSense AI', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Modern agriculture intelligence dashboard', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_unreadCount > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _unreadCount > 9 ? '9+' : '$_unreadCount',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }
}
