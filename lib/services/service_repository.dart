import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/service_item.dart';

class ServiceRepository {
  // Points to: users/<current user id>/services
  CollectionReference<Map<String, dynamic>> get _services {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('services');
  }

  // READ (live)
  Stream<List<ServiceItem>> watchServices() {
    return _services
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ServiceItem.fromDoc).toList());
  }

  // CREATE
  Future<void> addService({
    required String title,
    required String description,
    required String iconName,
  }) {
    return _services.add({
      'title': title.trim(),
      'description': description.trim(),
      'iconName': iconName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE
  Future<void> updateService({
    required String id,
    required String title,
    required String description,
    required String iconName,
  }) {
    return _services.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      'iconName': iconName,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // DELETE
  Future<void> deleteService(String id) {
    return _services.doc(id).delete();
  }
}