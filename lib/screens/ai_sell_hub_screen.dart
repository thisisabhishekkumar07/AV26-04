import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sell_request.dart';
import '../models/vendor_requirement.dart';
import '../services/ai_sell_hub_service.dart';
import '../services/firebase_sell_service.dart';
import '../services/auth_service.dart';

class AiSellHubScreen extends StatefulWidget {
  const AiSellHubScreen({super.key});

  @override
  State<AiSellHubScreen> createState() => _AiSellHubScreenState();
}

class _AiSellHubScreenState extends State<AiSellHubScreen>
    with TickerProviderStateMixin {
  final AiSellHubService _service = AiSellHubService();
  final FirebaseSellService _firebaseService = FirebaseSellService();

  List<Map<String, dynamic>> _products = [];
  Map<String, dynamic>? _selectedProduct;
  List<VendorRequirement> _matches = [];
  bool _isLoading = true;
  bool _isMatching = false;
  String _matchingStep = '';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _loadProducts();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _service.loadFarmerProducts();
      if (mounted) {
        setState(() {
          _products = products;
          _isLoading = false;
        });
        _fadeController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading products: $e')),
        );
      }
    }
  }

  Future<void> _findPerfectMatch() async {
    if (_selectedProduct == null) return;

    setState(() => _isMatching = true);

    // Animated loading steps
    final steps = [
      'Scout Agent analyzing market...',
      'Negotiator Agent comparing offers...',
      'Verification Agent checking reliability...',
      'Matching your perfect buyer...',
    ];

    for (final step in steps) {
      setState(() => _matchingStep = step);
      await Future.delayed(const Duration(seconds: 1));
    }

    try {
      final matches = await _service.findVendorMatches(_selectedProduct!);
      if (mounted) {
        setState(() {
          _matches = matches;
          _isMatching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isMatching = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error finding matches: $e')),
        );
      }
    }
  }

  Future<void> _requestToSell(VendorRequirement vendor) async {
    if (_selectedProduct == null) return;

    final farmerId = FirebaseAuth.instance.currentUser!.uid;
    print('AiSellHubScreen: Creating sell request for farmerId: $farmerId');

    final farmerName = await AuthService.getSavedName();
    final farmerPhone = await AuthService.getSavedPhone() ?? '';

    try {
      final request = SellRequest(
        farmerId: farmerId,
        farmerName: farmerName,
        farmerPhone: farmerPhone,
        vendorId: vendor.vendorId,
        vendorName: vendor.vendorName,
        vendorPhone: vendor.vendorPhone,
        cropListingId: _selectedProduct!['id'] ?? '',
        cropName: _selectedProduct!['crop'] ?? '',
        quantity: (_selectedProduct!['quantityKg'] ?? 0).toInt(),
        requestedPrice: vendor.offeredPricePerKg,
        expectedPrice: _selectedProduct!['expectedPricePerKg'] ?? 0.0,
        qualityGrade: _selectedProduct!['qualityGrade'] ?? '',
        location: _selectedProduct!['location'] ?? '',
        matchScore: vendor.matchScore,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _firebaseService.createSellRequest(request);
      print('AiSellHubScreen: Sell request created successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request sent successfully!')),
        );
        // Reset selection
        setState(() => _selectedProduct = null);
      }
    } catch (e) {
      print('AiSellHubScreen: Error creating sell request: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending request: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0F8F3),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _selectedProduct == null
                            ? _buildProductSelection()
                            : _matches.isEmpty
                                ? _buildMatchInterface()
                                : _buildMatchesView(),
                  ),
                ),
              ],
            ),
          ),
          if (_selectedProduct != null && _matches.isEmpty)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _buildFindMatchButton(),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Sell Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Smart buyer matchmaking and approval workflow',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductSelection() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Product to Sell',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A5C36),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _products.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      itemCount: _products.length,
                      itemBuilder: (context, index) {
                        final product = _products[index];
                        return _buildProductCard(product);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No products found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Upload produce first to start selling',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/upload-produce'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A5C36),
              foregroundColor: Colors.white,
            ),
            child: const Text('Upload Produce'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedProduct = product),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A5C36).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.grass,
                  color: Color(0xFF1A5C36),
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product['crop'] ?? 'Unknown Crop',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(product['quantityKg'] ?? product['quantity'] ?? 0).toStringAsFixed(0)} kg • ₹${(product['expectedPricePerKg'] ?? product['expectedPrice'] ?? 0).toStringAsFixed(2)}/kg',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product['qualityGrade'] ?? 'Grade A',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          product['location'] ?? 'Unknown',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchInterface() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.handshake,
              color: Colors.white,
              size: 60,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Selected: ${_selectedProduct!['crop']}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A5C36),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_selectedProduct!['quantityKg'] ?? _selectedProduct!['quantity'] ?? 0).toStringAsFixed(0)} kg • ₹${(_selectedProduct!['expectedPricePerKg'] ?? _selectedProduct!['expectedPrice'] ?? 0).toStringAsFixed(2)}/kg',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 40),
          const Text(
            'Ready to find perfect buyers?',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFindMatchButton() {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A5C36).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isMatching ? null : _findPerfectMatch,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: _isMatching
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _matchingStep,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '🤖 Find Perfect Match',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.search,
                    color: Colors.white,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildMatchesView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '🏆 Perfect Match Found!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A5C36),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => _showAllMatches(),
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _matches.length,
              itemBuilder: (context, index) {
                final vendor = _matches[index];
                return _buildVendorMatchCard(vendor, isTop: index == 0);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorMatchCard(VendorRequirement vendor, {bool isTop = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isTop ? 8 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: isTop
              ? const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                )
              : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isTop ? Icons.emoji_events : Icons.business,
                    color: isTop ? Colors.white : const Color(0xFF1A5C36),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vendor.vendorName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isTop ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isTop ? Colors.white.withOpacity(0.2) : const Color(0xFF1A5C36).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${vendor.matchScore.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: isTop ? Colors.white : const Color(0xFF1A5C36),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                vendor.buyerType,
                style: TextStyle(
                  color: isTop ? Colors.white.withOpacity(0.8) : Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: isTop ? Colors.white : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    vendor.location,
                    style: TextStyle(
                      color: isTop ? Colors.white.withOpacity(0.8) : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.attach_money,
                    size: 16,
                    color: isTop ? Colors.white : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '₹${vendor.offeredPricePerKg}/kg',
                    style: TextStyle(
                      color: isTop ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.verified,
                    size: 16,
                    color: isTop ? Colors.white : Colors.green,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Reliability: ${vendor.reliabilityScore}%',
                    style: TextStyle(
                      color: isTop ? Colors.white.withOpacity(0.8) : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.star,
                    size: 16,
                    color: isTop ? Colors.white : Colors.amber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${vendor.rating}',
                    style: TextStyle(
                      color: isTop ? Colors.white.withOpacity(0.8) : Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _requestToSell(vendor),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isTop ? Colors.white : const Color(0xFF6A1B9A),
                    foregroundColor: isTop ? const Color(0xFF1A5C36) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Request to Sell'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllMatches() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'All Matches',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _matches.length,
                itemBuilder: (context, index) {
                  final vendor = _matches[index];
                  return _buildVendorMatchCard(vendor, isTop: false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}