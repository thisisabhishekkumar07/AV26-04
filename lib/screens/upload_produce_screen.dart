import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/image_rotation_service.dart';

import '../models/farmer_produce_request.dart';
import '../models/farmer_crop_listing.dart';
import '../services/logistics_match_service.dart';
import '../services/farmer_crop_storage_service.dart';
import '../services/firestore_crop_service.dart';
import 'agent_processing_screen.dart';

class UploadProduceScreen extends StatefulWidget {
  const UploadProduceScreen({super.key});

  @override
  State<UploadProduceScreen> createState() => _UploadProduceScreenState();
}

class _UploadProduceScreenState extends State<UploadProduceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  // ── State ──
  int _step = 0; // 0=crop, 1=qty, 2=price, 3=date, 4=photo, 5=review
  String? _selectedCrop;
  double _qty = 100.0; // kg
  int _price = 20; // ₹/kg
  DateTime? _harvestDate;
  final List<Uint8List> _images = [];
  bool _isLoading = false;

  static const _crops = [
    ('🍅', 'Tomato'),
    ('🥔', 'Potato'),
    ('🧅', 'Onion'),
    ('🌾', 'Wheat'),
    ('🍚', 'Rice'),
    ('🌽', 'Maize'),
    ('🥬', 'Cabbage'),
    ('🫘', 'Soybean'),
    ('🥕', 'Carrot'),
    ('🌶️', 'Chilli'),
    ('🍆', 'Brinjal'),
    ('🥒', 'Cucumber'),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // ── Navigation ──
  void _next() {
    if (_step == 0 && _selectedCrop == null) {
      _snack('Please select a crop');
      return;
    }
    if (_step == 3 && _harvestDate == null) {
      _snack('Please pick a harvest date');
      return;
    }
    if (_step < 5) setState(() => _step++);
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontSize: 15)),
      backgroundColor: const Color(0xFFD32F2F),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  // ── Date ──
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _harvestDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      builder: (c, child) => Theme(
        data: Theme.of(c).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1A5C36),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF1A2B22),
          ),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _harvestDate = d);
  }

  // ── Photo ──
  Future<void> _pickPhoto(/* ImageSource src */) async {
    if (_images.length >= 5) return;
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
            setState(() => _images.add(correctedBytes));
          }
        }
      }
    } catch (_) {}
  }

  // ── Submit ──
  Future<void> _confirmSubmit() async {
    if (_selectedCrop == null) {
      _snack('Please select a crop');
      return;
    }

    final now = DateTime.now();
    final harvestDate = _harvestDate ?? now;
    final parsedQty = _qty > 0 ? _qty : 100.0;

    final listing = FarmerCropListing(
      id: 'listing_${now.millisecondsSinceEpoch}',
      farmerName: 'Rajesh Kumar',
      crop: _selectedCrop!,
      quantityKg: parsedQty,
      location: 'Rampur, Uttar Pradesh',
      expectedPricePerKg: _price.toDouble(),
      qualityGrade: 'Grade A',
      harvestDate: harvestDate,
      needsTransport: false,
      status: 'open',
      createdAt: now,
    );

    final request = FarmerProduceRequest(
      farmerName: listing.farmerName,
      crop: listing.crop,
      quantity: listing.quantityKg.toInt(),
      location: listing.location,
      harvestDate: harvestDate,
      imagePath: null,
    );

    setState(() => _isLoading = true);
    try {
      // Save to SharedPreferences (existing)
      await FarmerCropStorageService.saveCropListing(listing);

      // Save to Firestore (new)
      await FirestoreCropService().saveCropToFirestore(
        cropName: listing.crop,
        quantityKg: listing.quantityKg,
        location: listing.location,
        expectedPricePerKg: listing.expectedPricePerKg,
        qualityGrade: listing.qualityGrade,
        harvestDate: harvestDate,
        farmerName: listing.farmerName,
      );

      await LogisticsMatchService.saveTransportRequest(
        farmerName: request.farmerName,
        location: request.location,
        crop: request.crop,
        quantityKg: request.quantity.toDouble(),
        createdAt: request.harvestDate,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('✅ Crop saved and available for AI selling assistant.'),
        backgroundColor: const Color(0xFF1A5C36),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AgentProcessingScreen(request: request),
        ),
      );
    } catch (_) {
      _snack('Something went wrong while saving your request.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ══════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final titles = [
      'Select Crop 🌱',
      'How Much? ⚖️',
      'Your Price 💰',
      'Harvest Date 📅',
      'Add Photos 📸',
      'Review & Submit ✅',
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(children: [
          // Green header
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A5C36), Color(0xFF2E7D52)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(children: [
                  GestureDetector(
                    onTap: _back,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titles[_step],
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white)),
                          Text('Step ${_step + 1} of 6',
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFAAD4BC),
                                  fontWeight: FontWeight.w500)),
                        ]),
                  ),
                ]),
              ),
              // ── Progress bar ──
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / 6,
                    minHeight: 6,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF4ADE80)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // ── Body ──
              Expanded(child: _buildStep()),
              // ── Bottom button ──
              if (_step < 5)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A5C36),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        elevation: 0,
                      ),
                      child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Next →',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800)),
                          ]),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _stepCrop();
      case 1:
        return _stepQty();
      case 2:
        return _stepPrice();
      case 3:
        return _stepDate();
      case 4:
        return _stepPhoto();
      case 5:
        return _stepReview();
      default:
        return const SizedBox();
    }
  }

  // ── STEP 0: Crop (visual grid) ──
  Widget _stepCrop() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: _crops.length,
        itemBuilder: (_, i) {
          final crop = _crops[i];
          final selected = _selectedCrop == crop.$2;
          return GestureDetector(
            onTap: () => setState(() => _selectedCrop = crop.$2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF1A5C36) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF1A5C36)
                      : const Color(0xFFE0E0E0),
                  width: selected ? 2.5 : 1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                            color: const Color(0xFF1A5C36).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ]
                    : [],
              ),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(crop.$1, style: const TextStyle(fontSize: 36)),
                    const SizedBox(height: 6),
                    Text(crop.$2,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : const Color(0xFF1A2B22),
                        )),
                    if (selected)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Icon(Icons.check_circle,
                            color: Color(0xFF4ADE80), size: 18),
                      ),
                  ]),
            ),
          );
        },
      ),
    );
  }

  // ── STEP 1: Quantity (premium controls) ──
  Widget _stepQty() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⚖️', style: TextStyle(fontSize: 50)),
          const SizedBox(height: 16),
          const Text(
            'How much produce are you uploading?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2B22),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Text('${_qty.toStringAsFixed(0)} kg',
                    style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A5C36))),
                const SizedBox(height: 12),
                const Text('Quantity saved internally as a decimal',
                    style: TextStyle(fontSize: 14, color: Color(0xFF5A7A68))),
                const SizedBox(height: 26),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _roundBtn(Icons.remove, () {
                      if (_qty > 10) {
                        setState(() => _qty -= 10);
                      }
                    }),
                    _roundBtn(Icons.add, () => setState(() => _qty += 10)),
                  ],
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final value in [50, 100, 250, 500, 1000])
                      _chipBtn('$value kg', () {
                        setState(() => _qty = value.toDouble());
                      }, _qty == value),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── STEP 2: Price (+/- buttons) ──
  Widget _stepPrice() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('💰', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text('Price per kg?',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2B22))),
          const SizedBox(height: 28),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _roundBtn(Icons.remove, () {
              if (_price > 1) setState(() => _price -= 5);
            }),
            const SizedBox(width: 24),
            Container(
              width: 150,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF1A5C36), width: 2),
              ),
              child: Column(children: [
                Text('₹$_price',
                    style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A5C36))),
                const Text('per kg',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A7A68))),
              ]),
            ),
            const SizedBox(width: 24),
            _roundBtn(Icons.add, () => setState(() => _price += 5)),
          ]),
          const SizedBox(height: 20),
          Wrap(spacing: 10, runSpacing: 8, children: [
            for (final v in [10, 20, 50, 100, 200])
              _chipBtn('₹$v', () => setState(() => _price = v), _price == v),
          ]),
          const SizedBox(height: 16),
          Text('Total: ₹${_qty * _price}',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A5C36))),
        ]),
      ),
    );
  }

  // ── STEP 3: Date ──
  Widget _stepDate() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('📅', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text('When was it harvested?',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2B22))),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: _harvestDate != null
                        ? const Color(0xFF1A5C36)
                        : const Color(0xFFE0E0E0),
                    width: 2),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.calendar_month_rounded,
                    color: _harvestDate != null
                        ? const Color(0xFF1A5C36)
                        : Colors.grey,
                    size: 28),
                const SizedBox(width: 14),
                Text(
                  _harvestDate != null
                      ? DateFormat('dd MMM yyyy').format(_harvestDate!)
                      : 'Tap to pick date',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _harvestDate != null
                        ? const Color(0xFF1A2B22)
                        : Colors.grey,
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          // Quick date chips
          Wrap(spacing: 10, runSpacing: 8, children: [
            _chipBtn('Today', () => setState(() => _harvestDate = DateTime.now()),
                _isToday(_harvestDate)),
            _chipBtn(
                'Yesterday',
                () => setState(() =>
                    _harvestDate = DateTime.now().subtract(const Duration(days: 1))),
                _isYesterday(_harvestDate)),
          ]),
        ]),
      ),
    );
  }

  bool _isToday(DateTime? d) =>
      d != null &&
      d.day == DateTime.now().day &&
      d.month == DateTime.now().month;
  bool _isYesterday(DateTime? d) {
    if (d == null) return false;
    final y = DateTime.now().subtract(const Duration(days: 1));
    return d.day == y.day && d.month == y.month;
  }

  // ── STEP 4: Photo ──
  Widget _stepPhoto() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Center(
            child: Text('${_images.length}/5 photos',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5A7A68)))),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
              child: _photoSrcCard(Icons.camera_alt_rounded, 'Camera',
                  () => _pickPhoto())),
          const SizedBox(width: 12),
          Expanded(
              child: _photoSrcCard(Icons.photo_library_rounded, 'Gallery',
                  () => _pickPhoto())),
        ]),
        if (_images.isNotEmpty) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => Stack(clipBehavior: Clip.none, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(_images[i],
                      width: 100, height: 100, fit: BoxFit.cover),
                ),
                Positioned(
                  top: -6,
                  right: -6,
                  child: GestureDetector(
                    onTap: () => setState(() => _images.removeAt(i)),
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                          color: Color(0xFFD32F2F), shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 12),
        const Text('(Optional — but photos help sell faster!)',
            style: TextStyle(fontSize: 13, color: Color(0xFF5A7A68))),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            onPressed: _next,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF1A5C36)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Skip / Continue →',
                style: TextStyle(
                    color: Color(0xFF1A5C36),
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  Widget _photoSrcCard(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: const Color(0xFF1A5C36), size: 36),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2B22))),
        ]),
      ),
    );
  }

  // ── STEP 5: Review ──
  Widget _stepReview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row('🌱', 'Crop', _selectedCrop ?? ''),
                _row('⚖️', 'Quantity', '$_qty kg'),
                _row('💰', 'Price', '₹$_price/kg'),
                _row('💵', 'Total', '₹${_qty * _price}'),
                _row('📅', 'Date',
                    _harvestDate != null ? DateFormat('dd MMM yyyy').format(_harvestDate!) : '—'),
                _row('📸', 'Photos', '${_images.length}'),
              ]),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _confirmSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A5C36),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFF1A5C36).withOpacity(0.6),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              elevation: 0,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                : const Text('Save & Run AI Agents',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
        ),
      ]),
    );
  }

  Widget _row(String emoji, String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Text('$key:',
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5A7A68))),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1A2B22))),
      ]),
    );
  }

  // ── Shared widgets ──
  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1A5C36),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _chipBtn(String label, VoidCallback onTap, bool active) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF1A5C36) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color:
                  active ? const Color(0xFF1A5C36) : const Color(0xFFE0E0E0)),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : const Color(0xFF1A2B22),
            )),
      ),
    );
  }
}
