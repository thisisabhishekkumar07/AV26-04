import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../widgets/section_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/line_chart_card.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/risk_badge.dart';
import '../widgets/insight_card.dart';

class WeatherIntelligenceScreen extends StatelessWidget {
  final WeatherData? weatherData;
  final String currentLocation;
  final double? latitude;
  final double? longitude;
  final bool isLoading;
  final String? errorMessage;

  const WeatherIntelligenceScreen({
    super.key,
    this.weatherData,
    required this.currentLocation,
    this.latitude,
    this.longitude,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weather = weatherData ?? WeatherData(
      temperature: 28.0,
      humidity: 60,
      rainfall: 1.2,
      forecastRainfall: 92.0,
      rainyDays: 4,
      monsoonRisk: 'Medium',
      droughtRisk: 'Low',
      locationName: currentLocation,
      latitude: latitude,
      longitude: longitude,
    );

    final forecasts = _buildWeeklyForecasts(weather);
    final rainfallTrend = forecasts.map((forecast) => forecast.rainfall).toList();
    final tempTrend = forecasts.map((forecast) => forecast.highTemperature).toList();
    final heatStressLabel = _heatStressLabel(weather.temperature);
    final riskValues = [
      weather.droughtRisk == 'High' ? 82.0 : weather.droughtRisk == 'Medium' ? 56.0 : 32.0,
      weather.rainfall > 8.0 ? 74.0 : 42.0,
      weather.temperature >= 34 ? 85.0 : 50.0,
      weather.forecastRainfall >= 50 ? 68.0 : 44.0,
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                title: 'Weather Intelligence',
                subtitle: 'Premium weather outlook, risk indicators and sowing guidance.',
              ),
              const SizedBox(height: 18),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Current location', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 10),
                                Text(weather.locationName, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    _miniMetric(theme, Icons.opacity, 'Humidity', '${weather.humidity}%'),
                                    _miniMetric(theme, Icons.grain, 'Rain', '${weather.rainfall.toStringAsFixed(1)} mm'),
                                    _miniMetric(theme, Icons.cloud_queue, 'Forecast', '${weather.forecastRainfall.toStringAsFixed(0)} mm'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 118,
                            height: 118,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(_conditionIcon(weather), size: 38, color: Colors.white),
                                const SizedBox(height: 10),
                                Text('${weather.temperature.toStringAsFixed(0)}°C', style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          RiskBadge(label: 'Monsoon', value: weather.monsoonRisk, color: const Color(0xFF0288D1)),
                          RiskBadge(label: 'Drought', value: weather.droughtRisk, color: const Color(0xFFE65100)),
                          RiskBadge(label: 'Heat', value: heatStressLabel, color: weather.temperature >= 34 ? Colors.red : Colors.orange),
                          RiskBadge(label: 'Window', value: _optimalSowingWindow(weather.monsoonRisk, weather.droughtRisk, heatStressLabel), color: const Color(0xFF2E7D32)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  title: 'Weekly Forecast',
                  subtitle: 'Swipe through the next forecast windows.',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 280,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: forecasts.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 14),
                    itemBuilder: (context, index) => _forecastCard(forecasts[index], theme),
                  ),
                ),
                const SizedBox(height: 22),
                const SectionHeader(
                  title: 'Climate Trends',
                  subtitle: 'Temperature and rainfall behavior before planting.',
                ),
                const SizedBox(height: 14),
                LineChartCard(title: 'Temperature Trend', values: tempTrend, labels: const ['W1', 'W2', 'W3'], color: const Color(0xFF1B5E20)),
                const SizedBox(height: 16),
                LineChartCard(title: 'Rainfall Trend', values: rainfallTrend, labels: const ['W1', 'W2', 'W3'], color: const Color(0xFF0288D1)),
                const SizedBox(height: 16),
                BarChartCard(title: 'Risk Score Summary', values: riskValues, labels: const ['Drought', 'Flood', 'Heat', 'Forecast'], color: const Color(0xFF7C4DFF)),
                const SizedBox(height: 20),
                const InsightCard(
                  title: 'Planting Confidence',
                  subtitle: 'Reserve irrigation if next week shows high rain probability.',
                  icon: Icons.eco,
                ),
              ],
              if (errorMessage != null) ...[
                const SizedBox(height: 20),
                Text(errorMessage!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniMetric(ThemeData theme, IconData icon, String title, String value) {
    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha((0.12 * 255).round()),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _forecastCard(_WeeklyForecast forecast, ThemeData theme) {
    return GlassCard(
      child: SizedBox(
        width: 240,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(forecast.icon, size: 26, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(forecast.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(forecast.recommendation, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 16),
              _buildInfoLine('High', '${forecast.highTemperature.toStringAsFixed(0)}°C'),
              const SizedBox(height: 8),
              _buildInfoLine('Low', '${forecast.lowTemperature.toStringAsFixed(0)}°C'),
              const SizedBox(height: 8),
              _buildInfoLine('Rain', '${forecast.rainfall.toStringAsFixed(0)} mm'),
              const SizedBox(height: 8),
              _buildInfoLine('Humidity', '${forecast.humidity}%'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: forecast.risk == 'Low Risk'
                        ? Colors.green.withAlpha((0.14 * 255).round())
                        : forecast.risk == 'Moderate Risk'
                            ? Colors.orange.withAlpha((0.15 * 255).round())
                            : Colors.red.withAlpha((0.15 * 255).round()),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    forecast.risk,
                    style: TextStyle(
                      color: forecast.risk == 'Low Risk'
                          ? Colors.green
                          : forecast.risk == 'Moderate Risk'
                              ? Colors.orange.shade700
                              : Colors.red,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoLine(String name, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }

  List<_WeeklyForecast> _buildWeeklyForecasts(WeatherData weather) {
    if (weather.dailyForecasts.isNotEmpty) {
      final forecasts = <_WeeklyForecast>[];
      final daily = weather.dailyForecasts.take(7).toList();

      for (int i = 0; i < 3; i++) {
        final start = i * 2;
        final end = (i + 1) * 2 + (i == 2 ? 1 : 0);
        final weekDays = daily.sublist(start, end.clamp(0, daily.length));

        if (weekDays.isNotEmpty) {
          final avgDayTemp = weekDays.map((d) => d.dayTemp).reduce((a, b) => a + b) / weekDays.length;
          final avgNightTemp = weekDays.map((d) => d.nightTemp).reduce((a, b) => a + b) / weekDays.length;
          final totalRain = weekDays.map((d) => d.rain).reduce((a, b) => a + b);
          final avgHumidity = weekDays.map((d) => d.humidity).reduce((a, b) => a + b) / weekDays.length;

          forecasts.add(_WeeklyForecast(
            title: 'Week ${i + 1}',
            icon: _forecastIcon(totalRain / weekDays.length, avgHumidity.round()),
            highTemperature: avgDayTemp,
            lowTemperature: avgNightTemp,
            rainfall: totalRain,
            humidity: avgHumidity.round(),
            risk: _weeklyRisk(avgDayTemp, totalRain),
            recommendation: _getRecommendation(avgDayTemp, totalRain, avgHumidity),
          ));
        }
      }
      return forecasts;
    }

    final baseTemp = weather.temperature;
    final baseRain = (weather.rainfall + weather.forecastRainfall / 14.0).clamp(2.0, double.infinity);
    final baseHumidity = weather.humidity;

    return [
      _WeeklyForecast(
        title: 'Week 1',
        icon: _forecastIcon(baseRain, baseHumidity),
        highTemperature: baseTemp + 1,
        lowTemperature: baseTemp - 1,
        rainfall: baseRain * 0.95,
        humidity: (baseHumidity + 2).clamp(35, 100).toInt(),
        risk: _weeklyRisk(baseTemp + 1, baseRain * 0.95),
        recommendation: 'Good sowing conditions',
      ),
      _WeeklyForecast(
        title: 'Week 2',
        icon: _forecastIcon(baseRain + 2, baseHumidity + 3),
        highTemperature: baseTemp + 2,
        lowTemperature: baseTemp,
        rainfall: baseRain * 1.1,
        humidity: (baseHumidity + 4).clamp(35, 100).toInt(),
        risk: _weeklyRisk(baseTemp + 2, baseRain * 1.1),
        recommendation: 'Monitor irrigation',
      ),
      _WeeklyForecast(
        title: 'Week 3',
        icon: _forecastIcon(baseRain + 5, baseHumidity + 8),
        highTemperature: baseTemp + 3,
        lowTemperature: baseTemp + 1,
        rainfall: baseRain * 1.22,
        humidity: (baseHumidity + 8).clamp(35, 100).toInt(),
        risk: _weeklyRisk(baseTemp + 3, baseRain * 1.22),
        recommendation: 'Rain expected',
      ),
    ];
  }

  String _weeklyRisk(double highTemp, double rainfall) {
    if (rainfall >= 70 || highTemp >= 34) return 'High Risk';
    if (rainfall >= 45 || highTemp >= 32) return 'Moderate Risk';
    return 'Low Risk';
  }

  String _getRecommendation(double highTemp, double rainfall, double humidity) {
    if (rainfall >= 65 || humidity > 80) return 'Heavy rain expected';
    if (rainfall >= 35 || humidity >= 65) return 'Moderate rain possible';
    if (highTemp >= 34) return 'High heat, irrigate';
    return 'Good conditions';
  }

  IconData _forecastIcon(double rainfall, int humidity) {
    if (rainfall >= 65 || humidity > 80) return Icons.beach_access;
    if (humidity >= 65 || rainfall >= 35) return Icons.cloud;
    return Icons.wb_sunny;
  }

  IconData _conditionIcon(WeatherData weather) {
    if (weather.rainfall > 8.0) return Icons.beach_access;
    if (weather.humidity > 75) return Icons.cloud;
    return Icons.wb_sunny;
  }

  String _heatStressLabel(double temperature) {
    if (temperature >= 34) return 'High';
    if (temperature >= 31) return 'Moderate';
    return 'Low';
  }

  String _optimalSowingWindow(String monsoonRisk, String droughtRisk, String heatStress) {
    if (monsoonRisk == 'Low' && droughtRisk == 'High') return 'Wait';
    if (heatStress == 'High') return 'Short window';
    return 'Good window';
  }
}

class _WeeklyForecast {
  final String title;
  final IconData icon;
  final double highTemperature;
  final double lowTemperature;
  final double rainfall;
  final int humidity;
  final String risk;
  final String recommendation;

  _WeeklyForecast({
    required this.title,
    required this.icon,
    required this.highTemperature,
    required this.lowTemperature,
    required this.rainfall,
    required this.humidity,
    required this.risk,
    required this.recommendation,
  });
}
