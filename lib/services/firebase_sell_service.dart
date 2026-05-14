import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sell_request.dart';
import '../models/notification_model.dart';

class FirebaseSellService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createSellRequest(SellRequest request) async {
    await _firestore.collection('sell_requests').add(request.toMap());
  }

  Future<List<SellRequest>> getFarmerSellRequests(String farmerId) async {
    print('FirebaseSellService: Getting sell requests for farmerId: $farmerId');
    final snapshot = await _firestore
        .collection('sell_requests')
        .where('farmerId', isEqualTo: farmerId)
        .get();

    print('FirebaseSellService: Found ${snapshot.docs.length} sell requests');
    final requests = snapshot.docs
        .map((doc) => SellRequest.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    
    // Sort by createdAt descending
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return requests;
  }

  Future<List<SellRequest>> getVendorSellRequests(String vendorId) async {
    print('FirebaseSellService: Getting vendor sell requests for vendorId: $vendorId');
    final snapshot = await _firestore
        .collection('sell_requests')
        .where('vendorId', isEqualTo: vendorId)
        .where('status', isEqualTo: 'pending')
        .get();

    print('FirebaseSellService: Found ${snapshot.docs.length} pending sell requests for vendor');
    final requests = snapshot.docs
        .map((doc) => SellRequest.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    
    // Sort by createdAt descending
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return requests;
  }

  Future<List<SellRequest>> getVendorSellRequestsByStatus(
    String vendorId,
    String status,
  ) async {
    print('FirebaseSellService: Getting vendor sell requests for vendorId: $vendorId, status: $status');
    final snapshot = await _firestore
        .collection('sell_requests')
        .where('vendorId', isEqualTo: vendorId)
        .where('status', isEqualTo: status)
        .get();

    print('FirebaseSellService: Found ${snapshot.docs.length} $status sell requests for vendor');
    final requests = snapshot.docs
        .map((doc) => SellRequest.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    
    // Sort by createdAt descending
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return requests;
  }

  Future<void> updateSellRequestStatus(String requestId, String status) async {
    final updateData = {'status': status};
    if (status == 'approved') {
      updateData['approvedAt'] = DateTime.now().toIso8601String();
    } else if (status == 'rejected') {
      updateData['rejectedAt'] = DateTime.now().toIso8601String();
    }
    await _firestore.collection('sell_requests').doc(requestId).update(updateData);
  }

  Future<void> createNotification(NotificationModel notification) async {
    await _firestore.collection('notifications').add(notification.toMap());
  }

  Future<List<NotificationModel>> getUserNotifications(String userId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> approveSellRequest(String requestId, String farmerId, String vendorName) async {
    await updateSellRequestStatus(requestId, 'approved');

    // Create notification for farmer
    final notification = NotificationModel(
      id: '', // Will be set by Firestore
      userId: farmerId,
      title: 'Request Approved',
      message: 'Your sell request was approved by $vendorName',
      isRead: false,
      createdAt: DateTime.now(),
    );

    await createNotification(notification);
  }

  Future<void> rejectSellRequest(String requestId, String farmerId, String vendorName) async {
    await updateSellRequestStatus(requestId, 'rejected');

    // Create notification for farmer
    final notification = NotificationModel(
      id: '', // Will be set by Firestore
      userId: farmerId,
      title: 'Request Declined',
      message: 'Your sell request was declined by $vendorName',
      isRead: false,
      createdAt: DateTime.now(),
    );

    await createNotification(notification);
  }
}