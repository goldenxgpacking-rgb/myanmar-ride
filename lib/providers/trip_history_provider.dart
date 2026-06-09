import 'package:flutter/foundation.dart';
import '../models/trip_history.dart';

/// Trip history provider - manages past rides
class TripHistoryProvider extends ChangeNotifier {
  List<TripHistory> _trips = [];

  List<TripHistory> get trips => _trips;
  bool get isEmpty => _trips.isEmpty;

  /// Add a completed trip to history
  void addTrip(TripHistory trip) {
    _trips.insert(0, trip); // newest first
    notifyListeners();
  }

  /// Load mock history data for demo
  void loadMockHistory() {
    _trips = [
      TripHistory(
        id: 'trip_001',
        pickupAddress: 'My Location',
        pickupLat: 16.8661,
        pickupLng: 96.1951,
        dropoffAddress: 'Shwedagon Pagoda',
        dropoffLat: 16.7997,
        dropoffLng: 96.1604,
        distanceKm: 8.2,
        fareKs: 13660,
        rideTypeName: 'Car',
        driverName: 'U Myint Soe',
        vehiclePlate: 'YGN 4K / 5678',
        driverRating: 4.8,
        status: 'completed',
        completedAt: DateTime.now().subtract(const Duration(hours: 2)),
        durationMinutes: 22,
      ),
      TripHistory(
        id: 'trip_002',
        pickupAddress: 'My Location',
        pickupLat: 16.8661,
        pickupLng: 96.1951,
        dropoffAddress: 'Bogyoke Market',
        dropoffLat: 16.8736,
        dropoffLng: 96.1936,
        distanceKm: 3.5,
        fareKs: 7550,
        rideTypeName: 'Car',
        driverName: 'U Khin Maung',
        vehiclePlate: 'YGN 7J / 1234',
        driverRating: 4.5,
        status: 'completed',
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
        durationMinutes: 12,
      ),
      TripHistory(
        id: 'trip_003',
        pickupAddress: 'My Location',
        pickupLat: 16.8661,
        pickupLng: 96.1951,
        dropoffAddress: 'Yangon Airport',
        dropoffLat: 16.9036,
        dropoffLng: 96.1335,
        distanceKm: 12.1,
        fareKs: 18730,
        rideTypeName: 'Car',
        driverName: 'U Aung Kyaw',
        vehiclePlate: 'YGN 9A / 9012',
        driverRating: 5.0,
        status: 'completed',
        completedAt: DateTime.now().subtract(const Duration(days: 3)),
        durationMinutes: 35,
      ),
    ];
    notifyListeners();
  }

  /// Clear all history
  void clearHistory() {
    _trips.clear();
    notifyListeners();
  }
}