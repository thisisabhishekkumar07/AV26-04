import 'package:flutter/material.dart';
import '../models/sell_request.dart';
import '../services/firebase_sell_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SellRequestsScreen extends StatefulWidget {
  final bool isFarmer;
  const SellRequestsScreen({super.key, required this.isFarmer});

  @override
  State<SellRequestsScreen> createState() => _SellRequestsScreenState();
}

class _SellRequestsScreenState extends State<SellRequestsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<SellRequest> _requests = [];
  bool _loading = true;
  final FirebaseSellService _firebaseService = FirebaseSellService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.isFarmer ? 3 : 1, vsync: this);
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _loading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        if (widget.isFarmer) {
          _requests = await _firebaseService.getFarmerSellRequests(uid);
        } else {
          _requests = await _firebaseService.getVendorSellRequests(uid);
        }
      }
    } catch (e) {
      debugPrint('Error loading requests: $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  List<SellRequest> _getRequestsForTab(int tabIndex) {
    if (widget.isFarmer) {
      switch (tabIndex) {
        case 0: return _requests.where((r) => r.status == 'pending').toList();
        case 1: return _requests.where((r) => r.status == 'approved').toList();
        case 2: return _requests.where((r) => r.status == 'rejected').toList();
        default: return [];
      }
    } else {
      return _requests.where((r) => r.status == 'pending').toList();
    }
  }

  Future<void> _handleRequestAction(SellRequest request, bool approve) async {
    try {
      await _firebaseService.updateSellRequestStatus(request.id, approve ? 'approved' : 'rejected');
      await _loadRequests(); // Refresh the list
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request ${approve ? 'approved' : 'rejected'} successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.isFarmer ? 'My Sell Requests' : 'Incoming Sell Requests',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black87,
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF1A5C36),
          tabs: widget.isFarmer
              ? const [
                  Tab(text: 'Pending'),
                  Tab(text: 'Approved'),
                  Tab(text: 'Rejected'),
                ]
              : const [
                  Tab(text: 'Requests'),
                ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: List.generate(
                widget.isFarmer ? 3 : 1,
                (index) => _buildRequestsList(_getRequestsForTab(index)),
              ),
            ),
    );
  }

  Widget _buildRequestsList(List<SellRequest> requests) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.isFarmer ? Icons.inventory_2_outlined : Icons.inbox_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              widget.isFarmer ? 'No sell requests found' : 'No incoming requests',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) => _buildRequestCard(requests[index]),
    );
  }

  Widget _buildRequestCard(SellRequest request) {
    final isVendor = !widget.isFarmer;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A5C36).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.agriculture, color: Color(0xFF1A5C36)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.cropName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${request.quantity} kg • ₹${request.expectedPrice}/kg',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.isFarmer) ...[
              Text('Vendor: ${request.vendorName}', style: TextStyle(color: Colors.grey[700])),
              Text('Phone: ${request.vendorPhone}', style: TextStyle(color: Colors.grey[700])),
            ] else ...[
              Text('Farmer: ${request.farmerName}', style: TextStyle(color: Colors.grey[700])),
              Text('Phone: ${request.farmerPhone}', style: TextStyle(color: Colors.grey[700])),
            ],
            Text('Location: ${request.location}', style: TextStyle(color: Colors.grey[700])),
            Text('Date: ${_formatDate(request.createdAt)}', style: TextStyle(color: Colors.grey[700])),
            if (request.status == 'approved' && request.approvedAt != null)
              Text('Approved: ${_formatDate(request.approvedAt!)}', style: TextStyle(color: Colors.grey[700])),
            if (request.status == 'rejected' && request.rejectedAt != null)
              Text('Rejected: ${_formatDate(request.rejectedAt!)}', style: TextStyle(color: Colors.grey[700])),
            if (isVendor && request.status == 'pending') ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _handleRequestAction(request, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A5C36),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _handleRequestAction(request, false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        foregroundColor: Colors.red,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'approved': return const Color(0xFF1A5C36);
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}