import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.eco, size: 96, color: Color(0xFF2F6B45)),
                SizedBox(height: 24),
                Text(
                  'Welcome to AgriSense AI',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F4F34),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Your smart farming dashboard is ready. Build better harvests with AI-backed insights and premium agritech tools.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Color(0xFF5B6E6A),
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
