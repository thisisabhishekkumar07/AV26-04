import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/language_service.dart';

class VendorOnboardingScreen extends StatefulWidget {
  const VendorOnboardingScreen({super.key});

  @override
  State<VendorOnboardingScreen> createState() => _VendorOnboardingScreenState();
}

class _VendorOnboardingScreenState extends State<VendorOnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _cropsCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _qualityCtrl = TextEditingController();
  final _deliveryCtrl = TextEditingController();
  String? _buyerType;
  String? _frequency;
  bool _loading = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fade;
  String _t(String k) => LanguageService.t(k);

  final List<String> _buyerTypes = [
    'Retailer',
    'Restaurant',
    'Mandi Trader',
    'Wholesaler',
    'Orphanage / NGO',
    'Community Kitchen',
  ];

  final List<String> _frequencies = [
    'One-time',
    'Daily',
    'Weekly',
    'Monthly',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _cropsCtrl.dispose();
    _quantityCtrl.dispose();
    _qualityCtrl.dispose();
    _deliveryCtrl.dispose();
    super.dispose();
  }

  void _handleContinue() async {
    _nameCtrl.text = _nameCtrl.text.trim();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context).pushReplacementNamed('/vendor-dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5EE),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 160,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7B2D00), Color(0xFFE87C2A)],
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
                              title: _t('business_details'),
                              children: [
                                _buildField(
                                  controller: _nameCtrl,
                                  label: _t('vendor_name'),
                                  hint: _t('enter_name'),
                                  icon: Icons.storefront_outlined,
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
                                _buildField(
                                  controller: _locationCtrl,
                                  label: _t('location'),
                                  hint: 'City or area',
                                  icon: Icons.location_on_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildDropdown(
                                  label: _t('buyer_type'),
                                  value: _buyerType,
                                  hint: _t('select_buyer_type'),
                                  items: _buyerTypes,
                                  icon: Icons.category_outlined,
                                  onChanged: (val) => setState(() => _buyerType = val),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildSectionCard(
                              title: _t('buying_req'),
                              children: [
                                _buildField(
                                  controller: _cropsCtrl,
                                  label: _t('crops_needed'),
                                  hint: 'e.g. Tomato, Onion, Rice',
                                  icon: Icons.grass_rounded,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _quantityCtrl,
                                  label: _t('quantity_needed'),
                                  hint: 'e.g. 200 kg per week',
                                  icon: Icons.scale_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _qualityCtrl,
                                  label: _t('quality_grade'),
                                  hint: 'e.g. Grade A, Export quality',
                                  icon: Icons.verified_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _deliveryCtrl,
                                  label: _t('delivery_location'),
                                  hint: 'e.g. Azadpur Mandi, Delhi',
                                  icon: Icons.local_shipping_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildDropdown(
                                  label: _t('buying_frequency'),
                                  value: _frequency,
                                  hint: _t('how_often'),
                                  items: _frequencies,
                                  icon: Icons.repeat_rounded,
                                  onChanged: (val) => setState(() => _frequency = val),
                                ),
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
              Text(_t('vendor_reg'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  )),
              Text(_t('setup_buying'),
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFFFCB9A),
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
            child: const Icon(Icons.storefront_rounded,
                color: Colors.white, size: 22),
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
                  color: Color(0xFF2A1500),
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4A2200),
            )),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          validator: validator,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2A1500),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w400),
            prefixIcon: Icon(icon, color: const Color(0xFFE87C2A), size: 20),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFFFF8F2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFEED5BB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFEED5BB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE87C2A), width: 2),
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

  Widget _buildDropdown({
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
              color: Color(0xFF4A2200),
            )),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEED5BB)),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFE87C2A), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: value,
                    hint: Text(hint,
                        style: TextStyle(
                            color: Colors.grey[400], fontWeight: FontWeight.w400)),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFFE87C2A)),
                    items: items
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2A1500),
                                  )),
                            ))
                        .toList(),
                    onChanged: onChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
            colors: [Color(0xFF7B2D00), Color(0xFFE87C2A)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE87C2A).withOpacity(0.40),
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
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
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
                    Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 20),
                  ],
                ),
        ),
      ),
    );
  }
}
