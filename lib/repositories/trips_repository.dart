import 'package:cloud_firestore/cloud_firestore.dart';

class TripsRepository {
  final CollectionReference _tripsCollection =
      FirebaseFirestore.instance.collection('trips');

  Stream<List<Map<String, dynamic>>> getTripsStream() {
    return _tripsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {...data, 'id': doc.id}; 
      }).toList();
    });
  }

  Future<void> addTrip(Map<String, dynamic> tripData) async {
    await _tripsCollection.add(tripData);
  }

  Future<void> updateTrip(String id, Map<String, dynamic> tripData) async {
    await _tripsCollection.doc(id).update(tripData);
  }

  Future<void> deleteTrip(String id) async {
    await _tripsCollection.doc(id).delete();
  }
}