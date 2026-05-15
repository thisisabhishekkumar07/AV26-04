import 'package:flutter/material.dart';
import '../models/seed_variety_model.dart';
import '../models/soil_data_model.dart';
import '../services/seed_variety_service.dart';
import '../services/weather_service.dart';
import '../widgets/section_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/line_chart_card.dart';
import '../widgets/bar_chart_card.dart';
import '../widgets/risk_badge.dart';
import '../widgets/insight_card.dart';

class SeedVarietyAdvisorScreen extends StatefulWidget {
  final String crop;
  final SoilData soilData;
  final WeatherData weatherData;
  final double predictedYield;

  const SeedVarietyAdvisorScreen({
    required this.crop,
    required this.soilData,
    required this.weatherData,
    required this.predictedYield,
    super.key,
  });

  @override
  State<SeedVarietyAdvisorScreen> createState() => _SeedVarietyAdvisorScreenState();
}

class _SeedVarietyAdvisorScreenState extends State<SeedVarietyAdvisorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cropController = TextEditingController();
  final _variety1Controller = TextEditingController(text: '110-Day Variety');
  final _variety2Controller = TextEditingController(text: '130-Day Variety');
  final _variety3Controller = TextEditingController(text: '150-Day Variety');
  final _marketPriceController = TextEditingController(text: '40');
  final _seedCostController = TextEditingController(text: '18');
  final _areaController = TextEditingController(text: '1');
  String _irrigationType = 'Drip';
  String _waterAvailability = 'Medium';
  String _riskTolerance = 'Medium';
  bool _isLoading = false;
  SeedVarietyRecommendation? _recommendation;

  final List<String> _irrigationOptions = ['Drip', 'Sprinkler', 'Flood'];
  final List<String> _waterOptions = ['Low', 'Medium', 'High'];
  final List<String> _riskOptions = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    _cropController.text = widget.crop;
  }

  @override
  void dispose() {
    _cropController.dispose();
    _variety1Controller.dispose();
    _variety2Controller.dispose();
    _variety3Controller.dispose();
    _marketPriceController.dispose();
    _seedCostController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _compareVarieties() async {
    if (!_formKey.currentState!.validate()) return;

    final crop = _cropController.text.trim();
    final varietyNames = [
      _variety1Controller.text.trim().isEmpty ? '110-Day Variety' : _variety1Controller.text.trim(),
      _variety2Controller.text.trim().isEmpty ? '130-Day Variety' : _variety2Controller.text.trim(),
      _variety3Controller.text.trim().isEmpty ? '150-Day Variety' : _variety3Controller.text.trim(),
    ];
    final marketPrice = double.tryParse(_marketPriceController.text.replaceAll(RegExp(r'[^0-9\.]'), '')) ?? 40.0;
    final seedCost = double.tryParse(_seedCostController.text.replaceAll(RegExp(r'[^0-9\.]'), '')) ?? 18.0;
    final areaHa = double.tryParse(_areaController.text.replaceAll(RegExp(r'[^0-9\.]'), '')) ?? 1.0;

    setState(() => _isLoading = true);
    try {
      final result = await SeedVarietyService.getRecommendation(
        crop: crop,
        soil: widget.soilData,
        weather: widget.weatherData,
        predictedYield: widget.predictedYield,
        waterAvailability: _waterAvailability,
        riskTolerance: _riskTolerance,
        marketPrice: marketPrice,
        seedCost: seedCost,
        irrigationType: _irrigationType,
        areaHa: areaHa,
        varietyNames: varietyNames,
      );
      if (!mounted) return;
      setState(() => _recommendation = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to compare varieties: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, hintText: hint, border: const OutlineInputBorder()),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final alternatives = _recommendation?.alternatives ?? [];
    final profitValues = alternatives.map((item) => item.expectedProfit.toDouble()).toList();
    final riskValues = alternatives.map((item) => item.riskScore.toDouble()).toList();
    final labels = alternatives.map((item) => item.varietyName).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Seed Variety Advisor'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Variety Advisor', subtitle: 'Enter your crop, seed and water details.'),
            const SizedBox(height: 18),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        controller: _cropController,
                        label: 'Crop Name',
                        hint: 'Tomato, Wheat, Paddy',
                        validator: (value) => (value == null || value.isEmpty) ? 'Enter crop name' : null,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity, child: _buildTextField(controller: _variety1Controller, label: 'Variety 1', hint: '110-Day Variety')),
                          SizedBox(width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity, child: _buildTextField(controller: _variety2Controller, label: 'Variety 2', hint: '130-Day Variety')),
                          SizedBox(width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity, child: _buildTextField(controller: _variety3Controller, label: 'Variety 3', hint: '150-Day Variety')),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _buildDropdown(theme, 'Irrigation', _irrigationType, _irrigationOptions, (value) {
                            setState(() => _irrigationType = value ?? _irrigationType);
                          }),
                          _buildDropdown(theme, 'Water Availability', _waterAvailability, _waterOptions, (value) {
                            setState(() => _waterAvailability = value ?? _waterAvailability);
                          }),
                          _buildDropdown(theme, 'Risk Tolerance', _riskTolerance, _riskOptions, (value) {
                            setState(() => _riskTolerance = value ?? _riskTolerance);
                          }),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity, child: _buildTextField(controller: _marketPriceController, label: 'Market Price', hint: '₹ / kg', keyboardType: TextInputType.number, validator: (value) => (value == null || value.isEmpty) ? 'Enter market price' : null)),
                          SizedBox(width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 2 : double.infinity, child: _buildTextField(controller: _seedCostController, label: 'Seed Cost', hint: '₹ / kg', keyboardType: TextInputType.number, validator: (value) => (value == null || value.isEmpty) ? 'Enter seed cost' : null)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildTextField(controller: _areaController, label: 'Area (ha)', hint: '1.0', keyboardType: TextInputType.number, validator: (value) => (value == null || value.isEmpty) ? 'Enter area' : null),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _compareVarieties,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                        child: Text(_isLoading ? 'Comparing varieties...' : 'Compare Varieties'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_recommendation != null) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'AI Recommendation', subtitle: 'Optimized by soil, weather and market signals.'),
              const SizedBox(height: 14),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Best choice', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                      const SizedBox(height: 10),
                      Text(_recommendation!.recommendedVariety.varietyName, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Text('Expected yield: ${_recommendation!.recommendedVariety.expectedYield.toStringAsFixed(1)} t/ha', style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 6),
                      Text('Projected profit: ₹${_recommendation!.recommendedVariety.expectedProfit.toStringAsFixed(0)}', style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Wrap(spacing: 12, runSpacing: 12, children: [
                        RiskBadge(label: 'Water', value: _recommendation!.recommendedVariety.waterRequirement, color: const Color(0xFF0288D1)),
                        RiskBadge(label: 'Climate', value: _recommendation!.recommendedVariety.climateRisk, color: const Color(0xFFFB8C00)),
                        RiskBadge(label: 'Confidence', value: '${_recommendation!.recommendedVariety.confidence.toStringAsFixed(0)}%', color: const Color(0xFF2E7D32)),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              LineChartCard(title: 'Profit Comparison', values: profitValues, labels: labels, color: const Color(0xFF1B5E20)),
              const SizedBox(height: 18),
              BarChartCard(title: 'Risk Scores', values: riskValues, labels: labels, color: const Color(0xFFD84315)),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, '/smart-crop-calendar', arguments: {
                  'cropName': widget.crop,
                  'variety': _recommendation!.recommendedVariety,
                  'soilData': widget.soilData,
                  'weatherData': widget.weatherData,
                  'predictedYield': widget.predictedYield,
                  'expectedProfit': _recommendation!.recommendedVariety.expectedProfit,
                  'maturityDays': _recommendation!.recommendedVariety.durationDays,
                }),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                child: const Text('View Smart Crop Calendar'),
              ),
              const SizedBox(height: 18),
              const InsightCard(title: 'Recommendation Insight', subtitle: 'The chosen variety balances yield, profit and climate risk for your farm profile.', icon: Icons.insights),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Alternative Varieties', subtitle: 'Compare the top options side by side.'),
              const SizedBox(height: 14),
              SizedBox(
                height: 360,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: alternatives.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final variety = alternatives[index];
                    return _buildVarietyCard(variety, variety.varietyName == _recommendation!.recommendedVariety.varietyName, theme, MediaQuery.of(context).size.width > 680 ? 320 : MediaQuery.of(context).size.width - 56);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(ThemeData theme, String label, String value, List<String> options, ValueChanged<String?> onChanged) {
    return SizedBox(
      width: MediaQuery.of(context).size.width > 680 ? (MediaQuery.of(context).size.width - 80) / 3 : double.infinity,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            items: options.map((option) => DropdownMenuItem(value: option, child: Text(option))).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildVarietyCard(SeedVarietyOption variety, bool isBest, ThemeData theme, double width) {
    return SizedBox(
      width: width,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isBest) ...[
                Container(
                  decoration: BoxDecoration(color: theme.colorScheme.primary.withAlpha((255 * 0.16).round()), borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text('Recommended', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                ),
                const SizedBox(height: 12),
              ],
              Text(variety.varietyName, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _buildDetailLine('Duration', '${variety.durationDays} days', isBest, theme),
              _buildDetailLine('Yield', '${variety.expectedYield.toStringAsFixed(1)} t/ha', isBest, theme),
              _buildDetailLine('Profit', '₹${variety.expectedProfit.toStringAsFixed(0)}', isBest, theme),
              _buildDetailLine('Water', variety.waterRequirement, isBest, theme),
              _buildDetailLine('Risk', '${variety.riskScore.toStringAsFixed(0)}%', isBest, theme),
              _buildDetailLine('Confidence', '${variety.confidence.toStringAsFixed(0)}%', isBest, theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailLine(String label, String value, bool highlighted, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: highlighted ? theme.colorScheme.primary : theme.colorScheme.onSurface)),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: highlighted ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
