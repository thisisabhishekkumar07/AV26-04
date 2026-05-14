import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/purchase_request.dart';
import '../services/ai_buy_hub_service.dart';
import '../services/auth_service.dart';

class AiBuyHubScreen extends StatefulWidget {
  const AiBuyHubScreen({Key? key}) : super(key: key);

  @override
  State<AiBuyHubScreen> createState() => _AiBuyHubScreenState();
}

class _AiBuyHubScreenState extends State<AiBuyHubScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  String? _selectedCrop;
  List<Map<String, dynamic>> _availableFarmers = [];
  Map<String, dynamic>? _perfectMatch;
  Map<String, dynamic>? _negotiationResult;
  bool _isMatching = false;
  bool _isNegotiating = false;
  int _currentAgentStep = 0;

  final List<String> _agentSteps = [
    'Scout Agent analyzing supply...',
    'Quality Agent verifying produce...',
    'Negotiator Agent simulating counter-offers...',
    'Impact Agent evaluating NGO priority...',
    'Matching Agent selecting optimal farmer...',
  ];

  final List<String> _crops = [
    'Tomato', 'Onion', 'Potato', 'Banana', 'Rice', 'Wheat', 'Maize',
    'Cabbage', 'Carrot', 'Chilli', 'Soybean', 'Cotton', 'Sugarcane'
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableFarmers() async {
    if (_selectedCrop == null) return;

    setState(() => _availableFarmers = []);
    final farmers = await AiBuyHubService.getFarmersForCrop(_selectedCrop!);
    setState(() => _availableFarmers = farmers);
  }

  Future<void> _findPerfectMatch() async {
    if (_availableFarmers.isEmpty) return;

    setState(() {
      _isMatching = true;
      _currentAgentStep = 0;
      _perfectMatch = null;
    });

    // Animate through agent steps
    for (int i = 0; i < _agentSteps.length; i++) {
      setState(() => _currentAgentStep = i);
      await Future.delayed(const Duration(seconds: 1));
    }

    // Find the best match
    final match = await AiBuyHubService.findPerfectMatch(
      _availableFarmers,
      await AuthService.getSavedRole() ?? 'vendor',
    );

    setState(() {
      _perfectMatch = match;
      _isMatching = false;
    });
  }

  Future<void> _negotiateBestPrice() async {
    if (_perfectMatch == null) return;

    setState(() => _isNegotiating = true);

    // Simulate negotiation steps
    await Future.delayed(const Duration(seconds: 2));

    final result = await AiBuyHubService.negotiatePrice(
      _perfectMatch!,
      await AuthService.getSavedRole() ?? 'vendor',
    );

    setState(() {
      _negotiationResult = result;
      _isNegotiating = false;
    });
  }

  Future<void> _sendPurchaseRequest() async {
    if (_perfectMatch == null || _negotiationResult == null) return;

    try {
      final buyerId = FirebaseAuth.instance.currentUser!.uid;
      final buyerName = await AuthService.getSavedName() ?? 'Buyer';
      final buyerType = await AuthService.getSavedRole() ?? 'vendor';

      final request = PurchaseRequest(
        buyerId: buyerId,
        buyerName: buyerName,
        buyerType: buyerType,
        farmerId: _perfectMatch!['farmerId'],
        farmerName: _perfectMatch!['farmerName'],
        cropListingId: _perfectMatch!['id'],
        crop: _perfectMatch!['crop'],
        quantityKg: _perfectMatch!['quantityKg'],
        originalPrice: _perfectMatch!['expectedPricePerKg'],
        negotiatedPrice: _negotiationResult!['finalPrice'],
        matchScore: _perfectMatch!['matchScore'],
        status: 'negotiated',
        createdAt: DateTime.now(),
      );

      await AiBuyHubService.createPurchaseRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Purchase request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const SizedBox(width: 16),
              const Text(
                'AI Buy Hub',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover the best farmers using multi-agent AI',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_selectedCrop == null) {
      return _buildCropSelection();
    } else if (_perfectMatch == null) {
      return _buildFarmerDiscovery();
    } else if (_negotiationResult == null) {
      return _buildPerfectMatch();
    } else {
      return _buildNegotiationSummary();
    }
  }

  Widget _buildCropSelection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What would you like to buy?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A5C36),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a crop to find the best farmers',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: _crops.length,
              itemBuilder: (context, index) {
                final crop = _crops[index];
                return _buildCropCard(crop);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropCard(String crop) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCrop = crop);
        _loadAvailableFarmers();
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A5C36), Color(0xFF2E9E60)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A5C36).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            crop,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildFarmerDiscovery() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _selectedCrop = null),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5C36)),
              ),
              const SizedBox(width: 8),
              Text(
                'Available $_selectedCrop Farmers',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A5C36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_availableFarmers.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'No farmers found for this crop.\nTry another crop.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _availableFarmers.length,
                itemBuilder: (context, index) {
                  final farmer = _availableFarmers[index];
                  return _buildFarmerCard(farmer);
                },
              ),
            ),
          if (_availableFarmers.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _isMatching ? null : _findPerfectMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A5C36),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
                          Text(_agentSteps[_currentAgentStep]),
                        ],
                      )
                    : const Text(
                        '🤖 Find Perfect Match',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFarmerCard(Map<String, dynamic> farmer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  farmer['farmerName'] ?? 'Unknown Farmer',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A5C36),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A5C36).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(farmer['quantityKg'] ?? 0).toStringAsFixed(0)} kg',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A5C36),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  farmer['location'] ?? 'Unknown',
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.attach_money, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '₹${(farmer['expectedPricePerKg'] ?? 0).toStringAsFixed(0)}/kg',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerfectMatch() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _perfectMatch = null),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5C36)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Perfect Match Found!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A5C36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  '🏆',
                  style: TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 16),
                Text(
                  _perfectMatch!['farmerName'] ?? 'Unknown Farmer',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_perfectMatch!['crop']} • ${( _perfectMatch!['quantityKg'] ?? 0).toStringAsFixed(0)} kg',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Match Score: ${(_perfectMatch!['matchScore'] ?? 0).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: Show all matches
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A5C36)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('View All Matches'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _negotiateBestPrice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A1B9A),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('🤖 Negotiate Best Price'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNegotiationSummary() {
    final originalPrice = _perfectMatch!['expectedPricePerKg'] ?? 0.0;
    final negotiatedPrice = _negotiationResult!['finalPrice'] ?? 0.0;
    final savings = originalPrice - negotiatedPrice;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _negotiationResult = null),
                icon: const Icon(Icons.arrow_back, color: Color(0xFF1A5C36)),
              ),
              const SizedBox(width: 8),
              const Text(
                'Negotiation Summary',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A5C36),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A5C36), Color(0xFF6A1B9A)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1A5C36).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  '💰',
                  style: TextStyle(fontSize: 48),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AI Negotiation Complete',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                _buildPriceRow('Original Price', originalPrice),
                const SizedBox(height: 12),
                _buildPriceRow('Market Reference', _negotiationResult!['marketPrice'] ?? originalPrice),
                const SizedBox(height: 12),
                if (_negotiationResult!['ngoDiscount'] != null)
                  _buildPriceRow('NGO Priority Discount', -_negotiationResult!['ngoDiscount']),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildPriceRow('Final Negotiated Price', negotiatedPrice, isFinal: true),
                      const SizedBox(height: 8),
                      Text(
                        'Savings: ₹${savings.toStringAsFixed(2)}/kg',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Confidence: ${_negotiationResult!['confidence'] ?? 85}%',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    // TODO: Show full breakdown
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1A5C36)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('View Full Breakdown'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _sendPurchaseRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A5C36),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('📤 Send Purchase Request'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double price, {bool isFinal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isFinal ? Colors.white : Colors.white70,
            fontWeight: isFinal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '₹${price.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 14,
            color: isFinal ? Colors.white : Colors.white70,
            fontWeight: isFinal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
