import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/driver_model.dart';

/// Driver trip provider - manages driver trip state, ride requests
class DriverTripProvider extends ChangeNotifier {
  DriverTripStatus _tripStatus = DriverTripStatus.idle;
  DriverTripStatus get tripStatus => _tripStatus;

  // Current ride info (simulated)
  String? _pickupAddress;
  String? _dropoffAddress;
  String _passengerName = 'Passenger';
  double _fareAmount = 0;
  double _distanceKm = 0;
  int _estimatedMinutes = 0;

  String? get pickupAddress => _pickupAddress;
  String? get dropoffAddress => _dropoffAddress;
  String get passengerName => _passengerName;
  double get fareAmount => _fareAmount;
  double get distanceKm => _distanceKm;
  int get estimatedMinutes => _estimatedMinutes;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _rideRequestTimer;
  bool _isSearchingForRides = false;
  bool get isSearchingForRides => _isSearchingForRides;

  /// Start searching for rides (simulates incoming ride request after delay)
  void startSearching() {
    if (_tripStatus != DriverTripStatus.idle) return;

    _tripStatus = DriverTripStatus.idle; // stay idle but searching
    _isSearchingForRides = true;
    notifyListeners();

    // Simulate a ride request coming in after 5-10 seconds
    _rideRequestTimer?.cancel();
    final delay = Duration(seconds: 5 + (DateTime.now().millisecond % 6));
    _rideRequestTimer = Timer(delay, () {
      if (_isSearchingForRides) {
        _simulateNewRide();
      }
    });
  }

  void stopSearching() {
    _isSearchingForRides = false;
    _rideRequestTimer?.cancel();
    notifyListeners();
  }

  /// Simulate a new ride request from passenger
  void _simulateNewRide() {
    _pickupAddress = 'Bogyoke Aung San Market, Pabedan';
    _dropoffAddress = 'Yangon International Airport, Mingaladon';
    _passengerName = 'Aung Myint';
    _fareAmount = 4500 + (DateTime.now().millisecond % 3000);
    _distanceKm = 8.5 + (DateTime.now().millisecond % 12);
    _estimatedMinutes = 18 + (DateTime.now().millisecond % 15);

    _tripStatus = DriverTripStatus.newRide;
    _isSearchingForRides = false;
    debugPrint('🚕 New ride request: $_pickupAddress → $_dropoffAddress');
    notifyListeners();
  }

  /// Accept the current ride request
  void acceptRide() {
    _tripStatus = DriverTripStatus.accepted;
    debugPrint('✅ Ride accepted - heading to pickup');
    notifyListeners();
  }

  /// Decline/ignore the ride request
  void declineRide() {
    _tripStatus = DriverTripStatus.idle;
    _pickupAddress = null;
    _dropoffAddress = null;
    debugPrint('❌ Ride declined');
    notifyListeners();

    // Auto-start searching again
    if (_isSearchingForRides) {
      startSearching();
    }
  }

  /// Mark as arrived at pickup location
  void markArrived() {
    _tripStatus = DriverTripStatus.arrived;
    debugPrint('📍 Arrived at pickup location');
    notifyListeners();
  }

  /// Start trip (passenger in car)
  void startTrip() {
    _tripStatus = DriverTripStatus.inProgress;
    debugPrint('🚗 Trip started');
    notifyListeners();
  }

  /// Complete trip
  void completeTrip() {
    _tripStatus = DriverTripStatus.completed;
    debugPrint('✅ Trip completed! Fare: Ks ${_fareAmount.toStringAsFixed(0)}');
    notifyListeners();

    // Auto reset to idle after showing completion briefly
    Future.delayed(const Duration(seconds: 3), () {
      resetToIdle();
    });
  }

  /// Cancel trip
  void cancelTrip(String reason) {
    _tripStatus = DriverTripStatus.cancelled;
    _errorMessage = reason;
    debugPrint('⛔ Trip cancelled: $reason');
    notifyListeners();

    Future.delayed(const Duration(seconds: 2), () {
      resetToIdle();
    });
  }

  /// Reset to idle state
  void resetToIdle() {
    _tripStatus = DriverTripStatus.idle;
    _pickupAddress = null;
    _dropoffAddress = null;
    _passengerName = 'Passenger';
    _fareAmount = 0;
    _distanceKm = 0;
    _estimatedMinutes = 0;
    _errorMessage = null;
    notifyListeners();

    // Resume searching if was searching before
    if (_isSearchingForRides) {
      startSearching();
    }
  }

  String get fareDisplay => 'Ks ${_fareAmount.toStringAsFixed(0)}';
  String get distanceDisplay => '${_distanceKm.toStringAsFixed(1)} km';

  @override
  void dispose() {
    _rideRequestTimer?.cancel();
    super.dispose();
  }
}
