import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/language_service.dart';

class LogisticsOnboardingScreen extends StatefulWidget {
  const LogisticsOnboardingScreen({super.key});

  @override
  State<LogisticsOnboardingScreen> createState() => _LogisticsOnboardingScreenState();
}

class _LogisticsOnboardingScreenState extends State<LogisticsOnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  final _rangeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  String? _selectedState;
  String? _vehicleType;
  bool _loading = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fade;
  String _t(String k) => LanguageService.t(k);

  static const _vehicleTypes = [
    'Truck',
    'Mini-Truck',
    'Tractor',
    'Refrigerated Van',
    'Pick-up Van',
    'Temper',
  ];

  static const _indianStates = [
    'Andhra Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
    'Delhi', 'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh',
    'Jharkhand', 'Karnataka', 'Kerala', 'Madhya Pradesh',
    'Maharashtra', 'Manipur', 'Meghalaya', 'Odisha', 'Punjab',
    'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana',
    'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _capacityCtrl.dispose();
    _rangeCtrl.dispose();
    _priceCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    _nameCtrl.text = _nameCtrl.text.trim();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context).pushReplacementNamed('/logistics-dashboard');
  }

  double get _tripEstimate {
    final range = double.tryParse(_rangeCtrl.text) ?? 0;
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    return range * price;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7FF),
      body: Stack(
        children: [
          // Header bg
          Positioned(
            top: 0, left: 0, right: 0,
            height: 160,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D3D6B), Color(0xFF1E6FA8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
              ),
            ),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            _buildSectionCard(
                              title: _t('provider_details'),
                              children: [
                                _buildField(
                                  controller: _nameCtrl,
                                  label: _t('provider_name'),
                                  hint: 'e.g. SpeedCargo India',
                                  icon: Icons.business_rounded,
                                  keyboardType: TextInputType.name,
                                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')), LengthLimitingTextInputFormatter(30)],
                                  maxLength: 30,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return _t('required');
                                    final cleaned = v.trim();
                                    if (cleaned.isEmpty) return 'Please enter a valid name using letters only.';
                                    final isValid = RegExp(r'^[A-Za-z ]{2,30}$').hasMatch(cleaned) && cleaned.replaceAll(' ', '').length >= 2;
                                    if (!isValid) return 'Please enter a valid name using letters only.';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _phoneCtrl,
                                  label: _t('phone_number'),
                                  hint: _t('phone_hint'),
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  maxLength: 10,
                                  validator: (v) => v!.length < 10 ? _t('invalid_number') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildSearchableDropdown(
                                  label: _t('operating_state'),
                                  value: _selectedState,
                                  hint: _t('select_state'),
                                  items: _indianStates,
                                  icon: Icons.location_on_outlined,
                                  onChanged: (val) => setState(() => _selectedState = val),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildSectionCard(
                              title: _t('vehicle_section'),
                              children: [
                                _buildSearchableDropdown(
                                  label: _t('vehicle_type'),
                                  value: _vehicleType,
                                  hint: _t('select_vehicle'),
                                  items: _vehicleTypes,
                                  icon: Icons.local_shipping_outlined,
                                  onChanged: (val) => setState(() => _vehicleType = val),
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _plateCtrl,
                                  label: _t('vehicle_plate'),
                                  hint: 'e.g. MH 12 AB 3456',
                                  icon: Icons.confirmation_number_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _capacityCtrl,
                                  label: _t('capacity'),
                                  hint: 'e.g. 5',
                                  icon: Icons.scale_outlined,
                                  keyboardType: TextInputType.number,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _rangeCtrl,
                                  label: _t('max_range'),
                                  hint: 'e.g. 500',
                                  icon: Icons.route_outlined,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _priceCtrl,
                                  label: _t('price_per_km'),
                                  hint: 'e.g. 18',
                                  icon: Icons.currency_rupee_rounded,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => setState(() {}),
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildTripEstimator(),
                              ],
                            ),
                            const SizedBox(height: 28),
                            _buildContinueButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_t('logistics_reg'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  )),
              Text(_t('reg_transport'),
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFB0D4F0),
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.local_shipping_rounded,
                color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildTripEstimator() {
    final estimate = _tripEstimate;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E6FA8), Color(0xFF2E88C5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E6FA8).withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calculate_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_t('trip_estimate'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 4),
              Text(
                estimate > 0
                    ? '₹${estimate.toStringAsFixed(0)} ${_t('per_trip')}'
                    : _t('enter_estimate'),
                style: TextStyle(
                  color: estimate > 0 ? const Color(0xFFFFD875) : Colors.white70,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D3D6B),
                )),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A3A5C),
            )),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          validator: validator,
          onChanged: onChanged,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0D3D6B),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w400),
            prefixIcon: Icon(icon, color: const Color(0xFF1E6FA8), size: 20),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF0F7FF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFBDD8EF)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFBDD8EF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1E6FA8), width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchableDropdown({
    required String label,
    required String? value,
    required String hint,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A3A5C),
            )),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showSearchSheet(
            context: context,
            title: label,
            items: items,
            selected: value,
            onSelect: onChanged,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F7FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: value != null
                    ? const Color(0xFF1E6FA8)
                    : const Color(0xFFBDD8EF),
                width: value != null ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF1E6FA8), size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value ?? hint,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: value != null ? const Color(0xFF0D3D6B) : Colors.grey[400],
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF1E6FA8)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSearchSheet({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selected,
    required void Function(String?) onSelect,
  }) {
    String query = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = items
              .where((i) => i.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0D3D6B),
                      )),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: TextField(
                    autofocus: true,
                    onChanged: (v) => setSheetState(() => query = v),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF1E6FA8)),
                      filled: true,
                      fillColor: const Color(0xFFF0F7FF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      final isSelected = item == selected;
                      return ListTile(
                        title: Text(item,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF1E6FA8) : const Color(0xFF1A2B22),
                            )),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle_rounded,
                                color: Color(0xFF1E6FA8), size: 20)
                            : null,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        onTap: () {
                          onSelect(item);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContinueButton() {
    return GestureDetector(
      onTap: _loading ? null : _handleContinue,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D3D6B), Color(0xFF2E88C5)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E6FA8).withOpacity(0.40),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: _loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _t('continue_dashboard'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ],
                ),
        ),
      ),
    );
  }
}
