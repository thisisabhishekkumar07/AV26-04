import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'farmer_dashboard_screen.dart';
import '../services/auth_service.dart';

class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.location.status;
    if (status.isGranted) {
      _navigateToDashboard();
    } else if (status.isDenied) {
      // Permission not requested yet, request it
      await _requestPermission();
    } else if (status.isPermanentlyDenied) {
      // Show UI to open settings
      setState(() {});
    }
  }

  Future<void> _requestPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _navigateToDashboard();
    } else {
      setState(() {});
    }
  }

  Future<void> _openSettings() async {
    await openAppSettings();
    // After returning from settings, check permission again
    await _checkPermission();
  }

  void _navigateToDashboard() async {
    if (!mounted) return;
    
    // Default to farmer role for OTP login users
    // This skips the role selection screen and goes directly to farmer dashboard
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const FarmerDashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF00ACC1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 120,
                  color: Colors.white,
                ),
                const SizedBox(height: 32),
                const Text(
                  'Location Access Required',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'AgriSense AI uses your exact farm location to generate virtual soil health cards, fetch weather forecasts, and recommend the best crop varieties.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                ElevatedButton.icon(
                  onPressed: _requestPermission,
                  icon: const Icon(Icons.location_searching),
                  label: const Text('Allow Location Access'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1B5E20),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _openSettings,
                  child: const Text(
                    'Open App Settings',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}