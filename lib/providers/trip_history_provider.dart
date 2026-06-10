import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/trip_history.dart';
import '../services/api_service.dart';

/// Trip history provider - manages past rides, fetches from backend
class TripHistoryProvider extends ChangeNotifier {
  List<TripHistory> _trips = [];
  List<TripHistory> get trips => _trips;
  bool get isEmpty => _trips.isEmpty;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Fetch trip history from backend
  Future<void> fetchTrips(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService.get('/api/users/$userId/rides');

      if (result['success'] == true) {
        final rides = result['rides'] as List<dynamic>? ?? [];
        _trips = rides.map((json) => _tripHistoryFromRide(json)).toList();
        debugPrint('Fetched ${_trips.length} trips from backend');
      } else {
        debugPrint('Failed to fetch trips: ${result['message']}');
      }
    } catch (e) {
      debugPrint('fetchTrips error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Convert backend ride JSON to TripHistory model
  TripHistory _tripHistoryFromRide(Map<String, dynamic> json) {
    return TripHistory(
      id: json['id']?.toString() ?? '',
      pickupAddress: json['pickup_address']?.toString() ?? '',
      pickupLat: (json['pickup_lat'] as num?)?.toDouble() ?? 0,
      pickupLng: (json['pickup_lng'] as num?)?.toDouble() ?? 0,
      dropoffAddress: json['dest_address']?.toString() ?? '',
      dropoffLat: (json['dest_lat'] as num?)?.toDouble() ?? 0,
      dropoffLng: (json['dest_lng'] as num?)?.toDouble() ?? 0,
      distanceKm: (json['distance'] as num?)?.toDouble() ?? 0,
      fareKs: ((json['price'] as num?)?.toDouble() ?? 0).toDouble(),
      rideTypeName: json['ride_type']?.toString() ?? 'Car',
      driverName: 'Driver', // backend doesn't store driver name yet
      vehiclePlate: '...', // backend doesn't store plate yet
      driverRating: (json['rating'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'completed',
      completedAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
      durationMinutes: (json['duration'] as num?)?.toInt() ?? 0,
    );
  }

  /// Add a completed trip to local history (called after ride complete)
  void addTrip(TripHistory trip) {
    _trips.insert(0, trip); // newest first
    notifyListeners();
  }

  /// Clear all history
  void clearHistory() {
    _trips.clear();
    notifyListeners();
  }
}
