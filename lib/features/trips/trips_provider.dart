import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TripsProvider extends ChangeNotifier {
  // Основна колекція "trips"
  final CollectionReference _tripsCollection = FirebaseFirestore.instance.collection('trips');
  
  List<Map<String, dynamic>> _trips = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _selectedTrip;

  // Стан для підколекції "journal_entries"
  List<Map<String, dynamic>> _journalEntries = [];
  bool _isJournalLoading = false;

  List<Map<String, dynamic>> get trips => _trips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get selectedTrip => _selectedTrip;
  
  List<Map<String, dynamic>> get journalEntries => _journalEntries;
  bool get isJournalLoading => _isJournalLoading;

  void selectTrip(Map<String, dynamic>? trip) {
    _selectedTrip = trip;
    _journalEntries = []; 
    if (trip != null) {
      fetchJournalEntries(trip['id']);
    }
    notifyListeners();
  }

  Future<void> fetchTrips() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _tripsCollection.orderBy('created_at', descending: true).get();
      _trips = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error loading trips: $e');
      _errorMessage = 'Failed to load trips';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTrip(Map<String, dynamic> tripData) async {
    try {
      tripData['created_at'] = FieldValue.serverTimestamp();
      final docRef = await _tripsCollection.add(tripData);
      tripData['id'] = docRef.id;
      _trips.insert(0, tripData);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTrip(dynamic id, Map<String, dynamic> tripData) async {
    try {
      await _tripsCollection.doc(id.toString()).update(tripData);
      final index = _trips.indexWhere((t) => t['id'] == id);
      if (index != -1) {
        _trips[index] = {..._trips[index], ...tripData};
        if (_selectedTrip != null && _selectedTrip!['id'] == id) {
          _selectedTrip = _trips[index];
        }
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTrip(dynamic id) async {
    try {
      await _tripsCollection.doc(id.toString()).delete();
      _trips.removeWhere((t) => t['id'] == id);
      if (_selectedTrip != null && _selectedTrip!['id'] == id) {
        _selectedTrip = null;
      }
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> fetchJournalEntries(String tripId) async {
    _isJournalLoading = true;
    notifyListeners();

    try {
      final snapshot = await _tripsCollection
          .doc(tripId)
          .collection('journal_entries') 
          .orderBy('date', descending: true)
          .get();

      _journalEntries = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint("Error fetching journal subcollection: $e");
    } finally {
      _isJournalLoading = false;
      notifyListeners();
    }
  }

  Future<void> addJournalEntry(String tripId, Map<String, dynamic> entryData) async {
    try {
      final docRef = await _tripsCollection
          .doc(tripId)
          .collection('journal_entries')
          .add(entryData);
      
      entryData['id'] = docRef.id;
      _journalEntries.insert(0, entryData);

      updateTrip(tripId, {'entries': '${_journalEntries.length} Entries'});
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}