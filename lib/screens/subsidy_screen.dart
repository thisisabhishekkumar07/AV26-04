import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SubsidyScreen extends StatefulWidget {
  const SubsidyScreen({super.key});

  @override
  State<SubsidyScreen> createState() => _SubsidyScreenState();
}

class _SubsidyScreenState extends State<SubsidyScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  final List<Map<String, String>> _schemes = [
    {
      'emoji': '🌾',
      'name': 'PM-KISAN',
      'amount': '₹6,000/year',
      'description': 'Direct income support for farmer families',
      'eligibility': 'Aadhaar linked bank account, land record proof, resident of India',
      'documents': 'Aadhaar, Bank passbook, Land record',
      'officialUrl': 'https://pmkisan.gov.in/',
    },
    {
      'emoji': '🏦',
      'name': 'Kisan Credit Card',
      'amount': 'Up to ₹3,00,000',
      'description': 'Flexible farm credit with interest subsidy',
      'eligibility': 'Farmer family, land ownership or tenant proof, good repayment history',
      'documents': 'Aadhaar, Land records, Income proof, Bank details',
      'officialUrl': 'https://www.myscheme.gov.in/schemes/kcc',
    },
    {
      'emoji': '🌐',
      'name': 'e-NAM',
      'amount': 'Digital market access',
      'description': 'Online agricultural market platform for better prices',
      'eligibility': 'Registered farmer, linked bank account, valid mobile number',
      'documents': 'Aadhaar, Bank passbook, Mobile number',
      'officialUrl': 'https://www.enam.gov.in/',
    },
    {
      'emoji': '🧪',
      'name': 'Soil Health Card',
      'amount': 'Free soil testing',
      'description': 'Soil analysis and nutrient recommendations for farms',
      'eligibility': 'Farmer with cultivable land, Aadhaar or land document',
      'documents': 'Aadhaar, Land record, Sample soil details',
      'officialUrl': 'https://soilhealth.dac.gov.in/',
    },
    {
      'emoji': '☂️',
      'name': 'PM Fasal Bima Yojana',
      'amount': 'Crop insurance coverage',
      'description': 'Protects farmers against yield losses due to weather or pests',
      'eligibility': 'Farmer with insured crop, premium payment',
      'documents': 'Aadhaar, Bank account, Crop details, Land record',
      'officialUrl': 'https://pmfby.gov.in/',
    },
    {
      'emoji': '🌱',
      'name': 'National Horticulture Board',
      'amount': 'Support for horticulture infrastructure',
      'description': 'Grants for marketing and post-harvest infrastructure',
      'eligibility': 'Farmer, FPO, company or cooperative in horticulture sector',
      'documents': 'Project report, Aadhaar, Bank account, Land documents',
      'officialUrl': 'https://nhb.gov.in/',
    },
    {
      'emoji': '🏗️',
      'name': 'Agriculture Infrastructure Fund',
      'amount': 'Loans for storage and processing',
      'description': 'Financial support for farm infrastructure projects',
      'eligibility': 'Farmer, FPO, rural entrepreneur',
      'documents': 'Aadhaar, Business plan, Bank account, Land documents',
      'officialUrl': 'https://agriinfra.dac.gov.in/',
    },
    {
      'emoji': '🔍',
      'name': 'MyScheme Agriculture',
      'amount': 'Search agriculture schemes',
      'description': 'Find government schemes for agriculture and rural development',
      'eligibility': 'Farmers and rural entrepreneurs',
      'documents': 'Depends on selected scheme',
      'officialUrl': 'https://www.myscheme.gov.in/search/category/Agriculture,Rural%20&%20Environment',
    },
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open website. Please try again.')),
        );
      }
      return;
    }
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open website. Please try again.')),
        );
      }
    }
  }

  void _showSchemeDetails(Map<String, String> scheme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(scheme['name'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(scheme['description'] ?? '', style: const TextStyle(fontSize: 14, color: Colors.black87)),
              const SizedBox(height: 16),
              Text('Eligibility', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(scheme['eligibility'] ?? '', style: const TextStyle(fontSize: 13, color: Colors.black87)),
              const SizedBox(height: 14),
              Text('Documents', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(scheme['documents'] ?? '', style: const TextStyle(fontSize: 13, color: Colors.black87)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _openUrl(scheme['officialUrl'] ?? '');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00695C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Open Official Website', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F8F3),
      body: FadeTransition(
        opacity: _fade,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF26A69A), Color(0xFF00695C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Subsidy Finder',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Government schemes for farmers',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFB2DFDB),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F2F1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF00695C).withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00695C).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF00695C), size: 20),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Unlock ₹50,000+ in schemes for your farm',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF00695C),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Active Schemes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A2B22),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._schemes.expand((scheme) => [
                            _buildSubsidyCard(scheme),
                            const SizedBox(height: 12),
                          ]),
                          const SizedBox(height: 20),
                          const Text(
                            'Required Documents',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A2B22),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildDocumentTile('Aadhar Card'),
                          const SizedBox(height: 8),
                          _buildDocumentTile('Land Record (Jamabandi)'),
                          const SizedBox(height: 8),
                          _buildDocumentTile('Bank Account Details'),
                          const SizedBox(height: 8),
                          _buildDocumentTile('Crop Information'),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Application started!')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00695C),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Check Eligibility',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubsidyCard(Map<String, String> scheme) {
    final color = const Color(0xFF00695C);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(scheme['emoji'] ?? '🌾', style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scheme['name'] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(scheme['description'] ?? '', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Info',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(scheme['amount'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1A2B22))),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _subsidyButton('View Details', () => _showSchemeDetails(scheme)),
              _subsidyButton('Open Official Website', () => _openUrl(scheme['officialUrl'] ?? '')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _subsidyButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE0F2F1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF00695C).withOpacity(0.2)),
        ),
        child: Text(label, style: const TextStyle(color: Color(0xFF00695C), fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    );
  }

  Widget _buildDocumentTile(String doc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00695C).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.check_circle_rounded, color: Color(0xFF00695C), size: 18),
          ),
          const SizedBox(width: 10),
          Text(doc, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
