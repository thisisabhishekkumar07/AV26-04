import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sell_request.dart';
import '../services/firebase_sell_service.dart';
import '../services/auth_service.dart';

class VendorSellRequestsScreen extends StatefulWidget {
  const VendorSellRequestsScreen({Key? key}) : super(key: key);

  @override
  State<VendorSellRequestsScreen> createState() => _VendorSellRequestsScreenState();
}

class _VendorSellRequestsScreenState extends State<VendorSellRequestsScreen> {
  final _firebaseService = FirebaseSellService();
  late String _vendorId;
  String _vendorName = 'Loading...';
  late Future<List<SellRequest>> _requestsFuture;
  String _filterStatus = 'pending'; // pending, approved, rejected

  @override
  void initState() {
    super.initState();
    _vendorId = FirebaseAuth.instance.currentUser?.uid ?? '';
    _loadVendorName();
    _loadRequests();
  }

  Future<void> _loadVendorName() async {
    final name = await AuthService.getSavedName();
    setState(() => _vendorName = name ?? 'Vendor');
  }

  void _loadRequests() {
    setState(() {
      if (_filterStatus == 'pending') {
        _requestsFuture = _firebaseService.getVendorSellRequests(_vendorId);
      } else {
        // For approved/rejected, need to fetch all and filter
        _requestsFuture = _firebaseService
            .getVendorSellRequestsByStatus(_vendorId, _filterStatus);
      }
    });
  }

  Future<void> _refreshRequests() async {
    _loadRequests();
  }

  Future<void> _approveRequest(SellRequest request) async {
    try {
      await _firebaseService.approveSellRequest(
        request.id,
        request.farmerId,
        _vendorName,
      );
      _refreshRequests();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Approved ${request.farmerName}\'s ${request.cropName}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(SellRequest request) async {
    try {
      await _firebaseService.rejectSellRequest(
        request.id,
        request.farmerId,
        _vendorName,
      );
      _refreshRequests();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Declined ${request.farmerName}\'s ${request.cropName}'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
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
      appBar: AppBar(
        title: const Text('Farmer Sell Requests'),
        backgroundColor: const Color(0xFF1A5C36),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            color: const Color(0xFF1A5C36),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildFilterChip('pending', 'Pending'),
                const SizedBox(width: 8),
                _buildFilterChip('approved', 'Approved'),
                const SizedBox(width: 8),
                _buildFilterChip('rejected', 'Declined'),
              ],
            ),
          ),
          // Requests list
          Expanded(
            child: FutureBuilder<List<SellRequest>>(
              future: _requestsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A5C36)),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _refreshRequests,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A5C36),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final requests = snapshot.data ?? [];

                if (requests.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _filterStatus == 'pending'
                              ? 'No pending requests'
                              : 'No $_filterStatus requests',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshRequests,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final request = requests[index];
                      return _buildRequestCard(request);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String status, String label) {
    final isSelected = _filterStatus == status;
    return GestureDetector(
      onTap: () {
        setState(() => _filterStatus = status);
        _loadRequests();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF1A5C36) : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(SellRequest request) {
    final statusColor = request.status == 'approved'
        ? Colors.green
        : request.status == 'rejected'
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color: statusColor,
              width: 4,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request.farmerName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A5C36),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.cropName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      request.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Details
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDetailItem(
                      Icons.production_quantity_limits,
                      '${request.quantity} kg',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildDetailItem(
                      Icons.attach_money,
                      '₹${request.expectedPrice.toStringAsFixed(0)}/kg',
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.grey[300],
                    ),
                    _buildDetailItem(
                      Icons.call,
                      request.farmerPhone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Timestamp
              Text(
                'Requested: ${_formatDate(request.createdAt)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              if (request.approvedAt != null)
                Text(
                  'Approved: ${_formatDate(request.approvedAt!)}',
                  style: TextStyle(fontSize: 12, color: Colors.green[600]),
                ),
              if (request.rejectedAt != null)
                Text(
                  'Declined: ${_formatDate(request.rejectedAt!)}',
                  style: TextStyle(fontSize: 12, color: Colors.red[600]),
                ),
              const SizedBox(height: 12),

              // Action buttons (only for pending)
              if (request.status == 'pending')
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _rejectRequest(request),
                        icon: const Icon(Icons.close),
                        label: const Text('Decline'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red[300]!),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _approveRequest(request),
                        icon: const Icon(Icons.check),
                        label: const Text('Approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A5C36),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildDetailItem(IconData icon, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF1A5C36)),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
