import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final _db = FirebaseFirestore.instance;

  Future<void> logEvent({
    required String type,
    required String location,
    required String status,
  }) async {
    await _db.collection('logs').add({
      'type': type,
      'location': location,
      'status': status,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }
}