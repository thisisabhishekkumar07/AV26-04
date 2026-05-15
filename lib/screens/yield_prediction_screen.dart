import 'package:flutter/material.dart';
import '../models/soil_data_model.dart';
import '../services/weather_service.dart';
import '../services/yield_prediction_service.dart';

class YieldPredictionScreen extends StatefulWidget {
  final SoilData soilData;
  final double? latitude;
  final double? longitude;
  final String? city;

  const YieldPredictionScreen({
    required this.soilData,
    this.latitude,
    this.longitude,
    this.city,
    super.key,
  });

  @override
  State<YieldPredictionScreen> createState() => _YieldPredictionScreenState();
}

class _YieldPredictionScreenState extends State<YieldPredictionScreen> {
  late final TextEditingController _nController;
  late final TextEditingController _pController;
  late final TextEditingController _kController;
  late final TextEditingController _phController;
  late final TextEditingController _organicController;

  WeatherData? _weatherData;
  bool _isLoading = false;
  bool _isPredicting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nController = TextEditingController(text: widget.soilData.n.toString());
    _pController = TextEditingController(text: widget.soilData.p.toString());
    _kController = TextEditingController(text: widget.soilData.k.toString());
    _phController = TextEditingController(text: widget.soilData.ph.toString());
    _organicController =
        TextEditingController(text: widget.soilData.organicCarbon.toString());

    _fetchWeather();
  }

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _phController.dispose();
    _organicController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeather() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final weather = await WeatherService.fetchWeather(
        city: widget.city ?? 'Varanasi',
        latitude: widget.latitude,
        longitude: widget.longitude,
      );

      if (!mounted) return;
      setState(() {
        _weatherData = weather;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to fetch weather: $e';
      });
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _predict() async {
    if (!mounted) return;

    setState(() {
      _isPredicting = true;
      _error = null;
    });

    final soilData = SoilData(
      n: int.tryParse(_nController.text) ?? widget.soilData.n,
      p: int.tryParse(_pController.text) ?? widget.soilData.p,
      k: int.tryParse(_kController.text) ?? widget.soilData.k,
      ph: double.tryParse(_phController.text) ?? widget.soilData.ph,
      organicCarbon: double.tryParse(_organicController.text) ??
          widget.soilData.organicCarbon,
    );

    if (_weatherData == null) {
      setState(() {
        _error = 'Weather data is required before prediction.';
        _isPredicting = false;
      });
      return;
    }

    try {
      final prediction = await YieldPredictionService.predictYield(
        soilData: soilData,
        weatherData: _weatherData!,
      );

      if (!mounted) return;

      Navigator.pushNamed(
        context,
        '/prediction-result',
        arguments: {
          'prediction': prediction,
          'soilData': soilData,
          'weatherData': _weatherData!,
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Prediction failed: $e';
      });
    }

    if (!mounted) return;
    setState(() {
      _isPredicting = false;
    });
  }

  // ===================== UI HELPERS =====================

  Widget _buildHeroBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F9D58),
            Color(0xFF00ACC1),
            Color(0xFF1E88E5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📈 AI Yield Prediction',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Predict crop yield using soil nutrients, weather forecasts, and machine learning.',
            style: TextStyle(
              color: Colors.white,
              height: 1.4,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _HeroChip('98.7% Accuracy'),
              _HeroChip('Weather API'),
              _HeroChip('ML Powered'),
              _HeroChip('Profit Focused'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard(ThemeData theme) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('📍 Location Intelligence'),
          const SizedBox(height: 12),
          _buildKeyValue('City/District', widget.city ?? 'Unknown'),
          _buildKeyValue('Latitude',
              widget.latitude?.toStringAsFixed(6) ?? 'Not Available'),
          _buildKeyValue('Longitude',
              widget.longitude?.toStringAsFixed(6) ?? 'Not Available'),
          _buildKeyValue('Country', 'India'),
        ],
      ),
    );
  }

  Widget _buildNutrientGrid(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('🌱 Soil Nutrient Dashboard'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.25,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildNutrientCard(
              'Nitrogen',
              _nController,
              'mg/kg',
              Icons.eco,
              Colors.green,
            ),
            _buildNutrientCard(
              'Phosphorus',
              _pController,
              'mg/kg',
              Icons.science,
              Colors.orange,
            ),
            _buildNutrientCard(
              'Potassium',
              _kController,
              'mg/kg',
              Icons.bolt,
              Colors.deepPurple,
            ),
            _buildNutrientCard(
              'pH',
              _phController,
              '',
              Icons.water_drop,
              Colors.blue,
            ),
            _buildNutrientCard(
              'Organic Carbon',
              _organicController,
              '%',
              Icons.grass,
              Colors.brown,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNutrientCard(
    String label,
    TextEditingController controller,
    String suffix,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
            decoration: InputDecoration(
              isDense: true,
              suffixText: suffix.isEmpty ? null : suffix,
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(ThemeData theme) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionTitle('🌦️ Weather Intelligence'),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _isLoading ? null : _fetchWeather,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_weatherData != null)
            Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_rounded, size: 42),
                    const SizedBox(width: 12),
                    Text(
                      '${_weatherData!.temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _metricCard(
                        'Humidity',
                        '${_weatherData!.humidity}%',
                        Icons.opacity,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _metricCard(
                        'Rainfall',
                        '${_weatherData!.rainfall.toStringAsFixed(1)} mm',
                        Icons.grain,
                        Colors.indigo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _forecastRow(),
              ],
            )
          else
            Text(
              _error ?? 'Weather data unavailable.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }

  Widget _forecastRow() {
    final forecasts = [
      {'label': '1 Month', 'value': 'Normal'},
      {'label': '2 Months', 'value': 'Wet'},
      {'label': '3 Months', 'value': 'Stable'},
    ];

    return Row(
      children: forecasts.map((item) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  item['label']!,
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  item['value']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildModelCard() {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('🤖 AI Model Intelligence'),
          const SizedBox(height: 12),
          _buildKeyValue('Model Accuracy', '98.7%'),
          _buildKeyValue('Inputs Used', 'Soil + Weather + Historical Data'),
          _buildKeyValue('Optimization Goal', 'Max Yield & Profit'),
        ],
      ),
    );
  }

  Widget _buildPredictButton() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F9D58),
            Color(0xFF1E88E5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: _isPredicting ? null : _predict,
        icon: _isPredicting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.analytics_rounded),
        label: Text(
          _isPredicting
              ? 'Running AI Prediction...'
              : 'Submit for Prediction',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildKeyValue(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== BUILD =====================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        title: const Text('Yield Prediction'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeroBanner(theme),
            const SizedBox(height: 20),
            _buildLocationCard(theme),
            const SizedBox(height: 20),
            _buildNutrientGrid(theme),
            const SizedBox(height: 20),
            _buildWeatherCard(theme),
            const SizedBox(height: 20),
            _buildModelCard(),
            const SizedBox(height: 24),
            _buildPredictButton(),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.20),
                  ),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final String label;

  const _HeroChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.20),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}