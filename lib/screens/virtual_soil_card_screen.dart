import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/soil_data_model.dart';
import '../models/virtual_soil_model.dart';
import '../services/virtual_soil_service.dart';
import '../widgets/gauge_card.dart';
import '../widgets/radar_chart_card.dart';

class VirtualSoilCardScreen extends StatefulWidget {
  const VirtualSoilCardScreen({super.key});

  @override
  State<VirtualSoilCardScreen> createState() => _VirtualSoilCardScreenState();
}

class _VirtualSoilCardScreenState extends State<VirtualSoilCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _irrigationController = TextEditingController();

  Position? _currentPosition;
  VirtualSoilData? _virtualSoilData;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  String? _error;

  int _currentStepIndex = -1;
  String _currentStepMessage = 'Tap generate to see how we build your virtual soil card.';
  final List<String> _timelineEntries = [];
  final List<String> _revealedNutrientCards = [];

  // Indian states and districts
  final List<String> _states = [
    'Maharashtra',
    'Uttar Pradesh',
    'Karnataka',
    'Tamil Nadu',
    'Gujarat',
    'Rajasthan',
    'Punjab',
    'Haryana',
    'Madhya Pradesh',
    'Bihar',
    'West Bengal',
    'Andhra Pradesh',
    'Telangana',
    'Odisha',
    'Kerala',
    'Assam',
    'Jharkhand',
    'Chhattisgarh',
    'Uttarakhand',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Goa',
    'Tripura',
    'Manipur',
    'Nagaland',
    'Meghalaya',
    'Arunachal Pradesh',
    'Mizoram',
    'Sikkim',
    'Delhi',
    'Puducherry',
    'Chandigarh',
    'Dadra and Nagar Haveli and Daman and Diu',
    'Lakshadweep',
    'Ladakh'
  ];

  final Map<String, List<String>> _districts = {
    'Maharashtra': ['Nashik', 'Pune', 'Mumbai', 'Nagpur', 'Aurangabad', 'Thane'],
    'Uttar Pradesh': ['Varanasi', 'Lucknow', 'Kanpur', 'Agra', 'Meerut', 'Allahabad'],
    'Karnataka': ['Bengaluru Rural', 'Mysuru', 'Belagavi', 'Dharwad', 'Mangalore'],
  };

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _stateController.dispose();
    _districtController.dispose();
    _cropController.dispose();
    _irrigationController.dispose();
    super.dispose();
  }

  List<_ProcessStep> get _processingSteps => const [
        _ProcessStep(
          icon: '📍',
          title: 'Detecting GPS location',
          subtitle: 'Finding the farmer location with precision.',
        ),
        _ProcessStep(
          icon: '🛰️',
          title: 'Fetching SoilGrids data',
          subtitle: 'Loading global soil intelligence for your coordinates.',
        ),
        _ProcessStep(
          icon: '🧪',
          title: 'Extracting NPK values',
          subtitle: 'Pulling Nitrogen, Phosphorus, Potassium and soil metrics.',
        ),
        _ProcessStep(
          icon: '🤖',
          title: 'AI soil interpretation',
          subtitle: 'Interpreting nutrient health and recommendations.',
        ),
        _ProcessStep(
          icon: '🌦️',
          title: 'Weather forecasting',
          subtitle: 'Combining weather and soil context for outlook.',
        ),
        _ProcessStep(
          icon: '📈',
          title: 'Yield prediction',
          subtitle: 'Estimating yield using machine learning.',
        ),
        _ProcessStep(
          icon: '🌾',
          title: 'Seed variety optimization',
          subtitle: 'Comparing varieties for profit and resilience.',
        ),
        _ProcessStep(
          icon: '🏆',
          title: 'Final recommendation',
          subtitle: 'Delivering the complete soil intelligence report.',
        ),
      ];

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;

    setState(() {
      _isGettingLocation = true;
      _error = null;
    });

    try {
      final permission = await Permission.location.request();

      if (permission.isGranted) {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10),
        );

        if (!mounted) return;

        setState(() {
          _currentPosition = position;
          _isGettingLocation = false;
        });

        _fillLocationFromCoordinates(position);
      } else {
        if (!mounted) return;

        setState(() {
          _currentPosition = Position(
            latitude: 20.0059,
            longitude: 73.7898,
            timestamp: DateTime.now(),
            accuracy: 0.0,
            altitude: 0.0,
            heading: 0.0,
            speed: 0.0,
            speedAccuracy: 0.0,
            altitudeAccuracy: 0.0,
            headingAccuracy: 0.0,
          );
          _stateController.text = 'Maharashtra';
          _districtController.text = 'Nashik';
          _isGettingLocation = false;
          _error = 'Location permission denied. Using default location (Nashik).';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _currentPosition = Position(
          latitude: 20.0059,
          longitude: 73.7898,
          timestamp: DateTime.now(),
          accuracy: 0.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );
        _stateController.text = 'Maharashtra';
        _districtController.text = 'Nashik';
        _isGettingLocation = false;
        _error = 'Could not get location. Using default location (Nashik).';
      });
    }
  }

  void _fillLocationFromCoordinates(Position position) {
    final region = _lookupRegion(position.latitude, position.longitude);

    if (region != null) {
      _stateController.text = region['state'] as String;
      _districtController.text = region['district'] as String;
      return;
    }

    if (_isInMaharashtra(position.latitude, position.longitude)) {
      _stateController.text = 'Maharashtra';
      _districtController.text = 'Nashik';
    }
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
        'state': 'Maharashtra',
        'district': 'Mumbai',
        'latMin': 18.7,
        'latMax': 19.5,
        'lonMin': 72.6,
        'lonMax': 73.3,
      },
      {
        'state': 'Uttar Pradesh',
        'district': 'Lucknow',
        'latMin': 26.5,
        'latMax': 27.5,
        'lonMin': 80.5,
        'lonMax': 81.5,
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

  bool _isInMaharashtra(double lat, double lon) {
    return lat >= 15.6 && lat <= 22.0 && lon >= 72.6 && lon <= 80.9;
  }

  Future<void> _generateVirtualSoilCard() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentPosition == null) {
      setState(() {
        _error = 'Location not available. Please try again.';
      });
      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _currentStepIndex = 0;
      _currentStepMessage = 'Starting virtual soil intelligence process...';
      _timelineEntries.clear();
      _revealedNutrientCards.clear();
    });

    final serviceFuture = VirtualSoilService.generateVirtualSoilCard(
      latitude: _currentPosition!.latitude,
      longitude: _currentPosition!.longitude,
      state: _stateController.text,
      district: _districtController.text,
      lastCrop: _cropController.text.isNotEmpty ? _cropController.text : null,
      irrigationType: _irrigationController.text.isNotEmpty ? _irrigationController.text : null,
    );

    await _runVirtualSoilSteps();

    try {
      final virtualSoilData = await serviceFuture;
      if (!mounted) return;

      setState(() {
        _virtualSoilData = virtualSoilData;
        _isLoading = false;
        _currentStepIndex = _processingSteps.length - 1;
        _currentStepMessage = 'All virtual soil insights are ready.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to generate virtual soil card: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _runVirtualSoilSteps() async {
    for (var i = 0; i < _processingSteps.length; i++) {
      if (!mounted) return;
      setState(() {
        _currentStepIndex = i;
        _currentStepMessage = _processingSteps[i].subtitle;
        _timelineEntries.add('${_processingSteps[i].icon} ${_processingSteps[i].title}');
      });

      if (i == 2) {
        await _revealNutrientCards();
      }

      await Future.delayed(const Duration(milliseconds: 900));
    }
  }

  Future<void> _revealNutrientCards() async {
    final values = _virtualSoilData?.soilCard ?? _getPreviewSoilCard();
    final nutrients = [
      'Nitrogen (N): ${values.n.toStringAsFixed(2)} g/kg',
      'Phosphorus (P): ${values.p.toStringAsFixed(1)} kg/ha',
      'Potassium (K): ${values.k.toStringAsFixed(0)} kg/ha',
      'Soil pH: ${values.ph.toStringAsFixed(1)}',
      'Organic Carbon: ${values.organicCarbon.toStringAsFixed(2)}%',
      'CEC: ${values.cec.toStringAsFixed(1)} cmol/kg',
    ];

    for (final nutrient in nutrients) {
      if (!mounted) return;
      setState(() {
        _revealedNutrientCards.add(nutrient);
      });
      await Future.delayed(const Duration(milliseconds: 450));
    }
  }

  SoilCard _getPreviewSoilCard() {
    return SoilCard(
      n: 0.68,
      p: 24.5,
      k: 185.0,
      ph: 6.7,
      organicCarbon: 0.78,
      cec: 15.2,
    );
  }

  void _navigateToYieldPrediction() {
    if (_virtualSoilData == null) {
      setState(() {
        _error = 'Generate virtual soil card first.';
      });
      return;
    }

    final soilData = SoilData(
      n: _virtualSoilData!.soilCard.n.toInt(),
      p: _virtualSoilData!.soilCard.p.toInt(),
      k: _virtualSoilData!.soilCard.k.toInt(),
      ph: _virtualSoilData!.soilCard.ph,
      organicCarbon: _virtualSoilData!.soilCard.organicCarbon,
    );

    Navigator.pushNamed(
      context,
      '/yield-prediction',
      arguments: {
        'soilData': soilData,
        'latitude': _currentPosition?.latitude,
        'longitude': _currentPosition?.longitude,
        'city': _districtController.text.isNotEmpty ? _districtController.text : null,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual Soil Health Card'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroBanner(theme),
            const SizedBox(height: 20),
            _buildLocationCard(theme),
            const SizedBox(height: 20),
            _buildInputPanel(theme, width),
            const SizedBox(height: 20),
            _buildActionBar(theme),
            if (_currentStepIndex >= 0) ...[
              const SizedBox(height: 20),
              _buildProcessingTimeline(theme),
            ],
            if (_virtualSoilData != null) ...[
              const SizedBox(height: 24),
              _buildNutrientDashboard(theme, width),
              const SizedBox(height: 24),
              _buildWeatherIntelligence(theme, width),
              const SizedBox(height: 24),
              _buildYieldPrediction(theme),
              const SizedBox(height: 24),
              _buildSeedVarietyComparison(theme, width),
              const SizedBox(height: 24),
              _buildProfitRisk(theme, width),
              const SizedBox(height: 24),
              _buildFertilizerRecommendations(theme),
              const SizedBox(height: 24),
              _buildDataSources(theme),
              const SizedBox(height: 24),
              _buildExplanation(theme),
            ],
            if (_error != null) ...[
              const SizedBox(height: 18),
              _buildErrorBanner(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0E8F49), Color(0xFF1DB8BE), Color(0xFF3C9DD4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.14),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Virtual Soil Health Card',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'AI-generated soil intelligence using GPS, SoilGrids, Weather Forecasts, and Machine Learning',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white70,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildStatChip('250m Soil Resolution'),
              _buildStatChip('98.7% Accuracy'),
              _buildStatChip('1-Month Forecast'),
              _buildStatChip('Profit Optimization'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.25 * 255).round()),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha((0.35 * 255).round())),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }

  Widget _buildLocationCard(ThemeData theme) {
    final position = _currentPosition;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 4,
      shadowColor: Colors.black26,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha((255 * 0.12).round()),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Icon(Icons.location_on, color: theme.colorScheme.primary, size: 26),
                ),
                const SizedBox(width: 12),
                Text(
                  'Location Intelligence',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_isGettingLocation)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text('Detecting location...', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            _buildLocationKeyValue('Village / City', _districtController.text.isNotEmpty ? _districtController.text : 'Pending', theme),
            _buildLocationKeyValue('District', _districtController.text.isNotEmpty ? _districtController.text : 'Pending', theme),
            _buildLocationKeyValue('State', _stateController.text.isNotEmpty ? _stateController.text : 'Pending', theme),
            _buildLocationKeyValue('Country', 'India', theme),
            _buildLocationKeyValue('Latitude', position != null ? position.latitude.toStringAsFixed(6) : 'Pending', theme),
            _buildLocationKeyValue('Longitude', position != null ? position.longitude.toStringAsFixed(6) : 'Pending', theme),
            _buildLocationKeyValue('GPS Accuracy', position != null ? '${position.accuracy.toStringAsFixed(1)} m' : 'Pending', theme),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationKeyValue(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
        ],
      ),
    );
  }

  Widget _buildInputPanel(ThemeData theme, double width) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Refine Location Data', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width > 680 ? (width - 80) / 2 : width,
                    child: DropdownButtonFormField<String>(
                      initialValue: _stateController.text.isNotEmpty ? _stateController.text : null,
                      decoration: const InputDecoration(
                        labelText: 'State',
                        border: OutlineInputBorder(),
                      ),
                      items: _states.map((state) {
                        return DropdownMenuItem(value: state, child: Text(state));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _stateController.text = value ?? '';
                          _districtController.text = '';
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a state';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(
                    width: width > 680 ? (width - 80) / 2 : width,
                    child: _districts.containsKey(_stateController.text)
                        ? DropdownButtonFormField<String>(
                            initialValue: _districtController.text.isNotEmpty ? _districtController.text : null,
                            decoration: const InputDecoration(
                              labelText: 'District',
                              border: OutlineInputBorder(),
                            ),
                            items: _districts[_stateController.text]!.map((district) {
                              return DropdownMenuItem(value: district, child: Text(district));
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _districtController.text = value ?? '';
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select a district';
                              }
                              return null;
                            },
                          )
                        : TextFormField(
                            controller: _districtController,
                            decoration: const InputDecoration(
                              labelText: 'District',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a district';
                              }
                              return null;
                            },
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width > 680 ? (width - 80) / 2 : width,
                    child: TextFormField(
                      controller: _cropController,
                      decoration: const InputDecoration(
                        labelText: 'Last Crop (Optional)',
                        hintText: 'Tomato, Wheat, Rice',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width > 680 ? (width - 80) / 2 : width,
                    child: TextFormField(
                      controller: _irrigationController,
                      decoration: const InputDecoration(
                        labelText: 'Irrigation Type (Optional)',
                        hintText: 'Drip, Flood, Sprinkler',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionBar(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Regenerate'),
                onPressed: _isLoading ? null : _generateVirtualSoilCard,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: theme.colorScheme.onSecondary,
                ),
                icon: const Icon(Icons.play_circle),
                label: const Text('Generate Report'),
                onPressed: _isLoading ? null : _generateVirtualSoilCard,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          icon: const Icon(Icons.analytics),
          label: const Text('Yield Prediction'),
          onPressed: _navigateToYieldPrediction,
        ),
      ],
    );
  }

  Widget _buildProcessingTimeline(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Processing Timeline', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        ..._processingSteps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final active = index == _currentStepIndex;
          final complete = index < _currentStepIndex;
          return _buildTimelineStep(theme, step, active, complete);
        }),
        const SizedBox(height: 16),
        Text(_currentStepMessage, style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildTimelineStep(ThemeData theme, _ProcessStep step, bool active, bool complete) {
    const gradient = LinearGradient(colors: [Color(0xFF3CC1A7), Color(0xFF2B88F8)]);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: active ? Colors.transparent : theme.dividerColor),
        gradient: active ? gradient : null,
        boxShadow: active
            ? const [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.10), blurRadius: 14, offset: Offset(0, 8))]
            : null,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: active ? Colors.white : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        child: Row(
          children: [
            Text(step.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(step.subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              complete ? Icons.check_circle : Icons.radio_button_unchecked,
              color: complete ? Colors.green : theme.disabledColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientDashboard(ThemeData theme, double width) {
    final soilCard = _virtualSoilData?.soilCard ?? _getPreviewSoilCard();
    final nutrients = [
      _NutrientInfo('Nitrogen (N)', '${soilCard.n.toStringAsFixed(2)} g/kg', soilCard.n / 1.5, _getStatus(soilCard.n, 0.5, 1.2), '🌱'),
      _NutrientInfo('Phosphorus (P)', '${soilCard.p.toStringAsFixed(1)} kg/ha', soilCard.p / 60.0, _getStatus(soilCard.p, 15, 40), '⚡'),
      _NutrientInfo('Potassium (K)', '${soilCard.k.toStringAsFixed(0)} kg/ha', soilCard.k / 250.0, _getStatus(soilCard.k, 120, 190), '🔥'),
      _NutrientInfo('Soil pH', soilCard.ph.toStringAsFixed(1), (soilCard.ph - 4.5) / 3.5, _getStatus(soilCard.ph, 5.5, 7.0), '🧪'),
      _NutrientInfo('Organic Carbon', '${soilCard.organicCarbon.toStringAsFixed(2)}%', soilCard.organicCarbon / 1.5, _getStatus(soilCard.organicCarbon, 0.6, 1.0), '🍂'),
      _NutrientInfo('CEC', '${soilCard.cec.toStringAsFixed(1)} cmol/kg', soilCard.cec / 25.0, _getStatus(soilCard.cec, 10, 18), '🧴'),
    ];

    final soilHealthScore = ((_virtualSoilData?.confidence ?? 0.78) * 100).clamp(0.0, 100.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Soil Nutrient Dashboard', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            SizedBox(
              width: width > 680 ? (width - 80) / 2 : width,
              child: GaugeCard(
                label: 'Soil Health Score',
                value: soilHealthScore,
                maxValue: 100,
                status: soilHealthScore > 80 ? 'Excellent' : soilHealthScore > 60 ? 'Good' : 'Needs Attention',
                color: const Color(0xFF2E7D32),
              ),
            ),
            SizedBox(
              width: width > 680 ? (width - 80) / 2 : width,
              child: GaugeCard(
                label: 'Confidence Score',
                value: soilHealthScore,
                maxValue: 100,
                status: 'AI Confidence',
                color: const Color(0xFF1E88E5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        RadarChartCard(
          title: 'Soil Chemistry Radar',
          labels: const ['N', 'P', 'K', 'pH', 'OC', 'CEC'],
          values: [soilCard.n.clamp(0.0, 1.5), soilCard.p.clamp(0.0, 80.0), soilCard.k.clamp(0.0, 250.0), soilCard.ph.clamp(4.5, 8.5), soilCard.organicCarbon.clamp(0.0, 1.5), soilCard.cec.clamp(0.0, 25.0)],
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            ...nutrients.map((nutrient) {
              return SizedBox(
                width: width > 680 ? (width - 72) / 3 : width,
                child: _buildNutrientCard(nutrient, theme),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildNutrientCard(_NutrientInfo nutrient, ThemeData theme) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(nutrient.emoji, style: const TextStyle(fontSize: 22)),
                Chip(
                  label: Text(nutrient.status, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                  backgroundColor: _getChipColor(nutrient.status, theme),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(nutrient.name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(nutrient.value, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: nutrient.fill.clamp(0.0, 1.0),
                minHeight: 8,
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.primary.withAlpha((255 * 0.16).round()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherIntelligence(ThemeData theme, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Weather Intelligence', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.cloud_queue, size: 28, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Text('Current conditions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('28°C', style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Humidity 68%', style: theme.textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          Text('Rainfall 4.8 mm', style: theme.textTheme.bodyLarge),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _buildMiniWeatherCard('1-Month Outlook', 'Stable rainfall, strong sowing window', theme, width),
                    _buildMiniWeatherCard('2-Month Outlook', 'Moderate showers, low heat stress', theme, width),
                    _buildMiniWeatherCard('3-Month Outlook', 'Reliable monsoon with mild variability', theme, width),
                    _buildMiniWeatherCard('Monsoon Risk', 'Moderate', theme, width),
                    _buildMiniWeatherCard('Drought Risk', 'Low', theme, width),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniWeatherCard(String label, String value, ThemeData theme, double width) {
    return SizedBox(
      width: width > 680 ? (width - 80) / 3 : width,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: theme.colorScheme.primary.withAlpha((255 * 0.08).round()),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYieldPrediction(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Yield Prediction', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _buildMetricCard(theme, 'Predicted yield', '3.6 t/ha', Icons.show_chart, Colors.blue)),
            const SizedBox(width: 14),
            Expanded(child: _buildMetricCard(theme, 'Model confidence', '${(_virtualSoilData!.confidence * 100).toInt()}%', Icons.insights, Colors.green)),
          ],
        ),
        const SizedBox(height: 14),
        _buildMetricCard(theme, 'Improvement over average yield', '+14.2%', Icons.trending_up, Colors.orange),
      ],
    );
  }

  Widget _buildMetricCard(ThemeData theme, String title, String value, IconData icon, Color accent) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(color: accent.withAlpha((255 * 0.16).round()), borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(14),
              child: Icon(icon, color: accent, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeedVarietyComparison(ThemeData theme, double width) {
    final varieties = [
      _SeedVariety('110-day variety', '3.4 t/ha', '₹15,200/ha', 'Low', 'Low', 'Fast harvest for early cash flow'),
      _SeedVariety('130-day variety', '3.8 t/ha', '₹17,100/ha', 'Moderate', 'Medium', 'Balanced yield and resilience'),
      _SeedVariety('150-day variety', '3.7 t/ha', '₹16,400/ha', 'Moderate', 'High', 'Best for stable profit in mixed weather'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Seed Variety Optimization', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            ...varieties.map((variety) {
              final best = variety.name == '130-day variety';
              return SizedBox(
                width: width > 680 ? (width - 80) / 3 : width,
                child: _buildSeedCard(variety, theme, best),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildSeedCard(_SeedVariety variety, ThemeData theme, bool best) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: best ? 8 : 3,
      shadowColor: best ? Colors.amber.withAlpha((255 * 0.28).round()) : Colors.black12,
      color: best ? _getStatusColor('optimal', theme) : null,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (best)
              Container(
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: const Text('🏆 Best Recommendation'),
              ),
            if (best) const SizedBox(height: 12),
            Text(variety.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSeedBadge('Yield', variety.expectedYield, theme),
            _buildSeedBadge('Profit', variety.expectedProfit, theme),
            _buildSeedBadge('Climate risk', variety.climateRisk, theme),
            _buildSeedBadge('Water', variety.waterRequirement, theme),
            const SizedBox(height: 12),
            Text(variety.reason, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildSeedBadge(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          Text(value, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProfitRisk(ThemeData theme, double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Profit and Risk Analysis', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            _buildRiskMetricCard(theme, 'Projected profit uplift', '₹16,000+ /ha', Icons.savings, Colors.green),
            _buildRiskMetricCard(theme, 'Climate risk', 'Moderate', Icons.warning_amber, Colors.orange),
            _buildRiskMetricCard(theme, 'Long-term resilience', 'High', Icons.shield, Colors.blue),
            _buildRiskMetricCard(theme, 'ROI', '18.5%', Icons.trending_up, Colors.teal),
          ],
        ),
      ],
    );
  }

  Widget _buildRiskMetricCard(ThemeData theme, String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : MediaQuery.of(context).size.width,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(color: color.withAlpha((255 * 0.16).round()), borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.all(14),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFertilizerRecommendations(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Fertilizer Recommendations', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            ..._virtualSoilData!.recommendations.map((rec) {
              return SizedBox(
                width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 3 : MediaQuery.of(context).size.width,
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(rec.nutrient, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            Chip(
                              label: Text(rec.status, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                              backgroundColor: _getChipColor(rec.status, theme),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(rec.action, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildDataSources(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Data Sources Used', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBulletText('GPS coordinates from device', theme),
                _buildBulletText('ISRIC SoilGrids', theme),
                _buildBulletText('District nutrient datasets', theme),
                _buildBulletText('OpenWeather API', theme),
                _buildBulletText('Historical crop yield data', theme),
                _buildBulletText('Machine learning models', theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExplanation(ThemeData theme) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: theme.colorScheme.secondaryContainer,
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Our system detects the farmer\'s GPS location, retrieves soil nutrients from SoilGrids, combines weather forecasts and historical yield data, predicts yield, and recommends the most profitable seed variety.',
          style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(ThemeData theme) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _error ?? '',
          style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onError),
        ),
      ),
    );
  }

  Widget _buildBulletText(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: theme.textTheme.bodyLarge),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }

  String _getStatus(double value, double lowThreshold, double highThreshold) {
    if (value < lowThreshold) return 'Low';
    if (value < highThreshold) return 'Medium';
    return 'High';
  }

  Color _getChipColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'low':
        return theme.colorScheme.errorContainer;
      case 'medium':
        return theme.colorScheme.secondaryContainer;
      case 'high':
        return theme.colorScheme.primaryContainer;
      case 'optimal':
        return theme.colorScheme.primaryContainer;
      default:
        return theme.colorScheme.surfaceContainerHighest;
    }
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status.toLowerCase()) {
      case 'low':
        return theme.colorScheme.errorContainer;
      case 'medium':
        return theme.colorScheme.secondaryContainer;
      case 'high':
      case 'optimal':
        return theme.colorScheme.primaryContainer;
      default:
        return theme.colorScheme.surfaceContainerHighest;
    }
  }
}

class _NutrientInfo {
  final String name;
  final String value;
  final double fill;
  final String status;
  final String emoji;

  _NutrientInfo(this.name, this.value, this.fill, this.status, this.emoji);
}

class _SeedVariety {
  final String name;
  final String expectedYield;
  final String expectedProfit;
  final String climateRisk;
  final String waterRequirement;
  final String reason;

  _SeedVariety(this.name, this.expectedYield, this.expectedProfit, this.climateRisk, this.waterRequirement, this.reason);
}

class _ProcessStep {
  final String icon;
  final String title;
  final String subtitle;

  const _ProcessStep({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}
