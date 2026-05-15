import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/image_rotation_service.dart';
import '../services/language_service.dart';

class FarmerOnboardingScreen extends StatefulWidget {
  const FarmerOnboardingScreen({super.key});

  @override
  State<FarmerOnboardingScreen> createState() => _FarmerOnboardingScreenState();
}

class _FarmerOnboardingScreenState extends State<FarmerOnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _farmSizeCtrl = TextEditingController();
  final _cropCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  DateTime? _harvestDate;
  String? _needType;
  Uint8List? _pickedImageBytes;
  bool _loading = false;

  String _t(String k) => LanguageService.t(k);

  late final AnimationController _animCtrl;
  late final Animation<double> _fade;

  final List<String> _needTypes = [
    'Sell produce',
    'Check market price',
    'Find subsidy',
    'Find transport',
    'Join micro-cooperative',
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
    _villageCtrl.dispose();
    _farmSizeCtrl.dispose();
    _cropCtrl.dispose();
    _quantityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1A5C36),
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _harvestDate = picked);
  }

  void _handleContinue() async {
    _nameCtrl.text = _nameCtrl.text.trim();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.of(context).pushReplacementNamed('/farmer-dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: Stack(
        children: [
          // Header bg
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 160,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0E3320), Color(0xFF1A5C36)],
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
                              title: _t('personal_details'),
                              children: [
                                _buildField(
                                  controller: _nameCtrl,
                                  label: _t('farmer_name'),
                                  hint: _t('enter_name'),
                                  icon: Icons.person_outline_rounded,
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
                                  controller: _villageCtrl,
                                  label: _t('village'),
                                  hint: 'e.g. Rampur, UP',
                                  icon: Icons.location_on_outlined,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildSectionCard(
                              title: _t('farm_section'),
                              children: [
                                _buildField(
                                  controller: _farmSizeCtrl,
                                  label: _t('farm_size'),
                                  hint: 'e.g. 2.5 acres',
                                  icon: Icons.crop_square_rounded,
                                  keyboardType: TextInputType.number,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _cropCtrl,
                                  label: _t('main_crop'),
                                  hint: 'e.g. Wheat, Rice, Tomato',
                                  icon: Icons.grass_rounded,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildField(
                                  controller: _quantityCtrl,
                                  label: _t('crop_quantity'),
                                  hint: 'e.g. 500 kg',
                                  icon: Icons.scale_outlined,
                                  keyboardType: TextInputType.number,
                                  validator: (v) => v!.isEmpty ? _t('required') : null,
                                ),
                                const SizedBox(height: 16),
                                _buildDateField(),
                                const SizedBox(height: 16),
                                _buildDropdown(),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildPhotoUpload(),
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
              Text(_t('farmer_reg'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  )),
              Text(_t('farm_details'),
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFAAD4BC),
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD875).withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.agriculture_rounded,
                color: Color(0xFFFFD875), size: 22),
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
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A2B22),
              ),
            ),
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
              color: Color(0xFF2A4C38),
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
            color: Color(0xFF1A2B22),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w400),
            prefixIcon: Icon(icon, color: const Color(0xFF2E7D52), size: 20),
            counterText: '',
            filled: true,
            fillColor: const Color(0xFFF3F8F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD4E6DA)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD4E6DA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1A5C36), width: 2),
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

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('harvest_date'),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2A4C38),
            )),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickDate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F8F5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD4E6DA)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    color: Color(0xFF2E7D52), size: 20),
                const SizedBox(width: 12),
                Text(
                  _harvestDate == null
                      ? _t('select_harvest')
                      : '${_harvestDate!.day}/${_harvestDate!.month}/${_harvestDate!.year}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _harvestDate == null
                        ? Colors.grey[400]
                        : const Color(0xFF1A2B22),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF2E7D52), size: 22),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('need_type'),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2A4C38),
            )),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8F5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD4E6DA)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _needType,
              hint: Text(_t('select_need'),
                  style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w400)),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF2E7D52)),
              items: _needTypes
                  .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A2B22),
                            )),
                      ))
                  .toList(),
              onChanged: (val) => setState(() => _needType = val),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoUpload() {
    final uploaded = _pickedImageBytes != null;
    return GestureDetector(
      onTap: _showPhotoSourceDialog,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: uploaded ? const Color(0xFFDCF0E4) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: uploaded ? const Color(0xFF1A5C36) : const Color(0xFFCCDDD4),
            width: uploaded ? 2 : 1.5,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: uploaded
            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _pickedImageBytes != null
                      ? Image.memory(_pickedImageBytes!, width: 60, height: 60, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.check_circle_rounded, color: Color(0xFF1A5C36), size: 32))
                      : const Icon(Icons.check_circle_rounded, color: Color(0xFF1A5C36), size: 32),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_t('photo_uploaded'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A5C36))),
                  Text(_t('photo_hint'), style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ]),
              ])
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.camera_alt_outlined, color: Colors.grey[500], size: 28),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_t('upload_photo'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2A4C38))),
                  Text(_t('photo_sub'), style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ]),
              ]),
      ),
    );
  }

  void _showPhotoSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 18),
          Text(_t('photo_source'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A2B22))),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _photoSourceBtn(
              icon: Icons.camera_alt_rounded,
              label: _t('camera'),
              onTap: () { Navigator.pop(context); _pickImage(); },
            )),
            const SizedBox(width: 12),
            Expanded(child: _photoSourceBtn(
              icon: Icons.photo_library_rounded,
              label: _t('gallery'),
              onTap: () { Navigator.pop(context); _pickImage(); },
            )),
          ]),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Widget _photoSourceBtn({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F8F5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD4E6DA)),
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFF1A5C36), size: 32),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A5C36))),
        ]),
      ),
    );
  }

  Future<void> _pickImage(/* ImageSource source */) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          final correctedBytes = await ImageRotationService.correctImageOrientation(file.bytes!);
          if (mounted) {
            setState(() => _pickedImageBytes = correctedBytes);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_t('permission_denied')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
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
            colors: [Color(0xFF0E3320), Color(0xFF2E7D52)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A5C36).withOpacity(0.40),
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
