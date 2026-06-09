import 'package:flutter/material.dart';
import '../models/ride.dart';
import '../models/ride_type.dart';

class RideProvider extends ChangeNotifier {
  RideStatus _status = RideStatus.idle;
  RideStatus get status => _status;

  RideType _selectedRideType = RideType.available[0]; // default: Car
  RideType get selectedRideType => _selectedRideType;

  String _pickupAddress = '';
  String get pickupAddress => _pickupAddress;

  String _dropoffAddress = '';
  String get dropoffAddress => _dropoffAddress;

  double _pickupLat = 16.8661;  // Yangon default
  double _pickupLng = 96.1951;
  double get pickupLat => _pickupLat;
  double get pickupLng => _pickupLng;

  double _dropoffLat = 0;
  double _dropoffLng = 0;
  double get dropoffLat => _dropoffLat;
  double get dropoffLng => _dropoffLng;

  double _estimatedFare = 0;
  double get estimatedFare => _estimatedFare;

  double _estimatedDistanceKm = 0;
  double get estimatedDistanceKm => _estimatedDistanceKm;

  Ride? _currentRide;
  Ride? get currentRide => _currentRide;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setPickup(String address, double lat, double lng) {
    _pickupAddress = address;
    _pickupLat = lat;
    _pickupLng = lng;
    notifyListeners();
  }

  void setDropoff(String address, double lat, double lng) {
    _dropoffAddress = address;
    _dropoffLat = lat;
    _dropoffLng = lng;
    _estimateFare();
    _status = RideStatus.selecting;
    notifyListeners();
  }

  void selectRideType(RideType type) {
    _selectedRideType = type;
    _estimateFare();
    notifyListeners();
  }

  void _estimateFare() {
    if (_dropoffLat == 0) return;
    // Use the route distance if available (set by updateDistance), otherwise rough estimate
    if (_estimatedDistanceKm < 0.1) {
      final dLat = _dropoffLat - _pickupLat;
      final dLng = _dropoffLng - _pickupLng;
      _estimatedDistanceKm = (dLat * dLat + dLng * dLng) * 11132;
      if (_estimatedDistanceKm < 0.5) _estimatedDistanceKm = 0.5;
    }
    _estimatedFare = _selectedRideType.estimateFare(_estimatedDistanceKm);
  }

  /// Update distance from real OSRM routing result
  void updateDistance(double distanceKm) {
    _estimatedDistanceKm = distanceKm;
    if (_estimatedDistanceKm < 0.5) _estimatedDistanceKm = 0.5;
    _estimateFare();
  }

  Future<void> requestRide() async {
    _isLoading = true;
    _status = RideStatus.searching;
    notifyListeners();

    // Simulate finding driver
    await Future.delayed(const Duration(seconds: 3));

    _currentRide = Ride(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      pickupAddress: _pickupAddress,
      dropoffAddress: _dropoffAddress,
      pickupLat: _pickupLat,
      pickupLng: _pickupLng,
      dropoffLat: _dropoffLat,
      dropoffLng: _dropoffLng,
      rideType: _selectedRideType,
      estimatedFare: _estimatedFare,
      estimatedDistanceKm: _estimatedDistanceKm,
      estimatedMinutes: (_estimatedDistanceKm * 3).round(), // rough
      status: RideStatus.driverFound,
      driverName: 'U Myint Soe',
      driverPhone: '09-123456789',
      vehiclePlate: 'YGN 4K / 5678',
      driverRating: 4,
    );

    _status = RideStatus.driverFound;
    _isLoading = false;
    notifyListeners();
  }

  void startRide() {
    _status = RideStatus.inProgress;
    _currentRide = _currentRide?.copyWith(status: RideStatus.inProgress);
    notifyListeners();
  }

  void completeRide() {
    _status = RideStatus.completed;
    notifyListeners();
  }

  void cancelRide() {
    _status = RideStatus.idle;
    _currentRide = null;
    _dropoffAddress = '';
    _dropoffLat = 0;
    _dropoffLng = 0;
    _estimatedFare = 0;
    notifyListeners();
  }

  void reset() {
    _status = RideStatus.idle;
    _currentRide = null;
    _dropoffAddress = '';
    _estimatedFare = 0;
    _estimatedDistanceKm = 0;
    _isLoading = false;
    notifyListeners();
  }
}
